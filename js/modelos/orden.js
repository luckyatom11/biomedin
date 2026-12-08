// ============================================================
// BioMedin - MODELO: ORDEN
// Archivo: js/modelos/orden.js
// ============================================================

// Un "perfil" es un análisis que agrapa varias pruebas.
// Se guardan aquí los componentes de cada perfil del carrito:
//   componentes = { [idDelPerfil]: [ {id, nombre, orden}, ... ] }
// Los hijos NO se cobran: el precio vive solo en el perfil.
class ComponentesDePerfiles {
  constructor() {
    this.porPerfil = {};
  }

  cargar(idPerfil, componentes) {
    this.porPerfil[idPerfil] = componentes || [];
  }

  esPerfil(idAnalisis) {
    return this.porPerfil[idAnalisis] && this.porPerfil[idAnalisis].length > 0;
  }

  de(idAnalisis) {
    return this.porPerfil[idAnalisis] || [];
  }

  // IDs de todas las pruebas que viven dentro de los perfiles del carrito
  idsDePruebasIncluidas() {
    var salida = [];
    var lista = this.porPerfil;
    Object.keys(lista).forEach(function (idPerfil) {
      lista[idPerfil].forEach(function (c) { salida.push(c.id); });
    });
    return salida;
  }

  // Perfiles del carrito que ya incluyen cierta prueba
  perfilesQueIncluyen(idPrueba, nombrePrueba) {
    var salida = [];
    var lista = this.porPerfil;
    Object.keys(lista).forEach(function (idPerfil) {
      var incluye = lista[idPerfil].some(function (c) {
        return c.id === idPrueba || (nombrePrueba && c.nombre === nombrePrueba);
      });
      if (incluye) salida.push(Number(idPerfil));
    });
    return salida;
  }
}

class Orden {
  constructor({ id, numero_orden, paciente, doctor, observaciones, tipo_entrega, estado, total, sucursal_id, usuario_recepcion_id }) {
    this.id = id || null;
    this.numero_orden = numero_orden || null;
    this.paciente = paciente || null;       // Instancia de Paciente
    this.doctor = doctor || 'A quien Corresponda';
    this.observaciones = observaciones || '';
    this.tipo_entrega = tipo_entrega || 'impresos';   // digital | impresos | digital_impresos
    this.estado = estado || 'pendiente';
    this.total = Number(total) || 0;
    this.sucursal_id = sucursal_id || null;
    this.usuario_recepcion_id = usuario_recepcion_id || null;

    this.analisis = [];   // Array de Analisis (carrito)
    this.pagos = [];      // Array de { monto, metodo_pago, abono, referencia }
    this.componentes = new ComponentesDePerfiles();  // Qué perfiles hay y qué incluyen
  }

  // ── Carrito de análisis ──────────────────────────

  agregarAnalisis(analisis) {
    if (!(analisis instanceof Analisis)) return;
    if (this.analisis.some(function (a) { return a.id === analisis.id; })) return;
    this.analisis.push(analisis);
    this._recalcularTotal();
  }

  quitarAnalisis(analisisId) {
    this.analisis = this.analisis.filter(function (a) { return a.id !== analisisId; });
    this._recalcularTotal();
  }

  tieneAnalisis(analisisId) {
    return this.analisis.some(function (a) { return a.id === analisisId; });
  }

  _recalcularTotal() {
    this.total = this.analisis.reduce(function (s, a) { return s + a.precio; }, 0);
  }

  get totalFormateado() {
    return '$' + this.total.toFixed(2);
  }

  // ── Pagos ────────────────────────────────────────

  agregarPago({ monto, metodo_pago, abono, referencia }) {
    this.pagos.push({
      monto: Number(monto) || 0,
      metodo_pago: metodo_pago || '',
      abono: Number(abono) || 0,
      referencia: referencia || null,
    });
  }

  get totalPagado() {
    return this.pagos.reduce(function (s, p) { return s + p.monto; }, 0);
  }

  get saldo() {
    return this.total - this.totalPagado;
  }

  get estaPagada() {
    return this.saldo <= 0;
  }

  // Mapea texto del formulario a código de BD
  static mapearMetodoPago(texto) {
    switch (texto) {
      case 'Efectivo': return 'efectivo';
      case 'T. Crédito': return 'credito';
      case 'T. Débito': return 'debito';
      case 'Transferencia': return 'transferencia';
      default: return '';
    }
  }

  // ── Entrega de resultados ────────────────────────

  // Texto del formulario -> código de BD
  static mapearTipoEntrega(texto) {
    switch (texto) {
      case 'Digital': return 'digital';
      case 'Digital e impresos': return 'digital_impresos';
      case 'Impresos': return 'impresos';
      default: return '';
    }
  }

  // Código de BD -> texto para la pantalla
  static textoTipoEntrega(codigo) {
    switch (codigo) {
      case 'digital': return 'Digital';
      case 'digital_impresos': return 'Digital e impresos';
      case 'impresos': return 'Impresos';
      default: return 'Impresos';
    }
  }

  get tipoEntregaTexto() {
    return Orden.textoTipoEntrega(this.tipo_entrega);
  }

  // ¿Hay que sacar impresiones (el laboratorio tiene que entregarlas en papel)?
  get requiereImpresos() {
    return this.tipo_entrega === 'impresos' || this.tipo_entrega === 'digital_impresos';
  }

  // ¿Se le manda el resultado por correo/whatsapp?
  get esDigital() {
    return this.tipo_entrega === 'digital' || this.tipo_entrega === 'digital_impresos';
  }

  // ── Resumen de estados ───────────────────────────

  get resumenEstados() {
    var total = this.analisis.length;
    // Para una orden en memoria, los estados se conocen al cargar desde BD
    return { total: total, verificados: 0, pendientes: total };
  }

  // ── Validación ───────────────────────────────────

  validar() {
    if (!this.paciente) {
      return { valido: false, error: 'Selecciona un paciente.' };
    }
    if (this.analisis.length === 0) {
      return { valido: false, error: 'Agrega al menos un análisis al carrito.' };
    }
    if (this.pagos.length === 0) {
      return { valido: false, error: 'Registra al menos un pago.' };
    }
    for (var i = 0; i < this.pagos.length; i++) {
      var p = this.pagos[i];
      if (!p.metodo_pago || !p.monto) {
        return { valido: false, error: 'Cada pago necesita su método y su monto.' };
      }
    }
    return { valido: true, error: '' };
  }

  // ── Serialización ────────────────────────────────

  // Datos de la orden para insertar en Supabase
  toJSON() {
    return {
      paciente_id: this.paciente ? this.paciente.id : null,
      doctor: this.doctor,
      observaciones: this.observaciones || null,
      tipo_entrega: this.tipo_entrega || 'impresos',
      estado: this.estado,
      total: this.total,
      sucursal_id: this.sucursal_id,
      usuario_recepcion_id: this.usuario_recepcion_id,
    };
  }

  // IDs de análisis para insertar detalles
  get analisisIds() {
    return this.analisis.map(function (a) { return a.id; });
  }

  // ¿Es un perfil (conjunto de pruebas)?
  esPerfil(analisisId) {
    return !!this.componentes && this.componentes.esPerfil(analisisId);
  }

  // Pruebas que incluye un perfil (nunca devuelve undefined/null)
  componentesDe(analisisId) {
    if (!this.componentes) return [];
    return this.componentes.de(analisisId) || [];
  }

  // Si esta prueba (o el perfil que la contiene) ya está en el carrito,
  // devuelve los perfiles del carrito que la incluyen para poder avisar.
  // Si no hay conflicto, devuelve null.
  conflictoSiYaEstaIncluida(analisis) {
    var idPrueba = analisis.id;
    var nombrePrueba = analisis.nombre;

    // Solo miramos los perfiles que YA están en el carrito.
    var enCarrito = this.analisis.map(function (a) { return a.id; });
    var perfiles = this.componentes
      ? this.componentes.perfilesQueIncluyen(idPrueba, nombrePrueba)
      : [];
    perfiles = perfiles.filter(function (idPerfil) { return enCarrito.indexOf(idPerfil) !== -1; });

    if (perfiles.length === 0) return null;

    var nombres = perfiles.map(function (idPerfil) {
      var encontrado = this.analisis.find(function (a) { return a.id === idPerfil; });
      return encontrado ? encontrado.nombre : 'perfil #' + idPerfil;
    }, this);

    return {
      prueba: nombrePrueba,
      perfiles: perfiles,
      nombresPerfiles: nombres,
    };
  }

  // Caso inverso: se agrega un PERFIL que ya incluye pruebas sueltas
  // que ya están en el carrito. Devuelve esas pruebas o null.
  conflictoSiPerfilRepitePruebas(analisis) {
    if (!this.esPerfil(analisis.id)) return null;

    var nombresPerfil = this.componentesDe(analisis.id).map(function (c) { return c.nombre; });

    var repetidas = this.analisis.filter(function (a) {
      return nombresPerfil.indexOf(a.nombre) !== -1;
    });

    if (repetidas.length === 0) return null;

    return {
      perfil: analisis.nombre,
      repetidas: repetidas.map(function (a) { return a.nombre; }),
    };
  }

  // Filas de detalles listas para insertar.
  // Un perfil genera: 1 detalle PADRE (con su precio) + N detalles HIJOS
  // (precio 0) que el laboratorio captura por separado.
  detallesParaInsertar() {
    var filas = [];

    this.analisis.forEach(function (a) {
      // El padre siempre se inserta primero (con el precio real).
      filas.push({
        analisis_id: a.id,
        precio_unitario: a.precio,
        estado: 'pendiente',
        detalle_padre_id: null,
        _esPadre: this.componentes.esPerfil(a.id),
      });

      // Si es perfil, se agregan sus componentes con precio 0.
      this.componentesDe(a.id).forEach(function (comp) {
        filas.push({
          analisis_id: comp.id,
          precio_unitario: 0,
          estado: 'pendiente',
          detalle_padre_id: 'PENDIENTE_ENLACE',  // se reemplaza al insertar
          _esHijo: true,
          _padreAnalisisId: a.id,
        });
      });
    }, this);

    return filas;
  }

  // Filas de pagos listas para insertar
  get pagosParaInsertar() {
    return this.pagos.map(function (p) {
      return {
        monto: p.monto,
        abono: p.abono,
        metodo_pago: p.metodo_pago,
        referencia: p.referencia,
      };
    });
  }

  // Reconstruye una instancia desde datos de Supabase
  static desdeSupabase(ordenRow, pacienteRow, analisisRows, pagosRows) {
    var orden = new Orden({
      id: ordenRow.id,
      numero_orden: ordenRow.numero_orden,
      doctor: ordenRow.doctor,
      observaciones: ordenRow.observaciones,
      tipo_entrega: ordenRow.tipo_entrega,
      estado: ordenRow.estado,
      total: ordenRow.total,
      sucursal_id: ordenRow.sucursal_id,
      usuario_recepcion_id: ordenRow.usuario_recepcion_id,
    });

    if (pacienteRow) {
      orden.paciente = Paciente.desdeSupabase(pacienteRow);
    }

    if (analisisRows) {
      analisisRows.forEach(function (a) {
        orden.agregarAnalisis(new Analisis(a));
      });
    }

    if (pagosRows) {
      pagosRows.forEach(function (p) {
        orden.agregarPago(p);
      });
    }

    return orden;
  }
}
