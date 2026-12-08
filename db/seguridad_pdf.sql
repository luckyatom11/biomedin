-- ============================================================
-- SEGURIDAD: quien puede escribir en los PDF (15 oct 2026)
-- ============================================================
-- Que hacia esto y por que:
--
-- El bucket "resultados-pdf" tiene la politica de desarrollo
-- "dev_all_storage":  for all  to role public  using (true)
--
-- Eso significa que CUALQUIERA que tenga la llave publica de Supabase
-- (que esta escrita en el codigo de la pagina web, o sea, publica)
-- puede subir, reemplazar y BORRAR los resultados de los pacientes.
--
-- Con esto se cierra: solo un ADMINISTRADOR con sesion iniciada puede
-- escribir. Los PDF se siguen pudiendo ver sin iniciar sesion, porque
-- el bucket es publico y recepcion los abre con un link.
--
-- ACTUALIZADO 18 oct 2026: los que escriben ya no son solo los admin.
-- El PDF se publica SOLO al verificar un analisis y verifica el
-- laboratorista, asi que la politica paso a `puede_publicar_pdf`
-- (admin + laboratorio). Ver db/migracion_publicar_automatico.sql.
-- Recepcion nunca entra a esa lista.
--
-- PEGAR EN: Supabase -> SQL Editor -> New query -> Run
-- Es idempotente: se puede correr las veces que sea.
-- ============================================================

-- ------------------------------------------------------------
-- 1) FUNCION (va PRIMERO: las politicas de abajo la usan)
-- ------------------------------------------------------------
-- Dice si un correo es el de un administrador activo.
-- security definer porque la politica la evalua Supabase con un usuario
-- que solo puede leer, y necesita ver la tabla usuarios.
create or replace function public.es_admin_activo(correo text)
    returns boolean
    language sql
    stable
    security definer
    set search_path = public
    as $$
        select exists (
            select 1
              from public.usuarios
             where lower(email) = lower(es_admin_activo.correo)
               and activo
               and rol = 'admin'
        );
    $$;

-- El que decide hoy quien puede escribir en el bucket: el admin y el
-- laboratorista (que es quien verifica). La de admin se conserva porque
-- ahi se basaba el esquema viejo.
create or replace function public.puede_publicar_pdf(correo text)
    returns boolean
    language sql
    stable
    security definer
    set search_path = public
    as $$
        select exists (
            select 1
              from public.usuarios
             where lower(email) = lower(puede_publicar_pdf.correo)
               and activo
               and rol in ('admin', 'laboratorio')
        );
    $$;

-- ------------------------------------------------------------
-- 2) STORAGE: resultados de los pacientes
-- ------------------------------------------------------------
drop policy if exists "dev_all_storage" on storage.objects;
drop policy if exists "ver_resultados_pdf" on storage.objects;
drop policy if exists "admin_sube_resultados_pdf" on storage.objects;
drop policy if exists "admin_reemplaza_resultados_pdf" on storage.objects;
drop policy if exists "admin_borra_resultados_pdf" on storage.objects;
drop policy if exists "lab_sube_resultados_pdf" on storage.objects;
drop policy if exists "lab_reemplaza_resultados_pdf" on storage.objects;
drop policy if exists "lab_borra_resultados_pdf" on storage.objects;

-- Ver: libre, el bucket es publico (recepcion abre el PDF en el navegador).
create policy "ver_resultados_pdf" on storage.objects
    for select
    using (bucket_id = 'resultados-pdf');

-- Subir / reemplazar / borrar: laboratorio o admin, con sesion iniciada.
-- Se reconoce por el correo con el que entro, contra public.usuarios.
-- Asi NO hace falta guardar la llave maestra de Supabase en la PC.
create policy "lab_sube_resultados_pdf" on storage.objects
    for insert to authenticated
    with check (
        bucket_id = 'resultados-pdf'
        and public.puede_publicar_pdf(auth.jwt() ->> 'email')
    );

create policy "lab_reemplaza_resultados_pdf" on storage.objects
    for update to authenticated
    using (
        bucket_id = 'resultados-pdf'
        and public.puede_publicar_pdf(auth.jwt() ->> 'email')
    )
    with check (bucket_id = 'resultados-pdf');

create policy "lab_borra_resultados_pdf" on storage.objects
    for delete to authenticated
    using (
        bucket_id = 'resultados-pdf'
        and public.puede_publicar_pdf(auth.jwt() ->> 'email')
    );

-- ------------------------------------------------------------
-- 3) TABLA public.pdfs (el registro de que PDF se publico)
-- ------------------------------------------------------------
-- Antes: "dev_all_pdfs" for all to public  (cualquiera podia borrarlo)
drop policy if exists "dev_all_pdfs" on public.pdfs;
drop policy if exists "leer_pdfs" on public.pdfs;

-- Recepcion solo LEE esta tabla (de ahi saca el link del PDF).
create policy "leer_pdfs" on public.pdfs
    for select to authenticated
    using (true);

-- El laboratorio ESCRIBE por su conexion a Postgres (es dueno de la
-- tabla, asi que las reglas de RLS no le aplican), no por aqui.

-- ------------------------------------------------------------
-- COMPROBACION
-- ------------------------------------------------------------
select policyname, cmd, roles::text as rol
  from pg_policies
 where schemaname = 'storage'
    or (schemaname = 'public' and tablename = 'pdfs')
 order by policyname;
