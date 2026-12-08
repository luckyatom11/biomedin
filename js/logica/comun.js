// ============================================================
// BioMedin - LÓGICA COMÚN (constantes, pagos, notificaciones)
// Archivo: js/logica/comun.js
// ============================================================

const estadosOrden = ["pendiente", "verificado", "impreso"];
const estadosAnalisis = ["pendiente", "procesando", "capturado", "verificado"];

const negocioComun = {
  // ============================================================
  // PAGOS
  // ============================================================

  async registrarPago(pago) {
    if (!pago.orden_id || !pago.monto || !pago.metodo_pago) {
      return { error: new Error("Pago incompleto: falta orden, monto o método.") };
    }
    return db.insertarPago(pago);
  },

  async totalPagado(ordenId) {
    return db.totalPagadoPorOrden(ordenId);
  },

  // ============================================================
  // NOTIFICACIONES
  // ============================================================

  async listarNotificaciones(usuarioId) {
    return db.notificacionesPorUsuario(usuarioId);
  },

  async contarNoLeidas(usuarioId) {
    return db.contarNoLeidas(usuarioId);
  },

  async marcarLeida(notificacionId) {
    return db.marcarNotificacionLeida(notificacionId);
  },
};
