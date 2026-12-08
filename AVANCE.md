# ═══════════════════════════════════════════════════════════
# 📌 ESTADO (29 oct 2026)
# ═══════════════════════════════════════════════════════════
#
# ✅ VERIFICADO 29 oct: TARJETA DE DIAGNOSTICO DEL LOGIN
#    · Sintaxis de js/diagnostico.js, app.js y auth.js sin errores.
#    · Probado con credenciales invalidas, Supabase sin conexion y
#      configuracion faltante.
#    · El detalle se abre/cierra y "Copiar detalle" redacta secretos.
#    · La tarjeta solo aparece ante un error o al abrir la ayuda.
#
# ✅ HECHO 28 oct: TARJETA DE DIAGNOSTICO EN LOS DOS LOGINS
#    Recepcion (web) y Laboratorio (escritorio) muestran una tarjeta con
#    el estado del sistema y el ultimo error para saber por donde empezar.
#
#    · Recepcion: js/diagnostico.js prueba Supabase Auth
#      (/auth/v1/health), clasifica errores de credenciales, rol, red,
#      configuracion o consulta del perfil, y permite copiar el detalle.
#    · Escritorio: Infraestructura/DiagnosticoSistema.cs revisa App.config,
#      PostgreSQL, esquema y Supabase Auth; Login.cs lo pinta en una
#      tarjeta junto a las credenciales.
#    · Si el escritorio no puede leer App.config o conectar la BD, ya no
#      se cierra antes del login: abre la ventana y muestra el problema.
#    · La tarjeta nunca muestra contrasenas; el detalle es para soporte.
#
# ═══════════════════════════════════════════════════════════
#
# ✅ HECHO 28 oct: REDISENO DE LA APP DE ESCRITORIO
#    La app del laboratorio ya NO apila ventanas. Ahora es una sola
#    ventana con sidebar, barra superior y contenido que cambia:
#
#      Login -> Shell -> Ordenes -> orden + estudios + captura
#                     -> Pacientes (historial)
#                     -> Precios / Usuarios (solo admin)
#
#    · Editar paciente y PDF son paneles laterales (drawer), no modales.
#    · El "modo" (capturar/revisar/PDF) desaparecio del menu: se deduce
#      del estado del estudio.
#    · En el pie de captura quedan DOS acciones distintas, cada una con
#      confirmacion: "Guardar sin publicar" y "Guardar y verificar".
#    · Solo los estudios publicados se pueden descargar en PDF local.
#    · Atajos: / busca, Ctrl+S guarda borrador, Ctrl+Enter verifica,
#      Esc cierra panel/confirmacion.
#    · Probado a 150 % de escala de Windows.
#    · Las pantallas viejas (menu, seleccion de analisis, captura y
#      revision en ventanas aparte) ya se retiraron del proyecto.
#
#    Detalle completo, archivos y como probarlo:
#      laboratorio/AVANCE_ESCRITORIO.md
#
#    No se tocaron las reglas de Negocio ni el flujo de Recepcion: solo se
#    agrego el diagnostico y auth.js conserva el error real de la consulta
#    del perfil. Guardar, verificar, publicar, deskificar y estados siguen igual.
#
# ═══════════════════════════════════════════════════════════
#
# ⚠ CORRER ESTOS 5 SQL EN SUPABASE (SQL Editor) ANTES DE USAR NADA
#   La app de escritorio abre el login, pero no deja entrar sin 1 y 2
#   (faltan columnas).
#   3, 4 y 5 son de seguridad: sin ellos tu base queda ABIERTA a internet.
#     1) db/migracion_tipo_entrega.sql
#     2) db/migracion_impreso_detalle.sql
#     3) db/seguridad_pdf.sql                   (bucket de PDF: cierra escritura)
#     4) db/seguridad_tablas.sql                (las 13 tablas: el anonimo no ve nada)
#     5) db/migracion_publicar_automatico.sql   <-- EL PDF YA SE SUBE SOLO
#   Ademas falta crear un ADMIN: db/crear_admin.sql. YA NO hace falta para
#   publicar resultados (eso lo puede el laboratorista); solo queda para
#   *Gestion de Usuarios* y *Precios por sucursal*.
#   Los cinco son idempotentes (se pueden correr dos veces).
#   ⚠️ CORRER 3 Y 4 URGENTE: sin ellos, cualquier persona en internet
#      puede leer y borrar tus pacientes con la llave publica.
#
# ✅ HECHO 18 oct: EL PDF SE PUBLICA SOLO AL VERIFICAR
#    Verificar un analisis ya entrega el resultado a recepcion: la app
#    genera el PDF y lo sube ahi mismo. El boton "Publicar para
#    recepcion" dejo de ser un paso aparte. Ver la seccion de abajo.
#
# ✅ HECHO 15 oct: VISTA PREVIA antes de imprimir
#    El boton de la impresora del dashboard ya no manda directo a otra
#    pestana: abre un modal con el PDF adentro, los datos del paciente y
#    botones de Imprimir / Descargar / Abrir en otra pestana (esta ultima
#    NO marca como entregado). Se cierra con Esc o la X.
#
# ✅ HECHO HOY: "tipo de entrega" (digital / impresos / ambos)
#    · Columna nueva `ordenes.tipo_entrega`.
#    · Registro: seccion "Entrega de Resultados" (obligatoria).
#    · Dashboard: columna "Entrega" con badge + se puede buscar.
#    · Laboratorio: columna en ordenes pendientes, en los encabezados
#      y en el PDF de resultados.
#
# ✅ HECHO HOY: el DASHBOARD ya muestra las pruebas separadas
#    · El perfil (detalle padre) ya NO sale como fila. En su lugar
#      sale cada prueba, una fila con su estado propio.
#    · El badge de estado es POR PRUEBA, no por orden.
#    · Cada impresion marca SOLO esa prueba (`orden_detalles.impreso`).
#      La orden pasa a 'impreso' solo cuando se entregaron todas.
#    · El laboratorio desmarca "impreso" si vuelve a tocar el resultado.
#
# ❌ CANCELADO por el usuario (15 oct) - NO LO VOLVER A PROPONER
#
#   1) Nota / comprobante de VENTA imprimible (el perfil con su precio
#      unico y la lista de sus pruebas).
#      -> NO SE VA A HACER. Las notas de indicaciones de salubridad las
#         da el laboratorio A MANO en el mostrador, no en el sistema.
#
#   2) "Nota de pendientes" al final del PDF de resultados
#      ("Analisis pendientes: ..."), que pedia el plan original
#      (PLAN_RECEPCION.md linea 81).
#      -> NO SE VA A HACER. Con el PDF de una hoja por prueba ya no hace
#         falta: cada hoja es una prueba completa.
#
# 🟢 RECEPCION (web) QUEDO COMPLETA. Lo unico que faltaba era esto.
#

# ✅ LABORATORIO (WinForms) — RESUELTO 15 oct 2026
#    · "Seleccion de analisis": cada prueba hija se captura y
#      verifica por separado, el perfil sale apagado como agrupador.
#    · PDF: uno por PRUEBA (una hoja cada una).
#    · La orden llega a "verificado" cuando todas las hijas lo estan.
#    Detalle de lo que se encontro (la logica estaba invertida) en
#    `laboratorio/AVANCE_CATALOGO.md`, bloque de 15 oct 2026.
#
# COMO PROBARLO (con la orden BM-2026-0033, CHECK-UP diabetico):
#   1) App escritorio -> Ordenes pendientes -> BM-2026-0033
#   2) Seleccion de analisis: sale el perfil apagado
#      "(perfil: 4 pruebas)" y debajo BH, QS3, Hb glicosilada, EGO
#   3) Abrir CADA hija: se captura y se verifica por separado
#   4) Al terminar las 4, la orden debe quedar "verificado"
#   5) Generar PDF: salen las 4 pruebas (no el perfil), 4 hojas
# ═══════════════════════════════════════════════════════════

## EL PDF SE PUBLICA SOLO AL VERIFICAR (18 oct 2026)

### Que pasaba

Verificar un analisis **no** entregaba el resultado a recepcion. Eran
dos pasos distintos:

```
1) Revisar resultados -> "Verificar analisis"     (guarda y marca verificado)
2) Seleccion de PDF   -> "Publicar para recepcion" (sube el archivo)
```

Si no se hacia el paso 2, recepcion veia:

> *"Este analisis aun no tiene resultados PDF disponibles. Pide al
> laboratorio que lo publique."*

Lo grave: **el paso 2 no lo podia hacer nadie**. La pantalla se cerraba
sola si no eras admin (`SeleccionPdf.cs`), `Publicar` exigia admin
(`ExigirAdmin`), la politica del Storage exigia admin... **y no hay
ningun usuario con rol `admin` en el sistema** (`crear_admin.sql`
decia "NO HAY NINGUN USUARIO CON ROL 'admin'"). O sea, el PDF nunca
llego a recepcion.

### Que hace ahora

**Verificar ES el paso que lo entrega.** Al final de `btnVerificar_Click`
se genera el PDF y se sube, sin que el quimico haga nada mas:

```
Revisar resultados -> "Verificar analisis"
                          |
                          +-> se verifica  en la base
                          +-> se genera   el PDF (PdfSharp)
                          +-> se sube     a Supabase Storage
                          +-> se registra en public.pdfs
                          '-> "Analisis verificado. El resultado ya quedo
                              disponible para recepcion."
```

Recepcion **no cambio nada**: ya leia `public.pdfs` y abria el link.

### Si la subida falla

La verificacion **no se pierde**: ya quedo guardada en la base. Solo se
avisa con un aviso amarillo que dice que reintente desde
*Ordenes pendientes -> Seleccion de PDF*. Por eso a esa pantalla se le
suyo abrir al laboratorista (antes era solo para admins): es el
"reintentar a mano".

### La regla cambio: ya no solo el admin publica

Con el PDF publicandose al verificar, el que verifica es el
**laboratorista**. Si la politica siguiera pidiendo `rol = 'admin'`,
la subida se rebotaria siempre. Por eso:

| | Antes | Ahora |
|---|---|---|
| Puede publicar PDF | solo `admin` (y no hay ninguno) | `admin` **o** `laboratorio` |
| Ve "Seleccion de PDF" | solo `admin` | `admin` o `laboratorio` |
| Recepcion | nunca publica | sigue sin poder publicar |

> [!WARNING]
> **SIN CORRER `db/migracion_publicar_automatico.sql` NO FUNCIONA**: la
> politica vieja pide `admin` y la subida se rebota. El script crea la
> funcion `puede_publicar_pdf()` y reescribe las 3 politicas del bucket.

### Bug de paso: dos PDFs del mismo analisis

`public.pdfs` **no tenia** `unique (orden_detalle_id)`, pero recepcion
lo lee con `.maybeSingle()`. Si un analisis llegaba a tener 2 filas,
PostgREST responde con error y recepcion **no podia ver ninguno de los
dos**. La migracion borra el sobrante (deja el mas nuevo) y pone la
restriccion. `esquema.sql` ya la trae, asi que un reset no la pierde.
Ademas `pdfPorDetalle()` ahora pide el **ultimo** registro, por si
alguna vez se colara un duplicado.

### Archivos tocados
| Archivo | Que |
|---|---|
| `lab/Forms/RevisionResultados.cs` | Al verificar, publica el PDF (con relojito mientras sube) |
| `lab/Negocio/Servicios/PdfServicio.cs` | `ExigirAdmin` -> `ExigirPublicador` (admin o laboratorio) |
| `lab/Presentacion/Helpers/Sesion.cs` | NUEVO `PuedePublicar` |
| `lab/Forms/SeleccionPdf.cs` | Se abre al laboratorista (queda como reintento) |
| `lab/Forms/MenuPrincipal.cs` | El boton de PDF se ve tambien en laboratorista |
| `db/migracion_publicar_automatico.sql` | **NUEVO**: politicas del bucket + `unique` de `pdfs` |
| `db/seguridad_pdf.sql` | Actualizado (era la fuente de verdad de esas politicas) |
| `db/esquema.sql` | `uq_pdfs_orden_detalle` en `create table pdfs` |
| `js/supabase_client.js` | `pdfPorDetalle()` toma el ultimo registro |
| `js/app.js` | Mensaje de "aun no hay PDF" reescrito |

**Verificado:** `dotnet build` 0 errores · los 2 JS pasan `node --check`.

### COMO PROBARLO (falta, es el paso pendiente)

```
1) Correr en Supabase -> SQL Editor:
     db/migracion_publicar_automatico.sql
   Al final deben salir 0 pdfs_duplicados y, en la primera consulta,
   3 politicas "lab_*" (NO "admin_*").

2) App escritorio, entrar como LABORATORISTA (lab@biomedin.mx)
   -> Ordenes pendientes -> una orden -> capturar una prueba

3) Revisar resultados -> "Verificar analisis"
   - Si la subida va bien:  "Analisis verificado. El resultado ya
                             quedo disponible para recepcion."
   - Si algo falla:        aviso AMARILLO con el motivo (y el
                             resultado queda verificado igual)

4) Web -> Recepcion -> dashboard: esa fila debe salir "Para imprimir"
   y el boton de la impresora ABRE el PDF (ya no sale el aviso de
   "aun no tiene resultados PDF disponibles")

5) Probar el fallo: con la PC sin internet, verifica otra prueba.
   Debe salir el aviso amarillo. Al volver la conexion, entrar a
   Ordenes pendientes -> Seleccion de PDF -> "Publicar para
   recepcion" y revisar que ya abra en la web.
```

---


## PDF: NUEVO DISENO (18 oct 2026)

El PDF de resultados se rehizo **completo** para seguir el diseño que entrego
el laboratorio ("PDF de referencia.pdf" + "Logo_biomedin.png", en la raiz del
proyecto). Antes era un A4 con barras de color; ahora es el diseño de referencia.

### Que cambio

| | Antes | Ahora (diseño de referencia) |
|---|---|---|
| Página | A4 (595×842) | **Carta 8.5×11" (612×792)** |
| Encabezado | "LABORATORIO BIOMEDIN" en texto | **Logo real** centrado + telefonos |
| Datos del paciente | caja gris con 9 campos | **2 columnas sin caja**: PACIENTE / SEXO / DR.(A) / ENTREGA · EDAD / ORDEN / FECHA / HORA |
| Marco | barra teal por prueba | **rectángulo redondeado** que rodea todo |
| Título del estudio | barra teal con el estado | **caja redondeada** sobre el borde del marco |
| Tabla | 4 columnas con líneas y fondo | **ESTUDIO · RESULTADO · LIMITE DE REFERENCIA**, sin líneas de fila |
| Resultado | alineado a la derecha | **centrado y subrayado** (era el detalle que lo hacia ver profesional) |
| Fuera de rango | rojo + marca (L)/(H) | **rojo `*` mas grande**, como el diseño |
| Cifras absolutas | no existian | **se calculan** (ver abajo) |
| METODO | no salia | bloque al pie de la tabla |
| Firma | no habia | **bloque del profesional** abajo a la derecha |
| Pie | "Documento generado el…" | **"Pagina: N / M"** |
| QR de la referencia | — | **NO se pone** (decision del usuario) |
| CURP / "Verificado el… por" | salian | **ya no salen** (decision del usuario) |

> **Medido, no estimado.** Todas las constantes del generador salen de las
> coordenadas reales del PDF de referencia (marco en x=22, tabla en x=77.7,
> resultado centrado en x=341.2, paso de renglón 13.8 pt, etc.).

### Cifras absolutas

Se calculan solas: **leucocitos × porcentaje ÷ 100**, redondeado.
Aplica a los diferenciales de la formula blanca: SEGMENTADOS, BANDAS,
EOSINOFILOS, BASOFILOS, LINFOCITOS y MONOCITOS (lista en `CamposConAbsoluto`).

| Campo | % | Absoluto |
|---|---|---|
| SEGMENTADOS | 71 | **4,615** |
| BANDAS | 0 | **0** |
| LINFOCITOS | 23 | **1,495** |
| MONOCITOS | 6 | **390** |

Si no hay leucocitos capturado la columna se queda vacia (no se inventa nada).

### Lo que falta: la firma

El diseño trae una imagen de firma rubrica encima del bloque del profesional.
**Todavia no se ha entregado**, asi que el PDF sale sin ella (solo el texto
Q.F.B. / UNIVERSIDAD / CED. PROF.).

Para activarla: dejar el archivo como **`firma.png`** en la misma carpeta del
ejecutable (`LabLaboratorio.exe`). No hay que recompilar nada.

### PDFsharp no resuelve Lucida Fax ni Segoe UI

El diseño usa **Lucida Fax** (cuerpo) y **Segoe UI** (etiquetas). Esta maquina
las tiene instaladas en Windows, **pero PDFsharp 6 no las encuentra**:

```
InvalidOperationException: No appropriate font found for family name 'Lucida Fax'
```

Comprobado una por una: solo resuelve **Arial, Times New Roman, Verdana y
Lucida Console**. Por eso se usan **Times New Roman** (cuerpo, serif) y **Arial**
(etiquetas, sans), que es lo mas parecido disponible.

> Ojo al tocar `FuenteEtiqueta` / `FuenteCuerpo`: si se agrega una familia que
> PDFsharp no resuelve, cae en Helvetica y el PDF sale con otra tipografia sin
> avisar.

### Archivos tocados
| Archivo | Que |
|---|---|
| `lab/Negocio/Infraestructura/GeneradorPdfResultados.cs` | **reescrito completo** (461 → ~900 lineas) |
| `lab/Negocio/Recursos/Logo_biomedin.png` | **NUEVO**: el logo, embebido en el .exe |
| `lab/Negocio/LabLaboratorio.Negocio.csproj` | `<EmbeddedResource>` del logo |

**Verificado:** `dotnet build` 0 errores · BH de prueba **1 pagina Carta**
coincidiendo con el diseño (logo, marco, cifras absolutas 4,615/0/0/0/1,495/390,
RDW en rojo, METODO, firma, "Pagina 1 / 1") · caso de 3 pruebas con una de
30 campos → **3 paginas**, pies "1 / 3", "2 / 3", "3 / 3" y la firma **solo en la
ultima** · recurso del logo confirmado dentro del DLL.

**Pendiente:** ver el PDF desde la app con datos reales y mandar la firma.

---

## TIPO DE ENTREGA (15 oct 2026) — digital / impresos

Lo eligio recepcion al cobrar y le dice al laboratorio como se entrega
el resultado.

| Valor en BD | En pantalla |
|---|---|
| `digital` | Digital |
| `impresos` | Impresos |
| `digital_impresos` | Digital e impresos |

### ⚠ MIGRACION OBLIGATORIA (correr en Supabase -> SQL Editor)

```
Recepcion/db/migracion_tipo_entrega.sql
```

Agrega `ordenes.tipo_entrega varchar(20) default 'impresos'` con un CHECK
de los 3 valores. Es **idempotente** (si ya existe, no hace nada) y deja
las ordenes viejas en `impresos`. **Sin esto, la app de escritorio no
arranca**: el verificador de esquema avisa "falta columna
ordenes.tipo_entrega" y dice que archivo correr.

La columna **ya quedo incluida en `db/esquema.sql`**, asi que el reset
total (`drop_todo` -> `esquema` -> `datos`) ya la trae; el archivo de
migracion es solo para la base que esta en linea ahora.

### Archivos tocados
| Archivo | Que |
|---|---|
| `db/esquema.sql` | `tipo_entrega` en `create table ordenes` |
| `db/migracion_tipo_entrega.sql` | **NUEVO**: `alter table` para la base ya cargada |
| `index.html` | Seccion "Entrega de Resultados" + columna "Entrega" en el dashboard |
| `js/modelos/orden.js` | `tipo_entrega` en la clase, `mapearTipoEntrega()`, `textoTipoEntrega()`, `requiereImpresos`, `esDigital` |
| `js/app.js` | Lee/valida/limpia el campo, `entregaBadge()`, busqueda por entrega |
| `js/logica/registro.js` | `crearOrden()` guarda `tipo_entrega` |
| `js/logica/menu_Principal.js` | `datosParaTabla()` trae `tipoEntrega` |

### En el laboratorio (WinForms)

| Archivo | Que |
|---|---|
| `Datos/Entidades/Orden.cs` | `TipoEntrega` |
| `Datos/Contextos/LaboratorioContext.cs` | Mapea `tipo_entrega` |
| `Datos/ModelosLectura/OrdenResumen.cs` | `TipoEntrega` + `TipoEntregaTexto` |
| `Datos/Repositorios/OrdenRepositorio.cs` | Lo trae en las 2 consultas de ordenes y en el documento del PDF |
| `Datos/Conexion/VerificadorEsquema.cs` | Exige `ordenes.tipo_entrega` (avisa claro si falta) |
| `Forms/OrdenesPendientes.cs` | Columna "Entrega" |
| `Forms/SeleccionAnalisis.cs`, `Forms/SeleccionPdf.cs` | "Entrega: ..." en el encabezado |
| `Negocio/.../GeneradorPdfResultados.cs` | "Entrega de resultados" en el PDF |

**Verificado:** `dotnet build` 0 errores · PDF de prueba 4 páginas OK ·
los 4 JS pasan `node --check` · la migración se probó en una transacción
con rollback (crea la columna, el CHECK acepta los 3 valores y rechaza
'fax', y la base quedo igual).

---

## DASHBOARD: una fila por PRUEBA + "impreso" por prueba (15 oct 2026)

### 1. El perfil ya no sale como fila
`datosParaTabla` arma un `Set` con los ids de los detalles que son **padre**
de alguna prueba y los salta de la tabla. Con la orden BM-2026-0033
(CHECK-UP diabetico) el dashboard pasó de esto:

```
BM-2026-0033 | CHECK-UP diabetico (BH,QS3,Hb glic, EGO)   <- perfil
BM-2026-0033 | Biometria hematica (BH)
BM-2026-0033 | QS3(glu,urea, craet)
BM-2026-0033 | Hemoglobina glicosilada
BM-2026-0033 | Examen general de orina (EGO)
```

a esto:

```
BM-2026-0033 | Biometria hematica (BH)          | Procesando
BM-2026-0033 | QS3(glu,urea, craet)             | Pendiente
BM-2026-0033 | Hemoglobina glicosilada          | Procesando
BM-2026-0033 | Examen general de orina (EGO)    | Procesando
```

> **Trampa evitada:** un detalle solo se esconde si **de verdad tiene
> pruebas hijas**. Un perfil que se guardo sin desglosar (el bug viejo del
> catalogo de componentes) NO entra en el Set, asi que su fila se sigue
> viendo. Nunca se pierde una orden de la tabla.

### 2. "Impreso" ahora es por PRUEBA (⚠ requiere migración)
Antes, imprimir 1 resultado marcaba **toda la orden** como 'impreso', y
todas las filas de un perfil salian "Impreso" aunque faltaran 3 por dar.

```
Recepcion/db/migracion_impreso_detalle.sql
```
Agrega `orden_detalles.impreso boolean` y `orden_detalles.impreso_en timestamptz`.

Reglas:
- Al imprimir/descargar una prueba se marca **esa** prueba.
- La orden pasa a `impreso` solo cuando **todas** sus pruebas se entregaron
  (`recalcularEstadoImpresion`); si le falta una, se devuelve al estado real
  (`verificado` / `parcial`).
- Si el laboratorio vuelve a capturar ese resultado, se **desmarca** el
  `impreso`: lo entregado quedo obsoleto y hay que darlo de nuevo.

### Archivos tocados
| Archivo | Que |
|---|---|
| `db/esquema.sql` | `impreso` / `impreso_en` en `create table orden_detalles` |
| `db/migracion_impreso_detalle.sql` | **NUEVO**: `alter table` para la base en linea |
| `js/supabase_client.js` | `actualizarImpresoDetalle(id)` |
| `js/logica/menu_Principal.js` | `pruebasDeOrden()`, filtro de perfiles, `impreso` en las filas, `recalcularEstadoImpresion()` |
| `js/app.js` | `estadoBadge()` por prueba, `marcarImpresoPorDetalle()` |
| `lab/Datos/Entidades/OrdenDetalle.cs` | `Impreso`, `ImpresoEn` |
| `lab/Datos/Contextos/LaboratorioContext.cs` | Mapea las 2 columnas |
| `lab/Datos/Conexion/VerificadorEsquema.cs` | Las exige (avisa claro si faltan) |
| `lab/Datos/Repositorios/ResultadoRepositorio.cs` | Desmarca `impreso` al recapturar |
| `lab/Forms/SeleccionPdf.cs` | Muestra "entregado dd/MM/aaaa" |

**Verificado:** `dotnet build` 0 errores · todos los JS pasan `node --check` ·
la migración probada en transacción con rollback (crea las 2 columnas,
funciona al correrla 2 veces, marcar 1 de 4 pruebas deja la orden en
`procesando` y **no** en `impreso`, y la base quedó igual).



## PERFILES: se capturan por separado (12 oct 2026)

Un perfil/check-up es un análisis que agrupa varias pruebas
(`analisis_componentes`: 13 paneles, 65 componentes). Antes se cobraba como
**un solo detalle**, asi que el laboratorio lo capturaba como una sola prueba.
Ahora el perfil se guarda como **1 detalle padre (con el precio) + N detalles
hijos (precio 0)**, y cada hijo se captura y verifica por separado.

```
orden BM-2026-0001  detalle #1  Perfil Rutina (BH, QS6 y EGO)   $480  <- padre
                      detalle #2  Biometria hematica (BH)       $0   <- hijo
                      detalle #3  QS6(QS4, col y trig)         $0   <- hijo
                      detalle #4  Examen general de orina      $0   <- hijo
```

### BUG: no se creaba la orden (corregido 12 oct 2026)
**Sintoma:** al cobrar, la orden no se guardaba y no aparecia ningun aviso.
**Causa 1:** `guardarOrden()` en `app.js` tenia `try/finally` **sin `catch`**:
si `negocio.crearOrden()` lanzaba una excepcion, el error se perdia en
silencio y la orden no se guardaba sin avisar nada.
**Causa 2:** en `crearOrden` se usaba `var { data, error } = await ...` para
los detalles; se cambio a `const resPadres = await ...` (mas robusto).
**Correcciones:**
- `app.js`: se agrego `catch` que registra en consola y muestra el aviso.
- `app.js`: valida `!resOrden || resOrden.error`.
- `logica/registro.js`: `const` en vez de `var` con destructuring; proteccion
  si `orden.componentes` es null; aviso en consola si un perfil no se expandio.
- `modelos/orden.js`: `esPerfil()`, `componentesDe()` y los metodos de
  conflicto ya no rompen si `componentes` es undefined.

**Verificado end-to-end contra Supabase:** orden `BM-2026-0028` creada con
Perfil Rutina -> 1 PADRE ($480) + 3 HIJOS ($0, ligados por
`detalle_padre_id`). Pago registrado. Limpieza OK.

### BUG: los perfiles no se expandian con CHECK-UP (corregido 12 oct 2026)
**Sintoma:** el Perfil Rutina si funcionaba (probado en la prueba), pero con
los CHECK-UP no aparecia el desglose ni la alerta de prueba repetida.
**Causa:** error de PostgREST en `todosLosComponentes()`:
`analisis_componentes` tiene **DOS llaves foráneas** hacia
`catalogo_analisis` (`fk_comp_analisis` y `fk_comp_componente`). Al pedir el
embed `componente:catalogo_analisis(...)` sin nombrar la relacion, Supabase
responde **HTTP 300 "more than one relationship was found"** y NO devuelve
filas. Como `perfilesCatalogo` quedaba vacio:
- el carrito no mostraba "Incluye N pruebas"
- `conflictoSiYaEstaIncluida()` no encontraba nada -> sin alerta
- la orden se guardaba como un solo analisis (sin hijos)

**Correccion:** nombrar la relacion en el embed:
`componente:catalogo_analisis!fk_comp_componente(id, nombre)`.
Aplicado en `todosLosComponentes()` y `componentesDeAnalisis()`.

**Verificado:** 65 filas, 13 paneles, nombres correctos.
- CHECK-UP diabetico (75) -> 4 pruebas ✅
- Al agregar la BH con el CHECK-UP en el carrito -> **avisa** ✅
- 6 paneles incluyen la BH (75, 76, 77, 180, 184, 189) -> el 2do avisa ✅
- QS28 (202) -> 18 componentes, $900 ✅

Tambien se agrego log en consola (`Perfiles cargados: N`) para detectar
rapido si el catalogo viene vacio.

### BUG REAL: los perfiles nunca se cargaban (corregido 13 oct 2026)
**Sintoma:** al agregar un CHECK-UP (o cualquier perfil) no aparecia
"Incluye N pruebas", ni la alerta de prueba repetida, y la orden se
guardaba como un solo analisis. El aviso en consola decia:
*"hay un perfil en el carrito pero el catalogo de componentes no estaba
cargado"*.

**CAUSA RAIZ (esta era la de verdad):** la llamada a `cargarPerfilesCatalogo()`
se habia agregado **unicamente en `cambiarSucursal()`**, no en
`showScreen('registro')` que es la ruta real al entrar a la pantalla.
Al abrir Registro de forma normal, `perfilesCatalogo` nunca se llenaba.

**Correccion:** se creo `prepararRegistro()` en `app.js` que hace todo
(iniciarOrdenActual + cargarCatalogoRegistro + cargarPerfilesCatalogo +
aplicarPerfilesAOrden + pintarCarrito). Las 3 rutas que abren la pantalla
usan esa misma funcion:
- `showScreen('registro')`
- `cambiarSucursal()` (admin cambia de sucursal)
- `limpiarRegistro()` (despues de cobrar)

**Como se confirmo:** el propio aviso del navegador delata el problema
("el catalogo de componentes no estaba cargado"). Antes de probar el
embed con `!fk_comp_componente` se verifico que la consulta SI funciona
autenticado (65 filas, 13 paneles), o sea que el fallo era de JS, no de
Supabase. Ademas `applyPerfilesAOrden` ahora repinta el carrito al
terminar la carga.

**Verificado simulando el navegador (sesion real de amartinez@biomedin.mx):**
- Perfiles cargados: 13
- CHECK-UP diabetico -> 4 pruebas (BH, QS3, Hb glicosilada, EGO) OK
- Agregar BH con el CHECK-UP en el carrito -> AVISA OK
- Caso inverso (EGO suelto + perfil) -> AVISA OK

### Cambios en Recepcion (web)
| Archivo | Que |
|---|---|
| `js/supabase_client.js` | `todosLosComponentes()`: lee `analisis_componentes` (16 paneles) |
| `js/modelos/orden.js` | Clase `ComponentesDePerfiles` + `detallesParaInsertar()` (padre + hijos) + `conflictoSiYaEstaIncluida()` + `conflictoSiPerfilRepitePruebas()` |
| `js/logica/registro.js` | `crearOrden()` inserta padres, recibe sus ids y luego inserta los hijos con `detalle_padre_id` |
| `js/app.js` | `cargarPerfilesCatalogo()`, `aplicarPerfilesAOrden()`, aviso de duplicados, carrito con "Incluye N pruebas" |
| `index.html` | Carrito con 3 columnas (agrega columna Precio) |
| `js/app.js` | **NUEVO** `escaparHtml()` |

### Avisos agregados
- Agregar una prueba que **ya viene en un perfil** del carrito -> avisa.
- Agregar un perfil que **ya incluye una prueba** suelta del carrito ->
  ofrece quitar la duplicada.

### App escritorio
`Datos/Repositorios/OrdenRepositorio.cs`:
- `CalcularEstadoOrden(estados, detalleIds, padrePorDetalle)`: el estado de
  la orden se calcula sobre las pruebas reales (hijos + sueltos), **sin
  contar el panel**, para que la orden pueda llegar a "verificado".
- `DerivarEstadoPanel()`: el panel refleja el avance de sus hijos.

**Probado:** 9 casos de estado de orden + 5 casos de estado de panel, todos OK.
**Decision:** solo componentes de primer nivel (los directos del panel).

# ── HISTORIAL (resumen por fecha, lo de hoy esta arriba) ──

> **12-13 oct 2026:** la app de escritorio del laboratorio
> (`C:\Proyecto_BioMedin\laboratorio`) arranco a funcionar de punta a punta:
> login → órdenes → captura → verificación → PDF. Se resolvieron 3 bloqueos
> (deadlock del login, fechas UTC, grillas sin columnas).
> Los perfiles (CHECK-UP, etc.) empezaron a cobrarse como perfil pero a
> capturarse como pruebas individuales: se resolvieron 4 problemas (orden que
> no se guardaba, embed de PostgREST, y el catálogo de perfiles que nunca se
> cargaba al abrir la pantalla).
> Ver `laboratorio/AVANCE_CATALOGO.md` para el detalle.
>
> **15 oct 2026:** se termino el modulo. Ver el bloque de arriba.
>
> **18 oct 2026:** el PDF se publica solo al verificar y se rehizo el
> diseno del PDF de resultados.
>
> **28 oct 2026:** rediseno de la app de escritorio a una sola ventana
> (shell + sidebar + drawers). Se retiraron las pantallas viejas apiladas.
> Ver `laboratorio/AVANCE_ESCRITORIO.md`.

## Base de datos (6 oct 2026) — se recreó desde cero

Toda la base se reseteó (era solo datos ficticios del seed). Se crea con
**3 archivos** en `Recepcion/db/` (RESET TOTAL):

```
1. db/drop_todo.sql   borra TODO el esquema public (tablas, secuencias, trigger, policies)
2. db/esquema.sql     crea las 13 tablas + trigger de número de orden + RLS + políticas + grants
3. db/datos.sql       1 sucursal + 2 usuarios + 4 pacientes + catálogo real (242 análisis, 469 campos, 65 componentes, 242 precios) + BH
```

Orden de ejecución en Supabase → SQL Editor: **drop_todo → esquema → datos**.

> **OJO: esos 3 son solo para el reset total.** Para la base que ya esta
> en linea se usan las **migraciones** de acontinuacion, que no borran nada:
>
> | Migración (15 oct) | Qué agrega |
> |---|---|
> | `db/migracion_tipo_entrega.sql` | `ordenes.tipo_entrega` |
> | `db/migracion_impreso_detalle.sql` | `orden_detalles.impreso`, `orden_detalles.impreso_en` |
> | `db/seguridad_pdf.sql` | Cierra el bucket de PDF (ver sección de seguridad) |
> | `db/crear_admin.sql` | Promueve o crea el usuario ADMIN (hoy no hay ninguno) |
>
> `esquema.sql` **ya incluye** las columnas nuevas, asi que un reset futuro
> no necesita las migraciones.

- `datos.sql` es **generado** por `laboratorio/catalogo/generar_datos.py`.
- El esquema nuevo ya incluye las columnas que usa la app de laboratorio
  (`analisis_componentes`, `orden_detalles.detalle_padre_id/verificado_por_id`,
  `catalogo_analisis.nombre_reporte/ayuno_horas/preparacion`,
  `analisis_campos.orden/referencia/metodo/tipo_dato/valor_esperado`).
- **Eliminados** (obsoletos): `db/schema.sql`, `db/seed.sql`,
  `db/rls_politicas.sql`, `db/rls_pdfs.sql`.
- Verificado en un esquema temporal contra Supabase real: catálogo = 242, campos = 469,
  componentes = 65, precios = 242. Sin órdenes ni resultados iniciales.
- El login web sigue usando **Supabase Auth** (`auth.users`) + el perfil de la
  tabla `usuarios` por email; `drop_todo` no toca `auth.users`.
- **Cargado y verificado** contra `public`: 242 / 469 / 65 / 242. Sin órdenes.

## Conexión directa a Postgres: usar el pooler IPv4 (6 oct 2026)

**Sintoma:** la app de laboratorio marcaba error de conexión.

**Causa:** esta red no tiene IPv6 y `db.<ref>.supabase.co` **solo resuelve
IPv6** (AAAA). El DNS local además devolvía NXDOMAIN para ese nombre.

**Solución:** pooler compartido **Supavisor en modo sesión (IPv4)**, región
`us-east-1`, usuario `postgres.<project_ref>`:

```
Host=aws-0-us-east-1.pooler.supabase.com  Port=5432
Username=postgres.asrsxirjvyqftcjiyztx    (NO "postgres")
```

- Aplicado en `laboratorio/LabLaboratorio.Presentacion/App.config`.
- Aplicado en `Recepcion/config/.env` (`DATABASE_URL`).
- Modo **sesión** (5432) y no transaccional (6543) porque soporta prepared
  statements, que usa Npgsql/EF.
- Si la red llega a tener IPv6 se puede volver al host directo; el pooler
  funciona en ambos casos.

---

## Estado actual del código

### Arquitectura JS (frontend SPA, scripts clásicos, sin módulos ES6)

Orden de carga en `index.html`:

```
js/supabase_client.js     → define supabaseClient + db (capa de datos)
js/auth.js                → define auth (login/logout/perfil)
js/modelos/analisis.js    → clase Analisis (modelo de catálogo)
js/modelos/paciente.js    → clase Paciente (modelo de paciente)
js/modelos/orden.js       → clase Orden (modelo de orden con carrito y pagos)
js/logica/comun.js        → negocioComun (constantes, pagos, notificaciones)
js/logica/analisis.js     → negocioAnalisis (catálogo)
js/logica/registro.js     → negocioRegistro (pacientes, perfiles, crearOrden)
js/logica/menu_Principal.js → negocioDashboard (órdenes, estados, datosParaTabla)
js/logica_negocio.js      → ENSAMBLADOR: Object.assign → `negocio`
js/app.js                 → funciones de UI (showScreen, iniciarSesion, cerrarSesion)
```

### Decisiones tomadas
- `logica_negocio.js` era un monolito → se partió en `js/logica/*.js` por pantalla.
- API pública única: `negocio.operacion()`. Los `this.` internos funcionan porque Object.assign combina todo en un solo objeto.
- Se ELIMINÓ la lógica del laboratorista: `guardarResultados`, `verificarAnalisis`, `resultadosDeDetalle`, `notificarResultadoVerificado` (no la usa el módulo recepción).
- `db` en supabase_client.js conserva funciones de laboratorio sin usar (inofensivas, capa de datos).

### Login (funcional)
- `auth.login()` → supabase signIn + perfil de tabla `usuarios` por email → guarda `bm_perfil` en localStorage.
- `iniciarSesion()` en app.js conecta el formulario (#user, #password).

## Conceptos que el usuario está aprendiendo
- async/await, Promises, eventos (onsubmit/onclick), separación de archivos por ámbito global.
- **POO con clases**: Paciente, Analisis, Orden (16 ago 2026).

### Clases implementadas (16 ago 2026)

**`Analisis`** (`js/modelos/analisis.js`):
- Propiedades: `id`, `nombre`, `precio`, `tipo`, `tiempo_estimado`, `activo`
- Métodos: `precioFormateado` (getter), `static buscar(lista, termino)`, `static cargarCatalogo()`, `static desdeSupabase(row)`, `toJSON()`

**`Paciente`** (`js/modelos/paciente.js`):
- Propiedades: `id`, `nombre`, `apellidos`, `telefono`, `fecha_nacimiento`, `sexo`, `sucursal_id`
- Sin `curp` (no se pide en el formulario)
- Métodos: `nombreCompleto` (getter), `sexoTexto` (getter), `calcularEdad()`, `validar()`, `static mapearSexo(texto)`, `static desdeSupabase(row)`, `toJSON()`

**`Orden`** (`js/modelos/orden.js`):
- Propiedades: `id`, `numero_orden`, `paciente` (instancia Paciente), `doctor`, `observaciones`, **`tipo_entrega`**, `estado`, `total`, `sucursal_id`, `usuario_recepcion_id`
- Carrito: `analisis[]` (array de Analisis), `pagos[]`, `componentes` (`ComponentesDePerfiles`: qué perfiles hay y qué incluyen)
- Pagos: `agregarPago()`, `totalPagado` (getter), `saldo` (getter), `estaPagada` (getter), `static mapearMetodoPago(texto)`, `pagosParaInsertar` (getter)
- Entrega (15 oct): `static mapearTipoEntrega(texto)`, `static textoTipoEntrega(codigo)`, `tipoEntregaTexto` (getter), `requiereImpresos` (getter), `esDigital` (getter)
- Perfiles: `esPerfil(id)`, `componentesDe(id)`, `conflictoSiYaEstaIncluida(a)`, `conflictoSiPerfilRepitePruebas(a)`, `detallesParaInsertar()` (padre + hijos)
- Resto: `agregarAnalisis()`, `quitarAnalisis()`, `tieneAnalisis()`, `totalFormateado` (getter), `resumenEstados` (getter), `validar()`, `toJSON()`, `analisisIds` (getter), `static desdeSupabase()`

### Flujo POO del registro
```
app.js lee DOM → new Paciente({...}) → paciente.validar()
                → new Orden({sucursal_id, usuario_recepcion_id})
                → ordenActual.agregarAnalisis(new Analisis({...}))
                → ordenActual.agregarPago({monto, metodo_pago})
                → ordenActual.validar()
                → negocio.crearOrden(ordenActual, perfil)  // recibe la instancia
```

## Estado del dashboard
1. ✅ Tabla de órdenes dinámica (`negocioDashboard.datosParaTabla` + `pintarTablaDashboard` en app.js).
   - Consulta por lotes: `db.detallesDeOrdenes(ids)` y `db.pagosDeOrdenes(ids)`.
   - **Una fila por PRUEBA** (15 oct): los perfiles ya no salen como fila, solo sus pruebas.
   - El saldo = `orden.total - sum(pagos)`.
2. ✅ Botón **impresora** y botón **descargar** → abren la **vista previa**
   (`abrirVistaPrevia()`, modal `#modal-vista-previa`). Desde ahí:
   Imprimir / Descargar (sí marcan) o "Abrir en otra pestaña" (no marca).
   - `marcarImpresoPorDetalle(detalleId)` marca **esa prueba** (`impreso`),
     no la orden entera; `negocioDashboard.recalcularEstadoImpresion(ordenId)`
     pone la orden en 'impreso' solo cuando se entregaron todas.
   - `marcarPagado(btn)` → inserta pago por el saldo restante (metodo 'efectivo').
   - `entregaBadge(tipoEntrega)` → columna Entrega (violeta/gris/ámbar).
3. ✅ Buscador `#search-dashboard` → `filtrarDashboard()` (filtro en memoria
   sobre `filasDashboard`; busca por paciente, estudio, doctor, **entrega** y #orden).
4. ✅ Paginación: `pintarTablaDashboard()` pinta 20 filas por página sobre
   `filasDashboardActuales`; controles `#pagin-primera/#pagin-anterior/#pagin-info/#pagin-siguiente/#pagin-ultima`
   con `pintarPaginacion()`. `filtrarDashboard()` reinicia a página 1.
5. ✅ Perfil real en el header: `aplicarPerfil()` rellena `lbl-usuario-*` y `lbl-sucursal-*` en las 3 pantallas.
   - `showScreen('dashboard')` recarga la tabla automáticamente.
   - En `DOMContentLoaded`, si hay sesión activa entra directo al dashboard.

## Otras pantallas (estado)
- **Registro** (16 ago 2026):
  - ✅ `calcularEdad()` → usa `Paciente.calcularEdad()` (edad en años/meses/días + `edad-anios` oculto).
  - ✅ Búsqueda de análisis → usa `Analisis.buscar()` + `Analisis.cargarCatalogo()`.
  - ✅ Carrito → usa `ordenActual.agregarAnalisis()`/`ordenActual.quitarAnalisis()`/`pintarCarrito()`.
  - ✅ `guardarOrden()` → construye `new Paciente({...})` + `new Orden({...})`, registra paciente en BD, luego llama `negocio.crearOrden(ordenActual, perfil)`.
  - ✅ **Validaciones** → `Paciente.validar()` y `ordenActual.validar()` (nombre/apellidos solo letras, fecha de nacimiento obligatoria, teléfono 10 dígitos, sexo obligatorio).
    - `mostrarAviso(tipo, mensaje)` en app.js: ventana flotante `#toast-container` en la esquina superior derecha. Rojo para advertencias (se cierra con la X) y verde para éxito (se oculta a los 4s).
    - Todos los `alert()` de la app usan esa ventana flotante; el `confirm()` de pruebas duplicadas sigue siendo un diálogo nativo.
    - Ventana flotante `#modal-confirmar`: al pulsar Guardar, `confirmarGuardar()` valida; si todo está bien muestra el modal.
  - ✅ **Abono/Pago** tipo POS: columna `abono` en `pagos` (default 0 = pago exacto; >0 = abono). Solo UN pago por orden.
    - Sección **Pago**: `#total-a-pagar` (suma del carrito via `ordenActual.total`), `#tipo-pago`, `#monto-recibido`. En vivo: cambio/saldo pendiente.
    - `pintarPago()` recalcula en vivo desde `ordenActual.total`.
    - `guardarOrden()` arma un solo pago via `ordenActual.agregarPago()`.
    - Dashboard saldo = `total - Σ pagos.monto`.
- **Análisis clínicos**: ✅ catálogo dinámico (desde set 2026).
  `cargarCatalogoAnalisisScreen()` + `pintarTablaAnalisis()` + `filtrarAnalisis()`,
  con paginación propia (`cambiarPaginaAnalisis`) y buscador `#search-analisis`.
- **logout**: `cerrarSesion()` en app.js ya está.

---

## VISTA PREVIA DEL RESULTADO (15 oct 2026)

Antes el boton de la impresora mandaba directo a otra pestaña con
`window.open(url)`. Ahora abre un modal con el PDF adentro para revisarlo
antes de imprimirlo.

```
┌──────────────────────────────────────────────────────┐
│ Biometria hematica (BH)                           ✕  │
│ Miguel Angel Canche Pérez · 15-10-26 · Orden #33    │
├──────────────────────────────────────────────────────┤
│                                                      │
│                [ el PDF se ve aquí ]                 │
│                                                      │
├──────────────────────────────────────────────────────┤
│ Al imprimir o descargar, queda como entregada.      │
│ [Abrir en otra pestaña] [Descargar] [ 🖨 Imprimir ] │
└──────────────────────────────────────────────────────┘
```

| Pieza | Que hace |
|---|---|
| `index.html` | Modal `#modal-vista-previa` (iframe `#vp-iframe`, titulo, datos, 3 botones) |
| `app.js` `vistaPrevia` | Guarda `{ detalleId, url, nombre }` del resultado abierto |
| `abrirVistaPrevia(detalleId)` | Busca el PDF en `public.pdfs`, saca la URL publica y abre el modal |
| `imprimirPDF` / `descargarPDF` | Ahora **las dos** abren la vista previa |
| `imprimirDesdeVistaPrevia()` | Abre el PDF en su pestaña y marca la prueba como entregada |
| `descargarDesdeVistaPrevia()` | Baja el archivo y marca la prueba como entregada |
| `abrirPdfEnPestana()` | Solo mira: **no** marca nada |
| `cerrarVistaPrevia()` | Cierra y limpia el iframe |
| Tecla `Esc` | Cierra la vista previa |

> **Por que "Imprimir" abre otra pestaña y no llama a `print()`:** el PDF
> vive en Supabase (otro dominio), asi que el navegador no deja llamar
> `iframe.contentWindow.print()` por seguridad. La pestaña propia del PDF
> es donde el visor trae el boton de imprimir.

Si el laboratorio todavia no publico ese resultado, avisa:
*"Este analisis aun no tiene resultados PDF disponibles. Pide al laboratorio
que lo publique."*

---

## SEGURIDAD DEL BUCKET DE PDF (15 oct 2026)

### El problema que se encontro
La base tenia esta politica:

```
dev_all_storage | ALL | role: public | using (true)
```

Traduccion: **cualquier persona que abriera la pagina web de Recepcion
podia subir, reemplazar y BORRAR los resultados de los pacientes**, porque
la llave publica de Supabase esta escrita en el codigo HTML de la pagina
(es publica por definicion). Lo mismo con `dev_all_pdfs` en la tabla
`public.pdfs`: cualquiera podia borrar el registro de que PDF se publico.

### La correccion (`db/seguridad_pdf.sql`)

| Accion | Antes | Ahora |
|---|---|---|
| **Ver** el PDF | cualquiera | cualquiera (el bucket es publico, por eso `getPublicUrl` sigue sirviendo) |
| **Subir / reemplazar / borrar** el PDF | cualquiera | **solo un admin con sesion iniciada** |
| **Leer** `public.pdfs` | cualquiera | solo sesion iniciada |
| **Borrar** filas de `public.pdfs` | cualquiera | ya no se puede por API (el laboratorio escribe por su conexion a Postgres, que es dueno de la tabla) |

La politica nueva valida contra la propia tabla del sistema:

```sql
and public.es_admin_activo(auth.jwt() ->> 'email')
```

que es la funcion `public.es_admin_activo(correo)`: devuelve true si ese
correo existe en `public.usuarios`, esta `activo` y su `rol` es `'admin'`.

### La llave de servicio ya no hace falta para publicar
El `SupabaseServiceRoleKey` de `App.config` **ya no se usa para subir PDF**.
La app ahora sube con el **token de sesion** del usuario que esta entrando:

| | Antes | Ahora |
|---|---|---|
| `apikey` | service_role | anon (la de siempre) |
| `Authorization` | service_role (llave maestra) | token del usuario (expira) |

Asi no hay ninguna llave maestra guardada en el disco. El service role se
queda usandose **solo** para la pantalla *Gestion de Usuarios* (crear cuentas
en Supabase Auth), que sigue avisando si falta.

### OJO: no hay ningun usuario con rol 'admin'
```
amartinez@biomedin.mx   recepcion     si existe en Auth  (web)
lab@biomedin.mx         laboratorio  si existe en Auth  (escritorio)
bernabe11@biomedin.mx   laboratorio  NO existe en Auth  (no puede entrar)
```
Sin admin no se puede abrir *Seleccion de PDF* ni publicar nada. Se resuelve
con `db/crear_admin.sql` (Opcion A = promover `lab@biomedin.mx`; Opcion B =
crear una cuenta nueva en el dashboard + el insert).

### Las 13 tablas tambien estaban abiertas (cerrado el 15 oct)
Lo mismo pasaba con las tablas: todas tenian `dev_all_* for all to public`.
Comprobado con la sola llave publica desde esta maquina:

```
pacientes     -> HTTP 200, leyo 27 filas      ordenes  -> HTTP 200, 20 filas
usuarios      -> HTTP 200, leyo  3 filas      precios  -> HTTP 200, 242 filas
DELETE        -> HTTP 204 (permitido)
```

O sea: **nombres, telefonos, fechas de nacimiento, doctores, ordenes y los
hash de contrasena de los usuarios, a disposicion de cualquiera**, y con
permiso de borrarlos. Con `db/seguridad_tablas.sql`:

| | Antes | Ahora |
|---|---|---|
| `anon` (llave publica de la web) | lee y borra TODO | **sin permisos**, ni llega a las tablas |
| `authenticated` (con sesion) | todo | **solo lo que la web usa, tabla por tabla** |
| app de escritorio (dueño de las tablas) | todo | igual: **no le aplica RLS** |

Lo que la web si puede hacer (verificado una por una): leer sucursales,
usuarios, catalogo, precios, campos, componentes, pacientes, ordenes,
detalles, pagos y pdfs; e insertar pacientes, ordenes, detalles y pagos, y
actualizar pacientes, ordenes, detalles y notificaciones.

Lo que ya **no** puede desde la web: crear usuarios, escribir resultados
(esos solo los pone la app de escritorio), ni nada como anonimo.

`esquema.sql` ya quedo con estas politicas, asi que un reset futuro sale
seguro de origen.

---

## COMO PROBAR TODO (de punta a punta)

1. Correr los 5 SQL (ver el bloque de arriba). El admin ya solo hace
   falta para *Gestion de Usuarios* y *Precios por sucursal*.
2. App de escritorio, entrar -> Ordenes pendientes -> BM-2026-0033
3. Seleccion de analisis: el perfil sale apagado "(perfil: 4 pruebas)" y
   debajo sus 4 pruebas. Abrir y capturar CADA una
4. Revisar resultados -> verificar una por una. **Al verificar, el PDF
   se sube solo a Supabase** (no hay que hacer nada mas)
5. Al terminar las 4, la orden debe quedar **verificado**
6. "Seleccion de PDF" ya no hace falta para publicar. Sirve para generar
   una copia local y para REINTENTAR una subida que haya fallado
7. Web -> Recepcion -> dashboard: 4 filas, cada una "Para imprimir",
   columna Entrega, columna Doctor
8. Boton de la impresora -> **vista previa** -> Imprimir
9. La fila pasa a **Impreso**; cuando las 4 esten, la orden pasa a 'impreso'

---

## ARCHIVOS DEL MODULO

```
Recepcion/
├─ index.html                    pantallas + modales (confirmar, vista previa)
├─ css/styles.css
├─ config/.env                   SUPABASE_URL, ANON_KEY, DATABASE_URL
├─ js/
│  ├─ config.js                  colores de marca de Tailwind
│  ├─ supabase_client.js         capa de datos (db.*) contra Supabase
│  ├─ auth.js                    login / perfil / sesion
│  ├─ modelos/analisis.js        clase Analisis
│  ├─ modelos/paciente.js        clase Paciente
│  ├─ modelos/orden.js           clase Orden + ComponentesDePerfiles
│  ├─ logica/comun.js            pagos, notificaciones
│  ├─ logica/analisis.js         catalogo
│  ├─ logica/registro.js         pacientes, perfiles, crearOrden
│  ├─ logica/menu_Principal.js   ordenes, estados, tabla del dashboard
│  ├─ logica_negocio.js          ensamblador (Object.assign -> `negocio`)
│  └─ app.js                     toda la UI
└─ db/
   ├─ drop_todo.sql              RESET: borra el esquema public
   ├─ esquema.sql                RESET: crea las 13 tablas + RLS
   ├─ datos.sql                  RESET: datos (GENERADO por generar_datos.py)
   ├─ migracion_tipo_entrega.sql   <-- CORRER en la base en linea
   ├─ migracion_impreso_detalle.sql <-- CORRER en la base en linea
   ├─ seguridad_pdf.sql            <-- CORRER (cierra el bucket)
   ├─ crear_admin.sql              <-- CORRER (hoy no hay admin)
   └─ schema.sql / seed.sql / rls_politicas.sql / rls_pdfs.sql   OBSOLETOS
```

