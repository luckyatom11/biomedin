-- ============================================================
-- EL PDF SE PUBLICA SOLO AL VERIFICAR (18 oct 2026)
-- ============================================================
-- Que cambio:
--
-- Antes el PDF era un paso APARTE: el quimico verificaba el analisis y
-- despues, en otra pantalla ("Seleccion de PDF"), alguien pulsaba
-- "Publicar para recepcion". Si no se pulsaba, Recepcion veia:
--     "Este analisis aun no tiene resultados PDF disponibles.
--      Pide al laboratorio que lo publique."
--
-- Ahora al VERIFICAR el analisis la app genera el PDF y lo sube sola.
-- Verificar es el unico paso.
--
-- ESTE SCRIPT ES OBLIGATORIO, sin el la subida se rebota:
-- la politica del bucket pedia rol = 'admin' y hoy NO HAY NINGUN
-- admin en el sistema. Ademas, aunque hubiera uno, quien verifica es
-- el laboratorista, no el admin: asi que la politica tambien era
-- incorrecta para el flujo nuevo.
--
-- La funcion `es_admin_activo` de seguridad_pdf.sql se queda (no se
-- borra, por si algo la usa), pero las politicas del bucket ahora
-- pasan por `puede_publicar_pdf`, que acepta admin Y laboratorio.
--
-- Recepcion NO puede publicar: su rol no esta en la lista.
--
-- PEGAR EN: Supabase -> SQL Editor -> New query -> Run
-- Es idempotente: se puede correr las veces que sea.
-- ============================================================


-- ------------------------------------------------------------
-- 1) FUNCION (va PRIMERO: las politicas de abajo la usan)
-- ------------------------------------------------------------
-- Dice si un correo es de un usuario ACTIVO que puede publicar
-- resultados: el administrador o el laboratorista.
--
-- security definer porque la politica la evalua Supabase con un
-- usuario que solo puede leer, y necesita ver la tabla usuarios.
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
-- 2) STORAGE: reescribir las 3 politicas de escritura
-- ------------------------------------------------------------
-- SeVer: libre, el bucket es publico (recepcion abre el PDF en el
-- navegador). Esa politica no se toca.
drop policy if exists "admin_sube_resultados_pdf" on storage.objects;
drop policy if exists "admin_reemplaza_resultados_pdf" on storage.objects;
drop policy if exists "admin_borra_resultados_pdf" on storage.objects;
drop policy if exists "lab_sube_resultados_pdf" on storage.objects;
drop policy if exists "lab_reemplaza_resultados_pdf" on storage.objects;
drop policy if exists "lab_borra_resultados_pdf" on storage.objects;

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
-- 3) UN PDF POR ANALISIS (no habria debido haber duplicados)
-- ------------------------------------------------------------
-- Recepcion lo lee con maybeSingle(): si un analisis tuviera DOS filas,
-- Supabase responde con error y recepcion NO puede ver ese resultado
-- (ni el otro tampoco). Por eso la tabla exige un PDF por analisis.
--
-- Primero se borra el sobrante, dejando el MAS NUEVO (created_at, y a
-- Equal el id, que es lo unico que no puede empatar).
delete from public.pdfs a
      using public.pdfs b
      where a.orden_detalle_id = b.orden_detalle_id
        and (a.created_at, a.id) < (b.created_at, b.id);

alter table public.pdfs
    drop constraint if exists uq_pdfs_orden_detalle;

alter table public.pdfs
    add constraint uq_pdfs_orden_detalle unique (orden_detalle_id);


-- ------------------------------------------------------------
-- 4) COMPROBACION
-- ------------------------------------------------------------
-- La columna "quien" debe decir "admin, laboratorio" y NUNCA
-- "admin" sola: si sigue diciendo "admin", la politica vieja sigue
-- viva y la subida se va a seguir rebotando.
select policyname, cmd, roles::text as rol, qual
  from pg_policies
 where schemaname = 'storage'
   and policyname like '%resultados_pdf'
 order by cmd, policyname;

-- Que usuarios pueden publicar (rol <> 'recepcion' y activo).
select email, rol, activo, public.puede_publicar_pdf(email) as puede_publicar
  from public.usuarios
 order by rol, email;

-- Debe salir 0 duplicados y 1 por analisis.
select count(*) as pdfs_duplicados
  from (select orden_detalle_id from public.pdfs group by orden_detalle_id having count(*) > 1) d;
