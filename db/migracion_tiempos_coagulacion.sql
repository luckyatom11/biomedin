-- ============================================================
-- MIGRACION: Tiempos de Coagulacion (perfil 251)
-- Carpeta: examenes_ejemplos/perfiles
--
-- Objetivo: dejar los tiempos de coagulacion con sus limites
--          de referencia al dia.
--
-- Notas:
--   - TP (tiempo de protrombina): 9.4 - 12.5
--   - TTPa (tiempo de tromboplastina parcial activada): 25 - 35
--   - TT (tiempo de trombina): 10 - 15
--   - Fibrinogeno: pendiente de confirmacion
--
-- Idempotente: se puede correr varias veces.
-- ============================================================

begin;

-- ------------------------------------------------------------
-- 1. TP (tiempo de protrombina)
--    Referencia: 9.4 - 12.5
-- ------------------------------------------------------------
update public.analisis_campos
set nombre = 'TP (tiempo de protrombina)',
    unidad = 'segundos',
    referencia = '9.4 - 12.5',
    rango_min = 9.40,
    rango_max = 12.50,
    tipo_dato = 'numerico'
where analisis_id = 251
  and orden = 1;

-- ------------------------------------------------------------
-- 2. TTPa (tiempo de tromboplastina parcial activada)
--    Referencia: 25 - 35
-- ------------------------------------------------------------
update public.analisis_campos
set nombre = 'TTPa (tiempo de tromboplastina parcial activada)',
    unidad = 'segundos',
    referencia = '25 - 35',
    rango_min = 25.00,
    rango_max = 35.00,
    tipo_dato = 'numerico'
where analisis_id = 251
  and orden = 2;

-- ------------------------------------------------------------
-- 3. TT (tiempo de trombina)
--    Referencia: 10 - 15
-- ------------------------------------------------------------
update public.analisis_campos
set nombre = 'Tiempo de trombina (TT)',
    unidad = 'segundos',
    referencia = '10 - 15',
    rango_min = 10.00,
    rango_max = 15.00,
    tipo_dato = 'numerico'
where analisis_id = 251
  and orden = 3;

-- ------------------------------------------------------------
-- 4. Fibrinogeno
--    Referencia: por confirmar
-- ------------------------------------------------------------
update public.analisis_campos
set nombre = 'Fibrinogeno',
    unidad = 'mg/dL',
    referencia = 'por confirmar',
    tipo_dato = 'numerico'
where analisis_id = 251
  and orden = 4;

commit;
