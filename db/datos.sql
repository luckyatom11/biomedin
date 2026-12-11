-- ============================================================
-- BioMedin - DATOS DE LA BASE DE DATOS
-- Ejecutar en: Supabase Dashboard -> SQL Editor
-- Archivo: db/datos.sql  (GENERADO por laboratorio/catalogo/generar_datos.py)
--
-- REQUISITO: haber corrido antes db/drop_todo.sql y db/esquema.sql.
--
-- Contenido:
--   1. Datos base: sucursal central, usuarios (recepcion/laboratorio)
--      y pacientes de trabajo.
--   2. Catalogo real: 252 analisis, 423 campos, 27 paneles, 159
--      componentes y 252 precios (copiados a todas las sucursales).
--   3. Biometria Hematica: los 16 campos armados a mano.
--
-- Al terminar la base queda sin ordenes ni resultados: se llenan desde
-- las apps. Unicamente hay datos de catalogo y de trabajo.
-- ============================================================

-- ------------------------------------------------------------
-- 1. DATOS BASE
-- ------------------------------------------------------------

-- Sucursal
insert into public.sucursales (id, nombre, direccion, telefono) values
    (1, 'Sucursal Central - CDMX', 'Av. Insurgentes Sur 1234, CDMX', '55 1234 5678');

-- Usuarios (contrasena de prueba: 1234)
insert into public.usuarios (id, nombre, email, password_hash, rol, sucursal_id) values
    (1, 'Ana Karen Martinez', 'amartinez@biomedin.mx',
     '$2b$12$khkMNHz5NYzB/yxtlca7rOW.n5SKUysb10rS7LkKA2eIxdW/TRU72', 'recepcion', 1),
    (2, 'Laboratorista Demo', 'lab@biomedin.mx',
     '$2b$12$khkMNHz5NYzB/yxtlca7rOW.n5SKUysb10rS7LkKA2eIxdW/TRU72', 'laboratorio', 1);

-- Pacientes de trabajo
insert into public.pacientes (id, nombre, apellidos, telefono, fecha_nacimiento, sexo, sucursal_id) values
    (1, 'Martin', 'Solis Angulo',    '55 2345 6789', '1985-03-12', 'M', 1),
    (2, 'Elena',  'Rodriguez Ruiz',  '55 3456 7890', '1990-07-25', 'F', 1),
    (3, 'Ricardo','Alarcon',         '55 4567 8901', '1978-11-02', 'M', 1),
    (4, 'Sofia',  'Valenzuela',      '55 5678 9012', '2001-01-19', 'F', 1);

select setval(pg_get_serial_sequence('public.sucursales', 'id'), (select max(id) from public.sucursales));
select setval(pg_get_serial_sequence('public.usuarios',   'id'), (select max(id) from public.usuarios));
select setval(pg_get_serial_sequence('public.pacientes',  'id'), (select max(id) from public.pacientes));


-- ------------------------------------------------------------
-- 2. CATALOGO (catalogo/catalogo_biomedin.sql)
-- ------------------------------------------------------------

-- ============================================================
-- BioMedin - Catalogo de analisis (generado por importar_catalogo.py)
-- Generado: 242 analisis del Excel (+ extras), 453 campos, 16 paneles, 65 componentes
-- Fuente: registro_Resultados.xlsx (Hoja1, 242 + 1 filas)
-- Ademas se agregan los analisis de catalogo/catalogo_extra.sql.
-- Sin proveedor se importaron las de catalogo/proveedor_asignado.csv;
-- quedaron fuera 0
-- Los rangos por sexo/contexto se importaron con todo el texto (31).
-- La BH se carga aparte: catalogo/bh_manual.sql
-- ORDEN: primero db/limpiar_prueba_y_seed.sql
-- ============================================================

begin;

-- Guarda contra la trampa mas comun: este script inserta los ids 1..N de
-- forma explicita, asi que la tabla tiene que estar VACIA. Si el seed de
-- Recepcion sigue ahi, el insert revienta por clave primaria duplicada.
do $$
declare n integer;
begin
  select count(*) into n from public.catalogo_analisis;
  if n > 0 then
    raise exception 'catalogo_analisis tiene % filas. Corre primero db/limpiar_prueba_y_seed.sql', n;
  end if;
end $$;

-- ------------------------------------------------------------
-- 1. Analisis
-- ------------------------------------------------------------
insert into public.catalogo_analisis
    (id, proveedor, nombre, nombre_reporte, tipo_muestra, dias_entrega,
     ayuno_horas, preparacion, observaciones, activo)
values
    (1, 'ORTHIN', 'AC. ANCA (AC. ANT. CITOPLASMA DE NEUTROFILOS P Y C ANCA)', 'AC ANTI-CITOPLASMA DE NEUTROFILOS (ANCA) P Y C', 'Suero', 2, 8, null, null, true),
    (2, 'ORTHIN', 'Ac. Anti chikunguya IgG', 'AC ANTI-CHIKUNGUNYA IgG', 'Suero', 3, 8, 'UN SOLO TUBO PARA LA REALIZACION DE LA TOMA', 'UN SOLO TUBO PARA LA REALIZACION DE LA TOMA', true),
    (3, 'ORTHIN', 'Ac. Anti chikunguya IgG e IgM', 'AC ANTI-CHIKUNGUNYA IgG E IgM', 'Suero', 3, 8, 'UN SOLO TUBO PARA LA REALIZACION DE LA TOMA', 'UN SOLO TUBO PARA LA REALIZACION DE LA TOMA', true),
    (4, 'ORTHIN', 'Ac. Anti chikunguya IgM', 'AC ANTI-CHIKUNGUNYA IgM', 'Suero', 3, 8, 'UN SOLO TUBO PARA LA REALIZACION DE LA TOMA', 'UN SOLO TUBO PARA LA REALIZACION DE LA TOMA', true),
    (5, 'ORTHIN', 'Ac. Anti Citomegalovirus IgG', null, 'Suero', 3, 8, null, null, true),
    (6, 'ORTHIN', 'Ac. Anti Citomegalovirus IgG e IgM', null, 'Suero', 3, 8, null, null, true),
    (7, 'ORTHIN', 'Ac. Anti Citomegalovirus IgM', null, 'Suero', 3, 8, null, null, true),
    (8, 'LAB', 'Ac. Anti Dengue IgG', null, 'Suero', 1, 8, null, null, true),
    (9, 'LAB', 'Ac. Anti Dengue IgG e IgM', 'AC S ANTI-DENGUE IgG IgM, ANTIGENO NS1 DE DENGUE', 'Suero', 1, 8, null, null, true),
    (10, 'LAB', 'Ac. Anti Dengue IgM', null, 'Suero', 1, 8, null, null, true),
    (11, 'ORTHIN', 'AC. ANTI DNA UNA CADENA (desnaturalizado)', 'AC ANTI-DNA DE UNA CADENA', 'Suero', 2, 8, null, null, true),
    (12, 'ORTHIN', 'Ac. Anti helicobacter pilory IgA', 'AC ANTI-HELICOBACTER PYLORI IgA', 'Suero', 3, 8, null, null, true),
    (13, 'ORTHIN', 'Ac. Anti helicobacter pilory IgG', 'AC ANTI-HELICOBACTER PYLORI IgG', 'Suero', 3, 8, null, null, true),
    (14, 'ORTHIN', 'Ac. Anti helicobacter pilory IgG e IgM', 'AC ANTI-HELICOBACTER PYLORI IgG E IgM', 'Suero', 3, 8, null, null, true),
    (15, 'ORTHIN', 'Ac. Anti helicobacter pilory IgM', 'AC ANTI-HELICOBACTER PYLORI IgM', 'Suero', 3, 8, null, null, true),
    (16, 'ORTHIN', 'Ac. Anti Jo-1 (Polimiositis)', 'AC ANTI-JO-1', 'Suero', 2, 8, null, null, true),
    (17, 'ORTHIN', 'Ac. Anti Microsomales totales (Peroxidasa)', 'AC ANTI-MICROSOMALES (ANTI-TPO)', 'Suero', 2, 8, null, null, true),
    (18, 'ORTHIN', 'Ac. Anti Nucleares por inmunofluorescencia (ANA IFI)', 'AC ANTI-NUCLEARES (ANA)', 'Suero', 3, 8, 'SE VE TIPO Y PATRON', 'SE VE TIPO Y PATRON', true),
    (19, 'ORTHIN', 'Ac. Anti Péptido cíclico citrulinado IgG (CCP', null, 'Suero', 3, 8, null, null, true),
    (20, 'ORTHIN', 'AC. Anti Peroxidasa Titoidea TPO,TG', 'AC ANTI-PEROXIDASA TIROIDEA (TPO) Y ANTI-TIROGLOBULINA (TG)', 'Suero', 1, 8, null, null, true),
    (21, 'ORTHIN', 'AC. ANTI SMITH (SM) IgG', null, 'Suero', 2, 8, 'No exponer a temperaturas altas de calor', 'No exponer a temperaturas altas de calor', true),
    (22, 'ORTHIN', 'AC. ANTI SSA (RO)', null, 'Suero', 2, 8, 'No exponer a temperaturas altas de calor', 'No exponer a temperaturas altas de calor', true),
    (23, 'ORTHIN', 'AC. ANTI SSB (LA)', null, 'Suero', 2, 8, 'No exponer a temperaturas altas de calor', 'No exponer a temperaturas altas de calor', true),
    (24, 'ORTHIN', 'Ac. Anti Tiroglobulina totales', 'AC ANTI-TIROGLOBULINA', 'Suero', 1, null, null, null, true),
    (25, 'ORTHIN', 'Ac. Anti toxoplasma gondii IgG', null, 'Suero', 3, 8, null, null, true),
    (26, 'ORTHIN', 'Ac. Anti toxoplasma gondii IgG e IgM', null, 'Suero', 3, 8, null, null, true),
    (27, 'ORTHIN', 'Ac. Anti toxoplasma gondii IgM', null, 'Suero', 3, 8, null, null, true),
    (28, 'ORTHIN', 'Ac. Anti Trypanosoma cruzi (IgG)', null, 'Suero', 3, 8, null, null, true),
    (29, 'ORTHIN', 'Ac. Anti ZIKA IgG', null, 'Suero', 3, 8, null, null, true),
    (30, 'ORTHIN', 'Ac. Anti ZIKA IgG e IgM', null, 'Suero', 3, 8, null, null, true),
    (31, 'ORTHIN', 'Ac. Anti ZIKA IgM', null, 'Suero', 3, 8, null, null, true),
    (32, 'ORTHIN', 'Ac. Endomesiales IgA', null, 'Suero', 11, 8, null, null, true),
    (33, 'ORTHIN', 'Acido folico', null, 'Suero', 1, 8, 'PROTEGER DE LA LUZ', 'PROTEGER DE LA LUZ', true),
    (34, 'ORTHIN', 'Acido Urico en orina de 24 h', 'ACIDO URICO EN ORINA DE 24 HORAS', 'Orina 24 h', 1, null, 'Indicar si esta bajo tratamiento', 'Indicar si esta bajo tratamiento', true),
    (35, 'LAB', 'Acido urico (Suero)', 'ACIDO URICO SERICO', 'Suero', 1, 8, null, null, true),
    (36, 'ORTHIN', 'Acido valproico', null, 'Suero', 2, 8, null, null, true),
    (37, 'ORTHIN', 'Adenovirus en heces', null, 'Heces', 2, null, 'PREPARACION: PRIMERA DEL DÍA EN FRASCO DE MUESTRA', null, true),
    (38, 'LAB', 'Albumina', 'ALBUMINA SERICA', 'Suero', 1, 8, null, null, true),
    (39, 'ORTHIN', 'Alcohol en suero', 'ALCOHOL EN SUERO (ETANOL)', 'Suero', 1, 8, 'No usar alcohol para desinfectar, Tubo dorado', 'No usar alcohol para desinfectar, Tubo dorado', true),
    (40, 'ORTHIN', 'Aldosterona en suero', 'ALDOSTERONA SERICA', 'Suero', 3, 8, 'HORA DE LA TOMA Y POSICION DEL PACIENTE (RECOSTADO/DE PIE)', 'HORA DE LA TOMA Y POSICION DEL PACIENTE (RECOSTADO/DE PIE)', true),
    (41, 'MDM', 'Alfafetoproteina (AFP)', 'ALFATETOPROTEINA (AFP)', 'Suero', 1, 8, null, null, true),
    (42, 'MDM', 'Amiba en fresco', null, 'Heces', 1, null, 'PREPARACION: PRIMARA DEL DÍA EN FRASCO ESTERIL', null, true),
    (43, 'MDM', 'Amilasa', 'AMILASA SERICA', 'Suero', 1, 8, null, null, true),
    (44, 'ORTHIN', 'Amonio', 'AMONIO SERICO', 'Tubo EDTA', 1, 8, null, null, true),
    (45, 'ORTHIN', 'Androstenediona', null, 'Suero', 2, 8, null, null, true),
    (46, 'ORTHIN', 'Anticuerpos Anti HIV 1 Y 2', 'ANTICUERPOS ANTI-VIH 1/2', 'Suero', 2, 8, null, null, true),
    (47, 'ORTHIN', 'Anticuerpos antinucleares', 'ANTICUERPOS ANTINUCLEARES (ANA)', 'Suero', 3, 8, null, null, true),
    (48, 'MDM', 'ANTI- DOPING 5 DETERMINACIONES: Metanfetaminas, anfetaminas, opiaceos, cocaina, marihuana', 'ANTIDOPING 5 DETERMINACIONES', 'Orina', 1, null, 'PREPARACION: Orina ocasional en frasco estéril, recoleccion en custodia Si la px es menor de edad el familiar o el responsable debe de firmar una hoja de consentimiento informado, la toma de la muestra se realiza exclusivamente en laboratorio y no se aceptan muestras tomadas en otros lugares. la hoja de consentimiento informado se la queda laboratorio', 'Si la px es menor de edad el familiar o el responsable debe de firmar una hoja de consentimiento informado, la toma de la muestra se realiza exclusivamente en laboratorio y no se aceptan muestras tomadas en otros lugares. la hoja de consentimiento informado se la queda laboratorio', true),
    (49, 'ORTHIN', 'Anti ENA IgG', 'ANTICUERPOS ANTI-ENA IgG', 'Suero', 2, 8, null, null, true),
    (50, 'LAB', 'Antiestrepotolisisnas (ASO)', 'ANTIESTREPTOLISINAS (ASO)', 'Suero', 1, 8, null, null, true),
    (51, 'MDM', 'Antigeno carcinoembrionario (CEA)', null, 'Suero', 1, 8, null, null, true),
    (52, 'ORTHIN', 'Antígeno HLA-B27 por PCR', null, 'Tubo EDTA', 6, 8, null, null, true),
    (53, 'MDM', 'Antigeno prostatico (PSA)', null, 'Suero', 1, 8, null, null, true),
    (54, 'MDM', 'Antigeno prostatico (PSA) Libre', 'ANTIGENO PROSTATICO LIBRE (PSA LIBRE)', 'Suero', 1, 8, null, null, true),
    (55, 'ORTHIN', 'Anti-Gliadina IgA e IgG', 'AC ANTI-GLIADINA IgA E IgG', 'Suero', 4, 8, null, null, true),
    (56, 'LAB', 'Anti influenza tipo A y B (prueba rapida)', 'ANTI-INFLUENZA TIPO A Y B', 'Nasofaringeo', 1, 8, null, null, true),
    (57, 'ORTHIN', 'Anti-Trasglutaminosa Tisular IgA e IgG', 'AC ANTI-TRANSGLUTAMINASA TISULAR IgA E IgG', 'Suero', 1, 8, 'SOLO MARTES Y VIERNES SE REALIZA. LA MUESTRA DEBE ESTAR ANTES DE LAS 12:00 EN ORTHIN', 'SOLO MARTES Y VIERNES SE REALIZA. LA MUESTRA DEBE ESTAR ANTES DE LAS 12:00 EN ORTHIN', true),
    (58, 'ORTHIN', 'Apolipoproteinas A1 Y B (APO A1 Y B)', 'APOLIPOPROTEINAS A1 Y B', 'Suero', 3, 8, null, null, true),
    (59, 'MDM', 'Azucares reductores', 'AZUCARES REDUCTORES EN ORINA', 'Heces', 1, null, null, null, true),
    (60, 'ORTHIN', 'BAAR 1M', 'BAAR EN 1 MUESTRA (1M)', 'Espectoracion', 2, null, 'INDICACION', 'INDICACION', true),
    (61, 'ORTHIN', 'BAAR 3M', 'BAAR EN 3 MUESTRAS (3M)', 'Espectoracion', 2, null, 'INDICACION', 'INDICACION', true),
    (62, 'ORTHIN', 'Beta 2 MICROGLOBULINA', null, 'Suero', 3, 8, null, null, true),
    (63, 'LAB', 'Bilirubina directa', 'BILIRRUBINA DIRECTA', 'Suero', 1, 8, null, null, true),
    (64, 'LAB', 'Bilirubina total', 'BILIRRUBINA TOTAL', 'Suero', 1, 8, null, null, true),
    (65, 'LAB', 'Bilis (BT, BD, BI)', null, 'Suero', 1, 8, null, null, true),
    (66, 'LAB', 'Biometria hematica (BH)', 'CITOMETRIA HEMATICA', 'Tubo EDTA', 1, null, null, null, true),
    (67, 'MDM', 'CA 125', null, 'Suero', 1, 8, null, null, true),
    (68, 'MDM', 'CA 15-3', null, 'Suero', 1, 8, null, null, true),
    (69, 'MDM', 'CA 19-9', null, 'Suero', 1, 8, null, null, true),
    (70, 'ORTHIN', 'CADENAS KAPPA Y LAMBDA (LIGERAS)', 'CADENAS LIGERAS KAPPA Y LAMBDA', 'Suero', 3, 8, null, null, true),
    (71, 'ORTHIN', 'Calcio en orina', 'CALCIO EN ORINA DE 24 HRS', 'Orina 24 h', 1, null, null, null, true),
    (72, 'MDM', 'Calcio serico', null, 'Suero', 1, 8, null, null, true),
    (73, 'ORTHIN', 'Celulas LE', null, 'Tubo Sin Centrifugar (Suero)', 2, 8, 'UN TUBO SOLO PARA EL (LLENADO HASTA LA LINEA MARCADA)', 'UN TUBO SOLO PARA EL (LLENADO HASTA LA LINEA MARCADA)', true),
    (74, 'LAB', 'CERTIFICADO MEDICO DE TRABAJO (EGO, COPROPARACITOSCOPICO, RPR, GRUPO)', 'CERTIFICADO MEDICO DE TRABAJO (EGO, COPROPARASITOSCOPICO, RPR, GRUPO)', 'Orina', 4, 8, null, null, true),
    (75, 'LAB', 'CHECK-UP diabetico (BH,QS3,Hb glic, EGO)', 'CHECK-UP DIABETICO', 'Multiple', 1, 8, null, null, true),
    (76, 'LAB', 'CHECK-UP prenatal( BH, grupo y Rh,QS4,VDRL,EGO)', 'CHECK-UP PRENATAL', 'Multiple', 1, 8, null, null, true),
    (77, 'LAB', 'CHECK-UP saludable( BH,QS4,P. LIP, HB glic,EGO)', 'CHECK-UP SALUDABLE', 'Multiple', 1, 12, null, null, true),
    (78, 'MDM', 'Citologia en moco fecal', null, 'Heces', 1, null, 'PREPARACION: PRIMERA DEL DÍA EN FRASCO ESTERIL', null, true),
    (79, 'MDM', 'Citologia en moco nasal', null, 'Moco', 1, null, 'PREPARACION: NO SONARSE LA NARIZ', null, true),
    (80, 'ORTHIN', 'Citrato', 'CITRATO EN ORINA DE 24 HRS', 'Orina 24 h', 2, null, 'PROTEGER DE LA LUZ', 'PROTEGER DE LA LUZ', true),
    (81, 'MDM', 'CK-MB', null, 'Suero', 1, 8, null, null, true),
    (82, 'MDM', 'Cloro (Cl) suero', 'CLORO (Cl) SERICO', 'Suero', 1, 8, null, null, true),
    (83, 'LAB', 'Colesterol', 'COLESTEROL TOTAL', 'Suero', 1, 12, null, null, true),
    (84, 'LAB', 'Colesterol HDL', null, 'Suero', 1, 12, null, null, true),
    (85, 'MDM', 'Colesterol LDL', null, 'Suero', 1, 12, null, null, true),
    (86, 'ORTHIN', 'Complemento C3', null, 'Suero', 1, 8, null, null, true),
    (87, 'ORTHIN', 'Complemento C4', null, 'Suero', 1, 8, null, null, true),
    (88, 'LAB', 'Coombs directo', null, 'Tubo EDTA', 1, 8, null, null, true),
    (89, 'LAB', 'Coombs indirecto', null, 'Suero', 1, 8, null, null, true),
    (90, 'CULTIVO', 'Coprocultivo', null, 'Heces', 4, null, 'PREPARACION: PRIMERA DEL DÍA EN FRASCO ESTERIL', null, true),
    (91, 'MDM', 'Coprologico', null, 'Heces', 1, null, 'PREPARACION: PRIMERA DEL DÍA EN FRASCO ESTERIL', null, true),
    (92, 'LAB', 'Coproparasitoscopico 2 (CPS2)', null, 'Heces', 2, null, 'PREPARACION: PRIMERA DEL DÍA EN FRASCO ESTERIL', null, true),
    (93, 'LAB', 'Coproparasitoscopico 3 (cps3)', null, 'Heces', 3, null, 'PREPARACION: PRIMERA DEL DÍA EN FRASCO ESTERIL', null, true),
    (94, 'LAB', 'Coproparasitoscopico (CPS)', null, 'Heces', 1, null, 'PREPARACION: PRIMERA DEL DÍA EN FRASCO ESTERIL', null, true),
    (95, 'ORTHIN', 'CORTISOL', null, 'Suero', 2, null, null, null, true),
    (96, 'LAB', 'Covid antigeno', 'COVID-19 ANTIGENO', 'Nasofaringeo', 1, 8, null, null, true),
    (97, 'LAB', 'Covid (IGG e IGM)', 'COVID-19 IgG E IgM', 'Suero', 2, 8, null, null, true),
    (98, 'MDM', 'CPK', 'CREATIN FOSFOQUINASA (CPK)', 'Suero', 1, 8, null, null, true),
    (99, 'LAB', 'Creatinina', 'CREATININA SERICA', 'Suero', 1, 8, null, null, true),
    (100, 'ORTHIN', 'Cryptosporidium Parvum Antigeno', null, 'Heces', 7, 8, null, null, true),
    (101, 'MDM', 'Cuantificacion de fraccion beta gonadotropina corionica humana', 'FRACCION BETA DE GONADOTROPINA CORIONICA HUMANA', 'Suero', 1, 8, null, null, true),
    (102, 'CULTIVO', 'Cultivo seminal', null, 'Semen', 4, null, 'PREPARACION: TRES DÍAS DE ABSTINENCIA RECOLECTAR AL OMENTO (CONSULTORIO)', null, true),
    (103, 'LAB', 'Curva de tolerancia de glucosa 2 M (Osullivan)', 'CURVA DE TOLERANCIA A LA GLUCOSA 2 M (OSULLIVAN)', 'Suero', 1, 8, 'DURANTE EL AYUNO SOLO PUEDE CONSUMIR AGUA. EVITAR EL CONSUMO DE SUEROS PORQUE ALGUNOS DE ELLOS CONTIENEN GLUCOSA', 'DURANTE EL AYUNO SOLO PUEDE CONSUMIR AGUA. EVITAR EL CONSUMO DE SUEROS PORQUE ALGUNOS DE ELLOS CONTIENEN GLUCOSA', true),
    (104, 'LAB', 'Curva de tolerancia de glucosa 3 M', 'CURVA DE TOLERANCIA A LA GLUCOSA 3 M', 'Suero', 1, 8, null, null, true),
    (105, 'ORTHIN', 'Dehidroepiandrosterona (DHEA)', null, 'Suero', 2, 8, null, null, true),
    (106, 'ORTHIN', 'Dehidroepiandrosterona-S (DHEA-SO4)', 'DEHIDROEPIANDROSTERONA-SULFATO (DHEA-SO4)', 'Suero', 3, 8, null, null, true),
    (107, 'LAB', 'Depuracion de creatinina', null, 'Suero', 1, 8, null, null, true),
    (108, 'LAB', 'Deshidrogenasa lactica (DHL)', null, 'Suero', 1, 8, null, null, true),
    (109, 'ORTHIN', 'DETECCION ANTIGENO HLA B-27', null, 'Tubo EDTA', 4, 8, 'LLENADO CORRECTO', 'LLENADO CORRECTO', true),
    (110, 'ORTHIN', 'Dimero D', null, 'Tubo citrato', 1, 8, null, null, true),
    (111, 'ORTHIN', 'ELECTROFORESIS DE PROTEINAS', null, 'Suero', 3, null, null, null, true),
    (112, 'MDM', 'Electrolitos sericos 3 (Na,K,Cl)', null, 'Suero', 1, 8, null, null, true),
    (113, 'MDM', 'Electrolitos sericos 6 (Na,K,Cl, F, C, Mg)', 'ELECTROLITOS SERICOS 6 (Na, K, Cl, F, Ca, Mg)', 'Suero', 1, 8, null, null, true),
    (114, 'ORTHIN', 'Eosinófilos en moco nasal 1 m', 'EOSINOFILOS EN MOCO NASAL', 'Multiple', 3, null, null, null, true),
    (115, 'MIXTOS', 'Espermatobioscopia', null, 'Semen', 1, null, 'PREPARACION: TRES DÍAS DE ABSTINENCIA RECOLECTAR AL MOMENTO (CONSULTORIO), NO CONSUMIR ALCOHOL', null, true),
    (116, 'ORTHIN', 'ESTERES DE COLESTEROL/ COLESTEROL ESTERIFICADO', null, 'Suero', 2, 12, null, null, true),
    (117, 'MDM', 'ESTRADIOL', 'ESTRADIOL (E2)', 'Suero', 1, 8, null, null, true),
    (118, 'ORTHIN', 'ESTROGENOS TOTALES', null, 'Suero', 2, 8, null, null, true),
    (119, 'LAB', 'Examen general de orina (EGO)', null, 'Orina', 1, null, 'PREPARACION: PRIMERA DEL DÍA EN FRASCO ESTERIL', null, true),
    (120, 'CULTIVO', 'Exudado faringeo', null, 'Cultivo', 4, null, 'PREPARACION: SIN ASEO BUCAL', null, true),
    (121, 'ORTHIN', 'Exudado genital', null, 'Cultivo', 4, null, 'PREPARACION: PREVIO ASE', null, true),
    (122, 'ORTHIN', 'Exudado uretral', null, 'Cultivo', 4, null, 'PREPARACION: PREVIO ASEO', null, true),
    (123, 'ORTHIN', 'Exudado vaginal', null, 'Cultivo', 4, null, 'PREPARACION: PREVIO ASEO', null, true),
    (124, 'LAB', 'Facto reumatoide(latex)', 'FACTOR REUMATOIDE (LATEX)', 'Suero', 1, null, null, null, true),
    (125, 'MDM', 'Ferritina', null, 'Suero', 1, null, null, null, true),
    (126, 'ORTHIN', 'Fibrinogeno', null, 'Tubo citrato', 1, null, null, null, true),
    (127, 'ORTHIN', 'Fosfatasa acida total', null, 'Suero', 2, null, null, null, true),
    (128, 'LAB', 'Fosfatasa alcalina (ALP)', null, 'Suero', 1, null, null, null, true),
    (129, 'ORTHIN', 'Fosforo', 'FOSFORO EN ORINA DE 24 HRS', 'Orina 24 h', 1, null, 'INDICAR SI ESTA BAJO TRATAMIENTO', 'INDICAR SI ESTA BAJO TRATAMIENTO', true),
    (130, 'MDM', 'Fosforo serico', null, 'Suero', 1, null, null, null, true),
    (131, 'ORTHIN', 'FTA-BS (DTECCCION DE SIFILIS)', 'FTA-BS (DETECCION DE SIFILIS)', 'Suero', 4, null, null, null, true),
    (132, 'LAB', 'Gama glutamil transpeptidasa (GGT)', 'GAMMA GLUTAMIL TRANSPEPTIDASA (GGT)', 'Suero', 1, null, null, null, true),
    (133, 'ORTHIN', 'Giardia', 'GIARDIA (DETECCION DE ANTIGENO)', 'Heces', 2, null, null, null, true),
    (134, 'LAB', 'Glucosa', 'GLUCOSA EN SUERO', 'Suero', 1, null, null, null, true),
    (135, 'LAB', 'Glucosa posprandial', null, 'Suero', 1, null, null, null, true),
    (136, 'LAB', 'Grupo sanguineo', null, 'Tubo EDTA', 1, null, null, null, true),
    (137, 'ORTHIN', 'Helicobacter Pylori En Aliento', null, 'Aliento', 7, null, null, null, true),
    (138, 'LAB', 'Helicobacter Pylori En Heces', 'ANTIGENO DE HELICOBACTER PYLORI EN HECES', 'Heces', 1, 8, null, null, true),
    (139, 'LAB', 'Hemoglobina glicosilada', 'HEMOGLOBINA GLICOSILADA (HbA1c)', 'Tubo EDTA', 1, null, null, null, true),
    (140, 'ORTHIN', 'Hepatitis A, B y C marcadores IgG, IgM', null, 'Suero', 3, null, null, null, true),
    (141, 'ORTHIN', 'Hepatitis A IgG, IgM', 'HEPATITIS A IgG e IgM', 'Suero', 3, null, null, null, true),
    (142, 'ORTHIN', 'Hepatitis B ag. (HBS AG) AUSTRALIA', 'HEPATITIS B ANTIGENO (HBsAg) AUSTRALIA', 'Suero', 3, 8, null, null, true),
    (143, 'ORTHIN', 'Hepatitis C (Ac HVC)', null, 'Suero', 3, 8, null, null, true),
    (144, 'MDM', 'Hierro serico', null, 'Suero', 1, 8, null, null, true),
    (145, 'ORTHIN', 'HORMONA ADRENOCORTICOTROFICA (ACTH)', null, 'Sin especificar', null, null, null, null, true),
    (146, 'ORTHIN', 'Hormona anti Muleriana (MRH/AMH)', 'HORMONA ANTI-MULLERIANA (AMH)', 'Suero', 6, null, 'UN TUBO SOLO PARA EL', 'UN TUBO SOLO PARA EL', true),
    (147, 'ORTHIN', 'Hormona de crecimiento', 'HORMONA DE CRECIMIENTO (GH)', 'Suero', 3, 8, 'DESCANSO ABSOLUTO 30 MIN ANTES DE LA TOMA E INDICAR HORA DE LA TOMA', 'DESCANSO ABSOLUTO 30 MIN ANTES DE LA TOMA E INDICAR HORA DE LA TOMA', true),
    (148, 'MDM', 'Hormona estimulante de la tiroides (TSH)', null, 'Suero', 1, 8, null, null, true),
    (149, 'MDM', 'Hormona foliculo estimulante (FSH)', null, 'Suero', 1, 8, null, null, true),
    (150, 'MDM', 'Hormona luteinizante (LH)', null, 'Suero', 1, 8, null, null, true),
    (151, 'ORTHIN', 'IgA', 'INMUNOGLOBULINA A (IgA)', 'Suero', 1, 8, null, null, true),
    (152, 'ORTHIN', 'IgE', 'INMUNOGLOBULINA E (IgE)', 'Suero', 1, 8, null, null, true),
    (153, 'ORTHIN', 'IgG', 'INMUNOGLOBULINA G (IgG)', 'Suero', 1, 8, null, null, true),
    (154, 'ORTHIN', 'IgM', 'INMUNOGLOBULINA M (IgM)', 'Suero', 1, 8, null, null, true),
    (155, 'MDM', 'Indice Homa', null, 'Suero', 1, 8, null, null, true),
    (156, 'ORTHIN', 'INMUNOELECTROFORESIS (INMUNOFIJACION)', null, 'Suero', 9, 8, null, null, true),
    (157, 'MDM', 'Insulina', null, 'Suero', 1, null, 'PREPARACION: HRS', null, true),
    (158, 'ORTHIN', 'Lipasa', null, 'Suero', 1, 8, null, null, true),
    (159, 'ORTHIN', 'Lipidos totales', null, 'Suero', 1, 8, null, null, true),
    (160, 'ORTHIN', 'LITIO SERICO', null, 'Suero', 1, 8, '* INDICACION', '* INDICACION', true),
    (161, 'MDM', 'Magnesio (Mg) suero', 'MAGNESIO (Mg) SERICO', 'Suero', 1, 8, null, null, true),
    (162, 'ORTHIN', 'MICROALBUMINA', 'MICROALBUMINA EN ORINA', 'Orina 24 h', 3, null, null, null, true),
    (163, 'ORTHIN', 'Microalbuminuria', null, 'Orina', 3, null, null, null, true),
    (164, 'ORTHIN', 'Mioglobina', null, 'Suero', 2, 8, 'UN TUBO SOLO PARA EL', 'UN TUBO SOLO PARA EL', true),
    (165, 'ORTHIN', 'NT-proBNP', null, 'Suero', 7, 8, null, null, true),
    (166, 'ORTHIN', 'Oxalato', 'OXALATO EN ORINA DE 24 HRS', 'Orina 24 h', 2, null, 'PROTEGER DE LA LUZ', 'PROTEGER DE LA LUZ', true),
    (167, 'ORTHIN', 'PANEL VIRAL DE HEPATITIS (HEPATITIS A, B, C Y D MARCADORES COMPLETOS)', 'PANEL VIRAL DE HEPATITIS (A, B, C Y D MARCADORES COMPLETOS)', 'Suero', 3, 8, null, null, true),
    (168, 'ORTHIN', 'PERFIL ALERGICO INHALATORIO (40 ELEMENTOS)', 'PERFIL ALERGICO INHALATORIO', 'Suero', 3, 8, 'SE NECESITA EXCLUSIVAMENTE 3 TUBOS PARA LA REALIZACION DE ESTA MUESTRA COMPLETAMENTE LLENOS', 'SE NECESITA EXCLUSIVAMENTE 3 TUBOS PARA LA REALIZACION DE ESTA MUESTRA COMPLETAMENTE LLENOS', true),
    (169, 'MDM', 'Perfil Cardiaco (CPK,CK-MB,DHL,TGO,TGP)', 'PERFIL CARDIACO', 'Suero', 1, 8, null, null, true),
    (170, 'ORTHIN/MDM', 'Perfil de Hierro(hierro serico,transferrina, % de saturacion, ferritina, capacidad total de fijacion de hierro)', 'PERFIL DE HIERRO', 'Suero', 2, 8, null, null, true),
    (171, 'LAB', 'PERFIL DE LIPIDOS (COLESTEROL, TRIGLICERIDOS, HDL,LDL, VLDL, INDICE ATEROGENICO)', 'PERFIL DE LIPIDOS', 'Suero', 1, 12, null, null, true),
    (172, 'LAB', 'Perfil Dengue Duo', null, 'Suero', 1, 8, null, null, true),
    (173, 'ORTHIN', 'Perfil de Torch IgG e IgM(toxoplasma, rubeola, citomegalovirus, herpes I y herpesII)', 'PERFIL DE TORCH IgG E IgM', 'Suero', 3, 8, null, null, true),
    (174, 'ORTHIN', 'Perfil de Torch IgG (toxoplasma, rubeola, citomegalovirus, herpesI y herpesII)', 'PERFIL DE TORCH IgG', 'Suero', 3, 8, null, null, true),
    (175, 'ORTHIN', 'Perfil de Torch IgM (toxoplasma, rubeola, citomegalovirus, herpesI y herpesII)', 'PERFIL DE TORCH IgM', 'Suero', 3, 8, null, null, true),
    (176, 'ORTHIN', 'PERFIL HORMONAL COMPLETO (PERFIL GINECOLOGICO, PERFIL TIROIDEO, CORTISOL MATUTINO Y HORMONA DE CRECIMIENTO)', 'PERFIL HORMONAL COMPLETO', 'Suero', 2, 12, null, null, true),
    (177, 'MDM', 'Perfil Hormonal Ginecologico I(foliculo estimulante, luteinizante, prolactina,progesterona,estradiol)', 'PERFIL HORMONAL GINECOLOGICO I', 'Suero', 1, 8, null, null, true),
    (178, 'MDM', 'Perfil Hormonal Ginecologico II(foliculo estimulante, luteinizante, prolactina,progesterona,estradiol y testosterona total)', 'PERFIL HORMONAL GINECOLOGICO II', 'Suero', 1, 8, null, null, true),
    (179, 'dehidroepiandosterona', 'Perfil Hormonal Masculino(androstenediona, dehidroepiandosterona, hormona foliculo estimulante (FSH), hormona luteinazante (LH) y testosterona)', 'PERFIL HORMONAL MASCULINO', 'Suero', 1, 8, null, null, true),
    (180, 'LAB', 'Perfil Preoperatorio ( BH, QS4, grupo y rh, TP, TTPa, INR)', 'PERFIL PREOPERATORIO', 'Suero', 1, 8, null, null, true),
    (181, 'ORTHIN', 'Perfil reproductivo femenino (Progesterona, prolactina, estradiol, LH, FSH, cortisol)', 'PERFIL REPRODUCTIVO FEMENINO', 'Suero', 2, 8, null, null, true),
    (182, 'factor reumatoide', 'Perfil Reumatico (ac. Urico, factor reumatoide, proteina C reactiva, antiestreptolisinas, VSG y ex. Faringeo)', 'PERFIL REUMATICO', 'Tubo EDTA', 4, 8, null, null, true),
    (183, 'LAB', 'Perfil Reumatico sin Exudado', null, 'Tubo EDTA', 1, 8, null, null, true),
    (184, 'LAB', 'Perfil Rutina(BH, QS6 y EGO)', 'PERFIL RUTINA', 'Tubo EDTA', 1, 8, null, null, true),
    (185, 'ORTHIN', 'Perfil Testicular(FSH, HL, prolactina, testosterona total)', 'PERFIL TESTICULAR', 'Suero', 2, 8, null, null, true),
    (186, 'MDM', 'Perfil tiroideo I(T3 libre, TSH, T3 total,TU, T4,T4 libre,T4 yodo, ITL, IP, IB)', 'PERFIL TIROIDEO I', 'Suero', 1, 8, null, null, true),
    (187, 'ORTHIN', 'Potasio(K) en orina', 'POTASIO (K) EN ORINA DE 24 HRS', 'Orina', 2, 8, null, null, true),
    (188, 'MDM', 'Potasio (K) suero', 'POTASIO (K) SERICO', 'Suero', 1, 8, null, null, true),
    (189, 'LAB', 'Prenupciales', null, 'Suero', 1, null, null, '| 600 X PAREJA', true),
    (190, 'ORTHIN', 'Procalcitonina', null, 'Suero', 2, 8, null, null, true),
    (191, 'MDM', 'Progesterona', null, 'Suero', 1, 8, null, null, true),
    (192, 'MDM', 'Prolactina', null, 'Suero', 1, 8, null, null, true),
    (193, 'LAB', 'Proteina C reactiva', 'PROTEINA C REACTIVA (PCR)', 'Suero', 1, 8, null, null, true),
    (194, 'ORTHIN', 'Proteina C reactiva Ultrasensible (PCR Ult)', 'PROTEINA C REACTIVA ULTRASENSIBLE (PCR-US)', 'Suero', 2, 10, null, null, true),
    (195, 'LAB', 'Proteinas totales relacion A_G', 'PROTEINAS TOTALES CON RELACION A/G', 'Suero', 1, 8, null, null, true),
    (196, 'LAB', 'Proteina total (PT)', 'PROTEINAS TOTALES', 'Suero', 1, 8, null, null, true),
    (197, 'LAB', 'Prueba de embarazo (sangre u orina)', 'PRUEBA INMUNOLOGICA DE EMBARAZO EN SANGRE', 'Suero', 1, null, null, null, true),
    (198, 'LAB', 'Pruebas funcionales hepaticas (PFH)', null, 'Suero', 1, 8, null, null, true),
    (199, 'LAB', 'QS12 (QS6,BT,ALP,TGO,TGP,GGT,DHL)', 'QUIMICA SANGUINEA 12 ELEMENTOS', 'Suero', 1, 8, null, null, true),
    (200, 'MDM', 'QS18 (QS6,BT,ALP,TGO,TGP,GGT,DHL,ELECTROLITOS SERICOS 6)', 'QUIMICA SANGUINEA 18 ELEMENTOS', 'Suero', 1, 8, null, null, true),
    (201, 'MDM', 'QS24 (QS, P.LIP.,PFH,Ca, P. amy,ALP,DHL,GGT,hierro serico)', 'QUIMICA SANGUINEA 24 ELEMENTOS', 'Suero', 1, 12, null, null, true),
    (202, 'MDM', 'QS28 (QS4, P. LIPIDOS,PFH, Na,Ca,Cl,F,K,Mg, amilsa, fe)', 'QUIMICA SANGUINEA 28 ELEMENTOS', 'Suero', 1, 12, null, null, true),
    (203, 'ORTHIN/MDM', 'QS32 elementos', 'QUIMICA SANGUINEA 32 ELEMENTOS', 'Suero', 1, 12, null, null, true),
    (204, 'LAB', 'QS3(glu,urea, craet)', 'QUIMICA SANGUINEA 3 ELEMENTOS', 'Suero', 1, 8, null, null, true),
    (205, 'MDM', 'QS 40 Elementos', 'QUIMICA SANGUINEA 40 ELEMENTOS', 'Suero', 1, 12, null, null, true),
    (206, 'ORTHIN', 'QS44 elementos', 'QUIMICA SANGUINEA 44 ELEMENTOS', 'Suero', 1, 12, null, null, true),
    (207, 'LAB', 'QS4(gluc,urea, creat, ac. Urico)', 'QUIMICA SANGUINEA 4 ELEMENTOS', 'Suero', 1, 8, null, null, true),
    (208, 'LAB', 'QS6(QS4 ,col y trig)', 'QUIMICA SANGUINEA 6 ELEMENTOS', 'Suero', 1, 8, null, null, true),
    (209, 'LAB', 'Reacciones febriles', null, 'Suero', 1, 12, null, null, true),
    (210, 'MDM', 'Reticulocitos', null, 'Tubo EDTA', 1, 8, null, null, true),
    (211, 'ORTHIN', 'Rotavirus en heces', null, 'Heces', 2, null, 'PRIMERA DEL DIA EN FRASCO ESTERIL', 'PRIMERA DEL DIA EN FRASCO ESTERIL', true),
    (212, 'MDM', 'Sangre oculta en heces', null, 'Heces', 1, null, 'PRIMERA DEL DIA EN FRASCO ESTERIL', 'PRIMERA DEL DIA EN FRASCO ESTERIL', true),
    (213, 'MDM', 'Sodio (Na) suero', 'SODIO (Na) SERICO', 'Suero', 1, 8, null, null, true),
    (214, 'ORTHIN', 'SOMATOMEDINA C (IGF-1)', null, 'Sin especificar', null, null, null, null, true),
    (215, 'ORTHIN', 'Testosterona libre', null, 'Suero', 1, 8, null, null, true),
    (216, 'ORTHIN', 'Testosterona libre y total', null, 'Suero', 1, 8, null, null, true),
    (217, 'MDM', 'Testosterona total', null, 'Suero', 1, 8, null, null, true),
    (218, 'ORTHIN', 'Tiempo de trombina(TT)', null, 'Tubo citrato', 2, null, 'UN TUBO PARA EL SOLO', 'UN TUBO PARA EL SOLO', true),
    (219, 'ORTHIN', 'Tiroglobulina', null, 'Suero', 3, 10, null, null, true),
    (220, 'MDM', 'Tiroxina libre (T4 libre)', null, 'Suero', 1, 8, null, null, true),
    (221, 'MDM', 'Tiroxina total (T4)', null, 'Suero', 1, 8, null, null, true),
    (222, 'LAB', 'Toxicologico (antidoping) 3 pruebas anfetaminas,marihuana, cocaina)', 'TOXICOLOGICO (ANTIDOPING) 3 PRUEBAS', 'Orina', 1, null, 'PREPARACION: Orina ocasional en frasco estéril, recoleccion en custodia Si la px es menor de edad el familiar o el responsable debe de firmar una hoja de consentimiento informado, la toma de la muestra se realiza exclusivamente en laboratorio y no se aceptan muestras tomadas en otros lugares. la hoja de consentimiento informado se la queda laboratorio', 'Si la px es menor de edad el familiar o el responsable debe de firmar una hoja de consentimiento informado, la toma de la muestra se realiza exclusivamente en laboratorio y no se aceptan muestras tomadas en otros lugares. la hoja de consentimiento informado se la queda laboratorio', true),
    (223, 'LAB', 'TP (tiempo de protrombina)', 'TIEMPO DE PROTROMBINA (TP)', 'Tubo citrato', 1, 8, null, null, true),
    (224, 'LAB', 'TP y TTPa', null, 'Tubo citrato', 1, 8, null, null, true),
    (225, 'LAB', 'Transaminasa glutamico oxaloacetica(TGO,AST)', null, 'Suero', 1, 8, null, null, true),
    (226, 'LAB', 'Transaminasa glutamico piruvica(TGP,ALT)', null, 'Suero', 1, 8, null, null, true),
    (227, 'LAB', 'Trigliceridos', null, 'Suero', 1, 12, null, null, true),
    (228, 'MDM', 'TROPONINA I', null, 'Suero', 1, 8, null, null, true),
    (229, 'ORTHIN', 'TROPONINA I ULTRASENSIBLE', null, 'Suero', 2, 8, null, null, true),
    (230, 'ORTHIN', 'TROPONINA T', null, 'Tubo EDTA', 6, 10, 'SEPARAR MUESTRA', 'SEPARAR MUESTRA', true),
    (231, 'LAB', 'TTPa (tiempo de tromboplastina parcial activada)', 'TIEMPO DE TROMBOPLASTINA PARCIAL ACTIVADA (TTPa)', 'Tubo citrato', 1, 8, null, null, true),
    (232, 'LAB', 'Urea', 'UREA SERICA', 'Suero', 1, 8, null, null, true),
    (233, 'CULTIVO', 'Urocultivo', null, 'Orina', 4, null, null, null, true),
    (234, 'LAB', 'VDRL (reacciones lueticas)', 'VDRL (REACCIONES LUITICAS)', 'Suero', 1, 8, null, null, true),
    (235, 'LAB', 'Velocidad de sedimentacion globular (vsg)', null, 'Tubo EDTA', 1, 8, null, null, true),
    (236, 'LAB', 'VIH', 'VIH (PRUEBA RAPIDA)', 'Suero', 1, 8, null, null, true),
    (237, 'ORTHIN', 'Vitamina B12', null, 'Suero', 1, 8, 'PROTEGER DE LA LUZ', 'PROTEGER DE LA LUZ', true),
    (238, 'ORTHIN', 'Vitamina B12 Y folatos', null, 'Suero', 1, 8, 'PROTEGER DE LA LUZ', 'PROTEGER DE LA LUZ', true),
    (239, 'ORTHIN', 'VITAMINA D 1,25', 'VITAMINA D, 25 OH CALCITRIOL', 'Suero', 9, 10, 'PROTEGER DE LA LUZ', 'PROTEGER DE LA LUZ', true),
    (240, 'ORTHIN', 'Vitamina D (25-Hidroxi-Colecalciferol)', null, 'Suero', 3, 10, 'SUSPENDER INGENTA DE VITAMINAS 24 HRS', 'SUSPENDER INGENTA DE VITAMINAS 24 HRS', true),
    (241, 'ORTHIN', 'VITAMINA D3', 'VITAMINA D', 'Suero', 13, 10, 'PROTEGER DE LA LUZ', 'PROTEGER DE LA LUZ', true),
    (242, 'ORTHIN', 'Zinc en suero', null, 'Suero', 5, 8, 'EVITAR SUPLEMENTOS MINERALES X 5 DÍAS', 'EVITAR SUPLEMENTOS MINERALES X 5 DÍAS', true);

select setval('public.catalogo_analisis_id_seq', coalesce((select max(id) from public.catalogo_analisis), 1));

-- ------------------------------------------------------------
-- 2. Campos (los paneles no generan campos: van a componentes)
-- ------------------------------------------------------------
-- AC. ANCA (AC. ANT. CITOPLASMA DE NEUTROFILOS P Y C ANCA)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (1, 1, 'Negativo', 'TITULO', 'Negativo: < 1:20', 'INMUNOFLUORESCENCIA INDIRECTA', 'numerico');

-- Ac. Anti chikunguya IgG
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (2, 1, 'ANTICUERPOS IgG ANTI-CHIKUNGUNYA', 'U/mL', 'Negativo: < 20.0 U/mL | Indeterminado: 20.0 - 25.0 U/mL | Positivo: > 25.0 U/mL', 'ELISA', 'clasificacion');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Ac. Anti chikunguya IgG e IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (3, 1, 'IgG', 'U/mL / Indice', 'IgG: Negativo < 20.0 U/mL, Positivo > 25.0 U/mL', 'ELISA', 'numerico'),
    (3, 2, 'IgM', 'U/mL / Indice', 'IgM: Negativo < 20.0 U/mL, Positivo > 25.0 U/mL', 'ELISA', 'numerico');

-- Ac. Anti chikunguya IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (4, 1, 'ANTICUERPOS IgM ANTI-CHIKUNGUNYA', 'U/mL', 'Negativo: < 20.0 U/mL | Indeterminado: 20.0 - 25.0 U/mL | Positivo: > 25.0 U/mL', 'ELISA', 'clasificacion');

-- Ac. Anti Citomegalovirus IgG
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (5, 1, 'ANTICUERPOS IgG ANTI-CITOMEGALOVIRUS', 'U/mL', 'Negativo: < 9.0 U/mL | Equivoco: 9.0 - 10.9 U/mL | Positivo: >= 11.0 U/mL', 'QUIMIOLUMINISCENCIA', 'clasificacion');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Ac. Anti Citomegalovirus IgG e IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (6, 1, 'IgG', 'U/mL / Indice', 'IgG: Negativo < 9.0 U/mL, Positivo >= 11.0 U/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (6, 2, 'IgM', 'U/mL / Indice', 'IgM: Negativo < 0.8, Positivo >= 1.0 (Indice)', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Ac. Anti Citomegalovirus IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (7, 1, 'ANTICUERPOS IgM ANTI-CITOMEGALOVIRUS', 'Indice', 'Negativo: < 0.8 | Equivoco: 0.8 - 1.0 | Positivo: >= 1.0', 'QUIMIOLUMINISCENCIA', 'clasificacion');

-- Ac. Anti Dengue IgG
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (8, 1, 'AC ANTI-DENGUE IgG', 'Qualitativo', 'NEGATIVO', 'INMUNOCROMATOGRAFIA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Ac. Anti Dengue IgG e IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (9, 1, 'AC''S ANTI-DENGUE IgG', 'QUALITATIVO', 'NEGATIVO', 'INMUNOCROMATOGRAFIA', 'cualitativo'),
    (9, 2, 'AC´S ANTI-DENGUE IgM', 'QUALITATIVO', 'NEGATIVO', 'INMUNOCROMATOGRAFIA', 'cualitativo'),
    (9, 3, 'ANTIGENO NS1 DE DENGUE', 'QUALITATIVO', 'NEGATIVO', 'INMUNOCROMATOGRAFIA', 'cualitativo');

-- Ac. Anti Dengue IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (10, 1, 'AC ANTI-DENGUE IgM', 'Qualitativo', 'NEGATIVO', 'INMUNOCROMATOGRAFIA', 'cualitativo');

-- AC. ANTI DNA UNA CADENA (desnaturalizado)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (11, 1, 'ANTICUERPOS ANTI-DNA DESNATURALIZADO', 'U/mL', 'Negativo: < 100 U/mL | Positivo: >= 100 U/mL', 'ELISA', 'clasificacion');

-- Ac. Anti helicobacter pilory IgA
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (12, 1, 'ANTICUERPOS IgA ANTI-HELICOBACTER PYLORI', 'U/mL', 'Negativo: < 10.0 U/mL | Equivoco: 10.0 - 15.0 U/mL | Positivo: > 15.0 U/mL', 'ELISA', 'clasificacion');

-- Ac. Anti helicobacter pilory IgG
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (13, 1, 'ANTICUERPOS IgG ANTI-HELICOBACTER PYLORI', 'U/mL', 'Negativo: < 10.0 U/mL | Indeterminado: 10.0 - 12.5 U/mL | Positivo: > 12.5 U/mL', 'ELISA', 'clasificacion');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Ac. Anti helicobacter pilory IgG e IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (14, 1, 'IgG', 'U/mL', 'IgG: Negativo < 10.0 U/mL', 'ELISA', 'numerico'),
    (14, 2, 'IgM', 'U/mL', 'IgM: Negativo < 10.0 U/mL', 'ELISA', 'numerico');

-- Ac. Anti helicobacter pilory IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (15, 1, 'ANTICUERPOS IgM ANTI-HELICOBACTER PYLORI', 'U/mL', 'Negativo: < 20.0 U/mL | Positivo: > 25.0 U/mL', 'ELISA', 'clasificacion');

-- Ac. Anti Jo-1 (Polimiositis)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (16, 1, 'ANTICUERPOS ANTI-JO-1 (POLIMIOSITIS)', 'Indice', 'Negativo: < 1.0 | Positivo: >= 1.0', 'ELISA', 'clasificacion');

-- Ac. Anti Microsomales totales (Peroxidasa)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (17, 1, 'ANTICUERPOS ANTI-MICROSOMALES TOTALES (PEROXIDASA)', 'UI/mL', 'Negativo: < 35.0 UI/mL | Positivo: >= 35.0 UI/mL', 'QUIMIOLUMINISCENCIA', 'clasificacion');

-- Ac. Anti Nucleares por inmunofluorescencia (ANA IFI)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (18, 1, 'Negativo', 'TITULO', 'Negativo: < 1:40', 'INMUNOFLUORESCENCIA INDIRECTA (HEp-2)', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Ac. Anti Péptido cíclico citrulinado IgG (CCP
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (19, 1, 'Negativo', 'U/mL', 'Negativo: < 5.0 U/mL', 'ELISA', 'numerico'),
    (19, 2, 'Debil positivo', 'U/mL', 'Debil positivo: 5.0 - 10.0 U/mL', 'ELISA', 'numerico'),
    (19, 3, 'Positivo', 'U/mL', 'Positivo: >= 10.0 U/mL', 'ELISA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- AC. Anti Peroxidasa Titoidea TPO,TG
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (20, 1, 'Anti-TPO', 'UI/mL', 'Anti-TPO: Negativo < 5.61 UI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (20, 2, 'Anti-TG', 'UI/mL', 'Anti-TG: Negativo < 4.11 UI/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- AC. ANTI SMITH (SM) IgG
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (21, 1, 'ANTICUERPOS ANTI-SM (SMITH)', 'U/mL', 'Negativo: < 7.0 U/mL | Equivoco: 7.0 - 10.0 U/mL | Positivo: >= 10.0 U/mL', 'ELISA', 'clasificacion');

-- AC. ANTI SSA (RO)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (22, 1, 'ANTICUERPOS ANTI-SSA (RO)', 'U/mL', 'Negativo: < 10.0 U/mL | Positivo: >= 10.0 U/mL', 'ELISA', 'clasificacion');

-- AC. ANTI SSB (LA)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (23, 1, 'ANTICUERPOS ANTI-SSB (LA)', 'U/mL', 'Negativo: < 10.0 U/mL | Positivo: >= 10.0 U/mL', 'ELISA', 'clasificacion');

-- Ac. Anti Tiroglobulina totales
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (24, 1, 'ANTICUERPOS ANTI-TIROGLOBULINA TOTALES', 'UI/mL', 'Negativo: < 4.11 UI/mL | Positivo: >= 4.11 UI/mL', 'QUIMIOLUMINISCENCIA', 'clasificacion');

-- Ac. Anti toxoplasma gondii IgG
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (25, 1, 'ANTICUERPOS IgG ANTI-TOXOPLASMA GONDII', 'UI/mL', 'Negativo: < 10.0 UI/mL | Indeterminado: 10.0 - 30.0 UI/mL | Positivo: >= 30.0 UI/mL', 'QUIMIOLUMINISCENCIA', 'clasificacion');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Ac. Anti toxoplasma gondii IgG e IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (26, 1, 'IgG', 'UI/mL / Indice', 'IgG: Negativo < 10.0 UI/mL, Positivo >= 30.0 UI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (26, 2, 'IgM', 'UI/mL / Indice', 'IgM: Negativo < 0.70, Positivo >= 0.90 (Indice)', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Ac. Anti toxoplasma gondii IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (27, 1, 'ANTICUERPOS IgM ANTI-TOXOPLASMA GONDII', 'Indice', 'Negativo: < 0.70 | Equivoco: 0.70 - 0.90 | Positivo: >= 0.90', 'QUIMIOLUMINISCENCIA', 'clasificacion');

-- Ac. Anti Trypanosoma cruzi (IgG)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (28, 1, 'AC ANTI-TRYPANOSOMA CRUZI (IgG)', 'Indice', 'NEGATIVO', 'ELISA / INMUNOCROMATOGRAFIA', 'cualitativo');

-- Ac. Anti ZIKA IgG
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (29, 1, 'ANTICUERPOS IgG ANTI-ZIKA', 'Indice', 'Negativo: < 1.0 | Positivo: >= 1.0', 'ELISA / INMUNOCROMATOGRAFIA', 'clasificacion');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Ac. Anti ZIKA IgG e IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (30, 1, 'IgG', 'Indice', 'IgG: Negativo < 1.0, Positivo >= 1.0', 'ELISA / INMUNOCROMATOGRAFIA', 'numerico'),
    (30, 2, 'IgM', 'Indice', 'IgM: Negativo < 1.0, Positivo >= 1.0', 'ELISA / INMUNOCROMATOGRAFIA', 'numerico');

-- Ac. Anti ZIKA IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (31, 1, 'ANTICUERPOS IgM ANTI-ZIKA', 'Indice', 'Negativo: < 1.0 | Positivo: >= 1.0', 'ELISA / INMUNOCROMATOGRAFIA', 'clasificacion');

-- Ac. Endomesiales IgA
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (32, 1, 'ANTICUERPOS ANTI-ENDOMESIO (EMA) IgA', 'TITULO', 'Negativo: < 1:5 | Positivo: >= 1:5', 'INMUNOFLUORESCENCIA INDIRECTA', 'clasificacion');

-- Acido folico
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (33, 1, 'ACIDO FOLICO', 'ng/mL', '3.0 - 17.0 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Acido Urico en orina de 24 h
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (34, 1, 'ACIDO URICO EN ORINA DE 24 HORAS', 'mg/24hrs', '250 - 750 mg/24hrs', 'ESPECTROFOTOMETRIA AUTOMATIZADA', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Acido urico (Suero)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (35, 1, 'ACIDO URICO', 'mg/dL', 'Hombres: 3.5 - 7.2 mg/dL | Mujeres: 2.5 - 6.0 mg/dL', 'ENZIMATICO COLORIMETRICO', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Acido valproico
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (36, 1, 'Terapeutico', 'mcg/mL', 'Terapeutico: 50 - 100 mcg/mL', 'QUIMIOLUMINISCENCIA / INMUNOENSAYO', 'numerico'),
    (36, 2, 'Toxico', 'mcg/mL', 'Toxico: > 100 mcg/mL', 'QUIMIOLUMINISCENCIA / INMUNOENSAYO', 'numerico');

-- Adenovirus en heces
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (37, 1, 'ADENOVIRUS EN HECES', 'QUALITATIVO', 'NEGATIVO', 'INMUNOCROMATOGRAFIA', 'cualitativo');

-- Albumina
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (38, 1, 'ALBUMINA SERICA', 'g/dL', '3.5 - 5.0 g/dL', 'COLORIMETRICO (VERDE BROMOCRISOL)', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Alcohol en suero
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (39, 1, 'Alcohol en suero (parametro 1)', 'mg/dL', '< 10 mg/dL (sin ingesta)', 'ENZIMATICO (ALCOHOL DESHIDROGENASA)', 'numerico'),
    (39, 2, 'Intoxicacion leve', 'mg/dL', 'Intoxicacion leve: 50 - 100 mg/dL', 'ENZIMATICO (ALCOHOL DESHIDROGENASA)', 'numerico'),
    (39, 3, 'Intoxicacion severa', 'mg/dL', 'Intoxicacion severa: > 300 mg/dL', 'ENZIMATICO (ALCOHOL DESHIDROGENASA)', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Aldosterona en suero
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (40, 1, 'ALDOSTERONA', 'ng/dL', 'Acostado: 3 - 16 ng/dL | De pie: 7 - 30 ng/dL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Alfafetoproteina (AFP)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (41, 1, 'Adultos', 'UI/mL', 'Adultos: < 15 UI/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Amiba en fresco
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (42, 1, 'AMIBA EN FRESCO', 'QUALITATIVO', 'Sin parasitos / TROFOZOITOS DE ENTAMOEBA HISTOLYTICA: Negativo', 'MICROSCOPIA EN FRESCO', 'cualitativo');

-- Amilasa
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (43, 1, 'AMILASA SERICA', 'U/L', '28 - 100 U/L', 'ENZIMATICO COLORIMETRICO', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Amonio
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (44, 1, 'AMONIO (NH3)', 'mcg/dL', 'Adultos: 15 - 45 mcg/dL | Recien nacidos: 90 - 150 mcg/dL', 'ENZIMATICO UV', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Androstenediona
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (45, 1, 'ANDROSTENEDIONA', 'ng/mL', 'Hombres: 0.6 - 3.1 ng/mL | Mujeres: 0.3 - 3.3 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Anticuerpos Anti HIV 1 Y 2
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (46, 1, 'ANTICUERPOS ANTI-VIH 1/2', 'REACTIVO / NO REACTI', 'NO REACTIVO', 'INMUNOCROMATOGRAFIA (PRUEBA RAPIDA)', 'cualitativo');

-- Anticuerpos antinucleares
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (47, 1, 'Negativo', 'Indice / TITULO', 'Negativo: < 1.0 (Indice) / < 1:40 (titulo)', 'INMUNOFLUORESCENCIA / ELISA', 'numerico');

-- ANTI- DOPING 5 DETERMINACIONES: Metanfetaminas, anfetaminas, opiaceos, cocaina, marihuana
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (48, 1, 'ANTIDOPING 5 DETERMINACIONES', 'QUALITATIVO', 'NEGATIVO', 'INMUNOCROMATOGRAFIA (PRUEBA RAPIDA)', 'cualitativo');

-- Anti ENA IgG
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (49, 1, 'ANTICUERPOS ANTI-ANTIGENOS NUCLEARES EXTRABLES (ENA)', 'U/mL', 'Negativo: < 1.0 U/mL | Positivo: >= 1.0 U/mL', 'ELISA / WESTERN BLOT', 'clasificacion');

-- Antiestrepotolisisnas (ASO)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (50, 1, 'ANTIESTREPTOLISINA O', 'UI/mL', 'Negativo: < 200 UI/mL | Positivo: >= 200 UI/mL', 'NEFELOMETRIA / LATEX', 'clasificacion');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Antigeno carcinoembrionario (CEA)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (51, 1, 'CEA (ANTIGENO CARCINOEMBRIONARIO)', 'ng/mL', 'No fumadores: < 5.0 ng/mL | Fumadores: < 10.0 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Antígeno HLA-B27 por PCR
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (52, 1, 'ANTIGENO HLA-B27 POR PCR', 'QUALITATIVO', 'NEGATIVO', 'PCR EN TIEMPO REAL', 'cualitativo');

-- Antigeno prostatico (PSA)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (53, 1, 'ANTIGENO PROSTATICO (PSA)', 'ng/mL', '0 - 4.0 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Antigeno prostatico (PSA) Libre
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (54, 1, 'Antigeno prostatico (PSA) Libre (parametro 1)', 'ng/mL', '0 - 4 ng/mL (total)', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (54, 2, 'Antigeno prostatico (PSA) Libre (parametro 2)', 'ng/mL', 'Relacion PSA libre/total > 25 % baja probabilidad de cancer', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Anti-Gliadina IgA e IgG
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (55, 1, 'ANTICUERPOS ANTI-GLIADINA DEAMIDADA IgA e IgG', 'U/mL', 'Negativo: < 10.0 U/mL | Positivo: >= 10.0 U/mL', 'ELISA', 'clasificacion');

-- Anti influenza tipo A y B (prueba rapida)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (56, 1, 'ANTI-INFLUENZA TIPO A Y B', 'QUALITATIVO', 'NEGATIVO', 'INMUNOCROMATOGRAFIA (PRUEBA RAPIDA)', 'cualitativo');

-- Anti-Trasglutaminosa Tisular IgA e IgG
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (57, 1, 'AC ANTI-TRANSGLUTAMINASA TISULAR (tTG) IgA e IgG', 'U/mL', 'Negativo: < 20.0 U/mL | Equivoco: 20.0 - 30.0 U/mL | Positivo: > 30.0 U/mL', 'ELISA', 'clasificacion');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Apolipoproteinas A1 Y B (APO A1 Y B)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (58, 1, 'APO A1', 'mg/dL', 'APO A1: Hombres 100 - 200 mg/dL, Mujeres 110 - 210 mg/dL', 'NEFELOMETRIA / TURBIDIMETRIA', 'numerico'),
    (58, 2, 'APO B', 'mg/dL', 'APO B: Hombres 60 - 140 mg/dL, Mujeres 55 - 130 mg/dL', 'NEFELOMETRIA / TURBIDIMETRIA', 'numerico'),
    (58, 3, 'Apolipoproteinas A1 Y B (APO A1 Y B) (parametro 3)', 'mg/dL', 'Relacion ApoB/ApoA1 < 0.9', 'NEFELOMETRIA / TURBIDIMETRIA', 'numerico');

-- Azucares reductores
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (59, 1, 'AZUCARES REDUCTORES EN ORINA', 'QUALITATIVO', 'NEGATIVO', 'METODO DE BENEDICT (REDUCCION)', 'cualitativo');

-- BAAR 1M
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (60, 1, 'BAAR EN 1 MUESTRA (1M)', 'QUALITATIVO', 'NEGATIVO', 'TINCION DE ZIEHL-NEELSEN / BAAR', 'cualitativo');

-- BAAR 3M
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (61, 1, 'BAAR EN 3 MUESTRAS (3M)', 'QUALITATIVO', 'NEGATIVO EN LAS 3 MUESTRAS', 'TINCION DE ZIEHL-NEELSEN / BAAR', 'cualitativo');

-- Beta 2 MICROGLOBULINA
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (62, 1, 'BETA 2 MICROGLOBULINA', 'mcg/mL', '1.0 - 3.0 mcg/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Bilirubina directa
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (63, 1, 'BILIRRUBINA DIRECTA', 'mg/dL', '0.0 - 0.3 mg/dL', 'COLORIMETRICO (DIAZO)', 'numerico');

-- Bilirubina total
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (64, 1, 'BILIRRUBINA TOTAL', 'mg/dL', '0.1 - 1.2 mg/dL', 'COLORIMETRICO (DIAZO)', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Bilis (BT, BD, BI)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (65, 1, 'BT', 'mg/dL', 'BT: 0.1 - 1.2 mg/dL', 'COLORIMETRICO (DIAZO)', 'numerico'),
    (65, 2, 'BD', 'mg/dL', 'BD: 0.0 - 0.3 mg/dL', 'COLORIMETRICO (DIAZO)', 'numerico'),
    (65, 3, 'BI', 'mg/dL', 'BI: Calculada (BT-BD) 0.0 - 0.9 mg/dL', 'COLORIMETRICO (DIAZO)', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- CA 125
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (67, 1, 'Mujeres', 'U/mL', 'Mujeres: < 35 U/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (67, 2, 'Posmenopausicas', 'U/mL', 'Posmenopausicas: < 20 U/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- CA 15-3
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (68, 1, 'Adultos', 'U/mL', 'Adultos: < 30 U/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- CA 19-9
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (69, 1, 'Adultos', 'U/mL', 'Adultos: < 37 U/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- CADENAS KAPPA Y LAMBDA (LIGERAS)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (70, 1, 'Kappa', 'mg/dL', 'Kappa: 170 - 370 mg/dL', 'NEFELOMETRIA', 'numerico'),
    (70, 2, 'Lambda', 'mg/dL', 'Lambda: 90 - 210 mg/dL', 'NEFELOMETRIA', 'numerico'),
    (70, 3, 'Relacion K/L', 'mg/dL', 'Relacion K/L: 0.26 - 1.65', 'NEFELOMETRIA', 'numerico');

-- Calcio en orina
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (71, 1, 'Dieta normal', 'mg/24hrs', 'Dieta normal: 100 - 300 mg/24hrs', 'COLORIMETRICO / ESPECTROFOTOMETRIA', 'numerico');

-- Calcio serico
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (72, 1, 'CALCIO SERICO', 'mg/dL', '8.4 - 10.2 mg/dL', 'COLORIMETRICO (ARSENAZO III / O-CRESOLFTALEINA)', 'numerico');

-- Celulas LE
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (73, 1, 'CELULAS LE', 'QUALITATIVO', 'NEGATIVO', 'MICROSCOPIA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Citologia en moco fecal
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (78, 1, 'Celulas epiteliales', 'QUALITATIVO', 'Celulas epiteliales: escasas', 'MICROSCOPIA (TINCION)', 'cualitativo'),
    (78, 2, 'Leucocitos', 'QUALITATIVO', 'Leucocitos: escasos', 'MICROSCOPIA (TINCION)', 'cualitativo'),
    (78, 3, 'Parasitos', 'QUALITATIVO', 'Parasitos: no observados', 'MICROSCOPIA (TINCION)', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Citologia en moco nasal
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (79, 1, 'Eosinofilos', 'QUALITATIVO', 'Eosinofilos: < 3 % / Ausentes', 'MICROSCOPIA', 'numerico'),
    (79, 2, 'Celulas epiteliales', 'QUALITATIVO', 'Celulas epiteliales: escasas', 'MICROSCOPIA', 'cualitativo');

-- Citrato
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (80, 1, 'CITRATO EN ORINA DE 24 HRS', 'mg/24hrs', '320 - 700 mg/24hrs', 'ENZIMATICO', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- CK-MB
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (81, 1, 'U/L', 'U/L / ng/mL', 'U/L: 0 - 25 U/L', 'INMUNOENSAYO / KINETICO', 'numerico'),
    (81, 2, 'ng/mL (masa)', 'U/L / ng/mL', 'ng/mL (masa): 0 - 4.9 ng/mL', 'INMUNOENSAYO / KINETICO', 'numerico'),
    (81, 3, 'Indice CK-MB/CPK', 'U/L / ng/mL', 'Indice CK-MB/CPK: < 4 %', 'INMUNOENSAYO / KINETICO', 'numerico');

-- Cloro (Cl) suero
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (82, 1, 'CLORO (Cl) SERICO', 'mEq/L', '98 - 107 mEq/L', 'ELECTRODO SELECTIVO / COLORIMETRICO', 'numerico');

-- Colesterol
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (83, 1, 'COLESTEROL', 'mg/dL', 'Deseable: < 200 mg/dL | Limite alto: 200 - 239 mg/dL | Alto: >= 240 mg/dL', 'ENZIMATICO COLORIMETRICO (CHOD-PAP)', 'clasificacion');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Colesterol HDL
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (84, 1, 'Hombres', 'mg/dL', 'Hombres: 35 - 65 mg/dL', 'ENZIMATICO DIRECTO', 'numerico'),
    (84, 2, 'Mujeres', 'mg/dL', 'Mujeres: 40 - 85 mg/dL', 'ENZIMATICO DIRECTO', 'numerico'),
    (84, 3, 'Bajo', 'mg/dL', 'Bajo: < 40 mg/dL', 'ENZIMATICO DIRECTO', 'numerico'),
    (84, 4, 'Deseable', 'mg/dL', 'Deseable: > 60 mg/dL', 'ENZIMATICO DIRECTO', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Colesterol LDL
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (85, 1, 'Optimo', 'mg/dL', 'Optimo: < 100 mg/dL', 'ENZIMATICO DIRECTO / CALCULADO (FRIEDEWALD)', 'numerico'),
    (85, 2, 'Casi optimo', 'mg/dL', 'Casi optimo: 100 - 129 mg/dL', 'ENZIMATICO DIRECTO / CALCULADO (FRIEDEWALD)', 'numerico'),
    (85, 3, 'Limite alto', 'mg/dL', 'Limite alto: 130 - 159 mg/dL', 'ENZIMATICO DIRECTO / CALCULADO (FRIEDEWALD)', 'numerico'),
    (85, 4, 'Alto', 'mg/dL', 'Alto: 160 - 189 mg/dL', 'ENZIMATICO DIRECTO / CALCULADO (FRIEDEWALD)', 'numerico');

-- Complemento C3
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (86, 1, 'COMPLEMENTO C3', 'mg/dL', '82 - 173 mg/dL', 'NEFELOMETRIA', 'numerico');

-- Complemento C4
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (87, 1, 'COMPLEMENTO C4', 'mg/dL', '12 - 36 mg/dL', 'NEFELOMETRIA', 'numerico');

-- Coombs directo
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (88, 1, 'COOMBS DIRECTO', 'QUALITATIVO', 'NEGATIVO', 'AGLUTINACION (ANTIGLOBULINA)', 'cualitativo');

-- Coombs indirecto
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (89, 1, 'COOMBS INDIRECTO', 'QUALITATIVO', 'NEGATIVO', 'AGLUTINACION (ANTIGLOBULINA)', 'cualitativo');

-- Coprocultivo
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (90, 1, 'COPROCULTIVO', 'QUALITATIVO', 'SIN DESARROLLO DE BACTERIAS PATOGENAS (Salmonella, Shigella, E. coli enteroinvasiva, Vibrio cholerae, Campylobacter)', 'CULTIVO BACTERIOLOGICO', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Coprologico
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (91, 1, 'caracteristicas macroscopicas', 'QUALITATIVO', NULL, 'MICROSCOPIA', 'cualitativo'),
    (91, 2, 'consistencia', 'QUALITATIVO', 'consistencia: blanda', 'MICROSCOPIA', 'cualitativo'),
    (91, 3, 'color', 'QUALITATIVO', 'color: marrón', 'MICROSCOPIA', 'cualitativo'),
    (91, 4, 'moco', 'QUALITATIVO', 'moco: no se observa', 'MICROSCOPIA', 'cualitativo'),
    (91, 5, 'aspecto', 'QUALITATIVO', 'aspecto: lisa y suave', 'MICROSCOPIA', 'cualitativo'),
    (91, 6, 'sangre macroscopico', 'QUALITATIVO', 'sangre macroscopico: no se observa', 'MICROSCOPIA', 'cualitativo'),
    (91, 7, 'levaduras', 'QUALITATIVO', 'levaduras: no se observa', 'MICROSCOPIA', 'cualitativo'),
    (91, 8, 'parasitos macroscopicos', 'QUALITATIVO', 'parasitos macroscopicos: no se observa', 'MICROSCOPIA', 'cualitativo'),
    (91, 9, 'caracteristicas microscopicas', 'QUALITATIVO', NULL, 'MICROSCOPIA', 'cualitativo'),
    (91, 10, 'parasitos microscopicos', 'QUALITATIVO', 'parasitos microscopicos: no se observa', 'MICROSCOPIA', 'cualitativo'),
    (91, 11, 'leucocitos', 'QUALITATIVO', 'leucocitos: 1 - 5 X CAMPO', 'MICROSCOPIA', 'cualitativo'),
    (91, 12, 'caracteristicas quimicas', 'QUALITATIVO', NULL, 'MICROSCOPIA', 'cualitativo'),
    (91, 13, 'pH en heces', 'QUALITATIVO', 'pH en heces: 6.5 - 7.5', 'MICROSCOPIA', 'numerico'),
    (91, 14, 'sangre oculta', 'QUALITATIVO', 'sangre oculta: negativo', 'MICROSCOPIA', 'cualitativo'),
    (91, 15, 'azucares reductores', 'QUALITATIVO', 'azucares reductores: negativo', 'MICROSCOPIA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Coproparasitoscopico 2 (CPS2)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (92, 1, 'Coproparasitoscopico 2 (CPS2) (parametro 1)', 'QUALITATIVO', 'Sin parasitos', 'MICROSCOPIA (FERRICIAN / RITCHIE)', 'cualitativo'),
    (92, 2, 'Primera muestra', '', 'Primera muestra', '', 'texto'),
    (92, 3, 'Segunda muestra', '', 'Segunda muestra', '', 'texto'),
    (92, 4, 'consistencia', '', 'blanda', '', 'cualitativo'),
    (92, 5, 'color', '', 'marrón', '', 'cualitativo'),
    (92, 6, 'moco', '', 'no se observa', '', 'cualitativo'),
    (92, 7, 'aspecto', '', 'lisa y suave', '', 'cualitativo'),
    (92, 8, 'macroscopico', '', 'macroscopico', '', 'cualitativo'),
    (92, 9, 'microscopico', '', 'microscopico', '', 'cualitativo'),
    (92, 10, 'quistes', '', 'no se observa', '', 'cualitativo'),
    (92, 2, 'Parasitos intestinales', 'QUALITATIVO', 'Parasitos intestinales: Negativo', 'MICROSCOPIA (FERRICIAN / RITCHIE)', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Coproparasitoscopico 3 (cps3)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (93, 1, 'Coproparasitoscopico 3 (cps3) (parametro 1)', 'QUALITATIVO', 'Sin parasitos', 'MICROSCOPIA (FERRICIAN / RITCHIE)', 'cualitativo'),
    (93, 2, 'Primera muestra', '', 'Primera muestra', '', 'texto'),
    (93, 3, 'Segunda muestra', '', 'Segunda muestra', '', 'texto'),
    (93, 4, 'Tercera muestra', '', 'Tercera muestra', '', 'texto'),
    (93, 5, 'consistencia', '', 'blanda', '', 'cualitativo'),
    (93, 6, 'color', '', 'marrón', '', 'cualitativo'),
    (93, 7, 'moco', '', 'no se observa', '', 'cualitativo'),
    (93, 8, 'aspecto', '', 'lisa y suave', '', 'cualitativo'),
    (93, 9, 'macroscopico', '', 'macroscopico', '', 'cualitativo'),
    (93, 10, 'microscopico', '', 'microscopico', '', 'cualitativo'),
    (93, 11, 'quistes', '', 'no se observa', '', 'cualitativo'),
    (93, 2, 'Parasitos intestinales', 'QUALITATIVO', 'Parasitos intestinales: Negativo en las 3 muestras', 'MICROSCOPIA (FERRICIAN / RITCHIE)', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Coproparasitoscopico (CPS)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (94, 1, 'Coproparasitoscopico (CPS) (parametro 1)', 'QUALITATIVO', 'Sin parasitos', 'MICROSCOPIA (FERRICIAN / RITCHIE)', 'cualitativo'),
    (94, 2, 'Muestra única', '', 'Muestra única', '', 'texto'),
    (94, 3, 'consistencia', '', 'blanda', '', 'cualitativo'),
    (94, 4, 'color', '', 'marrón', '', 'cualitativo'),
    (94, 5, 'moco', '', 'no se observa', '', 'cualitativo'),
    (94, 6, 'aspecto', '', 'lisa y suave', '', 'cualitativo'),
    (94, 7, 'macroscopico', '', 'macroscopico', '', 'cualitativo'),
    (94, 8, 'microscopico', '', 'microscopico', '', 'cualitativo'),
    (94, 9, 'quistes', '', 'no se observa', '', 'cualitativo'),
    (94, 2, 'Parasitos intestinales', 'QUALITATIVO', 'Parasitos intestinales: Negativo', 'MICROSCOPIA (FERRICIAN / RITCHIE)', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- CORTISOL
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (95, 1, 'Matutino (7-9 am)', 'mcg/dL', 'Matutino (7-9 am): 5 - 25 mcg/dL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (95, 2, 'Vespertino (4-6 pm)', 'mcg/dL', 'Vespertino (4-6 pm): 3 - 16 mcg/dL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Covid antigeno
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (96, 1, 'COVID-19 ANTIGENO', 'QUALITATIVO', 'NEGATIVO', 'INMUNOCROMATOGRAFIA (PRUEBA RAPIDA)', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Covid (IGG e IGM)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (97, 1, 'IgG', 'QUALITATIVO', 'IgG: NEGATIVO', 'INMUNOCROMATOGRAFIA / QUIMIOLUMINISCENCIA', 'cualitativo'),
    (97, 2, 'IgM', 'QUALITATIVO', 'IgM: NEGATIVO', 'INMUNOCROMATOGRAFIA / QUIMIOLUMINISCENCIA', 'cualitativo');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- CPK
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (98, 1, 'CPK (CREATINA QUINASA)', 'U/L', 'Hombres: 39 - 308 U/L | Mujeres: 26 - 192 U/L', 'UV KINETICO (IFCC)', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Creatinina
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (99, 1, 'CREATININA', 'mg/dL', 'Hombres: 0.7 - 1.3 mg/dL | Mujeres: 0.6 - 1.1 mg/dL', 'JAFFE (QUIMICO COLORIMETRICO) / ENZIMATICO', 'numerico');

-- Cryptosporidium Parvum Antigeno
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (100, 1, 'CRYPTOSPORIDIUM PARVUM ANTIGENO', 'QUALITATIVO', 'NEGATIVO', 'ELISA / INMUNOCROMATOGRAFIA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Cuantificacion de fraccion beta gonadotropina corionica humana
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (101, 1, 'Mujer no embarazada', 'mUI/mL', 'Mujer no embarazada: < 5 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (101, 2, 'Embarazo (3 a 4 semanas)', 'mUI/mL', 'Embarazo (3 a 4 semanas): 5 - 425 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Cultivo seminal
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (102, 1, 'Cultivo seminal (parametro 1)', 'QUALITATIVO', 'SIN DESARROLLO DE BACTERIAS PATOGENAS', 'CULTIVO BACTERIOLOGICO', 'cualitativo'),
    (102, 2, 'Recuento bacteriano', 'QUALITATIVO', 'Recuento bacteriano: < 1000 UFC/mL', 'CULTIVO BACTERIOLOGICO', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Curva de tolerancia de glucosa 2 M (Osullivan)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (103, 1, 'Ayuno', 'mg/dL', 'Ayuno: 70 - 100 mg/dL', 'ENZIMATICO (GLUCOSA OXIDASA)', 'numerico'),
    (103, 2, '1 hora', 'mg/dL', '1 hora: < 180 mg/dL', 'ENZIMATICO (GLUCOSA OXIDASA)', 'numerico'),
    (103, 3, '2 horas', 'mg/dL', '2 horas: < 140 mg/dL', 'ENZIMATICO (GLUCOSA OXIDASA)', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Curva de tolerancia de glucosa 3 M
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (104, 1, 'Ayuno', 'mg/dL', 'Ayuno: 70 - 100 mg/dL', 'ENZIMATICO (GLUCOSA OXIDASA)', 'numerico'),
    (104, 2, '1 hora', 'mg/dL', '1 hora: < 180 mg/dL', 'ENZIMATICO (GLUCOSA OXIDASA)', 'numerico'),
    (104, 3, '2 horas', 'mg/dL', '2 horas: < 140 mg/dL', 'ENZIMATICO (GLUCOSA OXIDASA)', 'numerico'),
    (104, 4, '3 horas', 'mg/dL', '3 horas: 70 - 110 mg/dL', 'ENZIMATICO (GLUCOSA OXIDASA)', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Dehidroepiandrosterona (DHEA)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (105, 1, 'DHEA', 'ng/dL', 'Hombres: 180 - 1250 ng/dL | Mujeres: 130 - 980 ng/dL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Dehidroepiandrosterona-S (DHEA-SO4)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (106, 1, 'DHEA-S', 'mcg/dL', 'Hombres: 80 - 560 mcg/dL | Mujeres: 35 - 430 mcg/dL (premenopausicas)', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Depuracion de creatinina
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (107, 1, 'DEPURACION DE CREATININA ENDOGENA (ORINA DE 24 HRS)', 'mL/min', 'Hombres: 97 - 137 mL/min | Mujeres: 88 - 128 mL/min', 'CALCULO (CREATININA SERICA/URINARIA + VOLUMEN)', 'numerico');

-- Deshidrogenasa lactica (DHL)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (108, 1, 'DESHIDROGENASA LACTICA (DHL)', 'U/L', '140 - 280 U/L', 'UV KINETICO', 'numerico');

-- DETECCION ANTIGENO HLA B-27
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (109, 1, 'DETECCION ANTIGENO HLA B-27', 'QUALITATIVO', 'NEGATIVO', 'FLUJO: AGAR / CITOMETRIA DE FLUJO', 'cualitativo');

-- Dimero D
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (110, 1, 'DIMERO D', 'ng/mL / FEU', '< 500 ng/mL (FEU)', 'TURBIDIMETRIA / QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- ELECTROFORESIS DE PROTEINAS
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (111, 1, 'Albumina', 'g/dL / %', 'Albumina: 3.5 - 5.0 g/dL (55 - 65 %)', 'ELECTROFORESIS EN GEL DE AGAROSA / CAPILAR', 'numerico'),
    (111, 2, 'Alfa-1', 'g/dL / %', 'Alfa-1: 0.1 - 0.3 g/dL (2 - 4 %)', 'ELECTROFORESIS EN GEL DE AGAROSA / CAPILAR', 'numerico'),
    (111, 3, 'Alfa-2', 'g/dL / %', 'Alfa-2: 0.6 - 1.0 g/dL (8 - 12 %)', 'ELECTROFORESIS EN GEL DE AGAROSA / CAPILAR', 'numerico'),
    (111, 4, 'Beta', 'g/dL / %', 'Beta: 0.7 - 1.2 g/dL (12 - 15 %)', 'ELECTROFORESIS EN GEL DE AGAROSA / CAPILAR', 'numerico'),
    (111, 5, 'Gama', 'g/dL / %', 'Gama: 0.8 - 1.6 g/dL (12 - 22 %)', 'ELECTROFORESIS EN GEL DE AGAROSA / CAPILAR', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Electrolitos sericos 3 (Na,K,Cl)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (112, 1, 'Na', 'mEq/L', 'Na: 135 - 145 mEq/L', 'ELECTRODO SELECTIVO DE IONES', 'numerico'),
    (112, 2, 'K', 'mEq/L', 'K: 3.5 - 5.1 mEq/L', 'ELECTRODO SELECTIVO DE IONES', 'numerico'),
    (112, 3, 'Cl', 'mEq/L', 'Cl: 98 - 107 mEq/L', 'ELECTRODO SELECTIVO DE IONES', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Electrolitos sericos 6 (Na,K,Cl, F, C, Mg)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (113, 1, 'Na', 'mEq/L / mg/dL', 'Na: 135 - 145 mEq/L', 'ELECTRODO SELECTIVO / COLORIMETRICO', 'numerico'),
    (113, 2, 'K', 'mEq/L / mg/dL', 'K: 3.5 - 5.1 mEq/L', 'ELECTRODO SELECTIVO / COLORIMETRICO', 'numerico'),
    (113, 3, 'Cl', 'mEq/L / mg/dL', 'Cl: 98 - 107 mEq/L', 'ELECTRODO SELECTIVO / COLORIMETRICO', 'numerico'),
    (113, 4, 'P', 'mEq/L / mg/dL', 'P: 2.5 - 4.5 mg/dL', 'ELECTRODO SELECTIVO / COLORIMETRICO', 'numerico'),
    (113, 5, 'Ca', 'mEq/L / mg/dL', 'Ca: 8.4 - 10.2 mg/dL', 'ELECTRODO SELECTIVO / COLORIMETRICO', 'numerico'),
    (113, 6, 'Mg', 'mEq/L / mg/dL', 'Mg: 1.7 - 2.5 mg/dL', 'ELECTRODO SELECTIVO / COLORIMETRICO', 'numerico');

-- Eosinófilos en moco nasal 1 m
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (114, 1, 'EOSINOFILOS EN MOCO NASAL', '%', '< 3 % (Negativo)', 'MICROSCOPIA (TINCION HANSEL / WRIGHT)', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Espermatobioscopia
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (115, 1, 'Volumen', 'Ver valores', 'Volumen: >= 1.5 mL', 'ANALISIS DE SEMEN (OMS)', 'numerico'),
    (115, 2, 'Concentracion', 'Ver valores', 'Concentracion: >= 15 millones/mL', 'ANALISIS DE SEMEN (OMS)', 'numerico'),
    (115, 3, 'Total esperma', 'Ver valores', 'Total esperma: >= 39 millones', 'ANALISIS DE SEMEN (OMS)', 'numerico'),
    (115, 4, 'Movilidad', 'Ver valores', 'Movilidad: >= 40 %', 'ANALISIS DE SEMEN (OMS)', 'numerico'),
    (115, 5, 'Morfologia', 'Ver valores', 'Morfologia: >= 4 % normales', 'ANALISIS DE SEMEN (OMS)', 'numerico'),
    (115, 6, 'pH', 'Ver valores', 'pH: 7.2 - 8.0', 'ANALISIS DE SEMEN (OMS)', 'numerico'),
    (115, 7, 'Leucocitos', 'Ver valores', 'Leucocitos: < 1 millon/mL', 'ANALISIS DE SEMEN (OMS)', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- ESTERES DE COLESTEROL/ COLESTEROL ESTERIFICADO
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (116, 1, 'Colesterol esterificado', 'mg/dL / %', 'Colesterol esterificado: 60 - 75 % del total', 'ENZIMATICO COLORIMETRICO', 'numerico'),
    (116, 2, 'Colesterol libre', 'mg/dL / %', 'Colesterol libre: 25 - 40 % del total', 'ENZIMATICO COLORIMETRICO', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- ESTRADIOL
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (117, 1, 'Hombres', 'pg/mL', 'Hombres: 11 - 44 pg/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (117, 2, 'Mujeres folicular', 'pg/mL', 'Mujeres folicular: 27 - 122 pg/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (117, 3, 'Mujeres ovulatoria', 'pg/mL', 'Mujeres ovulatoria: 95 - 433 pg/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (117, 4, 'Mujeres lutea', 'pg/mL', 'Mujeres lutea: 49 - 291 pg/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (117, 5, 'Posmenopausica', 'pg/mL', 'Posmenopausica: < 41 pg/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- ESTROGENOS TOTALES
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (118, 1, 'ESTROGENOS TOTALES (E1+E2+E3)', 'pg/mL', 'Mujeres (ciclo folicular): 60 - 200 pg/mL | Mujeres (ciclo luteo): 90 - 250 pg/mL | Hombres: 20 - 80 pg/mL', 'QUIMIOLUMINISCENCIA / RIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Examen general de orina (EGO)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (119, 1, 'Analisis fisico', 'Cualitativo / Semi-c', NULL, 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 2, 'Color', 'Cualitativo / Semi-c', 'Color: Amarillo ambar', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 3, 'Aspecto', 'Cualitativo / Semi-c', 'Aspecto: Transparente/ligeramente turbio', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 4, 'Analisis quimico', 'Cualitativo / Semi-c', NULL, 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 5, 'Densidad', 'Cualitativo / Semi-c', 'Densidad: 1.000 - 1.030', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'numerico'),
    (119, 6, 'pH', 'Cualitativo / Semi-c', 'pH: 4.5 - 8.0', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'numerico'),
    (119, 7, 'Glucosa', 'Cualitativo / Semi-c', 'Glucosa: Negativo', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 8, 'Proteinas', 'Cualitativo / Semi-c', 'Proteinas: Negativo', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 9, 'Cuerpos cetonicos', 'Cualitativo / Semi-c', 'Cuerpos cetonicos: Negativo', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 10, 'Urobilinogeno', 'Cualitativo / Semi-c', 'Urobilinogeno: Negativo', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 11, 'Bilirrubina', 'Cualitativo / Semi-c', 'Bilirrubina: Negativo', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 12, 'Hemoglobina/Sangre', 'Cualitativo / Semi-c', 'Hemoglobina/Sangre: Negativo', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 13, 'Nitritos', 'Cualitativo / Semi-c', 'Nitritos: Negativo', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 14, 'Analisis del sedimento', 'Cualitativo / Semi-c', NULL, 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 15, 'Leucocitos', 'Cualitativo / Semi-c', 'Leucocitos: 0 - 5 X CAMPO', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 16, 'Eritrocitos', 'Cualitativo / Semi-c', 'Eritrocitos: 0 - 2 X CAMPOS', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 17, 'Bacterias', 'Cualitativo / Semi-c', 'Bacterias: Escasas', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 18, 'Cilindros', 'Cualitativo / Semi-c', 'Cilindros: Ausentes', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 19, 'Ceculas epiteliales', 'Cualitativo / Semi-c', NULL, 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 20, 'Pavimentosas', 'Cualitativo / Semi-c', 'Pavimentosas: Escasas', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 21, 'Transicion', 'Cualitativo / Semi-c', 'Transicion: Negativos', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 22, 'Renales', 'Cualitativo / Semi-c', 'Renales: Negativo', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 23, 'Cristales', 'Cualitativo / Semi-c', 'Cristales: Ausentes', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo'),
    (119, 24, 'Celulas epiteliales', 'Cualitativo / Semi-c', 'Celulas epiteliales: Escasas', 'ANALISIS AUTOMATIZADO (TIRA REACTIVA) + MICROSCOPIA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Exudado faringeo
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (120, 1, 'Exudado faringeo (parametro 1)', 'QUALITATIVO', 'Sin desarrollo de bacterias patogenas', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo'),
    (120, 2, 'Flora normal de faringe', 'QUALITATIVO', 'Flora normal de faringe: Neisseria spp., alfa-hemoliticos, difteromorfos', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Exudado genital
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (121, 1, 'Exudado genital (parametro 1)', 'QUALITATIVO', 'Sin desarrollo de bacterias patogenas (N. gonorrhoeae, etc.)', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo'),
    (121, 2, 'Exudado genital (parametro 2)', 'QUALITATIVO', 'Flora normal cervical', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Exudado uretral
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (122, 1, 'Exudado uretral (parametro 1)', 'QUALITATIVO', 'Sin desarrollo de bacterias patogenas', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo'),
    (122, 2, 'Neisserias', 'QUALITATIVO', 'Neisserias: Negativo', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo'),
    (122, 3, 'Tricomonas', 'QUALITATIVO', 'Tricomonas: Negativo', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo'),
    (122, 4, 'Candida', 'QUALITATIVO', 'Candida: Negativo', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Exudado vaginal
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (123, 1, 'Exudado vaginal (parametro 1)', 'QUALITATIVO', 'Flora vaginal normal (Lactobacillus)', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo'),
    (123, 2, 'Exudado vaginal (parametro 2)', 'QUALITATIVO', 'Sin desarrollo de bacterias patogenas', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo'),
    (123, 3, 'Tricomonas', 'QUALITATIVO', 'Tricomonas: Negativo', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo'),
    (123, 4, 'Candida', 'QUALITATIVO', 'Candida: Negativo', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Facto reumatoide(latex)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (124, 1, 'Negativo', 'UI/mL', 'Negativo: < 14 UI/mL', 'NEFELOMETRIA / LATEX', 'numerico'),
    (124, 2, 'Positivo', 'UI/mL', 'Positivo: >= 14 UI/mL', 'NEFELOMETRIA / LATEX', 'numerico'),
    (124, 3, '(LATEX', 'UI/mL', '(LATEX: No reactivo)', 'NEFELOMETRIA / LATEX', 'cualitativo');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Ferritina
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (125, 1, 'FERRITINA', 'ng/mL', 'Hombres: 24 - 336 ng/mL | Mujeres: 11 - 307 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Fibrinogeno
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (126, 1, 'FIBRINOGENO', 'mg/dL', '200 - 400 mg/dL', 'METODO DE CLAUSS (COAGULACION)', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Fosfatasa acida total
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (127, 1, 'FOSFATASA ACIDA TOTAL', 'U/L', 'Hombres: 0 - 8.5 U/L | Mujeres: 0 - 6.5 U/L', 'COLORIMETRICO (ALFA-NAFTILFOSFATO)', 'numerico');

-- Fosfatasa alcalina (ALP)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (128, 1, 'Adultos', 'U/L', 'Adultos: 44 - 147 U/L', 'ENZIMATICO (P-NITROFENILFOSFATO)', 'numerico');

-- Fosforo
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (129, 1, 'FOSFORO EN ORINA DE 24 HRS', 'mg/24hrs', '400 - 800 mg/24hrs', 'COLORIMETRICO (MOLIBDATO)', 'numerico');

-- Fosforo serico
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (130, 1, 'Adultos', 'mg/dL', 'Adultos: 2.5 - 4.5 mg/dL', 'COLORIMETRICO (MOLIBDATO)', 'numerico');

-- FTA-BS (DTECCCION DE SIFILIS)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (131, 1, 'FTA-BS (DETECCION DE SIFILIS)', 'QUALITATIVO', 'NO REACTIVO', 'INMUNOFLUORESCENCIA INDIRECTA', 'cualitativo');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Gama glutamil transpeptidasa (GGT)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (132, 1, 'GGT', 'U/L', 'Hombres: 8 - 61 U/L | Mujeres: 5 - 36 U/L', 'ENZIMATICO COLORIMETRICO', 'numerico');

-- Giardia
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (133, 1, 'GIARDIA (DETECCION DE ANTIGENO)', 'QUALITATIVO', 'NEGATIVO', 'ELISA / INMUNOCROMATOGRAFIA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Glucosa
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (134, 1, 'Ayuno', 'mg/dL', 'Ayuno: 70 - 100 mg/dL', 'ENZIMATICO (GLUCOSA OXIDASA)', 'numerico'),
    (134, 2, 'Pre-diabetes', 'mg/dL', 'Pre-diabetes: 100 - 125 mg/dL', 'ENZIMATICO (GLUCOSA OXIDASA)', 'numerico'),
    (134, 3, 'Diabetes', 'mg/dL', 'Diabetes: >= 126 mg/dL', 'ENZIMATICO (GLUCOSA OXIDASA)', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Glucosa posprandial
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (135, 1, 'Glucosa posprandial (parametro 1)', 'mg/dL', '< 140 mg/dL', 'ENZIMATICO (GLUCOSA OXIDASA)', 'numerico'),
    (135, 2, '140 - 199 mg/dL', 'mg/dL', '140 - 199 mg/dL: Intolerancia a la glucosa', 'ENZIMATICO (GLUCOSA OXIDASA)', 'cualitativo'),
    (135, 3, 'Glucosa posprandial (parametro 3)', 'mg/dL', '>= 200 mg/dL: Diabetes', 'ENZIMATICO (GLUCOSA OXIDASA)', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Grupo sanguineo
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (136, 1, 'ABO', 'QUALITATIVO', 'ABO: A / B / AB / O', 'AGLUTINACION EN PLACA (TIPIFICACION)', 'cualitativo'),
    (136, 2, 'Rh', 'QUALITATIVO', 'Rh: POSITIVO / NEGATIVO', 'AGLUTINACION EN PLACA (TIPIFICACION)', 'cualitativo');

-- Helicobacter Pylori En Aliento
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (137, 1, 'HELICOBACTER PYLORI EN ALIENTO', 'QUALITATIVO', 'NEGATIVO', 'PRUEBA DE ALIENTO (MASA ESPECTROMETRIA / CENTELLEO)', 'cualitativo');

-- Helicobacter Pylori En Heces
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (138, 1, 'ANTIGENO DE HELICOBACTER PYLORI EN HECES', 'QUALITATIVO', 'NEGATIVO', 'INMUNOCROMATOGRAFIA', 'cualitativo');

-- Hemoglobina glicosilada
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (139, 1, 'HEMOGLOBINA A1c', '%', 'Normal: 4.0 - 5.6 % | Pre-diabetes: 5.7 - 6.4 % | Diabetes: >= 6.5 % | Meta: < 7.0 %', 'HPLC / INMUNOTURBIDIMETRIA', 'clasificacion');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Hepatitis A, B y C marcadores IgG, IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (140, 1, 'VHA IgG/IgM', 'QUALITATIVO', 'VHA IgG/IgM: NEGATIVO', 'QUIMIOLUMINISCENCIA', 'cualitativo'),
    (140, 2, 'HBsAg', 'QUALITATIVO', 'HBsAg: NEGATIVO', 'QUIMIOLUMINISCENCIA', 'cualitativo'),
    (140, 3, 'Anti-HBc', 'QUALITATIVO', 'Anti-HBc: NEGATIVO', 'QUIMIOLUMINISCENCIA', 'cualitativo'),
    (140, 4, 'Anti-HBs', 'QUALITATIVO', 'Anti-HBs: NEGATIVO', 'QUIMIOLUMINISCENCIA', 'cualitativo'),
    (140, 5, 'Anti-HCV', 'QUALITATIVO', 'Anti-HCV: NEGATIVO', 'QUIMIOLUMINISCENCIA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Hepatitis A IgG, IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (141, 1, 'IgG', 'QUALITATIVO', 'IgG: NEGATIVO', 'QUIMIOLUMINISCENCIA', 'cualitativo'),
    (141, 2, 'IgM', 'QUALITATIVO', 'IgM: NEGATIVO', 'QUIMIOLUMINISCENCIA', 'cualitativo');

-- Hepatitis B ag. (HBS AG) AUSTRALIA
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (142, 1, 'HEPATITIS B ANTIGENO (HBsAg) AUSTRALIA', 'QUALITATIVO', 'NO REACTIVO', 'QUIMIOLUMINISCENCIA', 'cualitativo');

-- Hepatitis C (Ac HVC)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (143, 1, 'HEPATITIS C (Ac HVC)', 'QUALITATIVO', 'NO REACTIVO', 'QUIMIOLUMINISCENCIA', 'cualitativo');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Hierro serico
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (144, 1, 'HIERRO', 'mcg/dL', 'Hombres: 65 - 175 mcg/dL | Mujeres: 50 - 170 mcg/dL', 'COLORIMETRICO (FERROZINE / FENANTROLINA)', 'numerico');

-- HORMONA ADRENOCORTICOTROFICA (ACTH)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (145, 1, 'Basal (7-10 am)', 'pg/mL', 'Basal (7-10 am): 10 - 60 pg/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Hormona anti Muleriana (MRH/AMH)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (146, 1, 'HORMONA ANTI-MULLERIANA', 'ng/mL', 'Mujeres 25-30 anos: 1.4 - 9.5 ng/mL | Mujeres 35-40 anos: 0.5 - 5.4 ng/mL | Hombres: 2.0 - 13.0 ng/mL', 'ELISA / QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Hormona de crecimiento
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (147, 1, 'Basal', 'ng/mL', 'Basal: 0.4 - 10 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (147, 2, 'Hormona de crecimiento (parametro 2)', 'ng/mL', '(puede variar segun estimulacion/supresion)', 'QUIMIOLUMINISCENCIA', 'cualitativo');

-- Hormona estimulante de la tiroides (TSH)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (148, 1, 'HORMONA ESTIMULANTE DE LA TIROIDES (TSH)', 'uUI/mL', '0.27 - 4.20 uUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Hormona foliculo estimulante (FSH)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (149, 1, 'Hombres', 'mUI/mL', 'Hombres: 1.5 - 12.4 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (149, 2, 'Mujeres folicular', 'mUI/mL', 'Mujeres folicular: 3.5 - 12.5 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (149, 3, 'Ovulatoria', 'mUI/mL', 'Ovulatoria: 4.7 - 21.5 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (149, 4, 'Lutea', 'mUI/mL', 'Lutea: 1.7 - 7.7 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (149, 5, 'Posmenopausica', 'mUI/mL', 'Posmenopausica: 25.8 - 134.8 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Hormona luteinizante (LH)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (150, 1, 'Hombres', 'mUI/mL', 'Hombres: 1.7 - 8.6 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (150, 2, 'Mujeres folicular', 'mUI/mL', 'Mujeres folicular: 2.4 - 12.6 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (150, 3, 'Ovulatoria', 'mUI/mL', 'Ovulatoria: 14 - 95.6 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (150, 4, 'Lutea', 'mUI/mL', 'Lutea: 1.0 - 11.4 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (150, 5, 'Posmenopausica', 'mUI/mL', 'Posmenopausica: 7.7 - 58.5 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- IgA
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (151, 1, 'INMUNOGLOBULINA A (IgA)', 'g/L', '0.70 - 4.00 g/L', 'NEFELOMETRIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- IgE
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (152, 1, 'Adultos', 'UI/mL', 'Adultos: < 100 UI/mL', 'QUIMIOLUMINISCENCIA / ELISA', 'numerico'),
    (152, 2, 'IgE (parametro 2)', 'UI/mL', '(varia con edad)', 'QUIMIOLUMINISCENCIA / ELISA', 'cualitativo');

-- IgG
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (153, 1, 'INMUNOGLOBULINA G (IgG)', 'g/L', '7.00 - 16.00 g/L', 'NEFELOMETRIA', 'numerico');

-- IgM
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (154, 1, 'INMUNOGLOBULINA M (IgM)', 'g/L', '0.40 - 2.30 g/L', 'NEFELOMETRIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Indice Homa
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (155, 1, 'HOMA-IR', 'Indice', 'HOMA-IR: < 2.5', 'CALCULO (GLUCOSA x INSULINA / 405)', 'numerico'),
    (155, 2, 'HOMA-B', 'Indice', 'HOMA-B: 167 - 175 %', 'CALCULO (GLUCOSA x INSULINA / 405)', 'numerico');

-- Insulina
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (157, 1, 'Ayuno', 'uUI/mL', 'Ayuno: 2.6 - 24.9 uUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Lipasa
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (158, 1, 'LIPASA', 'U/L', '13 - 60 U/L', 'ENZIMATICO COLORIMETRICO', 'numerico');

-- Lipidos totales
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (159, 1, 'LIPIDOS TOTALES', 'mg/dL', '400 - 800 mg/dL', 'ENZIMATICO COLORIMETRICO', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- LITIO SERICO
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (160, 1, 'Terapeutico', 'mEq/L', 'Terapeutico: 0.6 - 1.2 mEq/L', 'ESPECTROFOTOMETRIA DE ABSORCION ATOMICA / COLORIMETRICO', 'numerico'),
    (160, 2, 'Toxico', 'mEq/L', 'Toxico: > 1.5 mEq/L', 'ESPECTROFOTOMETRIA DE ABSORCION ATOMICA / COLORIMETRICO', 'numerico');

-- Magnesio (Mg) suero
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (161, 1, 'MAGNESIO (Mg) SERICO', 'mg/dL', '1.7 - 2.5 mg/dL', 'COLORIMETRICO (XILIDIL) / ELECTRODO SELECTIVO', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- MICROALBUMINA
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (162, 1, 'Normal', 'mg/L / mg/24hrs', 'Normal: < 30 mg/24hrs (o < 30 mg/gr creatinina)', 'INMUNOTURBIDIMETRIA / NEFELOMETRIA', 'numerico'),
    (162, 2, 'Microalbuminuria', 'mg/L / mg/24hrs', 'Microalbuminuria: 30 - 300 mg/24hrs', 'INMUNOTURBIDIMETRIA / NEFELOMETRIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Microalbuminuria
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (163, 1, 'Normal', 'mg/L', 'Normal: < 30 mg/L', 'INMUNOTURBIDIMETRIA / NEFELOMETRIA', 'numerico'),
    (163, 2, 'Microalbuminuria', 'mg/L', 'Microalbuminuria: 30 - 300 mg/L', 'INMUNOTURBIDIMETRIA / NEFELOMETRIA', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Mioglobina
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (164, 1, 'MIOGLOBINA', 'ng/mL', 'Hombres: 19 - 92 ng/mL | Mujeres: 12 - 76 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- NT-proBNP
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (165, 1, 'NT-proBNP (parametro 1)', 'pg/mL', '< 125 pg/mL (menos de 75 anos)', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (165, 2, 'NT-proBNP (parametro 2)', 'pg/mL', '< 450 pg/mL (75 anos o mas)', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Oxalato
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (166, 1, 'OXALATO EN ORINA DE 24 HRS', 'mg/24hrs', '19 - 43 mg/24hrs', 'ENZIMATICO / HPLC', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- PANEL VIRAL DE HEPATITIS (HEPATITIS A, B, C Y D MARCADORES COMPLETOS)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (167, 1, 'VHA', 'QUALITATIVO', 'VHA: IgG/IgM NEGATIVO', 'QUIMIOLUMINISCENCIA', 'cualitativo'),
    (167, 2, 'VHB', 'QUALITATIVO', 'VHB: HBsAg, Anti-HBc, Anti-HBs, HBeAg, Anti-HBe NEGATIVOS', 'QUIMIOLUMINISCENCIA', 'cualitativo'),
    (167, 3, 'VHC', 'QUALITATIVO', 'VHC: Anti-HCV NEGATIVO', 'QUIMIOLUMINISCENCIA', 'cualitativo'),
    (167, 4, 'VHD', 'QUALITATIVO', 'VHD: Anti-HDV NEGATIVO', 'QUIMIOLUMINISCENCIA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- PERFIL ALERGICO INHALATORIO (40 ELEMENTOS)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (168, 1, 'Cada alergeno', 'Indice / Clases', 'Cada alergeno: Clase 0 (Negativo, < 0.35 kU/L)', 'ELISA / MICROARRAY DE ALERGENOS', 'numerico'),
    (168, 2, 'Clase 1-6', 'Indice / Clases', 'Clase 1-6: positivo creciente, >= 0.35 kU/L', 'ELISA / MICROARRAY DE ALERGENOS', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Perfil Cardiaco (CPK,CK-MB,DHL,TGO,TGP)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (169, 1, 'CPK', 'U/L', 'CPK: H 39-308 / M 26-192 U/L', 'UV KINETICO / ENZIMATICO', 'numerico'),
    (169, 2, 'CK-MB', 'U/L', 'CK-MB: 0 - 25 U/L', 'UV KINETICO / ENZIMATICO', 'numerico'),
    (169, 3, 'DHL', 'U/L', 'DHL: 140 - 280 U/L', 'UV KINETICO / ENZIMATICO', 'numerico'),
    (169, 4, 'TGO', 'U/L', 'TGO: 10 - 40 U/L', 'UV KINETICO / ENZIMATICO', 'numerico'),
    (169, 5, 'TGP', 'U/L', 'TGP: 7 - 56 U/L', 'UV KINETICO / ENZIMATICO', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Perfil de Hierro(hierro serico,transferrina, % de saturacion, ferritina, capacidad total de fijacion de hierro)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (170, 1, 'Hierro', 'mcg/dL / mg/dL / %', 'Hierro: H 65-175 / M 50-170 mcg/dL', 'COLORIMETRICO + QUIMIOLUMINISCENCIA', 'numerico'),
    (170, 2, 'Transferrina', 'mcg/dL / mg/dL / %', 'Transferrina: 200 - 360 mg/dL', 'COLORIMETRICO + QUIMIOLUMINISCENCIA', 'numerico'),
    (170, 3, 'Saturacion', 'mcg/dL / mg/dL / %', 'Saturacion: 20 - 50 %', 'COLORIMETRICO + QUIMIOLUMINISCENCIA', 'numerico'),
    (170, 4, 'Ferritina', 'mcg/dL / mg/dL / %', 'Ferritina: H 24-336 / M 11-307 ng/mL', 'COLORIMETRICO + QUIMIOLUMINISCENCIA', 'numerico'),
    (170, 5, 'CTFH', 'mcg/dL / mg/dL / %', 'CTFH: 250 - 450 mcg/dL', 'COLORIMETRICO + QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- PERFIL DE LIPIDOS (COLESTEROL, TRIGLICERIDOS, HDL,LDL, VLDL, INDICE ATEROGENICO)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (171, 1, 'Colesterol total', 'mg/dL', 'Colesterol total: < 200', 'ENZIMATICO COLORIMETRICO', 'numerico'),
    (171, 2, 'Trigliceridos', 'mg/dL', 'Trigliceridos: < 150', 'ENZIMATICO COLORIMETRICO', 'numerico'),
    (171, 3, 'HDL', 'mg/dL', 'HDL: >= 40', 'ENZIMATICO COLORIMETRICO', 'numerico'),
    (171, 4, 'LDL', 'mg/dL', 'LDL: < 100', 'ENZIMATICO COLORIMETRICO', 'numerico'),
    (171, 5, 'VLDL', 'mg/dL', 'VLDL: 5 - 40 mg/dL', 'ENZIMATICO COLORIMETRICO', 'numerico'),
    (171, 6, 'Indice aterogenico (Col/HDL)', 'mg/dL', 'Indice aterogenico (Col/HDL): < 4.5', 'ENZIMATICO COLORIMETRICO', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Perfil Dengue Duo
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (172, 1, 'IgG', 'QUALITATIVO', 'IgG: NEGATIVO', 'INMUNOCROMATOGRAFIA', 'cualitativo'),
    (172, 2, 'IgM', 'QUALITATIVO', 'IgM: NEGATIVO', 'INMUNOCROMATOGRAFIA', 'cualitativo'),
    (172, 3, 'NS1', 'QUALITATIVO', 'NS1: NEGATIVO', 'INMUNOCROMATOGRAFIA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Perfil de Torch IgG (toxoplasma, rubeola, citomegalovirus, herpesI y herpesII)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (174, 1, 'Toxoplasma IgG', 'UI/mL / Indice', 'Toxoplasma IgG: Neg <10, Pos >=30 UI/mL', 'QUIMIOLUMINISCENCIA / ELISA', 'numerico'),
    (174, 2, 'Rubeola IgG', 'UI/mL / Indice', 'Rubeola IgG: Neg <10, Pos >=10 UI/mL', 'QUIMIOLUMINISCENCIA / ELISA', 'numerico'),
    (174, 3, 'CMV IgG', 'UI/mL / Indice', 'CMV IgG: Neg <9, Pos >=11 U/mL', 'QUIMIOLUMINISCENCIA / ELISA', 'numerico'),
    (174, 4, 'HSV I y II IgG', 'UI/mL / Indice', 'HSV I y II IgG: Negativo', 'QUIMIOLUMINISCENCIA / ELISA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Perfil de Torch IgM (toxoplasma, rubeola, citomegalovirus, herpesI y herpesII)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (175, 1, 'Toxoplasma IgM', 'Indice / QUALITATIVO', 'Toxoplasma IgM: Negativo <0.70', 'QUIMIOLUMINISCENCIA / ELISA', 'numerico'),
    (175, 2, 'Rubeola IgM', 'Indice / QUALITATIVO', 'Rubeola IgM: Negativo', 'QUIMIOLUMINISCENCIA / ELISA', 'cualitativo'),
    (175, 3, 'CMV IgM', 'Indice / QUALITATIVO', 'CMV IgM: Negativo <0.8', 'QUIMIOLUMINISCENCIA / ELISA', 'numerico'),
    (175, 4, 'HSV I y II IgM', 'Indice / QUALITATIVO', 'HSV I y II IgM: Negativo', 'QUIMIOLUMINISCENCIA / ELISA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- PERFIL HORMONAL COMPLETO (PERFIL GINECOLOGICO, PERFIL TIROIDEO, CORTISOL MATUTINO Y HORMONA DE CRECIMIENTO)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (176, 1, 'PERFIL HORMONAL COMPLETO (PERFIL GINECOLOGICO, PERFIL TIROIDEO, CORTISOL MATUTINO Y HORMONA DE CRECI', 'Ver pruebas individu', 'FSH, LH, Prolactina, Progesterona, Estradiol', 'QUIMIOLUMINISCENCIA', 'cualitativo'),
    (176, 2, 'PERFIL HORMONAL COMPLETO (PERFIL GINECOLOGICO, PERFIL TIROIDEO, CORTISOL MATUTINO Y HORMONA DE CRECI', 'Ver pruebas individu', 'TSH, T3, T4 libres', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (176, 3, 'Cortisol matutino', 'Ver pruebas individu', 'Cortisol matutino: 5-25 mcg/dL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (176, 4, 'GH', 'Ver pruebas individu', 'GH: 0.4 - 10 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Perfil Hormonal Ginecologico I(foliculo estimulante, luteinizante, prolactina,progesterona,estradiol)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (177, 1, 'FSH', 'mUI/mL / ng/mL / pg/', 'FSH: 3.5 - 12.5 mUI/mL (folicular)', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (177, 2, 'LH', 'mUI/mL / ng/mL / pg/', 'LH: 2.4 - 12.6 mUI/mL (folicular)', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (177, 3, 'Prolactina', 'mUI/mL / ng/mL / pg/', 'Prolactina: 4.8 - 23.3 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (177, 4, 'Progesterona', 'mUI/mL / ng/mL / pg/', 'Progesterona: < 1.4 ng/mL (folicular)', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (177, 5, 'Estradiol', 'mUI/mL / ng/mL / pg/', 'Estradiol: 27 - 122 pg/mL (folicular)', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Perfil Hormonal Masculino(androstenediona, dehidroepiandosterona, hormona foliculo estimulante (FSH), hormona luteinazante (LH) y testosterona)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (179, 1, 'Androstenediona', 'ng/mL / mUI/mL / ng/', 'Androstenediona: 0.6 - 3.1 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (179, 2, 'DHEA', 'ng/mL / mUI/mL / ng/', 'DHEA: 180 - 1250 ng/dL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (179, 3, 'FSH', 'ng/mL / mUI/mL / ng/', 'FSH: 1.5 - 12.4 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (179, 4, 'LH', 'ng/mL / mUI/mL / ng/', 'LH: 1.7 - 8.6 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (179, 5, 'Testosterona total', 'ng/mL / mUI/mL / ng/', 'Testosterona total: 2.4 - 8.7 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Perfil reproductivo femenino (Progesterona, prolactina, estradiol, LH, FSH, cortisol)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (181, 1, 'Progesterona (folicular)', 'ng/mL / mUI/mL / pg/', 'Progesterona (folicular): < 1.4 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (181, 2, 'Prolactina', 'ng/mL / mUI/mL / pg/', 'Prolactina: 4.8 - 23.3 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (181, 3, 'Estradiol (folicular)', 'ng/mL / mUI/mL / pg/', 'Estradiol (folicular): 27 - 122 pg/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (181, 4, 'LH', 'ng/mL / mUI/mL / pg/', 'LH: 2.4 - 12.6 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (181, 5, 'FSH', 'ng/mL / mUI/mL / pg/', 'FSH: 3.5 - 12.5 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (181, 6, 'Cortisol', 'ng/mL / mUI/mL / pg/', 'Cortisol: 5 - 25 mcg/dL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Perfil Reumatico (ac. Urico, factor reumatoide, proteina C reactiva, antiestreptolisinas, VSG y ex. Faringeo)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (182, 1, 'Ac. Urico', 'Ver pruebas individu', 'Ac. Urico: 3.5 - 7.2 mg/dL', 'VER PRUEBAS INDIVIDUALES', 'numerico'),
    (182, 2, 'FR', 'Ver pruebas individu', 'FR: < 14 UI/mL', 'VER PRUEBAS INDIVIDUALES', 'numerico'),
    (182, 3, 'PCR', 'Ver pruebas individu', 'PCR: < 5.0 mg/L', 'VER PRUEBAS INDIVIDUALES', 'numerico'),
    (182, 4, 'ASO', 'Ver pruebas individu', 'ASO: < 200 UI/mL', 'VER PRUEBAS INDIVIDUALES', 'numerico'),
    (182, 5, 'VSG', 'Ver pruebas individu', 'VSG: H < 15 mm/hr / M < 20 mm/hr', 'VER PRUEBAS INDIVIDUALES', 'numerico'),
    (182, 6, 'Exudado faringeo', 'Ver pruebas individu', 'Exudado faringeo: sin patogenos', 'VER PRUEBAS INDIVIDUALES', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Perfil Reumatico sin Exudado
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (183, 1, 'Ac. Urico', 'Ver pruebas individu', 'Ac. Urico: 3.5 - 7.2 mg/dL', 'VER PRUEBAS INDIVIDUALES', 'numerico'),
    (183, 2, 'FR', 'Ver pruebas individu', 'FR: < 14 UI/mL', 'VER PRUEBAS INDIVIDUALES', 'numerico'),
    (183, 3, 'PCR', 'Ver pruebas individu', 'PCR: < 5.0 mg/L', 'VER PRUEBAS INDIVIDUALES', 'numerico'),
    (183, 4, 'ASO', 'Ver pruebas individu', 'ASO: < 200 UI/mL', 'VER PRUEBAS INDIVIDUALES', 'numerico'),
    (183, 5, 'VSG', 'Ver pruebas individu', 'VSG: H < 15 mm/hr / M < 20 mm/hr', 'VER PRUEBAS INDIVIDUALES', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Perfil Testicular(FSH, HL, prolactina, testosterona total)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (185, 1, 'FSH', 'mUI/mL / ng/mL', 'FSH: 1.5 - 12.4 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (185, 2, 'LH', 'mUI/mL / ng/mL', 'LH: 1.7 - 8.6 mUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (185, 3, 'Prolactina', 'mUI/mL / ng/mL', 'Prolactina: 4.0 - 15.2 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (185, 4, 'Testosterona total', 'mUI/mL / ng/mL', 'Testosterona total: 2.4 - 8.7 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Perfil tiroideo I(T3 libre, TSH, T3 total,TU, T4,T4 libre,T4 yodo, ITL, IP, IB)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (186, 1, 'TSH', 'uUI/mL / ng/mL / ng/', 'TSH: 0.27 - 4.20 uUI/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (186, 2, 'T3 total', 'uUI/mL / ng/mL / ng/', 'T3 total: 0.97 - 1.69 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (186, 3, 'T3 libre', 'uUI/mL / ng/mL / ng/', 'T3 libre: 2.0 - 4.4 pg/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (186, 4, 'T4 total', 'uUI/mL / ng/mL / ng/', 'T4 total: 5.1 - 14.1 mcg/dL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (186, 5, 'T4 libre', 'uUI/mL / ng/mL / ng/', 'T4 libre: 0.93 - 1.71 ng/dL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (186, 6, 'ITL/IB', 'uUI/mL / ng/mL / ng/', 'ITL/IB: Calculados', 'QUIMIOLUMINISCENCIA', 'cualitativo');

-- Potasio(K) en orina
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (187, 1, 'POTASIO (K) EN ORINA DE 24 HRS', 'mEq/24hrs', '25 - 125 mEq/24hrs', 'ELECTRODO SELECTIVO / ESPECTROFOTOMETRIA', 'numerico');

-- Potasio (K) suero
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (188, 1, 'POTASIO (K) SERICO', 'mEq/L', '3.5 - 5.1 mEq/L', 'ELECTRODO SELECTIVO DE IONES / COLORIMETRICO', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Procalcitonina
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (190, 1, 'Procalcitonina (parametro 1)', 'ng/mL', '< 0.5 ng/mL (baja probabilidad de sepsis)', 'QUIMIOLUMINISCENCIA / INMUNOCROMATOGRAFIA', 'numerico'),
    (190, 2, 'Procalcitonina (parametro 2)', 'ng/mL', '0.5 - 2.0 ng/mL (riesgo intermedio)', 'QUIMIOLUMINISCENCIA / INMUNOCROMATOGRAFIA', 'numerico'),
    (190, 3, 'Procalcitonina (parametro 3)', 'ng/mL', '> 2.0 ng/mL (alta probabilidad de sepsis)', 'QUIMIOLUMINISCENCIA / INMUNOCROMATOGRAFIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Progesterona
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (191, 1, 'Folicular', 'ng/mL', 'Folicular: < 1.4 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (191, 2, 'Ovulatoria', 'ng/mL', 'Ovulatoria: 0.3 - 1.5 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (191, 3, 'Lutea', 'ng/mL', 'Lutea: 1.7 - 27.0 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (191, 4, 'Posmenopausica', 'ng/mL', 'Posmenopausica: < 0.7 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (191, 5, 'Hombres', 'ng/mL', 'Hombres: < 0.5 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Prolactina
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (192, 1, 'PROLACTINA', 'ng/mL', 'Hombres: 4.0 - 15.2 ng/mL | Mujeres: 4.8 - 23.3 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Proteina C reactiva
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (193, 1, 'PROTEINA C REACTIVA (PCR)', 'mg/L', '< 5.0 mg/L (Negativo)', 'INMUNOTURBIDIMETRIA / NEFELOMETRIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Proteina C reactiva Ultrasensible (PCR Ult)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (194, 1, 'Riesgo cardiovascular bajo', 'mg/L', 'Riesgo cardiovascular bajo: < 1.0 mg/L', 'INMUNOTURBIDIMETRIA / QUIMIOLUMINISCENCIA', 'numerico'),
    (194, 2, 'Riesgo moderado', 'mg/L', 'Riesgo moderado: 1.0 - 3.0 mg/L', 'INMUNOTURBIDIMETRIA / QUIMIOLUMINISCENCIA', 'numerico'),
    (194, 3, 'Riesgo alto', 'mg/L', 'Riesgo alto: > 3.0 mg/L', 'INMUNOTURBIDIMETRIA / QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Proteinas totales relacion A_G
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (195, 1, 'Proteina total', 'g/dL / Indice', 'Proteina total: 6.0 - 8.3 g/dL', 'COLORIMETRICO (BIURET)', 'numerico'),
    (195, 2, 'Albuminas', 'g/dL / Indice', 'Albuminas: 3.5 - 5.0 g/dL', 'COLORIMETRICO (BIURET)', 'numerico'),
    (195, 3, 'Globulinas', 'g/dL / Indice', 'Globulinas: 2.0 - 3.5 g/dL', 'COLORIMETRICO (BIURET)', 'numerico'),
    (195, 4, 'Relacion A/G', 'g/dL / Indice', 'Relacion A/G: 1.0 - 2.2', 'COLORIMETRICO (BIURET)', 'numerico');

-- Proteina total (PT)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (196, 1, 'PROTEINAS TOTALES', 'g/dL', '6.0 - 8.3 g/dL', 'COLORIMETRICO (BIURET)', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Prueba de embarazo (sangre u orina)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (197, 1, 'MUJER NO EMBARAZADA', 'QUALITATIVO', 'MUJER NO EMBARAZADA: NEGATIVO (hCG < 5 mUI/mL)', 'INMUNOENSAYO POR CROMATOGRAFIA DE FLUJO LATERAL
SENSIBILIDAD: CAPAZ DE DETECTAR NIVELES DE Hgc de 10 UI/ml', 'numerico'),
    (197, 2, 'EMBARAZADA', 'QUALITATIVO', 'EMBARAZADA: POSITIVO', 'INMUNOENSAYO POR CROMATOGRAFIA DE FLUJO LATERAL
SENSIBILIDAD: CAPAZ DE DETECTAR NIVELES DE Hgc de 10 UI/ml', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Pruebas funcionales hepaticas (PFH)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (198, 1, 'BT', 'mg/dL / U/L', 'BT: 0.1 - 1.2 mg/dL', 'ENZIMATICO COLORIMETRICO / UV KINETICO', 'numerico'),
    (198, 2, 'BD', 'mg/dL / U/L', 'BD: 0.0 - 0.3 mg/dL', 'ENZIMATICO COLORIMETRICO / UV KINETICO', 'numerico'),
    (198, 3, 'ALP', 'mg/dL / U/L', 'ALP: 44 - 147 U/L', 'ENZIMATICO COLORIMETRICO / UV KINETICO', 'numerico'),
    (198, 4, 'TGO', 'mg/dL / U/L', 'TGO: 10 - 40 U/L', 'ENZIMATICO COLORIMETRICO / UV KINETICO', 'numerico'),
    (198, 5, 'TGP', 'mg/dL / U/L', 'TGP: 7 - 56 U/L', 'ENZIMATICO COLORIMETRICO / UV KINETICO', 'numerico'),
    (198, 6, 'GGT', 'mg/dL / U/L', 'GGT: 8 - 61 U/L', 'ENZIMATICO COLORIMETRICO / UV KINETICO', 'numerico'),
    (198, 7, 'DHL', 'mg/dL / U/L', 'DHL: 140 - 280 U/L', 'ENZIMATICO COLORIMETRICO / UV KINETICO', 'numerico');

-- QS32 elementos
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (203, 1, 'QUIMICA SANGUINEA 32 ELEMENTOS', 'Ver pruebas individu', 'Incluye QS28 + FOSFATASA ACIDA, LIPIDOS TOTALES, CD relación A/G, ALBUMINA', 'Ver pruebas individuales', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- QS3(glu,urea, craet)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (204, 1, 'Glucosa', 'mg/dL', 'Glucosa: 70 - 100 mg/dL', 'ENZIMATICO COLORIMETRICO / UV', 'numerico'),
    (204, 2, 'Urea', 'mg/dL', 'Urea: 17 - 43 mg/dL', 'ENZIMATICO COLORIMETRICO / UV', 'numerico'),
    (204, 3, 'Nit ureico', 'mg/dL', 'Nit ureico: 6 - 23 mg/dL', 'ENZIMATICO COLORIMETRICO / UV', 'numerico'),
    (204, 4, 'Creatinina', 'mg/dL', 'Creatinina: 0.6 - 1.3 mg/dL', 'ENZIMATICO COLORIMETRICO / UV', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- QS4(gluc,urea, creat, ac. Urico)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (207, 1, 'Glucosa', 'mg/dL', 'Glucosa: 70 - 100', 'ENZIMATICO COLORIMETRICO / UV', 'numerico'),
    (207, 2, 'Urea', 'mg/dL', 'Urea: 17 - 43', 'ENZIMATICO COLORIMETRICO / UV', 'numerico'),
    (207, 3, 'Nit ureico', 'mg/dL', 'Nit ureico: 6 - 23 mg/dL', 'ENZIMATICO COLORIMETRICO / UV', 'numerico'),
    (207, 4, 'Creatinina', 'mg/dL', 'Creatinina: 0.6 - 1.3', 'ENZIMATICO COLORIMETRICO / UV', 'numerico'),
    (207, 5, 'Ac. Urico', 'mg/dL', 'Ac. Urico: 3.5 - 7.2 mg/dL', 'ENZIMATICO COLORIMETRICO / UV', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- QS6(QS4 ,col y trig)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (208, 1, 'Glucosa', 'mg/dL', 'Glucosa: 70 - 100', 'ENZIMATICO COLORIMETRICO', 'numerico'),
    (208, 2, 'Urea', 'mg/dL', 'Urea: 17 - 43', 'ENZIMATICO COLORIMETRICO', 'numerico'),
    (208, 3, 'Nit ureico', 'mg/dL', 'Nit ureico: 6 - 23 mg/dL', 'ENZIMATICO COLORIMETRICO', 'numerico'),
    (208, 4, 'Creatinina', 'mg/dL', 'Creatinina: 0.6 - 1.3', 'ENZIMATICO COLORIMETRICO', 'numerico'),
    (208, 5, 'Ac. Urico', 'mg/dL', 'Ac. Urico: 3.5 - 7.2', 'ENZIMATICO COLORIMETRICO', 'numerico'),
    (208, 6, 'Colesterol', 'mg/dL', 'Colesterol: < 200', 'ENZIMATICO COLORIMETRICO', 'numerico'),
    (208, 7, 'Trigliceridos', 'mg/dL', 'Trigliceridos: < 150 mg/dL', 'ENZIMATICO COLORIMETRICO', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Reacciones febriles
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (209, 1, 'Negativo', 'TITULO', 'Negativo: < 1:80 (S. typhi O y H)', 'AGLUTINACION EN PLAQUETA (WIDAL)', 'numerico'),
    (209, 2, 'Negativo Brucella', 'TITULO', 'Negativo Brucella: < 1:80', 'AGLUTINACION EN PLAQUETA (WIDAL)', 'numerico'),
    (209, 3, 'Negativo OX19', 'TITULO', 'Negativo OX19: < 1:80', 'AGLUTINACION EN PLAQUETA (WIDAL)', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Reticulocitos
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (210, 1, 'Reticulocitos (parametro 1)', '% / millones/uL', '0.5 - 2.5 %', 'MICROSCOPIA / CITOMETRIA (TINCION SUPRAVITAL)', 'numerico'),
    (210, 2, '(Valor absoluto', '% / millones/uL', '(Valor absoluto: 25,000 - 75,000/uil)', 'MICROSCOPIA / CITOMETRIA (TINCION SUPRAVITAL)', 'numerico');

-- Rotavirus en heces
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (211, 1, 'ROTAVIRUS EN HECES', 'QUALITATIVO', 'NEGATIVO', 'INMUNOCROMATOGRAFIA / ELISA', 'cualitativo');

-- Sangre oculta en heces
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (212, 1, 'SANGRE OCULTA EN HECES', 'QUALITATIVO', 'NEGATIVO', 'INMUNOCROMATOGRAFIA (FECAL OCCULT BLOOD TEST)', 'cualitativo');

-- Sodio (Na) suero
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (213, 1, 'SODIO (Na) SERICO', 'mEq/L', '135 - 145 mEq/L', 'ELECTRODO SELECTIVO DE IONES', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- SOMATOMEDINA C (IGF-1)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (214, 1, 'Depende de la edad', 'ng/mL', 'Depende de la edad:', 'QUIMIOLUMINISCENCIA', 'cualitativo'),
    (214, 2, '20-30 anos', 'ng/mL', '20-30 anos: 116 - 358 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (214, 3, 'SOMATOMEDINA C (IGF-1) (parametro 3)', 'ng/mL', '(varia con edad)', 'QUIMIOLUMINISCENCIA', 'cualitativo');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Testosterona libre
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (215, 1, 'TESTOSTERONA LIBRE', 'pg/mL / ng/mL', 'Hombres: 8.7 - 25.1 pg/mL | Mujeres: 0.6 - 4.5 pg/mL', 'QUIMIOLUMINISCENCIA (DIALISIS) / CALCULO', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Testosterona libre y total
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (216, 1, 'Total', 'ng/mL / pg/mL', 'Total: H 2.4 - 8.7 / M 0.1 - 0.75 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (216, 2, 'Libre', 'ng/mL / pg/mL', 'Libre: H 8.7 - 25.1 / M 0.6 - 4.5 pg/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Testosterona total
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (217, 1, 'TESTOSTERONA TOTAL', 'ng/mL', 'Hombres: 2.4 - 8.7 ng/mL | Mujeres: 0.1 - 0.75 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Tiempo de trombina(TT)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (218, 1, 'Control', 'segundos', 'Control: 10 - 15 s', 'COAGULOMETRIA', 'numerico'),
    (218, 2, 'Tiempo de trombina(TT) (parametro 2)', 'segundos', '(se reporta relacion paciente/control)', 'COAGULOMETRIA', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Tiroglobulina
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (219, 1, 'Adultos', 'ng/mL', 'Adultos: 3 - 40 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (219, 2, 'Tiroglobulina (parametro 2)', 'ng/mL', '(confirmar negatividad con anti-Tg)', 'QUIMIOLUMINISCENCIA', 'cualitativo');

-- Tiroxina libre (T4 libre)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (220, 1, 'TIROXINA LIBRE (T4 LIBRE)', 'ng/dL', '0.93 - 1.71 ng/dL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Tiroxina total (T4)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (221, 1, 'TIROXINA TOTAL (T4)', 'mcg/dL', '5.1 - 14.1 mcg/dL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Toxicologico (antidoping) 3 pruebas anfetaminas,marihuana, cocaina)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (222, 1, 'TOXICOLOGICO (ANTIDOPING) 3 PRUEBAS', 'QUALITATIVO', 'NEGATIVO', 'INMUNOCROMATOGRAFIA (PRUEBA RAPIDA)', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- TP (tiempo de protrombina)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (223, 1, 'TP (tiempo de protrombina) (parametro 1)', 'segundos', '9.4 - 12.5 s', 'COAGULOMETRIA', 'numerico'),
    (223, 2, 'INR', 'segundos', 'INR: 0.8 - 1.2', 'COAGULOMETRIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- TP y TTPa
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (224, 1, 'TP', 'segundos / INR', 'TP: 9.4 - 12.5 s', 'COAGULOMETRIA', 'numerico'),
    (224, 2, 'TTPa', 'segundos / INR', 'TTPa: 25 - 35 s', 'COAGULOMETRIA', 'numerico'),
    (224, 3, 'INR', 'segundos / INR', 'INR: 0.8 - 1.2', 'COAGULOMETRIA', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Transaminasa glutamico oxaloacetica(TGO,AST)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (225, 1, 'TGO (AST)', 'U/L', 'Hombres: 10 - 40 U/L | Mujeres: 7 - 35 U/L', 'UV KINETICO (IFCC)', 'numerico');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Transaminasa glutamico piruvica(TGP,ALT)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (226, 1, 'TGP (ALT)', 'U/L', 'Hombres: 7 - 56 U/L | Mujeres: 7 - 45 U/L', 'UV KINETICO (IFCC)', 'numerico');

-- Trigliceridos
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (227, 1, 'TRIGLICERIDOS', 'mg/dL', 'Deseable: < 150 mg/dL | Limite alto: 150 - 199 mg/dL | Alto: 200 - 499 mg/dL | Muy alto: >= 500 mg/dL', 'ENZIMATICO COLORIMETRICO (GPO-POD)', 'clasificacion');

-- TROPONINA I
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (228, 1, 'TROPONINA I', 'ng/mL', 'Negativo: < 0.034 ng/mL | Positivo: >= 0.034 ng/mL', 'QUIMIOLUMINISCENCIA / INMUNOENSAYO', 'clasificacion');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- TROPONINA I ULTRASENSIBLE
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (229, 1, '99 percentil', 'ng/mL', '99 percentil: < 0.012 ng/mL', 'QUIMIOLUMINISCENCIA DE ALTA SENSIBILIDAD', 'numerico'),
    (229, 2, 'Lesion miocardica', 'ng/mL', 'Lesion miocardica: > 0.012 ng/mL', 'QUIMIOLUMINISCENCIA DE ALTA SENSIBILIDAD', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- TROPONINA T
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (230, 1, 'Negativo', 'ng/mL', 'Negativo: < 0.03 ng/mL', 'QUIMIOLUMINISCENCIA / ELISA', 'numerico'),
    (230, 2, 'Riesgo', 'ng/mL', 'Riesgo: >= 0.03 ng/mL (lesion miocardica)', 'QUIMIOLUMINISCENCIA / ELISA', 'numerico');

-- TTPa (tiempo de tromboplastina parcial activada)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (231, 1, 'TIEMPO DE TROMBOPLASTINA PARCIAL ACTIVADA (TTPa)', 'segundos', '25 - 35 s (relacion paciente/control < 1.3)', 'COAGULOMETRIA', 'numerico');

-- Urea
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (232, 1, 'UREA SERICA', 'mg/dL', '17 - 43 mg/dL', 'ENZIMATICO UREASE / UV KINETICO', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Urocultivo
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (233, 1, 'Urocultivo (parametro 1)', 'QUALITATIVO / UFC/mL', '< 10,000 UFC/mL (sin significancia clinica)', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'numerico'),
    (233, 2, 'Urocultivo (parametro 2)', 'QUALITATIVO / UFC/mL', '> 100,000 UFC/mL: Infeccion urinaria significativa', 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'numerico');

-- VDRL (reacciones lueticas)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (234, 1, 'VDRL (REACCIONES LUITICAS)', 'QUALITATIVO / TITULO', 'NO REACTIVO', 'AGLUTINACION EN PLAQUETA (FLOCULACION)', 'cualitativo');

-- POR VERIFICAR (RANGOS POR SEXO/CONTEXTO): ¿se parte en varios campos?
-- Velocidad de sedimentacion globular (vsg)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (235, 1, 'VSG', 'mm/hr', 'Hombres: 0 - 15 mm/hr | Mujeres: 0 - 20 mm/hr', 'METODO DE WESTERGREN', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- VIH
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (236, 1, 'VIH (parametro 1)', 'QUALITATIVO', 'NO REACTIVO', 'INMUNOCROMATOGRAFIA (PRUEBA RAPIDA)', 'cualitativo'),
    (236, 2, 'VIH (parametro 2)', 'QUALITATIVO', '(Si positivo, confirmar con Western Blot)', 'INMUNOCROMATOGRAFIA (PRUEBA RAPIDA)', 'cualitativo');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Vitamina B12
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (237, 1, 'Vitamina B12 (parametro 1)', 'pg/mL', '200 - 914 pg/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (237, 2, 'Deficiencia', 'pg/mL', 'Deficiencia: < 200 pg/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (237, 3, 'Limite', 'pg/mL', 'Limite: 200 - 300 pg/mL', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Vitamina B12 Y folatos
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (238, 1, 'B12', 'pg/mL / ng/mL', 'B12: 200 - 914 pg/mL', 'QUIMIOLUMINISCENCIA / INMUNOCROMATOGRAFIA', 'numerico'),
    (238, 2, 'Folato serico', 'pg/mL / ng/mL', 'Folato serico: 4.5 - 31.2 ng/mL', 'QUIMIOLUMINISCENCIA / INMUNOCROMATOGRAFIA', 'numerico');

-- VITAMINA D 1,25
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (239, 1, 'VITAMINA D, 25 OH CALCITRIOL', 'pg/mL', '19.90 - 79.30', 'QUIMIOLUMINISCENCIA', 'numerico');

-- POR VERIFICAR (MULTI-ANALITO): ¿se parte en varios campos?
-- Vitamina D (25-Hidroxi-Colecalciferol)
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (240, 1, 'Deficiencia', 'ng/mL', 'Deficiencia: < 20 ng/mL', 'QUIMIOLUMINISCENCIA / LC-MS/MS', 'numerico'),
    (240, 2, 'Insuficiencia', 'ng/mL', 'Insuficiencia: 20 - 29 ng/mL', 'QUIMIOLUMINISCENCIA / LC-MS/MS', 'numerico'),
    (240, 3, 'Suficiente', 'ng/mL', 'Suficiente: 30 - 100 ng/mL', 'QUIMIOLUMINISCENCIA / LC-MS/MS', 'numerico'),
    (240, 4, 'Toxico', 'ng/mL', 'Toxico: > 100 ng/mL', 'QUIMIOLUMINISCENCIA / LC-MS/MS', 'numerico');

-- VITAMINA D3
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (241, 1, 'VITAMINA D', 'ng/mL
ng/mL
ng/mL', '30.0 - 100.0', 'QUIMIOLUMINISCENCIA', 'numerico');

-- Zinc en suero
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
values
    (242, 1, 'ZINC EN SUERO', 'mcg/dL', '70 - 120 mcg/dL', 'ESPECTROFOTOMETRIA DE ABSORCION ATOMICA / COLORIMETRICO', 'numerico');

-- rangos y valor esperado (segunda pasada, evita nulls en el values)
update public.analisis_campos c set rango_min = v.lo, rango_max = v.hi
from (values
    (2, 1, null, 20.0),
    (4, 1, null, 20.0),
    (5, 1, null, 9.0),
    (7, 1, null, 0.8),
    (8, 1, null, null),
    (9, 1, null, null),
    (9, 2, null, null),
    (9, 3, null, null),
    (10, 1, null, null),
    (11, 1, null, 100.0),
    (12, 1, null, 10.0),
    (13, 1, null, 10.0),
    (15, 1, null, 20.0),
    (16, 1, null, 1.0),
    (17, 1, null, 35.0),
    (19, 2, 5.0, 10.0),
    (19, 3, 10.0, null),
    (21, 1, null, 7.0),
    (22, 1, null, 10.0),
    (23, 1, null, 10.0),
    (24, 1, null, 4.11),
    (25, 1, null, 10.0),
    (27, 1, null, 0.7),
    (28, 1, null, null),
    (29, 1, null, 1.0),
    (31, 1, null, 1.0),
    (32, 1, null, 1.0),
    (33, 1, 3.0, 17.0),
    (34, 1, 250.0, 750.0),
    (36, 1, 50.0, 100.0),
    (36, 2, 100.0, null),
    (37, 1, null, null),
    (38, 1, 3.5, 5.0),
    (39, 2, 50.0, 100.0),
    (39, 3, 300.0, null),
    (42, 1, null, null),
    (43, 1, 28.0, 100.0),
    (46, 1, null, null),
    (48, 1, null, null),
    (49, 1, null, 1.0),
    (50, 1, null, 200.0),
    (52, 1, null, null),
    (53, 1, 0.0, 4.0),
    (54, 1, 0.0, 4.0),
    (54, 2, 25.0, null),
    (55, 1, null, 10.0),
    (56, 1, null, null),
    (57, 1, null, 20.0),
    (59, 1, null, null),
    (60, 1, null, null),
    (61, 1, null, null),
    (62, 1, 1.0, 3.0),
    (63, 1, 0.0, 0.3),
    (64, 1, 0.1, 1.2),
    (65, 1, 0.1, 1.2),
    (65, 2, 0.0, 0.3),
    (65, 3, 0.0, 0.9),
    (70, 1, 170.0, 370.0),
    (70, 2, 90.0, 210.0),
    (70, 3, 0.26, 1.65),
    (71, 1, 100.0, 300.0),
    (72, 1, 8.4, 10.2),
    (73, 1, null, null),
    (78, 1, null, null),
    (78, 2, null, null),
    (78, 3, null, null),
    (79, 2, null, null),
    (80, 1, 320.0, 700.0),
    (81, 1, 0.0, 25.0),
    (81, 2, 0.0, 4.9),
    (82, 1, 98.0, 107.0),
    (83, 1, null, 200.0),
    (85, 2, 100.0, 129.0),
    (85, 3, 130.0, 159.0),
    (85, 4, 160.0, 189.0),
    (86, 1, 82.0, 173.0),
    (87, 1, 12.0, 36.0),
    (88, 1, null, null),
    (89, 1, null, null),
    (90, 1, null, null),
    (91, 1, null, null),
    (91, 2, null, null),
    (91, 3, null, null),
    (91, 4, null, null),
    (91, 5, null, null),
    (91, 6, null, null),
    (91, 7, null, null),
    (91, 8, null, null),
    (91, 9, null, null),
    (91, 10, null, null),
    (91, 11, null, null),
    (91, 12, null, null),
    (91, 13, 6.5, 7.5),
    (91, 14, null, null),
    (91, 15, null, null),
    (92, 1, null, null),
    (92, 2, null, null),
    (93, 1, null, null),
    (93, 2, null, null),
    (94, 1, null, null),
    (94, 2, null, null),
    (95, 1, 5.0, 25.0),
    (95, 2, 3.0, 16.0),
    (96, 1, null, null),
    (97, 1, null, null),
    (97, 2, null, null),
    (100, 1, null, null),
    (101, 2, 5.0, 425.0),
    (102, 1, null, null),
    (103, 1, 70.0, 100.0),
    (104, 1, 70.0, 100.0),
    (104, 4, 70.0, 110.0),
    (108, 1, 140.0, 280.0),
    (109, 1, null, null),
    (111, 1, 3.5, 65.0),
    (111, 2, 0.1, 4.0),
    (111, 3, 0.6, 12.0),
    (111, 4, 0.7, 15.0),
    (111, 5, 0.8, 22.0),
    (112, 1, 135.0, 145.0),
    (112, 2, 3.5, 5.1),
    (112, 3, 98.0, 107.0),
    (113, 1, 135.0, 145.0),
    (113, 2, 3.5, 5.1),
    (113, 3, 98.0, 107.0),
    (113, 4, 2.5, 4.5),
    (113, 5, 8.4, 10.2),
    (113, 6, 1.7, 2.5),
    (115, 1, 1.5, null),
    (115, 2, 15.0, null),
    (115, 3, 39.0, null),
    (115, 4, 40.0, null),
    (115, 5, 4.0, null),
    (115, 6, 7.2, 8.0),
    (116, 1, 60.0, 75.0),
    (116, 2, 25.0, 40.0),
    (119, 1, null, null),
    (119, 2, null, null),
    (119, 3, null, null),
    (119, 4, null, null),
    (119, 5, 1.000, 1.03),
    (119, 6, 4.5, 8.0),
    (119, 7, null, null),
    (119, 8, null, null),
    (119, 9, null, null),
    (119, 10, null, null),
    (119, 11, null, null),
    (119, 12, null, null),
    (119, 13, null, null),
    (119, 14, null, null),
    (119, 15, null, null),
    (119, 16, null, null),
    (119, 17, null, null),
    (119, 18, null, null),
    (119, 19, null, null),
    (119, 20, null, null),
    (119, 21, null, null),
    (119, 22, null, null),
    (119, 23, null, null),
    (119, 24, null, null),
    (120, 1, null, null),
    (120, 2, null, null),
    (121, 1, null, null),
    (121, 2, null, null),
    (122, 1, null, null),
    (122, 2, null, null),
    (122, 3, null, null),
    (122, 4, null, null),
    (123, 1, null, null),
    (123, 2, null, null),
    (123, 3, null, null),
    (123, 4, null, null),
    (124, 2, 14.0, null),
    (124, 3, null, null),
    (126, 1, 200.0, 400.0),
    (128, 1, 44.0, 147.0),
    (129, 1, 400.0, 800.0),
    (130, 1, 2.5, 4.5),
    (131, 1, null, null),
    (133, 1, null, null),
    (134, 1, 70.0, 100.0),
    (134, 2, 100.0, 125.0),
    (134, 3, 126.0, null),
    (135, 2, null, null),
    (135, 3, 200.0, null),
    (136, 1, null, null),
    (136, 2, null, null),
    (137, 1, null, null),
    (138, 1, null, null),
    (139, 1, 4.0, 5.6),
    (140, 1, null, null),
    (140, 2, null, null),
    (140, 3, null, null),
    (140, 4, null, null),
    (140, 5, null, null),
    (141, 1, null, null),
    (141, 2, null, null),
    (142, 1, null, null),
    (143, 1, null, null),
    (145, 1, 10.0, 60.0),
    (147, 1, 0.4, 10.0),
    (147, 2, null, null),
    (148, 1, 0.27, 4.2),
    (149, 3, 4.7, 21.5),
    (149, 4, 1.7, 7.7),
    (149, 5, 25.8, 134.8),
    (150, 3, 14.0, 95.6),
    (150, 4, 1.0, 11.4),
    (150, 5, 7.7, 58.5),
    (151, 1, 70.0, 400.0),
    (152, 2, null, null),
    (153, 1, 700.0, 1600.0),
    (154, 1, 40.0, 230.0),
    (155, 2, 167.0, 175.0),
    (157, 1, 2.6, 24.9),
    (158, 1, 13.0, 60.0),
    (159, 1, 400.0, 800.0),
    (160, 1, 0.6, 1.2),
    (160, 2, 1.5, null),
    (161, 1, 1.7, 2.5),
    (162, 2, 30.0, 300.0),
    (163, 2, 30.0, 300.0),
    (166, 1, 19.0, 43.0),
    (167, 1, null, null),
    (167, 2, null, null),
    (167, 3, null, null),
    (167, 4, null, null),
    (168, 2, 0.35, null),
    (169, 2, 0.0, 25.0),
    (169, 3, 140.0, 280.0),
    (169, 4, 10.0, 40.0),
    (169, 5, 7.0, 56.0),
    (170, 2, 200.0, 360.0),
    (170, 3, 20.0, 50.0),
    (170, 5, 250.0, 450.0),
    (171, 3, 40.0, null),
    (171, 5, 5.0, 40.0),
    (172, 1, null, null),
    (172, 2, null, null),
    (172, 3, null, null),
    (174, 4, null, null),
    (175, 2, null, null),
    (175, 4, null, null),
    (176, 1, null, null),
    (176, 3, 5.0, 25.0),
    (176, 4, 0.4, 10.0),
    (177, 1, 3.5, 12.5),
    (177, 2, 2.4, 12.6),
    (177, 3, 4.8, 23.3),
    (177, 5, 27.0, 122.0),
    (179, 1, 0.6, 3.1),
    (179, 2, 180.0, 1250.0),
    (179, 3, 1.5, 12.4),
    (179, 4, 1.7, 8.6),
    (179, 5, 2.4, 8.7),
    (181, 2, 4.8, 23.3),
    (181, 3, 27.0, 122.0),
    (181, 4, 2.4, 12.6),
    (181, 5, 3.5, 12.5),
    (181, 6, 5.0, 25.0),
    (182, 1, 3.5, 7.2),
    (182, 6, null, null),
    (183, 1, 3.5, 7.2),
    (185, 1, 1.5, 12.4),
    (185, 2, 1.7, 8.6),
    (185, 3, 4.0, 15.2),
    (185, 4, 2.4, 8.7),
    (186, 1, 0.27, 4.2),
    (186, 2, 0.97, 1.69),
    (186, 3, 2.0, 4.4),
    (186, 4, 5.1, 14.1),
    (186, 5, 0.93, 1.71),
    (186, 6, null, null),
    (187, 1, 25.0, 125.0),
    (188, 1, 3.5, 5.1),
    (190, 2, 0.5, 2.0),
    (190, 3, 2.0, null),
    (191, 2, 0.3, 1.5),
    (191, 3, 1.7, 27.0),
    (194, 2, 1.0, 3.0),
    (194, 3, 3.0, null),
    (195, 1, 6.0, 8.3),
    (195, 2, 3.5, 5.0),
    (195, 3, 2.0, 3.5),
    (195, 4, 1.0, 2.2),
    (196, 1, 6.0, 8.3),
    (197, 2, null, null),
    (198, 1, 0.1, 1.2),
    (198, 2, 0.0, 0.3),
    (198, 3, 44.0, 147.0),
    (198, 4, 10.0, 40.0),
    (198, 5, 7.0, 56.0),
    (198, 6, 8.0, 61.0),
    (198, 7, 140.0, 280.0),
    (204, 1, 70.0, 100.0),
    (204, 2, 17.0, 43.0),
    (204, 3, 0.6, 1.3),
    (207, 1, 70.0, 100.0),
    (207, 2, 17.0, 43.0),
    (207, 3, 0.6, 1.3),
    (207, 4, 3.5, 7.2),
    (208, 1, 70.0, 100.0),
    (208, 2, 17.0, 43.0),
    (208, 3, 0.6, 1.3),
    (208, 4, 3.5, 7.2),
    (210, 1, 0.5, 2.5),
    (210, 2, 25000.0, 75000.0),
    (211, 1, null, null),
    (212, 1, null, null),
    (213, 1, 135.0, 145.0),
    (214, 2, 116.0, 358.0),
    (214, 3, null, null),
    (218, 1, 10.0, 15.0),
    (218, 2, null, null),
    (219, 1, 3.0, 40.0),
    (219, 2, null, null),
    (220, 1, 0.93, 1.71),
    (221, 1, 5.1, 14.1),
    (222, 1, null, null),
    (223, 1, 9.4, 12.5),
    (223, 2, 0.8, 1.2),
    (224, 1, 9.4, 12.5),
    (224, 2, 25.0, 35.0),
    (224, 3, 0.8, 1.2),
    (227, 1, null, 150.0),
    (228, 1, null, 0.034),
    (229, 2, 0.012, null),
    (230, 2, 0.03, null),
    (231, 1, 25.0, 35.0),
    (232, 1, 17.0, 43.0),
    (233, 2, 100000.0, null),
    (234, 1, null, null),
    (236, 1, null, null),
    (236, 2, null, null),
    (237, 1, 200.0, 914.0),
    (237, 3, 200.0, 300.0),
    (238, 1, 200.0, 914.0),
    (238, 2, 4.5, 31.2),
    (239, 1, 19.9, 79.3),
    (240, 2, 20.0, 29.0),
    (240, 3, 30.0, 100.0),
    (240, 4, 100.0, null),
    (241, 1, 30.0, 100.0),
    (242, 1, 70.0, 120.0)) as v(analisis_id, orden, lo, hi)
where c.analisis_id = v.analisis_id and c.orden = v.orden;

update public.analisis_campos c set valor_esperado = v.valor
from (values
    (2, 1, 'NEGATIVO'),
    (4, 1, 'NEGATIVO'),
    (5, 1, 'NEGATIVO'),
    (7, 1, 'NEGATIVO'),
    (8, 1, 'NEGATIVO'),
    (9, 1, 'NEGATIVO'),
    (9, 2, 'NEGATIVO'),
    (9, 3, 'NEGATIVO'),
    (10, 1, 'NEGATIVO'),
    (11, 1, 'NEGATIVO'),
    (12, 1, 'NEGATIVO'),
    (13, 1, 'NEGATIVO'),
    (15, 1, 'NEGATIVO'),
    (16, 1, 'NEGATIVO'),
    (17, 1, 'NEGATIVO'),
    (21, 1, 'NEGATIVO'),
    (22, 1, 'NEGATIVO'),
    (23, 1, 'NEGATIVO'),
    (24, 1, 'NEGATIVO'),
    (25, 1, 'NEGATIVO'),
    (27, 1, 'NEGATIVO'),
    (28, 1, 'NEGATIVO'),
    (29, 1, 'NEGATIVO'),
    (31, 1, 'NEGATIVO'),
    (32, 1, 'NEGATIVO'),
    (37, 1, 'NEGATIVO'),
    (42, 1, 'SIN PARASITOS / TROFOZOITOS DE ENTAMOEBA HISTOLYTI'),
    (46, 1, 'NO REACTIVO'),
    (48, 1, 'NEGATIVO'),
    (49, 1, 'NEGATIVO'),
    (50, 1, 'NEGATIVO'),
    (52, 1, 'NEGATIVO'),
    (55, 1, 'NEGATIVO'),
    (56, 1, 'NEGATIVO'),
    (57, 1, 'NEGATIVO'),
    (59, 1, 'NEGATIVO'),
    (60, 1, 'NEGATIVO'),
    (61, 1, 'NEGATIVO EN LAS 3 MUESTRAS'),
    (73, 1, 'NEGATIVO'),
    (78, 1, 'ESCASAS'),
    (78, 2, 'ESCASOS'),
    (78, 3, 'NO OBSERVADOS'),
    (79, 2, 'ESCASAS'),
    (83, 1, 'DESEABLE'),
    (88, 1, 'NEGATIVO'),
    (89, 1, 'NEGATIVO'),
    (90, 1, 'SIN DESARROLLO DE BACTERIAS PATOGENAS (SALMONELLA,'),
    (91, 1, NULL),
    (91, 2, 'BLANDA'),
    (91, 3, 'MARRÓN'),
    (91, 4, 'NO SE OBSERVA'),
    (91, 5, 'LISA Y SUAVE'),
    (91, 6, 'NO SE OBSERVA'),
    (91, 7, 'NO SE OBSERVA'),
    (91, 8, 'NO SE OBSERVA'),
    (91, 9, NULL),
    (91, 10, 'NO SE OBSERVA'),
    (91, 11, '1 - 5 X CAMPO'),
    (91, 12, NULL),
    (91, 13, '6.5 - 7.5'),
    (91, 14, 'NEGATIVO'),
    (91, 15, 'NEGATIVO'),
    (92, 1, 'SIN PARASITOS'),
    (92, 2, 'NEGATIVO'),
    (93, 1, 'SIN PARASITOS'),
    (93, 2, 'NEGATIVO EN LAS 3 MUESTRAS'),
    (94, 1, 'SIN PARASITOS'),
    (94, 2, 'NEGATIVO'),
    (96, 1, 'NEGATIVO'),
    (97, 1, 'NEGATIVO'),
    (97, 2, 'NEGATIVO'),
    (100, 1, 'NEGATIVO'),
    (102, 1, 'SIN DESARROLLO DE BACTERIAS PATOGENAS'),
    (109, 1, 'NEGATIVO'),
    (119, 1, NULL),
    (119, 2, 'AMARILLO AMBAR'),
    (119, 3, 'TRANSPARENTE/LIGERAMENTE TURBIO'),
    (119, 4, NULL),
    (119, 5, NULL),
    (119, 6, NULL),
    (119, 7, 'NEGATIVO'),
    (119, 8, 'NEGATIVO'),
    (119, 9, 'NEGATIVO'),
    (119, 10, 'NEGATIVO'),
    (119, 11, 'NEGATIVO'),
    (119, 12, 'NEGATIVO'),
    (119, 13, 'NEGATIVO'),
    (119, 14, NULL),
    (119, 15, '0 - 5 X CAMPO'),
    (119, 16, '0 - 2 X CAMPOS'),
    (119, 17, 'ESCASAS'),
    (119, 18, 'AUSENTES'),
    (119, 19, NULL),
    (119, 20, 'ESCASAS'),
    (119, 21, 'NEGATIVOS'),
    (119, 22, 'NEGATIVO'),
    (119, 23, 'AUSENTES'),
    (119, 24, 'ESCASAS'),
    (120, 1, 'SIN DESARROLLO DE BACTERIAS PATOGENAS'),
    (120, 2, 'NEISSERIA SPP., ALFA-HEMOLITICOS, DIFTEROMORFOS'),
    (121, 1, 'SIN DESARROLLO DE BACTERIAS PATOGENAS (N. GONORRHO'),
    (121, 2, 'FLORA NORMAL CERVICAL'),
    (122, 1, 'SIN DESARROLLO DE BACTERIAS PATOGENAS'),
    (122, 2, 'NEGATIVO'),
    (122, 3, 'NEGATIVO'),
    (122, 4, 'NEGATIVO'),
    (123, 1, 'FLORA VAGINAL NORMAL (LACTOBACILLUS)'),
    (123, 2, 'SIN DESARROLLO DE BACTERIAS PATOGENAS'),
    (123, 3, 'NEGATIVO'),
    (123, 4, 'NEGATIVO'),
    (124, 3, 'NO REACTIVO)'),
    (131, 1, 'NO REACTIVO'),
    (133, 1, 'NEGATIVO'),
    (135, 2, 'INTOLERANCIA A LA GLUCOSA'),
    (136, 1, 'A / B / AB / O'),
    (136, 2, 'POSITIVO'),
    (137, 1, 'NEGATIVO'),
    (138, 1, 'NEGATIVO'),
    (139, 1, 'NORMAL'),
    (140, 1, 'NEGATIVO'),
    (140, 2, 'NEGATIVO'),
    (140, 3, 'NEGATIVO'),
    (140, 4, 'NEGATIVO'),
    (140, 5, 'NEGATIVO'),
    (141, 1, 'NEGATIVO'),
    (141, 2, 'NEGATIVO'),
    (142, 1, 'NO REACTIVO'),
    (143, 1, 'NO REACTIVO'),
    (147, 2, '(PUEDE VARIAR SEGUN ESTIMULACION/SUPRESION)'),
    (152, 2, '(VARIA CON EDAD)'),
    (167, 1, 'IGG/IGM NEGATIVO'),
    (167, 2, 'HBSAG, ANTI-HBC, ANTI-HBS, HBEAG, ANTI-HBE NEGATIV'),
    (167, 3, 'ANTI-HCV NEGATIVO'),
    (167, 4, 'ANTI-HDV NEGATIVO'),
    (172, 1, 'NEGATIVO'),
    (172, 2, 'NEGATIVO'),
    (172, 3, 'NEGATIVO'),
    (174, 4, 'NEGATIVO'),
    (175, 2, 'NEGATIVO'),
    (175, 4, 'NEGATIVO'),
    (176, 1, 'FSH, LH, PROLACTINA, PROGESTERONA, ESTRADIOL'),
    (182, 6, 'SIN PATOGENOS'),
    (186, 6, 'CALCULADOS'),
    (197, 2, 'POSITIVO'),
    (211, 1, 'NEGATIVO'),
    (212, 1, 'NEGATIVO'),
    (214, 3, '(VARIA CON EDAD)'),
    (218, 2, '(SE REPORTA RELACION PACIENTE/CONTROL)'),
    (219, 2, '(CONFIRMAR NEGATIVIDAD CON ANTI-TG)'),
    (222, 1, 'NEGATIVO'),
    (227, 1, 'DESEABLE'),
    (228, 1, 'NEGATIVO'),
    (234, 1, 'NO REACTIVO'),
    (236, 1, 'NO REACTIVO'),
    (236, 2, '(SI POSITIVO, CONFIRMAR CON WESTERN BLOT)')) as v(analisis_id, orden, valor)
where c.analisis_id = v.analisis_id and c.orden = v.orden;

select setval('public.analisis_campos_id_seq', coalesce((select max(id) from public.analisis_campos), 1));

-- ------------------------------------------------------------
-- 3. Componentes de los paneles (los hijos se cobran con precio 0)
-- ------------------------------------------------------------
insert into public.analisis_componentes (analisis_id, componente_id, orden)
values
    (74, 119, 1),
    (74, 94, 2),
    (74, 136, 3),
    (75, 66, 1),
    (75, 204, 2),
    (75, 139, 3),
    (75, 119, 4),
    (76, 66, 1),
    (76, 207, 2),
    (76, 234, 3),
    (76, 119, 4),
    (77, 66, 1),
    (77, 207, 2),
    (77, 171, 3),
    (77, 139, 4),
    (77, 119, 5),
    (173, 174, 1),
    (173, 154, 2),
    (173, 175, 3),
    (178, 217, 1),
    (180, 66, 1),
    (180, 207, 2),
    (180, 136, 3),
    (180, 224, 4),
    (184, 66, 1),
    (184, 208, 2),
    (184, 119, 3),
    (189, 136, 1),
    (189, 234, 2),
    (189, 119, 3),
    (189, 66, 4),
    (199, 208, 1),
    (199, 65, 2),
    (199, 128, 3),
    (199, 225, 4),
    (199, 226, 5),
    (199, 132, 6),
    (199, 108, 7),
    (200, 199, 1),
    (200, 213, 2),
    (200, 82, 3),
    (200, 72, 4),
    (200, 161, 5),
    (201, 200, 1),
    (201, 158, 2),
    (201, 43, 3),
    (201, 144, 4),
    (202, 134, 1),
    (202, 232, 2),
    (202, 99, 3),
    (202, 35, 4),
    (202, 83, 5),
    (202, 227, 6),
    (202, 84, 7),
    (202, 85, 8),
    (202, 65, 9),
    (202, 128, 10),
    (202, 225, 11),
    (202, 226, 12),
    (202, 132, 13),
    (202, 108, 14),
    (202, 213, 15),
    (202, 82, 16),
    (202, 72, 17),
    (202, 161, 18);

-- ------------------------------------------------------------
-- 4. Precios (sucursal 1 y copia a TODAS las sucursales existentes)
-- ------------------------------------------------------------
insert into public.precios_sucursal (sucursal_id, analisis_id, precio) values
    (1, 1, 1640.0),
    (1, 2, 750.0),
    (1, 3, 1310.0),
    (1, 4, 740.0),
    (1, 5, 520.0),
    (1, 6, 1030.0),
    (1, 7, 530.0),
    (1, 8, 300.0),
    (1, 9, 500.0),
    (1, 10, 300.0),
    (1, 11, 850.0),
    (1, 12, 700.0),
    (1, 13, 730.0),
    (1, 14, 1400.0),
    (1, 15, 720.0),
    (1, 16, 580.0),
    (1, 17, 570.0),
    (1, 18, 1000.0),
    (1, 19, 1010.0),
    (1, 20, 660.0),
    (1, 21, 790.0),
    (1, 22, 900.0),
    (1, 23, 900.0),
    (1, 24, 580.0),
    (1, 25, 500.0),
    (1, 26, 1000.0),
    (1, 27, 500.0),
    (1, 28, 580.0),
    (1, 29, 1600.0),
    (1, 30, 3200.0),
    (1, 31, 1700.0),
    (1, 32, 1180.0),
    (1, 33, 680.0),
    (1, 34, 180.0),
    (1, 35, 50.0),
    (1, 36, 740.0),
    (1, 37, 400.0),
    (1, 38, 50.0),
    (1, 39, 280.0),
    (1, 40, 950.0),
    (1, 41, 320.0),
    (1, 42, 100.0),
    (1, 43, 150.0),
    (1, 44, 500.0),
    (1, 45, 590.0),
    (1, 46, 800.0),
    (1, 47, 670.0),
    (1, 48, 600.0),
    (1, 49, 2150.0),
    (1, 50, 180.0),
    (1, 51, 320.0),
    (1, 52, 2000.0),
    (1, 53, 260.0),
    (1, 54, 350.0),
    (1, 55, 1260.0),
    (1, 56, 600.0),
    (1, 57, 1880.0),
    (1, 58, 1050.0),
    (1, 59, 130.0),
    (1, 60, 140.0),
    (1, 61, 410.0),
    (1, 62, 680.0),
    (1, 63, 90.0),
    (1, 64, 90.0),
    (1, 65, 90.0),
    (1, 66, 150.0),
    (1, 67, 430.0),
    (1, 68, 450.0),
    (1, 69, 430.0),
    (1, 70, 1780.0),
    (1, 71, 150.0),
    (1, 72, 150.0),
    (1, 73, 190.0),
    (1, 74, 490.0),
    (1, 75, 630.0),
    (1, 76, 650.0),
    (1, 77, 1100.0),
    (1, 78, 120.0),
    (1, 79, 130.0),
    (1, 80, 540.0),
    (1, 81, 160.0),
    (1, 82, 170.0),
    (1, 83, 80.0),
    (1, 84, 150.0),
    (1, 85, 160.0),
    (1, 86, 450.0),
    (1, 87, 520.0),
    (1, 88, 210.0),
    (1, 89, 220.0),
    (1, 90, 350.0),
    (1, 91, 320.0),
    (1, 92, 120.0),
    (1, 93, 150.0),
    (1, 94, 80.0),
    (1, 95, 330.0),
    (1, 96, 500.0),
    (1, 97, 800.0),
    (1, 98, 150.0),
    (1, 99, 50.0),
    (1, 100, 1650.0),
    (1, 101, 300.0),
    (1, 102, 350.0),
    (1, 103, 350.0),
    (1, 104, 460.0),
    (1, 105, 610.0),
    (1, 106, 510.0),
    (1, 107, 250.0),
    (1, 108, 170.0),
    (1, 109, 1400.0),
    (1, 110, 740.0),
    (1, 111, 700.0),
    (1, 112, 300.0),
    (1, 113, 600.0),
    (1, 114, 240.0),
    (1, 115, 370.0),
    (1, 116, 150.0),
    (1, 117, 270.0),
    (1, 118, 410.0),
    (1, 119, 80.0),
    (1, 120, 350.0),
    (1, 121, 350.0),
    (1, 122, 350.0),
    (1, 123, 350.0),
    (1, 124, 165.0),
    (1, 125, 400.0),
    (1, 126, 210.0),
    (1, 127, 130.0),
    (1, 128, 120.0),
    (1, 129, 150.0),
    (1, 130, 160.0),
    (1, 131, 730.0),
    (1, 132, 120.0),
    (1, 133, 1000.0),
    (1, 134, 70.0),
    (1, 135, 200.0),
    (1, 136, 100.0),
    (1, 137, 4300.0),
    (1, 138, 600.0),
    (1, 139, 300.0),
    (1, 140, 3240.0),
    (1, 141, 1370.0),
    (1, 142, 1040.0),
    (1, 143, 950.0),
    (1, 144, 170.0),
    (1, 145, 570.0),
    (1, 146, 2800.0),
    (1, 147, 520.0),
    (1, 148, 270.0),
    (1, 149, 270.0),
    (1, 150, 270.0),
    (1, 151, 310.0),
    (1, 152, 400.0),
    (1, 153, 310.0),
    (1, 154, 310.0),
    (1, 155, 400.0),
    (1, 156, 3100.0),
    (1, 157, 300.0),
    (1, 158, 330.0),
    (1, 159, 270.0),
    (1, 160, 550.0),
    (1, 161, 120.0),
    (1, 162, 480.0),
    (1, 163, 370.0),
    (1, 164, 885.0),
    (1, 165, 2355.0),
    (1, 166, 1250.0),
    (1, 167, 3750.0),
    (1, 168, 5900.0),
    (1, 169, 450.0),
    (1, 170, 800.0),
    (1, 171, 300.0),
    (1, 172, 500.0),
    (1, 173, 3680.0),
    (1, 174, 1820.0),
    (1, 175, 1800.0),
    (1, 176, 2400.0),
    (1, 177, 790.0),
    (1, 178, 810.0),
    (1, 179, 1340.0),
    (1, 180, 690.0),
    (1, 181, 750.0),
    (1, 182, 1200.0),
    (1, 183, 690.0),
    (1, 184, 480.0),
    (1, 185, 700.0),
    (1, 186, 660.0),
    (1, 187, 150.0),
    (1, 188, 150.0),
    (1, 189, 600.0),
    (1, 190, 850.0),
    (1, 191, 280.0),
    (1, 192, 280.0),
    (1, 193, 150.0),
    (1, 194, 650.0),
    (1, 195, 100.0),
    (1, 196, 65.0),
    (1, 197, 150.0),
    (1, 198, 350.0),
    (1, 199, 600.0),
    (1, 200, 680.0),
    (1, 201, 790.0),
    (1, 202, 900.0),
    (1, 203, 950.0),
    (1, 204, 180.0),
    (1, 205, 1000.0),
    (1, 206, 1050.0),
    (1, 207, 250.0),
    (1, 208, 300.0),
    (1, 209, 190.0),
    (1, 210, 100.0),
    (1, 211, 450.0),
    (1, 212, 120.0),
    (1, 213, 150.0),
    (1, 214, 850.0),
    (1, 215, 500.0),
    (1, 216, 760.0),
    (1, 217, 270.0),
    (1, 218, 210.0),
    (1, 219, 830.0),
    (1, 220, 270.0),
    (1, 221, 270.0),
    (1, 222, 450.0),
    (1, 223, 150.0),
    (1, 224, 285.0),
    (1, 225, 70.0),
    (1, 226, 70.0),
    (1, 227, 90.0),
    (1, 228, 680.0),
    (1, 229, 1100.0),
    (1, 230, 1825.0),
    (1, 231, 150.0),
    (1, 232, 50.0),
    (1, 233, 350.0),
    (1, 234, 130.0),
    (1, 235, 130.0),
    (1, 236, 350.0),
    (1, 237, 740.0),
    (1, 238, 790.0),
    (1, 239, 3700.0),
    (1, 240, 1310.0),
    (1, 241, 1652.0),
    (1, 242, 940.0);

-- Decision 2026-10-06: los mismos precios en todas las sucursales,
-- despues cada una se edita por separado desde la pantalla de Precios.
-- `on conflict do nothing` = no pisa los que ya tengan precio propio.
insert into public.precios_sucursal (sucursal_id, analisis_id, precio)
select s.id, p.analisis_id, p.precio
from public.precios_sucursal p
cross join public.sucursales s
on conflict do nothing;

-- ------------------------------------------------------------
-- 5. Extras que no vienen en registro_Resultados.xlsx
--    (catalogo/catalogo_extra.sql)
-- ------------------------------------------------------------
-- ============================================================
-- Ajustes al catalogo que NO vienen en registro_Resultados.xlsx
--
-- Este archivo lo agrega importar_catalogo.py al final de
-- catalogo_biomedin.sql y, por lo tanto, tambien llega a
-- Recepcion/db/datos.sql.
--
-- Contenido:
--   1. Cultivo de herida
--   2. Analisis nuevos: Transferrina, CTFH, T3 total, T3 libre y
--      % de saturacion de transferrina
--   3. Paneles nuevos: Inmunoglobulinas sericas, Marcadores de
--      antigeno prostatico y Tiempos de coagulacion
--   4. Ajustes: EGO sin unidades, Grupo sanguineo sin unidad,
--      Embarazo con un solo campo, Urocultivo como texto,
--      Microalbuminuria con un solo campo, IgE y PSA libre
--      corregidos, TP/TT con nombres y unidades correctos
--   5. Perfiles que dejan de ser "campos" y pasan a ser paneles:
--      Perfil Cardiaco, Perfil de Hierro, Perfil Reumatico,
--      Perfil Hormonal Completo, Ginecologico I/II, Masculino,
--      Reproductivo femenino, Testicular y Tiroideo I
--
-- Todo es idempotente: se puede ejecutar varias veces.
-- ============================================================

-- ------------------------------------------------------------
-- 1. Cultivo de herida (examenes_ejemplos/3fu.pdf)
-- ------------------------------------------------------------
insert into public.catalogo_analisis
    (id, proveedor, nombre, nombre_reporte, tipo_muestra, dias_entrega,
     ayuno_horas, preparacion, observaciones, activo)
select 243, 'CULTIVO', 'Cultivo de herida', 'CULTIVO DE HERIDA', 'Herida', 4,
       null, null, null, true
where not exists (select 1 from public.catalogo_analisis where id = 243);

update public.catalogo_analisis
   set proveedor = 'CULTIVO',
       nombre = 'Cultivo de herida',
       nombre_reporte = 'CULTIVO DE HERIDA',
       tipo_muestra = 'Herida',
       dias_entrega = 4,
       activo = true
 where id = 243;

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
select v.analisis_id, v.orden, v.nombre, v.unidad, v.referencia, v.metodo, v.tipo_dato
from (values
    (243, 1, 'SE AISLO', null, null, 'CULTIVO BACTERIOLOGICO', 'cualitativo'),
    (243, 2, 'ANTIBIOGRAMA', null, null, 'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo')
) as v(analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
where not exists (
    select 1 from public.analisis_campos c
    where c.analisis_id = v.analisis_id and c.orden = v.orden
);

insert into public.precios_sucursal (sucursal_id, analisis_id, precio)
select s.id, 243, 350 from public.sucursales s
where not exists (
    select 1 from public.precios_sucursal p
    where p.sucursal_id = s.id and p.analisis_id = 243
);

-- ------------------------------------------------------------
-- 2. Analisis nuevos (ids 244 a 248)
-- ------------------------------------------------------------
insert into public.catalogo_analisis
    (id, proveedor, nombre, nombre_reporte, tipo_muestra, dias_entrega,
     ayuno_horas, preparacion, observaciones, activo)
select v.id, v.proveedor, v.nombre, v.nombre_reporte, v.muestra, v.dias,
       null, null, null, true
from (values
    (244, 'MDM', 'Transferrina', 'TRANSFERRINA', 'Suero', 1),
    (245, 'MDM', 'Capacidad total de fijacion de hierro (CTFH)',
     'CAPACIDAD TOTAL DE FIJACION DE HIERRO (CTFH)', 'Suero', 1),
    (246, 'MDM', 'Triyodotironina total (T3 total)', 'T3 TOTAL', 'Suero', 1),
    (247, 'MDM', 'Triyodotironina libre (T3 libre)', 'T3 LIBRE', 'Suero', 1),
    (248, 'MDM', 'Saturacion de transferrina (%)', 'SATURACION DE TRANSFERRINA', 'Suero', 1),
    (252, 'LAB', 'Relacion albumina/globulina (A/G)', 'RELACION A/G', 'Suero', 1)
) as v(id, proveedor, nombre, nombre_reporte, muestra, dias)
where not exists (select 1 from public.catalogo_analisis a where a.id = v.id);

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
select v.analisis_id, v.orden, v.nombre, v.unidad, v.referencia, v.metodo, v.tipo_dato
from (values
    (244, 1, 'TRANSFERRINA', 'mg/dL', '200 - 360 mg/dL', 'NEFELOMETRIA', 'numerico'),
    (245, 1, 'CAPACIDAD TOTAL DE FIJACION DE HIERRO (CTFH)', 'mcg/dL',
     '250 - 450 mcg/dL', 'COLORIMETRICO', 'numerico'),
    (246, 1, 'T3 TOTAL', 'ng/mL', '0.97 - 1.69 ng/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (247, 1, 'T3 LIBRE', 'pg/mL', '2.0 - 4.4 pg/mL', 'QUIMIOLUMINISCENCIA', 'numerico'),
    (248, 1, 'SATURACION DE TRANSFERRINA', '%', '20 - 50 %',
     'CALCULO (HIERRO / CTFH)', 'numerico'),
    (252, 1, 'RELACION A/G', null, '1.0 - 2.2',
     'CALCULO (ALBUMINA / GLOBULINA)', 'numerico')
) as v(analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
where not exists (
    select 1 from public.analisis_campos c
    where c.analisis_id = v.analisis_id and c.orden = v.orden
);

insert into public.precios_sucursal (sucursal_id, analisis_id, precio)
select s.id, v.analisis_id, v.precio
from public.sucursales s
cross join (values
    (244, 300.00),
    (245, 150.00),
    (246, 270.00),
    (247, 270.00),
    (248, 100.00),
    (252, 100.00)
) as v(analisis_id, precio)
where not exists (
    select 1 from public.precios_sucursal p
    where p.sucursal_id = s.id and p.analisis_id = v.analisis_id
);

-- ------------------------------------------------------------
-- 3. Paneles nuevos (ids 249 a 251)
-- ------------------------------------------------------------
insert into public.catalogo_analisis
    (id, proveedor, nombre, nombre_reporte, tipo_muestra, dias_entrega,
     ayuno_horas, preparacion, observaciones, activo)
select v.id, v.proveedor, v.nombre, v.nombre_reporte, v.muestra, v.dias,
       null, null, null, true
from (values
    (249, 'ORTHIN', 'Inmunoglobulinas sericas (IgA, IgG, IgM)',
     'INMUNOGLOBULINAS SERICAS', 'Suero', 1),
    (250, 'MDM', 'Marcadores de antigeno prostatico (PSA total y libre)',
     'MARCADORES DE ANTIGENO PROSTATICO', 'Suero', 1),
    (251, 'LAB', 'Tiempos de coagulacion (TP, TTPa, TT, fibrinogeno)',
     'TIEMPOS DE COAGULACION', 'Tubo citrato', 1)
) as v(id, proveedor, nombre, nombre_reporte, muestra, dias)
where not exists (select 1 from public.catalogo_analisis a where a.id = v.id);

insert into public.precios_sucursal (sucursal_id, analisis_id, precio)
select s.id, v.analisis_id, v.precio
from public.sucursales s
cross join (values
    (249, 850.00),
    (250, 550.00),
    (251, 650.00)
) as v(analisis_id, precio)
where not exists (
    select 1 from public.precios_sucursal p
    where p.sucursal_id = s.id and p.analisis_id = v.analisis_id
);

-- ------------------------------------------------------------
-- 4. Ajustes a analisis existentes
-- ------------------------------------------------------------

-- 4.1 EGO: quitar la unidad "Cualitativo / Semi-c" de los 16 campos
update public.analisis_campos
   set unidad = null
 where analisis_id = 119;

-- 4.2 Grupo sanguineo: ABO y Rh son cualitativos, no llevan unidad
update public.analisis_campos
   set unidad = null
 where analisis_id = 136;

-- 4.3 Prueba de embarazo: un solo campo
delete from public.resultados r
 using public.analisis_campos c
 where r.campo_id = c.id
   and c.analisis_id = 197
   and c.orden = 2;

delete from public.analisis_campos
 where analisis_id = 197 and orden = 2;

update public.analisis_campos
   set nombre = 'PRUEBA DE EMBARAZO',
       unidad = null,
       referencia = 'NEGATIVO / POSITIVO (hCG)',
       tipo_dato = 'cualitativo'
 where analisis_id = 197 and orden = 1;

-- 4.4 Urocultivo: un solo campo de texto (SE AISLO + ANTIBIOGRAMA)
delete from public.analisis_campos
 where analisis_id = 233
   and nombre like 'Urocultivo (parametro%';

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
select 233, 1, 'UROCULTIVO', null,
       'Sin desarrollo de bacterias. Si hay crecimiento: germen, UFC/mL y antibiograma',
       'CULTIVO BACTERIOLOGICO + ANTIBIOGRAMA', 'cualitativo'
where not exists (
    select 1 from public.analisis_campos where analisis_id = 233 and orden = 1
);

-- 4.5 Microalbuminuria: un solo campo (el otro era un rango, no un analito)
delete from public.analisis_campos
 where analisis_id = 162 and nombre = 'Normal';

update public.analisis_campos
   set nombre = 'Microalbuminuria',
       unidad = 'mg/24 h',
       referencia = 'Normal: < 30 mg/24 h | Microalbuminuria: 30 - 300 mg/24 h | Albuminuria clinica: > 300 mg/24 h'
 where analisis_id = 162 and nombre = 'Microalbuminuria';

delete from public.analisis_campos
 where analisis_id = 163 and nombre = 'Normal';

update public.analisis_campos
   set nombre = 'Microalbuminuria',
       unidad = 'mg/L',
       referencia = 'Normal: < 30 mg/L | Microalbuminuria: 30 - 300 mg/L | Albuminuria clinica: > 300 mg/L'
 where analisis_id = 163 and nombre = 'Microalbuminuria';

-- 4.6 IgE: quitar el campo generico "(parametro 2)"
delete from public.analisis_campos
 where analisis_id = 152 and nombre like 'IgE (parametro%';

update public.analisis_campos
   set nombre = 'IgE TOTAL',
       referencia = 'Adultos: < 100 UI/mL'
 where analisis_id = 152 and orden = 1;

-- 4.7 PSA libre: nombrar los dos campos que si son analitos
update public.analisis_campos
   set nombre = 'PSA LIBRE',
       unidad = 'ng/mL',
       referencia = '0 - 0.93 ng/mL'
 where analisis_id = 54 and orden = 1;

update public.analisis_campos
   set nombre = '% PSA LIBRE / TOTAL',
       unidad = '%',
       referencia = '> 25 %'
 where analisis_id = 54 and orden = 2;

-- 4.8 TP y TT: nombres y unidades correctos (INR no lleva unidad)
update public.analisis_campos
   set nombre = 'TP (tiempo de protrombina)',
       unidad = 'segundos',
       referencia = '9.4 - 12.5 s'
 where analisis_id = 223 and orden = 1;

update public.analisis_campos
   set unidad = null
 where analisis_id = 223 and orden = 2;

update public.analisis_campos
   set nombre = 'Tiempo de trombina (TT)',
       unidad = 'segundos',
       referencia = '10 - 15 s'
 where analisis_id = 218 and orden = 1;

update public.analisis_campos
   set nombre = 'Relacion paciente/control',
       unidad = null,
       referencia = '0.8 - 1.3',
       tipo_dato = 'numerico'
 where analisis_id = 218 and orden = 2;

-- 4.9 Microalbuminuria: el campo que queda pasa a ser el orden 1
update public.analisis_campos
   set orden = 1
 where analisis_id = 162 and nombre = 'Microalbuminuria';

update public.analisis_campos
   set orden = 1
 where analisis_id = 163 and nombre = 'Microalbuminuria';

-- 4.10 Perfil tiroideo I: el nombre debe reflejar sus 5 componentes
update public.catalogo_analisis
   set nombre = 'Perfil tiroideo I (TSH, T3 total, T3 libre, T4 total, T4 libre)',
       nombre_reporte = 'PERFIL TIROIDEO I'
 where id = 186;

-- 4.11 QS32: deja de ser un campo unico y pasa a panel (ver seccion 6)
delete from public.analisis_campos c
 where c.analisis_id = 203
   and not exists (select 1 from public.resultados r where r.campo_id = c.id);

-- 4.12 Inmunoelectroforesis: un solo campo cualitativo
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
select 156, 1, 'INMUNOELECTROFORESIS (INMUNOFIJACION)', null,
       'Sin paraproteinas monoclonales | IgG, IgA, IgM: valores individuales',
       'ELECTROFORESIS + INMUNOFIJACION', 'cualitativo'
where not exists (
    select 1 from public.analisis_campos where analisis_id = 156 and orden = 1
);

-- 4.13 QS40: campo de captura. El Excel no trae el desglose de los 40
--      elementos (dice "ver catalogo BioMedin"), asi que por ahora se
--      transcribe el reporte del proveedor en un solo campo.
insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato)
select 205, 1, 'RESULTADO / INTERPRETACION (QS40)', null,
       'Transcribir el reporte del proveedor (40 elementos)',
       'QUIMICA SANGUINEA', 'cualitativo'
where not exists (
    select 1 from public.analisis_campos where analisis_id = 205 and orden = 1
);

-- 4.14 QS44: se configura como panel en configurar_qs_final.sql
--      (9 hijos: QS4, Perfil Cardiaco, Inmunoglobulinas sericas,
--      Serologia, Perfil Reumatico sin Exudado, Perfil de Hierro,
--      Electrolitos sericos 6, PFH y Perfil de Lipidos).
--      No se crea el campo de texto 'RESULTADO / INTERPRETACION (QS44)'.

-- 4.15 QS40: marcarlo como pendiente en el catalogo.
--      El Excel no trae el desglose; se conserva el campo de texto
--      482 como respaldo de la orden BM-2026-0003.
update public.catalogo_analisis
   set observaciones = 'PENDIENTE: falta definir el desglose de los 40 elementos. El Excel solo dice ver catalogo BioMedin. Por ahora se captura el reporte del proveedor en un solo campo.'
 where id = 205;

-- ------------------------------------------------------------
-- 5. Perfiles que pasan de "campos" a paneles
--    (se borran sus campos; el resultado se captura en los hijos)
-- ------------------------------------------------------------
delete from public.analisis_campos c
 where c.analisis_id in (169, 170, 176, 177, 179, 181, 182, 183, 185, 186)
   and not exists (select 1 from public.resultados r where r.campo_id = c.id);

-- ------------------------------------------------------------
-- 6. Componentes de los paneles
--
--   169 Perfil Cardiaco .............. 98 CPK, 81 CK-MB, 108 DHL,
--                                     225 TGO, 226 TGP
--   170 Perfil de Hierro ............. 144 hierro, 125 ferritina,
--                                     244 transferrina, 245 CTFH,
--                                     248 % saturacion
--   176 Perfil Hormonal Completo ..... 149 FSH, 150 LH, 192 prolactina,
--                                     191 progesterona, 117 estradiol,
--                                     148 TSH, 246 T3 total, 247 T3 libre,
--                                     221 T4 total, 220 T4 libre,
--                                     95 cortisol, 147 GH
--   177 Ginecologico I ............... 149, 150, 192, 191, 117
--   178 Ginecologico II .............. 149, 150, 192, 191, 117, 217
--   179 Masculino .................... 45 androstenediona, 105 DHEA,
--                                     149, 150, 217 testosterona
--   181 Reproductivo femenino ........ 191, 192, 117, 150, 149, 95
--   182 Reumatico .................... 35 ac. urico, 124 FR, 193 PCR,
--                                     50 ASO, 235 VSG, 120 exudado
--   183 Reumatico sin exudado ........ 35, 124, 193, 50, 235
--   185 Testicular ................... 149, 150, 192, 217
--   186 Tiroideo I ................... 148 TSH, 246 T3 total, 247 T3 libre,
--                                     221 T4 total, 220 T4 libre
--   203 QS32 ........................ QS28 (sus 18 hijos) + 127 fosfatasa
--                                     acida, 159 lipidos totales,
--                                     38 albumina y 252 relacion A/G
--   249 Inmunoglobulinas ............. 151 IgA, 153 IgG, 154 IgM
--   250 Marcadores prostaticos ....... 53 PSA total, 54 PSA libre
--   251 Tiempos de coagulacion ....... 223 TP, 231 TTPa, 218 TT, 126 fibrinogeno
-- ------------------------------------------------------------
insert into public.analisis_componentes (analisis_id, componente_id, orden)
select v.analisis_id, v.componente_id, v.orden
from (values
    (169,  98, 1), (169,  81, 2), (169, 108, 3), (169, 225, 4), (169, 226, 5),
    (170, 144, 1), (170, 125, 2), (170, 244, 3), (170, 245, 4), (170, 248, 5),
    (176, 149, 1), (176, 150, 2), (176, 192, 3), (176, 191, 4), (176, 117, 5),
    (176, 148, 6), (176, 246, 7), (176, 247, 8), (176, 221, 9), (176, 220, 10),
    (176,  95, 11), (176, 147, 12),
    (177, 149, 1), (177, 150, 2), (177, 192, 3), (177, 191, 4), (177, 117, 5),
    (178, 149, 1), (178, 150, 2), (178, 192, 3), (178, 191, 4), (178, 117, 5),
    (178, 217, 6),
    (179,  45, 1), (179, 105, 2), (179, 149, 3), (179, 150, 4), (179, 217, 5),
    (181, 191, 1), (181, 192, 2), (181, 117, 3), (181, 150, 4), (181, 149, 5),
    (181,  95, 6),
    (182,  35, 1), (182, 124, 2), (182, 193, 3), (182,  50, 4), (182, 235, 5),
    (182, 120, 6),
    (183,  35, 1), (183, 124, 2), (183, 193, 3), (183,  50, 4), (183, 235, 5),
    (185, 149, 1), (185, 150, 2), (185, 192, 3), (185, 217, 4),
    (186, 148, 1), (186, 246, 2), (186, 247, 3), (186, 221, 4), (186, 220, 5),
    (203, 134, 1), (203, 232, 2), (203,  99, 3), (203,  35, 4), (203,  83, 5),
    (203, 227, 6), (203,  84, 7), (203,  85, 8), (203,  65, 9), (203, 128, 10),
    (203, 225, 11), (203, 226, 12), (203, 132, 13), (203, 108, 14), (203, 213, 15),
    (203,  82, 16), (203,  72, 17), (203, 161, 18), (203, 127, 19), (203, 159, 20),
    (203,  38, 21), (203, 252, 22),
    (249, 151, 1), (249, 153, 2), (249, 154, 3),
    (250,  53, 1), (250,  54, 2),
    (251, 223, 1), (251, 231, 2), (251, 218, 3), (251, 126, 4)
) as v(analisis_id, componente_id, orden)
where not exists (
    select 1 from public.analisis_componentes c
    where c.analisis_id = v.analisis_id and c.componente_id = v.componente_id
);

-- El 217 ya era componente del 178: se mueve al final del perfil
update public.analisis_componentes
   set orden = 6
 where analisis_id = 178 and componente_id = 217;

-- ------------------------------------------------------------
-- 7. Ajustar secuencias (se insertaron ids explicitos)
-- ------------------------------------------------------------
select setval('public.catalogo_analisis_id_seq',
              coalesce((select max(id) from public.catalogo_analisis), 1));
select setval('public.analisis_campos_id_seq',
              coalesce((select max(id) from public.analisis_campos), 1));

commit;

-- Verificacion: debe dar estos numeros
--   analisis   = 242 (+ los de catalogo_extra.sql)
--   campos     = 453 + 16 de la BH (bh_manual.sql)
--   paneles    = 16
--   componentes= 65
--   precios    = 242 (base sucursal 1, copiados a las demas)


-- ------------------------------------------------------------
-- 3. BIOMETRIA HEMATICA (catalogo/bh_manual.sql)
-- ------------------------------------------------------------

-- ============================================================
-- BioMedin - Biometria hematica (BH): 16 campos armados a mano
-- Se corre DESPUES de catalogo_biomedin.sql
-- Metodo: CITOMETRIA HEMATICA AUTOMATIZADA
-- ============================================================

-- AVISO: Plaquetas: el Excel traia "150,000 - 40,000 /uL" (minimo mayor que el maximo,
-- AVISO: typo). CONFIRMADO por el usuario 2026-10-06: 150,000 - 450,000 /uL.
-- AVISO: La BH tiene 25 renglones en la columna de nombres pero solo 16 rangos: los otros 9 son titulos de seccion (FORMULA ROJA, INDICE ERITROCITARIOS, FORMULA BLANCA, CIFRAS ABSOLUTAS, FORMULA TROMBOCITICA) o renglones vacios.
-- AVISO: Los rangos vienen del Excel sin verificar por el laboratorio. Un rango mal puesto pinta resultados correctos como fuera de rango.

insert into public.analisis_campos
    (analisis_id, orden, nombre, unidad, referencia, metodo, tipo_dato, rango_min, rango_max)
select a.id, v.orden, v.nombre, v.unidad, v.referencia,
       'CITOMETRIA HEMATICA AUTOMATIZADA', 'numerico', v.rango_min, v.rango_max
from public.catalogo_analisis a, (values
    (1, 'ERITROCITOS', '/μL', '4,000,000 - 5,000,000 /μL', 4000000.0, 5000000.0),
    (2, 'HEMOGLOBINA', 'g/dL', '11 - 16 g/dL', 11.0, 16.0),
    (3, 'HEMATOCRITO', '%', '37 - 50 %', 37.0, 50.0),
    (4, 'CMHb (HEMOGLOBINA CORPUSCULAR MEDIA)', 'g/dL', '30 - 36 g/dL', 30.0, 36.0),
    (5, 'VGM (VOLUMEN GLOBULAR MEDIO)', 'fL', '82 - 100 fL', 82.0, 100.0),
    (6, 'HGM (HEMOGLOBINA GLOBULAR MEDIA)', 'pg', '27 - 32 pg', 27.0, 32.0),
    (7, 'RDW (INDICE DE DISTRIBUCION ERITROCITARIA)', '%', '11 - 15 %', 11.0, 15.0),
    (8, 'LEUCOCITOS TOTALES', '/μL', '5,000 - 10,000 /μL', 5000.0, 10000.0),
    (9, 'SEGMENTADOS', '%', '40 - 74 %', 40.0, 74.0),
    (10, 'BANDAS', '%', '0 - 4 %', 0.0, 4.0),
    (11, 'EOSINOFILOS', '%', '0 - 4 %', 0.0, 4.0),
    (12, 'BASOFILOS', '%', '0 - 3 %', 0.0, 3.0),
    (13, 'LINFOCITOS', '%', '10 - 45 %', 10.0, 45.0),
    (14, 'MONOCITOS', '%', '0 - 10 %', 0.0, 10.0),
    (15, 'PLAQUETAS (MET. AUTOMATIZADO)', '/μL', '150,000 - 450,000 /μL', 150000.0, 450000.0),
    (16, 'VPM (VOLUMEN PLAQUETARIO MEDIO)', 'fL', '7 - 11 fL', 7.0, 11.0)
) as v(orden, nombre, unidad, referencia, rango_min, rango_max)
where a.nombre = 'Biometria hematica (BH)';

select setval('public.analisis_campos_id_seq', coalesce((select max(id) from public.analisis_campos), 1));


-- ============================================================
-- VERIFICACION FINAL
-- Esperado:
--   sucursales            = 1
--   usuarios              = 2
--   pacientes             = 4
--   catalogo_analisis     = 252
--   analisis_campos       = 423  (407 del catalogo + 16 de la BH)
--   analisis_componentes  = 159
--   precios_sucursal      = 252 x (numero de sucursales)
--   ordenes               = 0
-- ============================================================
select 'sucursales'          as tabla, count(*) from public.sucursales
union all select 'usuarios',           count(*) from public.usuarios
union all select 'pacientes',          count(*) from public.pacientes
union all select 'catalogo_analisis',  count(*) from public.catalogo_analisis
union all select 'analisis_campos',    count(*) from public.analisis_campos
union all select 'analisis_componentes', count(*) from public.analisis_componentes
union all select 'precios_sucursal',   count(*) from public.precios_sucursal
order by 1;
