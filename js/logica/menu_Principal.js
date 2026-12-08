const negocioDashboard = {
  // ============================================================
  // ÓRDENES
  // ============================================================

  async listarOrdenes(sucursalId) {
    return db.ordenesPorSucursal(sucursalId);
  },

  // Filas para la tabla del dashboard: una fila por PRUEBA.
  // Un perfil/check-up se guarda como 1 detalle PADRE (el que se cobra) + N
  // hijos (las pruebas). El padre no tiene resultados propios, asi que NO
  // sale en la tabla: se ve cada prueba por separado con su estado.
  // Calcula el saldo de cada orden = total - sum(pagos).
  async datosParaTabla(sucursalId) {
    const { data: ordenes, error } = await db.ordenesPorSucursal(sucursalId);
    if (error) return { data: null, error };

    const ordenIds = (ordenes || []).map((o) => o.id);
    let detalles = [];
    let pagos = [];
    if (ordenIds.length) {
      const rDet = await db.detallesDeOrdenes(ordenIds);
      if (rDet.error) return { data: null, error: rDet.error };
      detalles = rDet.data || [];

      const rPag = await db.pagosDeOrdenes(ordenIds);
      if (rPag.error) return { data: null, error: rPag.error };
      pagos = rPag.data || [];
    }

    const pagadoPorOrden = pagos.reduce((acc, p) => {
      acc[p.orden_id] = (acc[p.orden_id] || 0) + Number(p.monto);
      return acc;
    }, {});

    // IDs de los detalles que son PADRE de alguna prueba (los perfiles).
    // Si un perfil se guardo sin desglosar sus pruebas NO entra aqui, asi que
    // su fila si se ve: nunca se pierde una orden de la tabla.
    const idsPerfiles = new Set(
      detalles.filter((d) => d.detalle_padre_id).map((d) => d.detalle_padre_id)
    );

    const detallesPorOrden = detalles.reduce((acc, d) => {
      (acc[d.orden_id] = acc[d.orden_id] || []).push(d);
      return acc;
    }, {});

    const filas = [];
    (ordenes || []).forEach((orden) => {
      const nombrePaciente = orden.paciente
        ? `${orden.paciente.nombre} ${orden.paciente.apellidos}`.trim()
        : "—";
      const doctor = orden.doctor || "A quien Corresponda";
      const total = Number(orden.total) || 0;
      const saldo = total - (pagadoPorOrden[orden.id] || 0);
      (detallesPorOrden[orden.id] || []).forEach((detalle) => {
        // El perfil no se lista: en su lugar van sus pruebas, una por fila.
        if (idsPerfiles.has(detalle.id)) return;

        filas.push({
          ordenId: orden.id,
          detalleId: detalle.id,
          fecha: orden.fecha,
          paciente: nombrePaciente,
          estudio: detalle.analisis ? detalle.analisis.nombre : "—",
          doctor,
          tipoEntrega: orden.tipo_entrega || "impresos",
          tipoEntregaTexto: Orden.textoTipoEntrega(orden.tipo_entrega),
          impreso: !!detalle.impreso,
          impresoEn: detalle.impreso_en || null,
          estadoDetalle: detalle.estado,
          estadoOrden: orden.estado,
          saldo,
        });
      });
    });

    filas.sort((a, b) => new Date(b.fecha) - new Date(a.fecha));
    return { data: filas, error: null };
  },

  async detalleOrden(ordenId) {
    const { data: orden, error } = await db.ordenPorId(ordenId);
    if (error) return { data: null, error };
    const { data: detalles, error: errDet } = await db.detallesPorOrden(ordenId);
    if (errDet) return { data: null, error: errDet };
    return { data: { orden, detalles }, error: null };
  },

  // Las PRUEBAS de una orden: los hijos de cada perfil más los análisis
  // sueltos. El detalle PADRE de un perfil se queda fuera: no tiene
  // resultados propios y su estado lo deriva la app del laboratorio.
  pruebasDeOrden(detalles) {
    const idsPerfiles = new Set(
      (detalles || []).filter((d) => d.detalle_padre_id).map((d) => d.detalle_padre_id)
    );
    return (detalles || []).filter((d) => !idsPerfiles.has(d.id));
  },

  // Número de análisis verificados vs total (solo pruebas, sin perfiles)
  resumenAnalisis(detalles) {
    const pruebas = this.pruebasDeOrden(detalles);
    const total = pruebas.length;
    const verificados = pruebas.filter((d) => d.estado === "verificado").length;
    return { total, verificados };
  },

  // ============================================================
  // ESTADOS DE ORDEN (reglas del plan)
  // ============================================================

  // Recalcula el estado general de la orden según sus PRUEBAS:
  //   todos verificados -> 'verificado'
  //   algunos verificados -> 'parcial'
  //   ninguno y al menos uno en trabajo -> 'procesando'
  //   ninguno trabajado -> 'pendiente'
  async recalcularEstadoOrden(ordenId) {
    const { data: detalles, error } = await db.detallesPorOrden(ordenId);
    if (error) return { error };
    const pruebas = this.pruebasDeOrden(detalles);
    if (pruebas.length === 0) return { data: null, error: null };

    const { verificados } = this.resumenAnalisis(detalles);
    let nuevoEstado = "pendiente";
    if (verificados === pruebas.length) nuevoEstado = "verificado";
    else if (verificados > 0) nuevoEstado = "parcial";
    else if (pruebas.some((d) => d.estado !== "pendiente")) nuevoEstado = "procesando";

    return await db.actualizarEstadoOrden(ordenId, nuevoEstado);
  },

  // ============================================================
  // ENTREGA DE RESULTADOS (impreso)
  // ============================================================

  // La orden pasa a 'impreso' solo cuando TODAS sus pruebas se entregaron.
  // Con perfiles esto importa: imprimir 1 de 4 no cierra la orden.
  async recalcularEstadoImpresion(ordenId) {
    const { data: detalles, error } = await db.detallesPorOrden(ordenId);
    if (error) return { error };

    const pruebas = this.pruebasDeOrden(detalles);
    if (pruebas.length === 0) return { data: null, error: null };

    const todasImpresas = pruebas.every((d) => d.impreso);

    if (todasImpresas) return await db.actualizarEstadoOrden(ordenId, "impreso");

    // Falta alguna: si estaba 'impreso' se devuelve al estado real del trabajo.
    const { data: orden } = await db.ordenPorId(ordenId);
    if (!orden || orden.estado !== "impreso") return { data: orden || null, error: null };

    return await this.recalcularEstadoOrden(ordenId);
  },
};
