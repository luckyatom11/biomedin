-- ============================================================
-- BioMedin - RESET TOTAL DE LA BASE DE DATOS
-- Ejecutar en: Supabase Dashboard -> SQL Editor
--
-- CUIDADO: borra TODO el esquema publico:
--   tablas, secuencias, funciones, triggers, indices, vistas y
--   politicas RLS. Deja el esquema public VACIO y listo para
--   volver a crear con db/esquema.sql + db/datos.sql
--
-- No toca: el proyecto/instancia de Supabase, roles, auth.users,
-- ni las politicas de Storage. Solo se reconstruye el esquema public.
--
-- ORDEN:
--   1. db/drop_todo.sql   <- este archivo
--   2. db/esquema.sql
--   3. db/datos.sql
-- ============================================================

drop schema if exists public cascade;

create schema public;

-- Permisos de Supabase sobre el esquema recien creado
grant usage on schema public to postgres, anon, authenticated, service_role;