-- ============================================================
-- MIGRACION: marcar cada PRUEBA como impresa (15 oct 2026)
-- ============================================================
-- Antes de esto la web marcaba la ORDEN entera como 'impreso' al
-- imprimir un solo resultado. Con perfiles eso era mentiroso: al
-- imprimir 1 de 4 pruebas, las 4 salian con "Impreso".
--
-- Ahora cada detalle (prueba) lleva su propia marca, y la orden pasa
-- a 'impreso' solo cuando TODAS sus pruebas fueron entregadas.
--
-- PEGAR EN: Supabase -> SQL Editor -> New query -> Run
-- Es idempotente: si ya existe la columna, no hace nada.
-- ============================================================

alter table public.orden_detalles
    add column if not exists impreso boolean not null default false;

alter table public.orden_detalles
    add column if not exists impreso_en timestamptz;

-- Las ordenes que YA estaban en 'impreso' se reflejan tal cual: sus
-- pruebas se marcan como entregadas para no perder el historico.
update public.orden_detalles d
   set impreso = true,
       impreso_en = o.fecha
  from public.ordenes o
 where o.id = d.orden_id
   and o.estado = 'impreso'
   and d.impreso = false;

-- Comprobacion
select count(*) as detalles,
       count(*) filter (where impreso) as impresos
  from public.orden_detalles;
