// ============================================================
// BioMedin - LÓGICA DE PANTALLA "REGISTRO DE PACIENTE"
// Archivo: js/logica/registro.js
// ============================================================

const negocioRegistro = {
  // ============================================================
  // PACIENTES
  // ============================================================

  async listarPacientes(sucursalId, termino = "") {
    return db.pacientesPorSucursal(sucursalId, termino);
  },

  async obtenerPaciente(pacienteId) {
    return db.pacientePorId(pacienteId);
  },

  async registrarPaciente({ nombre, apellidos, telefono, fecha_nacimiento, sexo }, sucursalId) {
    if (!nombre || !apellidos) {
      return { error: new Error("Nombre y apellidos son obligatorios.") };
    }
    return db.insertarPaciente({
      nombre,
      apellidos,
      telefono: telefono || null,
      fecha_nacimiento: fecha_nacimiento || null,
      sexo: sexo || null,
      sucursal_id: sucursalId,
    });
  },

  async editarPaciente(pacienteId, datos) {
    return db.actualizarPaciente(pacienteId, datos);
  },

  // ============================================================
  // ÓRDENES (Punto de Venta)
  // ============================================================

  // Qué perfiles hay en el catálogo y qué pruebas incluye cada uno.
  // Se usa para: mostrar "incluye N pruebas" en el carrito y avisar
  // si se agrega una prueba que ya viene dentro de un perfil.
  async catalogoDePerfiles() {
    var { data, error } = await db.todosLosComponentes();
    if (error) return { perfiles: {}, error: error };

    var porPerfil = {};
    (data || []).forEach(function (c) {
      if (!porPerfil[c.analisis_id]) porPerfil[c.analisis_id] = [];
      porPerfil[c.analisis_id].push({
        id: c.componente_id,
        nombre: c.componente ? c.componente.nombre : "",
        orden: c.orden,
      });
    });

    Object.keys(porPerfil).forEach(function (id) {
      porPerfil[id].sort(function (a, b) { return a.orden - b.orden; });
    });

    return { perfiles: porPerfil, error: null };
  },

  // Crear orden completa en un solo paso usando una instancia de Orden.
  // El número de orden lo genera el trigger de BD.
  // La sucursal sale de orden.sucursal_id (el admin puede haberla cambiado).
  async crearOrden(orden, usuario) {
    // 1. Validar con el método de la clase
    var validacion = orden.validar();
    if (!validacion.valido) return { error: new Error(validacion.error) };

    // 2. Insertar la orden (el trigger genera numero_orden BM-YYYY-NNNN)
    var { data: ordenGuardada, error: errOrden } = await db.insertarOrden({
      paciente_id: orden.paciente.id,
      sucursal_id: orden.sucursal_id,
      usuario_recepcion_id: usuario.id,
      doctor: orden.doctor || null,
      observaciones: orden.observaciones || null,
      tipo_entrega: orden.tipo_entrega || "impresos",
      estado: "pendiente",
      total: orden.total,
    });
    if (errOrden) return { error: errOrden };

    // 3. Insertar los detalles.
    //    Un perfil (conjunto de pruebas) se guarda como:
    //      - 1 detalle PADRE con el precio real (es lo que se cobra)
    //      - N detalles HIJOS con precio 0, ligado por detalle_padre_id,
    //        para que el laboratorio capture cada prueba por separado.
    var ordenId = ordenGuardada.id;

    var analisisComprados = orden.analisis || [];

    if (!analisisComprados.length) {
      return { error: new Error("Agrega al menos un analisis antes de cobrar.") };
    }

    // Si el carrito tiene perfiles pero el catalogo de componentes no esta
    // cargado, se avisa por consola: la orden se guarda igual, pero el
    // perfil queda sin expandir.
    var componentes = orden.componentes || null;
    var hayPerfil = analisisComprados.some(function (a) {
      return componentes && componentes.esPerfil(a.id);
    });

    if (!hayPerfil) {
      var parecePerfil = analisisComprados.some(function (a) {
        return a && /perfil|check-?up|qs\d|preoperatorio|prenupcial|torch|certificado/i.test(a.nombre || '');
      });

      if (parecePerfil) {
        console.warn('Aviso: hay un perfil en el carrito pero el catalogo de ' +
          'componentes no estaba cargado. Se guardara como un solo analisis.');
      }
    }

    // Primero los padres (los análisis que se compraron).
    const filasPadres = analisisComprados.map(function (a) {
      return {
        orden_id: ordenId,
        analisis_id: a.id,
        precio_unitario: a.precio,
        estado: "pendiente",
        detalle_padre_id: null,
      };
    });

    const resPadres = await db.insertarDetalles(filasPadres);
    if (resPadres.error) return { error: resPadres.error };
    const guardados = resPadres.data || [];

    // Después los hijos de cada perfil, enlazados a su detalle padre.
    var filasHijos = [];

    (guardados || []).forEach(function (padre) {
      var delPadre = componentes ? (componentes.de(padre.analisis_id) || []) : [];
      delPadre.forEach(function (comp) {
        filasHijos.push({
          orden_id: ordenId,
          analisis_id: comp.id,
          precio_unitario: 0,
          estado: "pendiente",
          detalle_padre_id: padre.id,
        });
      });
    });

    if (filasHijos.length) {
      var { error: errHijos } = await db.insertarDetalles(filasHijos);
      if (errHijos) return { error: errHijos };
    }

    // 4. Registrar los pagos/abonos
    var filasPagos = orden.pagos.map(function (p) {
      return {
        orden_id: ordenGuardada.id,
        monto: p.monto,
        abono: p.abono || 0,
        metodo_pago: p.metodo_pago,
        referencia: p.referencia || null,
      };
    });
    var { error: errPagos } = await db.insertarPagos(filasPagos);
    if (errPagos) return { error: errPagos };

    return { data: { orden: ordenGuardada, total: orden.total }, error: null };
  },
};
