-- ============================================================
-- LIMPIAR DATOS DE PRUEBA (15 oct 2026)
-- ============================================================
-- Deja la base como recien instalada, para empezar a simular en serio.
--
-- SE BORRA:
--   ordenes (20), orden_detalles (13), resultados, pagos (5),
--   pdfs, notificaciones
--   + los 23 pacientes que se crearon en las pruebas
--
-- NO SE TOCA:
--   catalogo_analisis (242), precios_sucursal (242),
--   analisis_campos (469), analisis_componentes (65)
--   sucursales (1), usuarios (3)
--   + los 4 pacientes del seed (Martin, Elena, Ricardo, Sofia)
--
-- El numero de orden se reinicia: la siguiente sera BM-2026-0001.
--
-- PEGAR EN: Supabase -> SQL Editor -> New query -> Run
-- Es idempotente: se puede correr las veces que sea sin romper nada.
-- ============================================================

begin;

-- ------------------------------------------------------------
-- 1. Primero los hijos, despues las padres (por las llaves foraneas)
-- ------------------------------------------------------------
delete from public.notificaciones;
delete from public.pdfs;
delete from public.resultados;
delete from public.pagos;
delete from public.orden_detalles;      -- va antes que ordenes (fk)
delete from public.ordenes;

-- ------------------------------------------------------------
-- 2. Pacientes de las pruebas (se quedan los 4 del seed)
-- ------------------------------------------------------------
delete from public.pacientes
 where nombre ilike 'PRUEBA%'
    or nombre ilike 'hola%'
    or (nombre = 'Miguel Angel' and apellidos like 'Canche%');

-- ------------------------------------------------------------
-- 3. Reiniciar la numeracion de ordenes y los id automaticos
-- ------------------------------------------------------------
alter sequence public.seq_numero_orden restart with 1;

alter table public.ordenes       alter column id restart with 1;
alter table public.orden_detalles alter column id restart with 1;
alter table public.pagos         alter column id restart with 1;
alter table public.pdfs          alter column id restart with 1;

commit;

-- ============================================================
-- LOS PDF DEL BUCKET SE BORRAN DESARROLLO, NO CON ESTE SCRIPT
-- ============================================================
-- Supabase no deja borrar de storage.objects por SQL ("Direct deletion
-- from storage tables is not allowed"), asi que se hace a mano:
--
--   Supabase -> Storage -> resultados-pdf -> borra la carpeta BM-2026-0001
--
-- Son 15 archivos de 415 bytes de una prueba vieja. La tabla `pdfs` ya
-- queda vacia, asi que la app no los muestra; solo se limpian para que
-- el bucket quede como nuevo (y para no dejar PDFs accesibles por link).
-- ============================================================


-- ------------------------------------------------------------
-- COMPROBACION
-- ------------------------------------------------------------
-- Debe salir: catalogo 242 / precios 242 / campos 469 / componentes 65
--             sucursales 1 / usuarios 3 / pacientes 4
--             ordenes 0 / detalles 0 / pagos 0 / pdfs 0 / resultados 0
select 'catalogo_analisis'       as tabla, count(*) from public.catalogo_analisis
union all select 'precios_sucursal',    count(*) from public.precios_sucursal
union all select 'analisis_campos',     count(*) from public.analisis_campos
union all select 'analisis_componentes', count(*) from public.analisis_componentes
union all select 'sucursales',          count(*) from public.sucursales
union all select 'usuarios',            count(*) from public.usuarios
union all select 'pacientes',           count(*) from public.pacientes
union all select 'ordenes',             count(*) from public.ordenes
union all select 'orden_detalles',      count(*) from public.orden_detalles
union all select 'resultados',          count(*) from public.resultados
union all select 'pagos',               count(*) from public.pagos
union all select 'pdfs',                count(*) from public.pdfs
union all select 'notificaciones',      count(*) from public.notificaciones
union all select 'PDFs en el bucket',   count(*) from storage.objects
order by 1;
