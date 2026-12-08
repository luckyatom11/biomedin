-- ============================================================
-- SEGURIDAD: cerrar las 13 tablas al acceso anonimo (15 oct 2026)
-- ============================================================
-- Que pasaba: TODAS las tablas tenian una politica de desarrollo
-- "dev_all_*  for all to public  using (true)".
--
-- La llave publica de Supabase esta escrita en el codigo HTML de la
-- pagina de Recepcion, o sea que NO es un secreto: cualquiera que
-- abriera la pagina podia leer Y BORRAR pacientes, ordenes, usuarios
-- (con su password_hash) y precios. Comprobado antes de este cambio:
-- con solo la llave publica se leyeron 27 pacientes y 20 ordenes.
--
-- Con este script:
--   · anon (la llave publica)   -> SIN acceso a nada
--   · authenticated (con sesion) -> lo que la web necesita, tabla por tabla
--   · la app de escritorio       -> no se ve afectada (va por su
--     conexion a Postgres y es duena de las tablas, asi que RLS no le
--     aplica a ella)
--
-- PEGAR EN: Supabase -> SQL Editor -> New query -> Run
-- Es idempotente: se puede correr las veces que sea.
-- ============================================================

-- Se borran TODAS las politicas de desarrollo (se llaman "dev_*"). Se hace
-- en bloque porque sus nombres varian ("dev_all_campos", "dev_all_catalogo",
-- "dev_all_detalles", "dev_select_usuarios"...).
do $$
declare
    r record;
begin
    for r in
        select tablename, policyname
          from pg_policies
         where schemaname = 'public'
           and policyname like 'dev\_%' escape '\'
    loop
        execute format('drop policy if exists %I on public.%I', r.policyname, r.tablename);
    end loop;
end $$;


alter table public.sucursales enable row level security;
drop policy if exists "web_lectura_sucursales" on public.sucursales;
create policy "web_lectura_sucursales"
    on public.sucursales
    for select to authenticated
    using (true);

alter table public.usuarios enable row level security;
drop policy if exists "web_lectura_usuarios" on public.usuarios;
create policy "web_lectura_usuarios"
    on public.usuarios
    for select to authenticated
    using (true);

alter table public.catalogo_analisis enable row level security;
drop policy if exists "web_lectura_catalogo_analisis" on public.catalogo_analisis;
create policy "web_lectura_catalogo_analisis"
    on public.catalogo_analisis
    for select to authenticated
    using (true);

alter table public.precios_sucursal enable row level security;
drop policy if exists "web_lectura_precios_sucursal" on public.precios_sucursal;
create policy "web_lectura_precios_sucursal"
    on public.precios_sucursal
    for select to authenticated
    using (true);

alter table public.analisis_campos enable row level security;
drop policy if exists "web_lectura_analisis_campos" on public.analisis_campos;
create policy "web_lectura_analisis_campos"
    on public.analisis_campos
    for select to authenticated
    using (true);

alter table public.analisis_componentes enable row level security;
drop policy if exists "web_lectura_analisis_componentes" on public.analisis_componentes;
create policy "web_lectura_analisis_componentes"
    on public.analisis_componentes
    for select to authenticated
    using (true);

alter table public.pacientes enable row level security;
drop policy if exists "web_lectura_pacientes" on public.pacientes;
create policy "web_lectura_pacientes"
    on public.pacientes
    for select to authenticated
    using (true);
drop policy if exists "web_inserta_pacientes" on public.pacientes;
create policy "web_inserta_pacientes"
    on public.pacientes
    for insert to authenticated
    with check (true);
drop policy if exists "web_actualiza_pacientes" on public.pacientes;
create policy "web_actualiza_pacientes"
    on public.pacientes
    for update to authenticated
    using (true) with check (true);

alter table public.ordenes enable row level security;
drop policy if exists "web_lectura_ordenes" on public.ordenes;
create policy "web_lectura_ordenes"
    on public.ordenes
    for select to authenticated
    using (true);
drop policy if exists "web_inserta_ordenes" on public.ordenes;
create policy "web_inserta_ordenes"
    on public.ordenes
    for insert to authenticated
    with check (true);
drop policy if exists "web_actualiza_ordenes" on public.ordenes;
create policy "web_actualiza_ordenes"
    on public.ordenes
    for update to authenticated
    using (true) with check (true);

alter table public.orden_detalles enable row level security;
drop policy if exists "web_lectura_orden_detalles" on public.orden_detalles;
create policy "web_lectura_orden_detalles"
    on public.orden_detalles
    for select to authenticated
    using (true);
drop policy if exists "web_inserta_orden_detalles" on public.orden_detalles;
create policy "web_inserta_orden_detalles"
    on public.orden_detalles
    for insert to authenticated
    with check (true);
drop policy if exists "web_actualiza_orden_detalles" on public.orden_detalles;
create policy "web_actualiza_orden_detalles"
    on public.orden_detalles
    for update to authenticated
    using (true) with check (true);

alter table public.pagos enable row level security;
drop policy if exists "web_lectura_pagos" on public.pagos;
create policy "web_lectura_pagos"
    on public.pagos
    for select to authenticated
    using (true);
drop policy if exists "web_inserta_pagos" on public.pagos;
create policy "web_inserta_pagos"
    on public.pagos
    for insert to authenticated
    with check (true);

alter table public.notificaciones enable row level security;
drop policy if exists "web_lectura_notificaciones" on public.notificaciones;
create policy "web_lectura_notificaciones"
    on public.notificaciones
    for select to authenticated
    using (true);
drop policy if exists "web_actualiza_notificaciones" on public.notificaciones;
create policy "web_actualiza_notificaciones"
    on public.notificaciones
    for update to authenticated
    using (true) with check (true);

alter table public.pdfs enable row level security;
drop policy if exists "web_lectura_pdfs" on public.pdfs;
create policy "web_lectura_pdfs"
    on public.pdfs
    for select to authenticated
    using (true);

alter table public.resultados enable row level security;
-- public.resultados: sin politicas (ni anon ni authenticated). solo la app de escritorio, por su conexion a Postgres (es duena de la tabla, asi que RLS no le aplica).

-- La llave publica (rol anon) se queda SIN acceso a todo lo demas.
revoke all on all tables    in schema public from anon;
revoke all on all sequences in schema public from anon;

-- ------------------------------------------------------------
-- COMPROBACION
-- ------------------------------------------------------------
-- Deben salir SOLO politicas web_*; ninguna dev_* y ninguna con rol public.
select tablename, policyname, cmd, roles::text as rol
  from pg_policies
 where schemaname = 'public'
 order by tablename, cmd;
