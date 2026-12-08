# Plan: Recepción - Laboratorio de Análisis Clínicos

## Tecnologías
- **JavaScript** (frontend SPA + lógica de negocio en el navegador)
- **Supabase** (PostgreSQL + Auth + RLS en la nube)
- HTML + Tailwind (frontend responsive)
- Supabase Auth (login con email/contraseña)

---

## Arquitectura

```
Sucursal A (recepcionista)  ──┐
Sucursal B (recepcionista)  ──┼──→  Navegador (JS)  ──→  Supabase (PostgreSQL + Auth)
Sucursal C (recepcionista)  ──┘
Laboratorista (C# WinForms)  ─────→  Supabase REST API  ──→  PostgreSQL
```

### Principio clave: UNA sola lógica de negocio
- **js/logica_negocio.js** es el "cerebro": toda la lógica vive aquí (validar permisos, crear órdenes, verificar resultados, etc.)
- **HTML** es solo la "cara" del recepcionista: muestra botones, formularios, tablas
- **Supabase (RLS + triggers)** protege los datos en la "memoria"
- **C# WinForms** es solo la "cara" del laboratorista: consume la misma API REST de Supabase
- **Supabase Auth** maneja la autenticación (auth.users); `public.usuarios` guarda rol + sucursal vinculados por email

---

## Flujo del recepcionista

```
1. Inicia sesión (solo accede a su sucursal)
2. Ve LISTADO DE PACIENTES (pantalla principal) con banner de notificaciones
3. Opción A: Selecciona paciente existente → Crear Orden (Punto de Venta)
4. Opción B: [Registrar Paciente] → Registrar → Volver a lista
5. Opción C: [Cotizar Precios] → Ver catálogo, calcular total (independiente)
6. En Punto de Venta:
   - Buscar y agregar análisis al carrito
   - Aplicar descuento (libre)
   - Seleccionar método de pago
   - Si efectivo: indicar pago con → calcula cambio
   - Si tarjeta: últimos 4 dígitos + referencia
7. [Cobrar y Crear Orden] → Guarda orden + pago
8. Orden queda en estado "pendiente"
9. (Laboratorista captura y verifica análisis individualmente)
10. Recepcionista recibe notificación cuando hay resultados verificados
11. Puede imprimir parcial en cualquier momento (solo paciente por paciente)
12. PDF incluye solo análisis verificados + nota de pendientes
```

---

## Estados de una orden

### Estado general de la orden
```
pendiente → procesando → parcial → verificado → impreso
```

### Estado por cada análisis (orden_detalle)
```
pendiente → procesando → capturado → verificado
```

### Reglas de estados de la orden
- **pendiente**: esperando ser procesada (con pago registrado)
- **procesando**: al menos un análisis está siendo trabajado
- **parcial**: algunos análisis verificados, otros pendientes
- **verificado**: TODOS los análisis están verificados
- **impreso**: recepción ya imprimió los resultados completos

### Reglas de estados por análisis
- **pendiente**: esperando ser procesado
- **procesando**: el laboratorista está trabajando en él
- **capturado**: resultados tecleados, pero aún sin validar
- **verificado**: el químico revisó y confirmó (BLOQUEADO, no se puede editar)

### Impresión parcial
- Se puede imprimir en cualquier momento mientras haya al menos 1 análisis verificado
- El PDF solo incluye análisis verificados
- ~~Nota al final del PDF: "Análisis pendientes: [nombre del análisis]"~~
  > **Cancelado 15 oct 2026.** El PDF ahora es **una hoja por prueba**, así que
  > cada hoja ya sale completa. No hace falta la nota de pendientes.
  > Ver `AVANCE.md`.
- Impresión paciente por paciente (evita errores de traspapeleo)

---

## Reglas de acceso (recepcionista)
- Solo ve pacientes registrados en SU sucursal
- Solo ve órdenes de SU sucursal
- No puede ver datos de otras sucursales
- Solo puede registrar pacientes en SU sucursal
- Solo puede imprimir resultados verificados

---

## Base de datos SQL (PostgreSQL)

```sql
-- Sucursales
CREATE TABLE sucursales (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    direccion TEXT,
    telefono VARCHAR(20)
);

-- Usuarios del sistema
CREATE TABLE usuarios (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    rol VARCHAR(20) NOT NULL,        -- 'recepcion', 'laboratorio', 'admin'
    sucursal_id INTEGER,
    activo BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (sucursal_id) REFERENCES sucursales(id)
);

-- Pacientes (registrados por sucursal)
CREATE TABLE pacientes (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    curp VARCHAR(18) UNIQUE,
    telefono VARCHAR(20),
    email VARCHAR(100),
    fecha_nacimiento DATE,
    sexo VARCHAR(1),
    sucursal_id INTEGER NOT NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sucursal_id) REFERENCES sucursales(id)
);

-- Catálogo de análisis
CREATE TABLE catalogo_analisis (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    tipo VARCHAR(50),              -- 'sangre', 'orina', 'microbiologia'
    precio DECIMAL(10,2),
    tiempo_estimado VARCHAR(50),
    activo BOOLEAN DEFAULT TRUE
);

-- Campos de cada análisis (define que valores se capturan)
CREATE TABLE analisis_campos (
    id SERIAL PRIMARY KEY,
    analisis_id INTEGER NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    unidad VARCHAR(20),
    rango_min DECIMAL(10,2),
    rango_max DECIMAL(10,2),
    FOREIGN KEY (analisis_id) REFERENCES catalogo_analisis(id)
);

-- Órdenes de análisis
CREATE TABLE ordenes (
    id SERIAL PRIMARY KEY,
    numero_orden VARCHAR(20) UNIQUE,
    paciente_id INTEGER NOT NULL,
    sucursal_id INTEGER NOT NULL,
    usuario_recepcion_id INTEGER NOT NULL,
    usuario_lab_id INTEGER,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado VARCHAR(20) DEFAULT 'pendiente',
    total DECIMAL(10,2),
    descuento_porcentaje DECIMAL(5,2) DEFAULT 0,
    descuento_monto DECIMAL(10,2) DEFAULT 0,
    verificado_en TIMESTAMP,
    FOREIGN KEY (paciente_id) REFERENCES pacientes(id),
    FOREIGN KEY (sucursal_id) REFERENCES sucursales(id),
    FOREIGN KEY (usuario_recepcion_id) REFERENCES usuarios(id),
    FOREIGN KEY (usuario_lab_id) REFERENCES usuarios(id)
);

-- Detalle: análisis incluidos en cada orden
CREATE TABLE orden_detalles (
    id SERIAL PRIMARY KEY,
    orden_id INTEGER NOT NULL,
    analisis_id INTEGER NOT NULL,
    precio_unitario DECIMAL(10,2),
    estado VARCHAR(20) DEFAULT 'pendiente',  -- NUEVO: estado por análisis
    verificado_en TIMESTAMP,                  -- NUEVO: fecha verificación
    FOREIGN KEY (orden_id) REFERENCES ordenes(id),
    FOREIGN KEY (analisis_id) REFERENCES catalogo_analisis(id)
);

-- Resultados capturados por el laboratorista
CREATE TABLE resultados (
    id SERIAL PRIMARY KEY,
    orden_detalle_id INTEGER NOT NULL,
    campo_id INTEGER NOT NULL,
    valor VARCHAR(50),
    FOREIGN KEY (orden_detalle_id) REFERENCES orden_detalles(id),
    FOREIGN KEY (campo_id) REFERENCES analisis_campos(id)
);

-- Pagos
CREATE TABLE pagos (
    id SERIAL PRIMARY KEY,
    orden_id INTEGER NOT NULL,
    monto DECIMAL(10,2) NOT NULL,
    metodo_pago VARCHAR(20) NOT NULL,  -- 'efectivo', 'credito', 'debito'
    pago_con DECIMAL(10,2),           -- Solo para efectivo
    cambio DECIMAL(10,2),             -- Solo para efectivo
    referencia VARCHAR(100),          -- Últimos 4 dígitos o referencia
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (orden_id) REFERENCES ordenes(id)
);

-- Notificaciones (NUEVO)
CREATE TABLE notificaciones (
    id SERIAL PRIMARY KEY,
    usuario_id INTEGER NOT NULL,
    tipo VARCHAR(50) NOT NULL,  -- 'resultado_verificado', 'orden_parcial'
    titulo VARCHAR(100),
    mensaje TEXT,
    orden_id INTEGER,
    leida BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
    FOREIGN KEY (orden_id) REFERENCES ordenes(id)
);
```

---

## Pantallas del Sistema

### 1. Pantalla Principal (Dashboard) - Listado de Pacientes
```
┌─────────────────────────────────────────────────────────┐
│  Laboratorio BioMedin    Sucursal: Norte  [Salir]       │
├─────────────────────────────────────────────────────────┤
│  Buscar paciente: [________________] [Buscar]           │
│                                        [ Registrar Paciente ] │
├──────┬───────────────┬──────────────────┬───────────────┤
│ #    │ Nombre        │ Teléfono         │ Acciones      │
├──────┼───────────────┼──────────────────┼───────────────┤
│ 1    │ Juan Pérez    │ 555-1234         │ [Crear Orden] │
│ 2    │ María López   │ 555-5678         │ [Crear Orden] │
├──────┴───────────────┴──────────────────┴───────────────┤
│  [ Cotizar Precios ]  [ Ver Órdenes ]  [ Imprimir ]    │
└─────────────────────────────────────────────────────────┘
```

### 2. Cotización Independiente (Solo ver precios)
```
┌─────────────────────────────────────────────────────────┐
│  COTIZACIÓN                          [Volver]           │
├─────────────────────────────────────────────────────────┤
│  Buscar análisis: [________________] [Buscar]           │
├─────────────────────────────────────────────────────────┤
│  ┌──────────────────────────────┬─────────┬──────────┐  │
│  │ Análisis                     │ Precio  │ Seleccionar│
│  ├──────────────────────────────┼─────────┼──────────┤  │
│  │ Biometría Hemática Completa  │ $250.00 │ [  ✓  ]   │  │
│  │ Examen General de Orina      │ $150.00 │ [     ]   │  │
│  │ Perfil Lípidos               │ $350.00 │ [  ✓  ]   │  │
│  └──────────────────────────────┴─────────┴──────────┘  │
├─────────────────────────────────────────────────────────┤
│  Seleccionados: 2    Subtotal: $600.00                  │
│  Descuento: [____] %  (-$60.00)                         │
│  TOTAL: $540.00                                         │
├─────────────────────────────────────────────────────────┤
│  [ Limpiar Selección ]                                  │
└─────────────────────────────────────────────────────────┘
```

### 3. Punto de Venta (Crear Orden)
```
┌─────────────────────────────────────────────────────────┐
│  PUNTO DE VENTA - Paciente: Juan Pérez     [Cambiar]    │
├─────────────────────────────────────────────────────────┤
│  Buscar análisis: [________________] [Buscar]           │
├─────────────────────────────────────────────────────────┤
│  ANÁLISIS DISPONIBLES:                                  │
│  ┌──────────────────────────────┬─────────┬──────────┐  │
│  │ Biometría Hemática Completa  │ $250.00 │ [ + Agregar ] │
│  │ Examen General de Orina      │ $150.00 │ [ + Agregar ] │
│  │ Perfil Lípidos               │ $350.00 │ [ + Agregar ] │
│  │ Glucosa en Ayunas            │ $80.00  │ [ + Agregar ] │
│  └──────────────────────────────┴─────────┴──────────┘  │
├─────────────────────────────────────────────────────────┤
│  CARRITO:                                               │
│  ┌──────────────────────────────┬─────────┬──────┐      │
│  │ Biometría Hemática           │ $250.00 │ [X]  │      │
│  │ Glucosa en Ayunas            │ $80.00  │ [X]  │      │
│  └──────────────────────────────┴─────────┴──────┘      │
├─────────────────────────────────────────────────────────┤
│  Subtotal: $330.00                                      │
│  Descuento: [10] %  (-$33.00)                           │
│  TOTAL: $297.00                                         │
├─────────────────────────────────────────────────────────┤
│  FORMA DE PAGO:                                         │
│  (●) Efectivo  ( ) Tarjeta Crédito  ( ) Tarjeta Débito │
│                                                         │
│  [Efectivo]: Pago con: [ $500.00 ]  Cambio: $203.00    │
│  [Tarjeta]: Últ. 4 dígitos: [____] Ref: [________]     │
├─────────────────────────────────────────────────────────┤
│  [ COBRAR Y CREAR ORDEN ]            [ Cancelar ]       │
└─────────────────────────────────────────────────────────┘
```

### 4. Lista de Órdenes (con estado parcial)
```
┌─────────────────────────────────────────────────────────┐
│  ÓRDENES                      🔔 3 nuevos resultados   │
├──────┬──────────┬───────────────┬──────────┬────────────┤
│ #    │ Orden    │ Paciente      │ Estado   │ Acciones   │
├──────┼──────────┼───────────────┼──────────┼────────────┤
│ 1    │ 2024-0156│ Juan Pérez    │ 2/3 ✓    │ [Imprimir] │
│ 2    │ 2024-0157│ María López   │ 3/3 ✓    │ [Imprimir] │
│ 3    │ 2024-0158│ Carlos Ruiz   │ 0/2 ✓    │ [Ver]      │
├──────┴──────────┴───────────────┴──────────┴────────────┤
│  ✓ Completos (2)  ⏳ Parciales (1)  ○ Pendientes (5)   │
└─────────────────────────────────────────────────────────┘
```

### 5. Detalle de Orden (con análisis individuales)
```
┌─────────────────────────────────────────────────────────┐
│  Orden #2024-0156 - Juan Pérez           [Imprimir PDF] │
├─────────────────────────────────────────────────────────┤
│  Análisis:                                              │
│  ✓ Biometría Hemática      Verificado 18/07 10:30      │
│  ✓ Examen General de Orina Verificado 18/07 11:15      │
│  ⏳ Perfil Lípidos          Pendiente                   │
├─────────────────────────────────────────────────────────┤
│  [Imprimir Parcial]  [Esperar Todos]                    │
└─────────────────────────────────────────────────────────┘
```

### 6. Banner de Notificación
```
┌─────────────────────────────────────────────────────────┐
│  🔔 2 nuevos resultados verificados                     │
│  • Biometría Hemática (Juan Pérez)                      │
│  • Examen de Orina (María López)                        │
│  [Ver Órdenes] [Marcar como leído]                      │
└─────────────────────────────────────────────────────────┘
```

---

## API de datos (Supabase)

Ya no hay endpoints propios: el frontend llama directo a Supabase.
La tabla `js/logica_negocio.js` expone cada operación:

| Operación | Función JS | Tabla Supabase |
|-----------|-----------|----------------|
| Iniciar sesión | `auth.login(email, pass)` | Supabase Auth (`auth.users`) |
| Cerrar sesión | `auth.logout()` | Supabase Auth |
| Listar/buscar pacientes | `negocio.listarPacientes(sucursalId, q)` | `pacientes` |
| Registrar paciente | `negocio.registrarPaciente(datos, sucursalId)` | `pacientes` |
| Catálogo de análisis | `negocio.listarAnalisis()` | `catalogo_analisis` |
| Campos de un análisis | `negocio.camposDeAnalisis(id)` | `analisis_campos` |
| Cotizar (total sin descuento) | `negocio.cotizar(ids)` | `catalogo_analisis` |
| Crear orden + detalles + pago | `negocio.crearOrden(orden, carrito, pago, usuario)` | `ordenes`, `orden_detalles`, `pagos` |
| Órdenes de la sucursal | `negocio.listarOrdenes(sucursalId)` | `ordenes` |
| Detalle de orden | `negocio.detalleOrden(id)` | `ordenes` + `orden_detalles` |
| Registrar pago | `negocio.registrarPago(pago)` | `pagos` |
| Guardar resultados | `negocio.guardarResultados(detalleId, valores)` | `resultados` |
| Verificar análisis | `negocio.verificarAnalisis(detalleId, labId)` | `orden_detalles` + `ordenes` |
| Notificaciones | `negocio.listarNotificaciones(usuarioId)` | `notificaciones` |
| Marcar notificación leída | `negocio.marcarLeida(id)` | `notificaciones` |

---

## Funciones del recepcionista

1. Iniciar sesión (solo accede a su sucursal)
2. Ver listado de pacientes (pantalla principal)
3. Ver banner de notificaciones (resultados verificados)
4. Registrar paciente (nombre, CURP, teléfono, email, fecha nacimiento, sexo)
5. Cotizar precios (independiente, sin paciente)
6. Crear orden tipo Punto de Venta:
   - Seleccionar paciente
   - Buscar y agregar análisis al carrito
   - Aplicar descuento (libre)
   - Seleccionar método de pago (efectivo/tarjeta)
   - Registrar pago
7. Asignar número de orden
8. Ver historial de órdenes de la sucursal
9. Buscar paciente por nombre
10. Ver estado de cada análisis en una orden (parcial/completo)
11. Imprimir resultados parciales (solo análisis verificados)
12. Imprimir resultados completos (cuando todos estén verificados)
13. Marcar notificaciones como leídas

---

## Estructura del proyecto (JS + Supabase)

```
Recepcion/
├── index.html                 # SPA (login + dashboard + registro + análisis)
├── db/
│   ├── schema.sql             # Todas las tablas (Supabase)
│   ├── seed.sql               # Datos de prueba
│   ├── rls_politicas.sql      # Políticas RLS (dev: abiertas)
│   └── test_conexion.py       # Solo diagnóstico de la conexión (legacy)
├── config/
│   └── .env                   # Credenciales Supabase
└── js/
    ├── supabase_client.js     # Cliente Supabase + capa de acceso a datos
    ├── auth.js                # Login/logout con Supabase Auth + rol/sucursal
    ├── diagnostico.js         # Tarjeta de diagnóstico del login + copiar detalle
    └── logica_negocio.js      # Toda la lógica de negocio
```

> La lógica es la misma que consumirá el C# WinForms: las tablas de
> Supabase expuestas vía REST son el contrato único entre ambos sistemas.

---

## PASOS DE IMPLEMENTACIÓN

### FASE 1: Base de datos y conexión
1. Crear estructura de carpetas
2. Configurar Supabase (PostgreSQL + Auth)
3. Crear schema SQL completo (con tablas pagos)
4. Crear seed.sql con datos de prueba
5. Conectar el frontend con supabase-js

### FASE 2: Login y seguridad
6. Crear sistema de login con Supabase Auth
7. Crear auth.js (sesión + rol/sucursal por email)
8. Ejecutar rls_politicas.sql (políticas de desarrollo)

### FASE 3: Lógica de negocio (js/logica_negocio.js)
9. Crear funciones para CRUD de pacientes
10. Crear funciones para análisis/catálogo
11. Crear funciones para cotización
12. Crear funciones para órdenes (con carrito)
13. Crear funciones para pagos
14. Crear funciones para resultados
15. Crear funciones para verificación por análisis
16. Crear funciones para notificaciones

### FASE 4: Interfaz web (index.html + pantallas)
17. Conectar login con Supabase Auth
18. Crear dashboard (listado de pacientes) con datos reales
19. Crear formulario de registro de pacientes
20. Crear pantalla de cotización independiente
21. Crear pantalla de Punto de Venta (POS)
22. Crear pantallas de historial de órdenes
23. Crear banner de notificaciones

### FASE 5: Probar
24. Probar login, registro, POS y órdenes en el navegador
25. Probar que WinForms puede consumir la API REST de Supabase
26. Corregir errores

---

## PENDIENTE (ver PLAN_LABORATORIO.md)
- App de escritorio C# WinForms (consume la API)
- Flujo del administrador (reportes, catálogo, usuarios)

---

## NOTAS
- Este diseño es una lluvia de ideas y puede cambiar
- El Punto de Venta tipo POS es el corazón del sistema de recepción
- **Sin descuentos** (se eliminaron del alcance)
- La cotización es independiente (no necesita paciente)
- El pago se registra al momento de crear la orden
- **Impresión parcial**: Se puede imprimir en cualquier momento (solo análisis verificados)
- **Notificaciones**: Banner en dashboard cuando hay resultados verificados
- **Impresión paciente por paciente**: Evita errores de traspapeleo
- **Estado por análisis**: Cada análisis en una orden tiene su propio estado
- El login usa Supabase Auth; el perfil (rol/sucursal) se lee de `public.usuarios` por email
- Las políticas RLS actuales son abiertas (desarrollo)
