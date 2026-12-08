-- ============================================================
-- MIGRACION: tipo de entrega de los resultados (15 oct 2026)
-- ============================================================
-- Para que la BASE YA CARGADA tenga la columna (la web y la app de
-- escritorio la necesitan para no tronarse).
--
-- PEGAR EN: Supabase -> SQL Editor -> New query -> Run
--
-- Es idempotente: si ya existe la columna, no hace nada.
-- NO borra datos ni cambia nada mas de la tabla.
-- ============================================================

alter table public.ordenes
    add column if not exists tipo_entrega varchar(20) default 'impresos';

-- La lista de valores validos. Si la columna ya existed sin restriccion,
-- primero se suelta la anterior (if exists) para no chocar.
alter table public.ordenes
    drop constraint if exists ck_ordenes_tipo_entrega;

alter table public.ordenes
    add constraint ck_ordenes_tipo_entrega
    check (tipo_entrega in ('digital', 'impresos', 'digital_impresos'));

-- Las ordenes que ya existen (creadas antes de este campo) se marcan como
-- 'impresos', que era como se entregaban antes.
update public.ordenes
   set tipo_entrega = 'impresos'
 where tipo_entrega is null;

-- Comprobacion: debe salir la columna y el conteo por tipo.
select tipo_entrega, count(*)
  from public.ordenes
 group by tipo_entrega
 order by 1;
