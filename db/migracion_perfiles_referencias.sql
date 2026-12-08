-- ============================================================
-- Perfiles: referencias tomadas de los reportes de ejemplo
-- Carpeta: examenes_ejemplos/perfiles
--
-- - Corrige los limites de referencia que no coincidian.
-- - Agrega las pruebas que faltaban en los perfiles de la carpeta
--   (tiroideo, lipidos y reacciones febriles).
-- - Reordena los componentes de los perfiles para que el PDF salga
--   en el mismo orden que los reportes de ejemplo.
--
-- Es idempotente: se puede correr varias veces.
-- No borra campos que ya tengan resultados capturados.
-- ============================================================

begin;

-- ------------------------------------------------------------
-- 1. PROTEINA C REACTIVA
--    Reporte: 0.00 - 1.00 mg/dL
-- ------------------------------------------------------------
update public.analisis_campos
set unidad = 'mg/dL',
    referencia = '0.00 - 1.00 mg/dL',
    rango_min = 0.00,
    rango_max = 1.00,
    tipo_dato = 'numerico'
where analisis_id = 193
  and nombre = 'PROTEINA C REACTIVA (PCR)';

update public.analisis_campos
set nombre = 'PROTEINA C REACTIVA'
where analisis_id = 193
  and nombre = 'PROTEINA C REACTIVA (PCR)';

-- ------------------------------------------------------------
-- 2. FACTOR REUMATOIDE
--    Reporte: NEGATIVO < 8 IU/mL
--    Se deja un solo campo (antes habia Negativo/Positivo/Latex).
-- ------------------------------------------------------------
delete from public.analisis_campos c
where c.analisis_id = 124
  and not exists (select 1 from public.resultados r where r.campo_id = c.id);

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato, valor_esperado)
select 124, 1, 'FACTOR REUMATOIDE', 'UI/mL', 'Negativo < 8 UI/mL',
       'NEFELOMETRIA / LATEX', 'cualitativo', 'NEGATIVO'
where not exists (
    select 1 from public.analisis_campos
    where analisis_id = 124 and nombre = 'FACTOR REUMATOIDE'
);

-- ------------------------------------------------------------
-- 3. ANTIESTREPTOLISINA O (ASO)
--    Reporte: NEGATIVO < 200 UI/mL
-- ------------------------------------------------------------
update public.analisis_campos
set referencia = 'Negativo < 200 UI/mL',
    rango_max = 200.00,
    tipo_dato = 'clasificacion',
    valor_esperado = 'NEGATIVO'
where analisis_id = 50
  and nombre = 'ANTIESTREPTOLISINA O';

-- ------------------------------------------------------------
-- 4. PERFIL DE HIERRO
--    Reporte: Hierro 49 - 181, CTFH 261 - 462,
--             % saturacion 20 - 50, Transferrina 163 - 344,
--             Ferritina 12 - 300
-- ------------------------------------------------------------
update public.analisis_campos
set nombre = 'HIERRO SERICO',
    referencia = '49 - 181 mcg/dL',
    rango_min = 49.00,
    rango_max = 181.00
where analisis_id = 144;

update public.analisis_campos
set referencia = '12 - 300 ng/mL',
    rango_min = 12.00,
    rango_max = 300.00
where analisis_id = 125;

update public.analisis_campos
set referencia = '163 - 344 mg/dL',
    rango_min = 163.00,
    rango_max = 344.00
where analisis_id = 244;

update public.analisis_campos
set nombre = 'CAPACIDAD TOTAL DE FIJACION DE HIERRO (TIBC)',
    referencia = '261 - 462 mcg/dL',
    rango_min = 261.00,
    rango_max = 462.00
where analisis_id = 245;

update public.analisis_campos
set referencia = '20 - 50 %',
    rango_min = 20.00,
    rango_max = 50.00
where analisis_id = 248;

-- Orden del reporte: hierro, CTFH, saturacion, transferrina, ferritina
update public.analisis_componentes set orden = 1 where analisis_id = 170 and componente_id = 144;
update public.analisis_componentes set orden = 2 where analisis_id = 170 and componente_id = 245;
update public.analisis_componentes set orden = 3 where analisis_id = 170 and componente_id = 248;
update public.analisis_componentes set orden = 4 where analisis_id = 170 and componente_id = 244;
update public.analisis_componentes set orden = 5 where analisis_id = 170 and componente_id = 125;

-- ------------------------------------------------------------
-- 5. PERFIL DE LIPIDOS
--    Reporte: Colesterol hasta 200, Trigliceridos hasta 160,
--             HDL 35 - 65, VLDL 6 - 30, LDL 0 - 160,
--             Lipidos totales hasta 1000, indices de riesgo.
-- ------------------------------------------------------------
update public.analisis_campos
set referencia = 'Hasta 200 mg/dL',
    rango_min = null,
    rango_max = 200.00,
    orden = 1
where id = 298;

update public.analisis_campos
set referencia = 'Hasta 160 mg/dL',
    rango_min = null,
    rango_max = 160.00,
    orden = 2
where id = 299;

update public.analisis_campos
set referencia = '35 - 65 mg/dL',
    rango_min = 35.00,
    rango_max = 65.00,
    orden = 3
where id = 300;

-- LDL pasa al lugar 5 del reporte y VLDL al 4.
update public.analisis_campos
set referencia = '0 - 160 mg/dL',
    rango_min = 0.00,
    rango_max = 160.00,
    orden = 5
where id = 301;

update public.analisis_campos
set referencia = '6 - 30 mg/dL',
    rango_min = 6.00,
    rango_max = 30.00,
    orden = 4
where id = 302;

update public.analisis_campos
set referencia = '< 4.5',
    rango_min = null,
    rango_max = 4.50,
    orden = 7
where id = 303;

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, rango_min, rango_max, referencia, metodo, tipo_dato)
select 171, 6, 'Lipidos totales', 'mg/dL', null, 1000.00, 'Hasta 1000 mg/dL',
       'ENZIMATICO COLORIMETRICO', 'numerico'
where not exists (
    select 1 from public.analisis_campos where analisis_id = 171 and nombre = 'Lipidos totales'
);

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
select 171, 8, 'Indice de Rouffy', '',
       'RIESGO BAJO: > 0.45 | RIESGO PROMEDIO: 0.23 - 0.45 | RIESGO ALTO: < 0.23',
       'CALCULO', 'numerico'
where not exists (
    select 1 from public.analisis_campos where analisis_id = 171 and nombre = 'Indice de Rouffy'
);

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
select 171, 9, 'Colesterol total/Col. HDL', '',
       'RIESGO BAJO: 0.0 - 3.4 | RIESGO PROMEDIO: 3.5 - 5.0 | RIESGO ALTO: > 5.0',
       'CALCULO', 'numerico'
where not exists (
    select 1 from public.analisis_campos where analisis_id = 171 and nombre = 'Colesterol total/Col. HDL'
);

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
select 171, 10, 'Colesterol LDL/Col. HDL', '',
       'RIESGO BAJO: 0.0 - 1.0 | RIESGO PROMEDIO: 1.1 - 3.5 | RIESGO ALTO: > 3.5',
       'CALCULO', 'numerico'
where not exists (
    select 1 from public.analisis_campos where analisis_id = 171 and nombre = 'Colesterol LDL/Col. HDL'
);

-- ------------------------------------------------------------
-- 6. REACCIONES FEBRILES
--    Reporte: S. typhi O/H, S. paratyphi A/B, Brucella, Proteus OX-19
--    Todos NEGATIVO.
-- ------------------------------------------------------------
delete from public.analisis_campos c
where c.analisis_id = 209
  and not exists (select 1 from public.resultados r where r.campo_id = c.id);

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato, valor_esperado)
select 209, 1, 'S. TYPHI "O"', 'TITULO', 'Negativo', 'AGLUTINACION', 'cualitativo', 'NEGATIVO'
where not exists (select 1 from public.analisis_campos where analisis_id = 209 and nombre = 'S. TYPHI "O"');

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato, valor_esperado)
select 209, 2, 'S. TYPHI "H"', 'TITULO', 'Negativo', 'AGLUTINACION', 'cualitativo', 'NEGATIVO'
where not exists (select 1 from public.analisis_campos where analisis_id = 209 and nombre = 'S. TYPHI "H"');

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato, valor_esperado)
select 209, 3, 'S. PARATYPHI "A"', 'TITULO', 'Negativo', 'AGLUTINACION', 'cualitativo', 'NEGATIVO'
where not exists (select 1 from public.analisis_campos where analisis_id = 209 and nombre = 'S. PARATYPHI "A"');

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato, valor_esperado)
select 209, 4, 'S. PARATYPHI "B"', 'TITULO', 'Negativo', 'AGLUTINACION', 'cualitativo', 'NEGATIVO'
where not exists (select 1 from public.analisis_campos where analisis_id = 209 and nombre = 'S. PARATYPHI "B"');

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato, valor_esperado)
select 209, 5, 'BRUCELLA ABORTUS', 'TITULO', 'Negativo', 'AGLUTINACION', 'cualitativo', 'NEGATIVO'
where not exists (select 1 from public.analisis_campos where analisis_id = 209 and nombre = 'BRUCELLA ABORTUS');

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato, valor_esperado)
select 209, 6, 'PROTEUS OX-19', 'TITULO', 'Negativo', 'AGLUTINACION', 'cualitativo', 'NEGATIVO'
where not exists (select 1 from public.analisis_campos where analisis_id = 209 and nombre = 'PROTEUS OX-19');

-- ------------------------------------------------------------
-- 7. PERFIL TIROIDEO
--    Reporte: T3 total 0.64 - 1.52, T3 libre 1.88 - 3.18,
--             T4 total 4.87 - 11.72, T4 libre 0.70 - 1.48,
--             IFT4 5.06 - 9.42, Capacidad T3 0.69 - 1.41,
--             TSH 0.35 - 4.94, Yodo proteico 2.9 - 8.1.
-- ------------------------------------------------------------
update public.analisis_campos
set referencia = '0.35 - 4.94 uUI/mL', rango_min = 0.35, rango_max = 4.94
where analisis_id = 148;

update public.analisis_campos
set referencia = '0.64 - 1.52 ng/mL', rango_min = 0.64, rango_max = 1.52
where analisis_id = 246;

update public.analisis_campos
set referencia = '1.88 - 3.18 pg/mL', rango_min = 1.88, rango_max = 3.18
where analisis_id = 247;

update public.analisis_campos
set referencia = '4.87 - 11.72 mcg/dL', rango_min = 4.87, rango_max = 11.72
where analisis_id = 221;

update public.analisis_campos
set referencia = '0.70 - 1.48 ng/dL', rango_min = 0.70, rango_max = 1.48
where analisis_id = 220;

-- Nuevas pruebas del perfil tiroideo.
do $$
declare
    v_ift4 bigint;
    v_cap_t3 bigint;
    v_yodo bigint;
begin
    select id into v_ift4
    from public.catalogo_analisis
    where nombre = 'IFT4 (Indice de la fijacion de la tiroxina)';

    if v_ift4 is null then
        insert into public.catalogo_analisis (nombre, nombre_reporte, tipo_muestra, activo)
        values ('IFT4 (Indice de la fijacion de la tiroxina)', 'IFT4', 'Suero', true)
        returning id into v_ift4;

        insert into public.analisis_campos
            (analisis_id, orden, nombre, unidad, rango_min, rango_max, referencia, metodo, tipo_dato)
        values (v_ift4, 1, 'IFT4', 'mcg/dL', 5.06, 9.42, '5.06 - 9.42 mcg/dL',
                'QUIMIOLUMINISCENCIA (CMIA)', 'numerico');
    end if;

    select id into v_cap_t3
    from public.catalogo_analisis
    where nombre = 'Capacidad T3';

    if v_cap_t3 is null then
        insert into public.catalogo_analisis (nombre, nombre_reporte, tipo_muestra, activo)
        values ('Capacidad T3', 'CAPACIDAD T3', 'Suero', true)
        returning id into v_cap_t3;

        insert into public.analisis_campos
            (analisis_id, orden, nombre, unidad, rango_min, rango_max, referencia, metodo, tipo_dato)
        values (v_cap_t3, 1, 'CAPACIDAD T3', 'Unidades T Uptak', 0.69, 1.41,
                '0.69 - 1.41 Unidades T Uptak', 'QUIMIOLUMINISCENCIA (CMIA)', 'numerico');
    end if;

    select id into v_yodo
    from public.catalogo_analisis
    where nombre = 'Yodo proteico';

    if v_yodo is null then
        insert into public.catalogo_analisis (nombre, nombre_reporte, tipo_muestra, activo)
        values ('Yodo proteico', 'YODO PROTEICO', 'Suero', true)
        returning id into v_yodo;

        insert into public.analisis_campos
            (analisis_id, orden, nombre, unidad, rango_min, rango_max, referencia, metodo, tipo_dato)
        values (v_yodo, 1, 'YODO PROTEICO', 'mcg/dL', 2.9, 8.1, '2.9 - 8.1 mcg/dL',
                'COLORIMETRICO', 'numerico');
    end if;

    -- Orden del reporte: T3 total, T3 libre, T4 total, T4 libre,
    -- IFT4, capacidad T3, TSH, yodo proteico.
    insert into public.analisis_componentes (analisis_id, componente_id, orden)
    select 186, 246, 1
    where not exists (select 1 from public.analisis_componentes where analisis_id = 186 and componente_id = 246);

    insert into public.analisis_componentes (analisis_id, componente_id, orden)
    select 186, 247, 2
    where not exists (select 1 from public.analisis_componentes where analisis_id = 186 and componente_id = 247);

    insert into public.analisis_componentes (analisis_id, componente_id, orden)
    select 186, 221, 3
    where not exists (select 1 from public.analisis_componentes where analisis_id = 186 and componente_id = 221);

    insert into public.analisis_componentes (analisis_id, componente_id, orden)
    select 186, 220, 4
    where not exists (select 1 from public.analisis_componentes where analisis_id = 186 and componente_id = 220);

    insert into public.analisis_componentes (analisis_id, componente_id, orden)
    select 186, v_ift4, 5
    where not exists (select 1 from public.analisis_componentes where analisis_id = 186 and componente_id = v_ift4);

    insert into public.analisis_componentes (analisis_id, componente_id, orden)
    select 186, v_cap_t3, 6
    where not exists (select 1 from public.analisis_componentes where analisis_id = 186 and componente_id = v_cap_t3);

    insert into public.analisis_componentes (analisis_id, componente_id, orden)
    select 186, 148, 7
    where not exists (select 1 from public.analisis_componentes where analisis_id = 186 and componente_id = 148);

    insert into public.analisis_componentes (analisis_id, componente_id, orden)
    select 186, v_yodo, 8
    where not exists (select 1 from public.analisis_componentes where analisis_id = 186 and componente_id = v_yodo);
end $$;

-- Orden definitivo (tambien corrige los componentes que ya existian).
update public.analisis_componentes set orden = 1 where analisis_id = 186
  and componente_id = (select id from public.catalogo_analisis where nombre = 'Triyodotironina total (T3 total)');
update public.analisis_componentes set orden = 2 where analisis_id = 186
  and componente_id = (select id from public.catalogo_analisis where nombre = 'Triyodotironina libre (T3 libre)');
update public.analisis_componentes set orden = 3 where analisis_id = 186
  and componente_id = (select id from public.catalogo_analisis where nombre = 'Tiroxina total (T4)');
update public.analisis_componentes set orden = 4 where analisis_id = 186
  and componente_id = (select id from public.catalogo_analisis where nombre = 'Tiroxina libre (T4 libre)');
update public.analisis_componentes set orden = 5 where analisis_id = 186
  and componente_id = (select id from public.catalogo_analisis where nombre = 'IFT4 (Indice de la fijacion de la tiroxina)');
update public.analisis_componentes set orden = 6 where analisis_id = 186
  and componente_id = (select id from public.catalogo_analisis where nombre = 'Capacidad T3');
update public.analisis_componentes set orden = 7 where analisis_id = 186
  and componente_id = (select id from public.catalogo_analisis where nombre = 'Hormona estimulante de la tiroides (TSH)');
update public.analisis_componentes set orden = 8 where analisis_id = 186
  and componente_id = (select id from public.catalogo_analisis where nombre = 'Yodo proteico');

update public.catalogo_analisis
set nombre = 'Perfil tiroideo (TSH, T3 total, T3 libre, T4 total, T4 libre, IFT4, capacidad T3, yodo proteico)',
    nombre_reporte = 'PERFIL TIROIDEO'
where id = 186;

-- ------------------------------------------------------------
-- 8. PERFIL HORMONAL GINECOLOGICO (178)
--    Reporte: LH, FSH, Estradiol, Prolactina, Progesterona,
--             Testosterona total.
-- ------------------------------------------------------------
update public.analisis_componentes set orden = 1 where analisis_id = 178 and componente_id = 150;
update public.analisis_componentes set orden = 2 where analisis_id = 178 and componente_id = 149;
update public.analisis_componentes set orden = 3 where analisis_id = 178 and componente_id = 117;
update public.analisis_componentes set orden = 4 where analisis_id = 178 and componente_id = 192;
update public.analisis_componentes set orden = 5 where analisis_id = 178 and componente_id = 191;
update public.analisis_componentes set orden = 6 where analisis_id = 178 and componente_id = 217;

-- LH
update public.analisis_campos
set referencia = 'Hombres: 1.70 - 8.60 mUI/mL', rango_min = 1.70, rango_max = 8.60
where id = 256;

update public.analisis_campos
set nombre = 'Fase folicular', referencia = 'Fase folicular: 1.80 - 11.80 mUI/mL',
    rango_min = 1.80, rango_max = 11.80
where id = 257;

update public.analisis_campos
set nombre = 'Fase ovulatoria', referencia = 'Fase ovulatoria: 7.60 - 89.00 mUI/mL',
    rango_min = 7.60, rango_max = 89.00
where id = 258;

update public.analisis_campos
set nombre = 'Fase lutea', referencia = 'Fase lutea: 0.50 - 5.47 mUI/mL',
    rango_min = 0.50, rango_max = 5.47
where id = 259;

update public.analisis_campos
set referencia = 'Postmenopausica: 5.16 - 61.99 mUI/mL',
    rango_min = 5.16, rango_max = 61.99
where id = 260;

-- FSH
update public.analisis_campos
set referencia = 'Hombres: 1.50 - 12.40 mUI/mL', rango_min = 1.50, rango_max = 12.40
where id = 251;

update public.analisis_campos
set nombre = 'Fase folicular', referencia = 'Fase folicular: 3.03 - 8.08 mUI/mL',
    rango_min = 3.03, rango_max = 8.08
where id = 252;

update public.analisis_campos
set nombre = 'Fase ovulatoria', referencia = 'Fase ovulatoria: 2.55 - 16.69 mUI/mL',
    rango_min = 2.55, rango_max = 16.69
where id = 253;

update public.analisis_campos
set nombre = 'Fase lutea', referencia = 'Fase lutea: 1.38 - 5.47 mUI/mL',
    rango_min = 1.38, rango_max = 5.47
where id = 254;

update public.analisis_campos
set referencia = 'Postmenopausica: 26.70 - 133.40 mUI/mL',
    rango_min = 26.70, rango_max = 133.40
where id = 255;

-- Estradiol
update public.analisis_campos
set referencia = 'Mujeres folicular: 21.0 - 251.0 pg/mL', rango_min = 21.0, rango_max = 251.0
where id = 180;

update public.analisis_campos
set referencia = 'Mujeres ovulatoria: 38.0 - 649.0 pg/mL', rango_min = 38.0, rango_max = 649.0
where id = 181;

update public.analisis_campos
set referencia = 'Mujeres lutea: 21.0 - 312.0 pg/mL', rango_min = 21.0, rango_max = 312.0
where id = 182;

update public.analisis_campos
set referencia = 'Postmenopausica: < 28.0 pg/mL', rango_min = null, rango_max = 28.0
where id = 183;

-- Prolactina
update public.analisis_campos
set referencia = '5.18 - 26.53 ng/mL', rango_min = 5.18, rango_max = 26.53
where id = 366;

-- Progesterona
update public.analisis_campos
set referencia = 'Folicular: 0.00 - 1.13 ng/mL', rango_min = 0.00, rango_max = 1.13
where id = 361;

update public.analisis_campos
set referencia = 'Ovulatoria: 0.48 - 1.72 ng/mL', rango_min = 0.48, rango_max = 1.72
where id = 362;

update public.analisis_campos
set referencia = 'Lutea: 0.95 - 21.0 ng/mL', rango_min = 0.95, rango_max = 21.0
where id = 363;

update public.analisis_campos
set referencia = 'Postmenopausica: 0.00 - 1.0 ng/mL', rango_min = 0.00, rango_max = 1.0
where id = 364;

-- Las pruebas hormonales se capturan UNA sola vez por paciente y el
-- reporte muestra una sola fila. Antes habia un campo por sexo/fase, lo
-- que hacia que el PDF imprimiera varias filas. Se deja un campo con la
-- referencia completa (sexo y fases) en el texto.
delete from public.analisis_campos c
where c.analisis_id = 150
  and not exists (select 1 from public.resultados r where r.campo_id = c.id);

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
select 150, 1, 'HORMONA LUTEINIZANTE (LH)', 'mUI/mL',
       'Hombres: 1.70 - 8.60 mUI/mL | Fase folicular: 1.80 - 11.80 mUI/mL | Fase ovulatoria: 7.60 - 89.00 mUI/mL | Fase lutea: 0.50 - 5.47 mUI/mL | Postmenopausica: 5.16 - 61.99 mUI/mL',
       'QUIMIOLUMINISCENCIA', 'numerico'
where not exists (select 1 from public.analisis_campos where analisis_id = 150 and nombre = 'HORMONA LUTEINIZANTE (LH)');

delete from public.analisis_campos c
where c.analisis_id = 149
  and not exists (select 1 from public.resultados r where r.campo_id = c.id);

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
select 149, 1, 'HORMONA FOLICULO ESTIMULANTE (FSH)', 'mUI/mL',
       'Hombres: 1.50 - 12.40 mUI/mL | Fase folicular: 3.03 - 8.08 mUI/mL | Fase ovulatoria: 2.55 - 16.69 mUI/mL | Fase lutea: 1.38 - 5.47 mUI/mL | Postmenopausica: 26.70 - 133.40 mUI/mL',
       'QUIMIOLUMINISCENCIA', 'numerico'
where not exists (select 1 from public.analisis_campos where analisis_id = 149 and nombre = 'HORMONA FOLICULO ESTIMULANTE (FSH)');

delete from public.analisis_campos c
where c.analisis_id = 117
  and not exists (select 1 from public.resultados r where r.campo_id = c.id);

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
select 117, 1, 'ESTRADIOL', 'pg/mL',
       'Hombres: 11 - 44 pg/mL | Mujeres folicular: 21.0 - 251.0 pg/mL | Mujeres ovulatoria: 38.0 - 649.0 pg/mL | Mujeres lutea: 21.0 - 312.0 pg/mL | Postmenopausica: < 28.0 pg/mL',
       'QUIMIOLUMINISCENCIA', 'numerico'
where not exists (select 1 from public.analisis_campos where analisis_id = 117 and nombre = 'ESTRADIOL');

delete from public.analisis_campos c
where c.analisis_id = 191
  and not exists (select 1 from public.resultados r where r.campo_id = c.id);

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
select 191, 1, 'PROGESTERONA', 'ng/mL',
       'Folicular: 0.00 - 1.13 ng/mL | Ovulatoria: 0.48 - 1.72 ng/mL | Lutea: 0.95 - 21.0 ng/mL | Postmenopausica: 0.00 - 1.0 ng/mL | Hombres: < 0.5 ng/mL',
       'QUIMIOLUMINISCENCIA', 'numerico'
where not exists (select 1 from public.analisis_campos where analisis_id = 191 and nombre = 'PROGESTERONA');

-- Testosterona total
update public.analisis_campos
set referencia = 'Hombres 20-49 años: 2.49 - 8.36 ng/mL | Hombres >= 50 años: 1.93 - 7.40 ng/mL | Mujeres 20-49 años: 0.08 - 0.48 ng/mL | Mujeres >= 50 años: 0.02 - 0.40 ng/mL',
    rango_min = null, rango_max = null
where id = 413;

-- ------------------------------------------------------------
-- 9. PERFIL HORMONAL MASCULINO (179)
--    Reporte: LH, FSH, Testosterona total, Androstenediona, DHEA.
-- ------------------------------------------------------------
update public.analisis_componentes set orden = 1 where analisis_id = 179 and componente_id = 150;
update public.analisis_componentes set orden = 2 where analisis_id = 179 and componente_id = 149;
update public.analisis_componentes set orden = 3 where analisis_id = 179 and componente_id = 217;
update public.analisis_componentes set orden = 4 where analisis_id = 179 and componente_id = 45;
update public.analisis_componentes set orden = 5 where analisis_id = 179 and componente_id = 105;

update public.analisis_campos
set referencia = 'Hombres (adulto): 0.5 - 3.5 ng/mL | Mujeres premenopausicas: 0.4 - 3.4 ng/mL | Mujeres posmenopausicas: 0.1 - 2.1 ng/mL',
    rango_min = null, rango_max = null
where id = 58;

update public.analisis_campos
set unidad = 'ng/mL',
    referencia = 'Mujer < 50 años: 1.9 - 12.6 ng/mL | Mujer >= 50 años: 1.1 - 5.4 ng/mL | Hombre < 50 años: 2.4 - 15.8 ng/mL | Hombre >= 50 años: 0.3 - 5.6 ng/mL',
    rango_min = null, rango_max = null
where id = 149;

-- ------------------------------------------------------------
-- 10. PERFIL HORMONAL COMPLETO (176)
--     Se conserva su composicion; solo toma las referencias
--     corregidas de las pruebas que comparte con los demas.
-- ------------------------------------------------------------
update public.analisis_campos
set referencia = '5.18 - 26.53 ng/mL', rango_min = 5.18, rango_max = 26.53
where analisis_id = 192;

-- ------------------------------------------------------------
-- 11. AJUSTES FINALES - REACCIONES FEBRILES (reporte: reacciones_febriles.pdf)
--     La comparacion con el reporte de ejemplo detecto que las
--     referencias estaban como texto plano ("Negativo"). El reporte
--     define el limite por titulo (Widal), por lo que se actualizan:
--       S. Typhi O: Negativo < 1:160
--       S. Typhi H: Negativo < 1:40
--       S. Parattyphi A/B: Negativo
--       Brucella: Negativo < 1:80
--       Proteus OX-19: Negativo < 1:320
-- ------------------------------------------------------------
update public.analisis_campos
set referencia = 'Negativo < 1:160',
    tipo_dato = 'cualitativo',
    valor_esperado = 'NEGATIVO'
where analisis_id = 209
  and nombre = 'S. TYPHI "O"';

update public.analisis_campos
set referencia = 'Negativo < 1:40',
    tipo_dato = 'cualitativo',
    valor_esperado = 'NEGATIVO'
where analisis_id = 209
  and nombre = 'S. TYPHI "H"';

update public.analisis_campos
set referencia = 'Negativo',
    tipo_dato = 'cualitativo',
    valor_esperado = 'NEGATIVO'
where analisis_id = 209
  and nombre in ('S. PARATYPHI "A"', 'S. PARATYPHI "B"');

update public.analisis_campos
set referencia = 'Negativo < 1:80',
    tipo_dato = 'cualitativo',
    valor_esperado = 'NEGATIVO'
where analisis_id = 209
  and nombre = 'BRUCELLA ABORTUS';

update public.analisis_campos
set referencia = 'Negativo < 1:320',
    tipo_dato = 'cualitativo',
    valor_esperado = 'NEGATIVO'
where analisis_id = 209
  and nombre = 'PROTEUS OX-19';

-- ------------------------------------------------------------
-- 12. INMUNOGLOBULINAS SERICAS (249) Y IGE (152)
--     Pruebas agregadas a la comparacion: IgA, IgG, IgM e IgE.
--     Referencias: catalogo / Excel (registro_Resultados.xlsx), en g/L.
--       IgA: 0.70 - 4.00 g/L
--       IgG: 7.00 - 16.00 g/L
--       IgM: 0.40 - 2.30 g/L
--       IgE: Adultos < 100 UI/mL
-- ------------------------------------------------------------
update public.analisis_campos
set unidad = 'g/L',
    referencia = '0.70 - 4.00 g/L',
    rango_min = 0.70,
    rango_max = 4.00
where analisis_id = 249
  and orden = 1;

update public.analisis_campos
set unidad = 'g/L',
    referencia = '7.00 - 16.00 g/L',
    rango_min = 7.00,
    rango_max = 16.00
where analisis_id = 249
  and orden = 2;

update public.analisis_campos
set unidad = 'g/L',
    referencia = '0.40 - 2.30 g/L',
    rango_min = 0.40,
    rango_max = 2.30
where analisis_id = 249
  and orden = 3;

update public.analisis_campos
set referencia = 'Adultos: < 100 UI/mL',
    tipo_dato = 'numerico'
where analisis_id = 152
  and orden = 1;

commit;
