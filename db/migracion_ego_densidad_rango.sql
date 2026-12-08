-- ============================================================
-- MIGRACION: rango de referencia de la Densidad en el EGO
-- ============================================================
-- Cambia el limite inferior de 1.005 a 1.000 (queda 1.000 - 1.030).
-- Se actualizan las dos cosas que usa la app:
--   * referencia  -> texto que se imprime en la captura y el PDF
--   * rango_min   -> valor con el que se evalua "fuera de rango"
--
-- PEGAR EN: Supabase -> SQL Editor -> New query -> Run
--
-- Es idempotente: si ya esta aplicado, deja el mismo valor.
-- NO borra datos ni toca otros campos del catalogo.
-- ============================================================

update public.analisis_campos
   set referencia = 'Densidad: 1.000 - 1.030',
       rango_min  = 1.000,
       rango_max  = 1.030
 where analisis_id = 119
   and orden = 3;

-- Comprobacion: debe salir "Densidad: 1.000 - 1.030" con min 1.00 y max 1.03.
select analisis_id, orden, nombre, referencia, rango_min, rango_max
  from public.analisis_campos
 where analisis_id = 119
   and orden = 3;
