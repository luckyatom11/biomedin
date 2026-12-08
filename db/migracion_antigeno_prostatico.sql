-- ============================================================
-- MIGRACION: Marcadores de Antigeno Prostatico (perfil 250)
-- Carpeta: examenes_ejemplos/perfiles
--
-- Objetivo: dejar el perfil de antigenos prostaticos con sus
--          estudios y limites de referencia al dia.
--
-- Notas:
--   - PSA total: 0 - 4.0 ng/mL
--   - PSA libre: 0 - 4.0 ng/mL (valor total) ; % libre/total > 25
--
-- Idempotente: se puede correr varias veces.
-- ============================================================

begin;

-- ------------------------------------------------------------
-- 1. PSA TOTAL
--    Estudio: Antigeno prostatico (PSA)
--    Referencia: 0 - 4.0 ng/mL
-- ------------------------------------------------------------
update public.analisis_campos
set nombre = 'PSA TOTAL',
    unidad = 'ng/mL',
    referencia = '0 - 4.0 ng/mL',
    rango_min = 0.00,
    rango_max = 4.00,
    tipo_dato = 'numerico'
where analisis_id = 250
  and orden = 1;

-- ------------------------------------------------------------
-- 2. PSA LIBRE
--    Estudio: Antigeno prostatico (PSA) Libre
--    Referencia: 0 - 4.0 ng/mL (valor total)
-- ------------------------------------------------------------
update public.analisis_campos
set nombre = 'PSA LIBRE',
    unidad = 'ng/mL',
    referencia = '0 - 4.0 ng/mL',
    tipo_dato = 'numerico'
where analisis_id = 250
  and orden = 2;

-- ------------------------------------------------------------
-- 3. % PSA LIBRE / TOTAL
--    Calculo: relacion PSA libre / PSA total > 25
-- ------------------------------------------------------------
update public.analisis_campos
set nombre = '% PSA LIBRE / TOTAL',
    unidad = '%',
    referencia = '> 25',
    rango_min = 25.00,
    tipo_dato = 'numerico'
where analisis_id = 250
  and orden = 3;

commit;
