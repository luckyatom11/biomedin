// ============================================================
// BioMedin - Cliente Supabase (JS v2)
// Archivo: js/supabase_client.js
// ============================================================
// Cargar en index.html ANTES que cualquier otro script:
//   <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
//   <script src="js/supabase_client.js"></script>
// ============================================================

// Configuración (misma que config/.env) ----------------------
const SUPABASE_URL = "https://asrsxirjvyqftcjiyztx.supabase.co";
const SUPABASE_ANON_KEY = "sb_publishable_ffBO8laEPWSXJBZifrbbiw_-WEJv9Xh";

// Crear el cliente único de la aplicación ---------------------
// Nota: se llama supabaseClient y NO "supabase" porque el CDN de
// supabase-js ya declara una variable global "supabase" (var supabase = ...).
// Declarar otra con el mismo nombre lanza "already been declared".
const supabaseClient = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

// ============================================================
// Capa de acceso a datos (todas las consultas de la app)
// Cada función regresa { data, error } de Supabase
// ============================================================
const db = {
  // ---------------- Sucursales ----------------
  sucursales: async () => supabaseClient.from("sucursales").select("*").order("id"),

  // ---------------- Pacientes ----------------
  pacientesPorSucursal: async (sucursalId, termino = "") => {
    let q = supabaseClient
      .from("pacientes")
      .select("*")
      .eq("sucursal_id", sucursalId)
      .order("fecha_registro", { ascending: false });
    if (termino) {
      const t = `%${termino}%`;
      q = q.or(`nombre.ilike.${t},apellidos.ilike.${t},curp.ilike.${t},telefono.ilike.${t}`);
    }
    return q;
  },

  pacientePorId: (id) => supabaseClient.from("pacientes").select("*").eq("id", id).single(),

  insertarPaciente: (datos) => supabaseClient.from("pacientes").insert(datos).select().single(),

  actualizarPaciente: (id, datos) =>
    supabaseClient.from("pacientes").update(datos).eq("id", id).select().single(),

  // ---------------- Catálogo de análisis ----------------
  analisisActivos: async (sucursalId) =>
    supabaseClient
      .from("catalogo_analisis")
      .select("*, precio:precios_sucursal!fk_precios_analisis(precio)")
      .eq("activo", true)
      .eq("precios_sucursal.sucursal_id", sucursalId)
      .order("nombre"),

  camposPorAnalisis: (analisisId) =>
    supabaseClient
      .from("analisis_campos")
      .select("*")
      .eq("analisis_id", analisisId)
      .order("id"),

  analisisPorIds: (ids, sucursalId) =>
    supabaseClient
      .from("catalogo_analisis")
      .select("*, precio:precios_sucursal!fk_precios_analisis(precio)")
      .in("id", ids)
      .eq("precios_sucursal.sucursal_id", sucursalId),

  // ---------------- Órdenes ----------------
  insertarOrden: (orden) => supabaseClient.from("ordenes").insert(orden).select().single(),

  ordenPorId: (id) => supabaseClient.from("ordenes").select("*").eq("id", id).single(),

  ordenesPorSucursal: (sucursalId) =>
    supabaseClient
      .from("ordenes")
      .select("*, paciente:pacientes(id, nombre, apellidos)")
      .eq("sucursal_id", sucursalId)
      .order("fecha", { ascending: false }),

  ordenesPendientes: (sucursalId) =>
    supabaseClient
      .from("ordenes")
      .select("*, paciente:pacientes(id, nombre, apellidos)")
      .eq("sucursal_id", sucursalId)
      .in("estado", ["pendiente", "procesando", "parcial"])
      .order("fecha", { ascending: true }),

  actualizarEstadoOrden: (id, estado) =>
    supabaseClient.from("ordenes").update({ estado }).eq("id", id).select().single(),

  // ---------------- Componentes de paneles (perfiles) ----------------
  // Un perfil es un análisis hecho de varios ("Perfil Rutina" = BH + QS6 + EGO).
  // analisis_componentes dice qué pruebas incluye cada perfil y en qué orden.
  componentesDeAnalisis: (analisisId) =>
    supabaseClient
      .from("analisis_componentes")
      .select("analisis_id, componente_id, orden, componente:catalogo_analisis!fk_comp_componente(id, nombre)")
      .eq("analisis_id", analisisId)
      .order("orden"),

  // Todos los perfiles del catálogo (son pocos) con sus componentes.
  // IMPORTANTE: hay que nombrar la relación (fk_comp_componente) porque
  // analisis_componentes tiene DOS llaves foráneas hacia catalogo_analisis
  // (fk_comp_analisis y fk_comp_componente) y sin esto PostgREST responde
  // "more than one relationship was found" y no devuelve nada.
  todosLosComponentes: () =>
    supabaseClient
      .from("analisis_componentes")
      .select("analisis_id, componente_id, orden, componente:catalogo_analisis!fk_comp_componente(id, nombre)")
      .order("orden"),

  // ---------------- Detalles de orden ----------------
  insertarDetalles: (detalles) => supabaseClient.from("orden_detalles").insert(detalles).select(),

  detallesPorOrden: (ordenId) =>
    supabaseClient
      .from("orden_detalles")
      .select("*, analisis:catalogo_analisis(id, nombre)")
      .eq("orden_id", ordenId)
      .order("id"),

  // Detalles de varias órdenes a la vez (tabla del dashboard)
  detallesDeOrdenes: (ordenIds) =>
    supabaseClient
      .from("orden_detalles")
      .select("*, analisis:catalogo_analisis(id, nombre)")
      .in("orden_id", ordenIds)
      .order("id"),

  // Pagos de varias órdenes a la vez (para calcular saldos)
  pagosDeOrdenes: (ordenIds) =>
    supabaseClient.from("pagos").select("orden_id, monto").in("orden_id", ordenIds),

  actualizarEstadoDetalle: (id, estado) =>
    supabaseClient
      .from("orden_detalles")
      .update({ estado, verificado_en: estado === "verificado" ? new Date().toISOString() : null })
      .eq("id", id)
      .select()
      .single(),

  // Una PRUEBA se marca como entregada cuando se imprime/descarga su PDF.
  // El estado de la orden se recalcula aparte (menu_Principal.recalcularEstadoImpresion).
  actualizarImpresoDetalle: (id, impreso = true) =>
    supabaseClient
      .from("orden_detalles")
      .update({ impreso, impreso_en: impreso ? new Date().toISOString() : null })
      .eq("id", id)
      .select()
      .single(),

  // ---------------- Resultados ----------------
  resultadosPorDetalle: (ordenDetalleId) =>
    supabaseClient.from("resultados").select("*").eq("orden_detalle_id", ordenDetalleId),

  insertarResultados: (rows) => supabaseClient.from("resultados").insert(rows).select(),

  borrarResultadosDeDetalle: (ordenDetalleId) =>
    supabaseClient.from("resultados").delete().eq("orden_detalle_id", ordenDetalleId),

  // ---------------- Pagos ----------------
  insertarPago: (pago) => supabaseClient.from("pagos").insert(pago).select().single(),

  // Varios pagos a la vez (abonos de una orden)
  insertarPagos: (pagos) => supabaseClient.from("pagos").insert(pagos).select(),

  pagosPorOrden: (ordenId) => supabaseClient.from("pagos").select("*").eq("orden_id", ordenId),

  totalPagadoPorOrden: async (ordenId) => {
    const { data, error } = await supabaseClient
      .from("pagos")
      .select("monto")
      .eq("orden_id", ordenId);
    if (error) return { data: 0, error };
    const total = (data || []).reduce((acc, p) => acc + Number(p.monto), 0);
    return { data: total, error: null };
  },

  // ---------------- Notificaciones ----------------
  notificacionesPorUsuario: (usuarioId) =>
    supabaseClient
      .from("notificaciones")
      .select("*, orden:ordenes(numero_orden)")
      .eq("usuario_id", usuarioId)
      .order("created_at", { ascending: false }),

  contarNoLeidas: (usuarioId) =>
    supabaseClient
      .from("notificaciones")
      .select("id", { count: "exact", head: true })
      .eq("usuario_id", usuarioId)
      .eq("leida", false),

  marcarNotificacionLeida: (id) =>
    supabaseClient.from("notificaciones").update({ leida: true }).eq("id", id).select().single(),

  insertarNotificacion: (notif) => supabaseClient.from("notificaciones").insert(notif).select().single(),

  // ---------------- PDFs ----------------
  // Un PDF por detalle, pero se toma el ULTIMO a proposito: si por lo que
  // sea hay dos filas (pruebas viejas, una publicacion a la vez), maybeSingle()
  // solo con .eq() devolveria error y recepcion no podria ver NADA de esa
  // prueba. Con order+limit agarra el mas reciente y sigue mostrando el PDF.
  pdfPorDetalle: (detalleId) =>
    supabaseClient
      .from("pdfs")
      .select("*")
      .eq("orden_detalle_id", detalleId)
      .order("id", { ascending: false })
      .limit(1)
      .maybeSingle(),

  urlPDF: (ruta) =>
    supabaseClient.storage
      .from("resultados-pdf")
      .getPublicUrl(ruta),
};
