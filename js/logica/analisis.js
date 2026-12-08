// ============================================================
// BioMedin - LÓGICA DE PANTALLA "ANÁLISIS CLÍNICOS"
// Archivo: js/logica/analisis.js
// ============================================================

const negocioAnalisis = {
  // ============================================================
  // CATÁLOGO DE ANÁLISIS
  // ============================================================

  async listarAnalisis(sucursalId) {
    return db.analisisActivos(sucursalId);
  },

  async camposDeAnalisis(analisisId) {
    return db.camposPorAnalisis(analisisId);
  },
};
