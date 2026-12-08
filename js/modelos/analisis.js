// ============================================================
// BioMedin - MODELO: ANÁLISIS CLÍNICO
// Archivo: js/modelos/analisis.js
// ============================================================

class Analisis {
  constructor({ id, proveedor, nombre, tipo_muestra, dias_entrega, precio, observaciones, activo }) {
    this.id = id;
    this.proveedor = proveedor || '';
    this.nombre = nombre;
    this.tipo_muestra = tipo_muestra || '';
    this.dias_entrega = Number(dias_entrega) || 0;
    this.precio = Number(Array.isArray(precio) ? precio[0]?.precio : precio) || 0;
    this.observaciones = observaciones || '';
    this.activo = activo !== false;
  }

  get precioFormateado() {
    return '$' + this.precio.toFixed(2);
  }

  static async cargarCatalogo(sucursalId) {
    const res = await db.analisisActivos(sucursalId);
    if (res.error) return { data: null, error: res.error };
    const analisis = (res.data || []).map(function (a) { return new Analisis(a); });
    return { data: analisis, error: null };
  }

  static buscar(lista, termino) {
    var t = (termino || '').toLowerCase().trim();
    return lista.filter(function (a) {
      return !t || a.nombre.toLowerCase().indexOf(t) !== -1;
    });
  }

  static desdeSupabase(row) {
    return new Analisis(row);
  }

  toJSON() {
    return {
      id: this.id,
      proveedor: this.proveedor,
      nombre: this.nombre,
      tipo_muestra: this.tipo_muestra,
      dias_entrega: this.dias_entrega,
      precio: this.precio,
      observaciones: this.observaciones,
      activo: this.activo,
    };
  }
}
