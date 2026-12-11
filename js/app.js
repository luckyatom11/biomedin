
// ============================================================
// BioMedin - UI (app.js)
// Navegación entre pantallas, login/logout y dashboard dinámico.
// ============================================================

// ------------------------------------------------------------
// NAVEGACIÓN
// ------------------------------------------------------------
function showScreen(Id) {
    // CONTROL DE ACCESO: solo 'recepcion' y 'admin' pueden ver el módulo.
    if (Id !== 'login' && !sesionPermitida()) {
        mostrarAviso('aviso', 'Tu rol no tiene acceso al módulo de Recepción.');
        cerrarSesion();
        return;
    }
    document.querySelectorAll('.screen').forEach(function (s) {
        s.classList.remove('active');
    });
    document.getElementById('screen-' + Id).classList.add('active');
    if (Id === 'dashboard') cargarDashboard();
    if (Id === 'registro') prepararRegistro();
    if (Id === 'analisis') cargarCatalogoAnalisisScreen();
    reiniciarTiempoInactividad();
}

// ------------------------------------------------------------
// INACTIVIDAD: si no hay interacción, la app vuelve al login
// (tiempo configurable según se necesite).
// ------------------------------------------------------------
var SEGUNDOS_INACTIVIDAD = 900; // 15 minutos sin uso antes de cerrar la sesión
var _temporizadorInactividad = null;

function reiniciarTiempoInactividad() {
    if (_temporizadorInactividad) window.clearTimeout(_temporizadorInactividad);
    _temporizadorInactividad = window.setTimeout(function () {
        _temporizadorInactividad = null;
        cerrarSesion();        // cierra la sesión y limpia el perfil
        showScreen('login');    // vuelve al login
    }, SEGUNDOS_INACTIVIDAD * 1000);
}

['mousemove', 'mousedown', 'mouseup', 'keydown', 'keyup', 'touchstart', 'touchmove', 'scroll']
    .forEach(function (ev) {
        window.addEventListener(ev, reiniciarTiempoInactividad, { passive: true });
    });

// Prepara la pantalla de registro: orden nueva, catálogo de análisis y el
// catálogo de perfiles (para saber qué análisis son perfiles y qué incluyen).
function prepararRegistro() {
    console.log('[BioMedin] preparando pantalla de registro...');
    marcarIndicadorPerfiles(null, 'cargando...');

    iniciarOrdenActual();
    cargarCatalogoRegistro();

    cargarPerfilesCatalogo()
        .then(function () {
            console.log('[BioMedin] perfiles listos, se aplican a la orden');
            aplicarPerfilesAOrden();
            pintarCarrito();
        })
        .catch(function (ex) {
            console.error('[BioMedin] fallo al cargar perfiles:', ex);
            marcarIndicadorPerfiles(0, 'ERROR');
        });
}

// Verificación rápida (síncrona) de que hay un perfil con rol permitido
function sesionPermitida() {
    return auth.tieneRol(auth.perfilGuardado());
}

// Crea una instancia limpia de Orden para el formulario de registro
function iniciarOrdenActual() {
    var perfil = auth.perfilGuardado();
    ordenActual = new Orden({
        sucursal_id: auth.sucursalActual(),
        usuario_recepcion_id: perfil ? perfil.id : null,
    });
}

// Menu lateral colapsable (mobile)
function toggleMenu(id) {
    var screen = document.getElementById('screen-' + id);
    var aside = screen.querySelector('.sidebar');
    var overlay = screen.querySelector('.sidebar-overlay');
    aside.classList.toggle('open');
    if (overlay) overlay.classList.toggle('open');
}

// ------------------------------------------------------------
// LOGIN / LOGOUT
// ------------------------------------------------------------
async function iniciarSesion() {
    var user = document.getElementById('user').value.trim();
    var password = document.getElementById('password').value;

    try {
        var res = await auth.login(user, password);

        if (res.error) {
            mostrarAviso('aviso', res.error.message);
            return;
        }

        aplicarPerfil();
        showScreen('dashboard');
    } catch (ex) {
        mostrarAviso('aviso', ex.message || String(ex));
    }
}

async function cerrarSesion() {
    await auth.logout();
    aplicarPerfil();
    showScreen('login');
}

// Muestra nombre, rol y sucursal reales del usuario en todos los headers
function aplicarPerfil() {
    var perfil = auth.perfilGuardado();
    var nombre = perfil ? (perfil.nombre || 'Usuario') : '';
    var rol = auth.etiquetaRol(perfil);
    var sucursal = perfil ? ((perfil.sucursal && perfil.sucursal.nombre) || 'Sucursal') : '';

    ['dashboard', 'registro', 'analisis'].forEach(function (scr) {
        var elU = document.getElementById('lbl-usuario-' + scr);
        var elS = document.getElementById('lbl-sucursal-' + scr);
        var elR = document.getElementById('lbl-rol-' + scr);
        if (elU) elU.textContent = nombre;
        if (elS) elS.textContent = sucursal;
        if (elR) elR.textContent = rol;
    });

    pintarSelectorSucursal();
}

// El dropdown de sucursal SOLO existe para el admin.
// El recepcionista ve su sucursal fija como texto.
async function pintarSelectorSucursal() {
    var perfil = auth.perfilGuardado();
    var esAdmin = !!perfil && perfil.rol === 'admin';

    var res = esAdmin ? await db.sucursales() : { data: [] };
    var actual = auth.sucursalActual();

    ['dashboard', 'registro', 'analisis'].forEach(function (scr) {
        var info = document.getElementById('sucursal-info-' + scr);
        var sel = document.getElementById('sel-sucursal-' + scr);
        if (info) info.classList.toggle('hidden', esAdmin);
        if (!sel) return;
        sel.classList.toggle('hidden', !esAdmin);
        if (!esAdmin) { sel.innerHTML = ''; return; }

        if (res.error) {
            sel.innerHTML =
                '<span class="text-[10px] text-slate-400 uppercase font-bold tracking-wider">Sucursal</span>' +
                '<span class="text-sm font-semibold text-red-500">Error al cargar</span>';
            return;
        }

        var opciones = (res.data || []).map(function (s) {
            var esLaActual = String(s.id) === String(actual);
            return '<option value="' + s.id + '"' + (esLaActual ? ' selected' : '') + '>' + s.nombre + '</option>';
        }).join('');

        sel.innerHTML =
            '<span class="text-[10px] text-slate-400 uppercase font-bold tracking-wider">Sucursal</span>' +
            '<select class="text-sm font-semibold text-slate-700 border border-slate-300 rounded-lg px-2 py-1 ' +
            'focus:ring-biomedin-teal focus:border-biomedin-teal" onchange="cambiarSucursal(this.value)">' +
            opciones + '</select>';
    });
}

// El admin cambia de sucursal en caliente: se recarga todo con el filtro nuevo
async function cambiarSucursal(sucursalId) {
    auth.guardarSucursalActual(sucursalId == null || sucursalId === '' ? null : Number(sucursalId));

    // El catálogo de precios del registro depende de la sucursal: hay que limpiarlo
    analisisCatalogo = [];
    pintarCarrito();

    var scr = pantallaActiva();
    if (scr === 'dashboard') cargarDashboard();
    if (scr === 'analisis') cargarCatalogoAnalisisScreen();
    if (scr === 'registro') prepararRegistro();
}

function pantallaActiva() {
    var activa = document.querySelector('.screen.active');
    return activa ? activa.id.replace('screen-', '') : 'login';
}

// ------------------------------------------------------------
// DASHBOARD (tabla de órdenes)
// ------------------------------------------------------------
var filasDashboard = [];           // todas las órdenes de la sucursal
var filasDashboardActuales = [];   // las que se muestran (filtradas o no)
var paginaDashboard = 1;
var POR_PAGINA_DASHBOARD = 20;
var SVG_IMPRESORA = '<svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path d="M17 17h2a2 2 0 002-2v-4a2 2 0 00-2-2H5a2 2 0 00-2 2v4a2 2 0 002 2h2m2 4h6a2 2 0 002-2v-4a2 2 0 00-2-2H9a2 2 0 00-2 2v4a2 2 0 002 2zm8-12V5a2 2 0 00-2-2H9a2 2 0 00-2 2v4h10z" stroke-linecap="round" stroke-linejoin="round" stroke-width="2"></path></svg>';
var SVG_DESCARGAR = '<svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path d="M4 16v1a3 3 0 003 3h10a3 3 0 003-3v-1m-4-4l-4 4m0 0l-4-4m4 4V4" stroke-linecap="round" stroke-linejoin="round" stroke-width="2"></path></svg>';
var SVG_OJO = '<svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" stroke-linecap="round" stroke-linejoin="round" stroke-width="2"></path><circle cx="12" cy="12" r="3" stroke-linecap="round" stroke-linejoin="round" stroke-width="2"></circle></svg>';

// ------------------------------------------------------------
// PANTALLA ANÁLISIS CLÍNICOS
// ------------------------------------------------------------
var analisisCatalogoCompleto = [];   // todos los análisis de la sucursal
var analisisFiltrados = [];          // los que se muestran (filtrados o no)
var paginaAnalisis = 1;
var POR_PAGINA_ANALISIS = 20;

async function cargarDashboard() {
    var perfil = auth.perfilGuardado();
    if (!perfil) return;
    var sucursalId = auth.sucursalActual();
    if (!sucursalId) { mostrarAviso('aviso', 'Selecciona una sucursal para continuar.'); return; }
    var res = await negocioDashboard.datosParaTabla(sucursalId);
    if (res.error) {
        mostrarAviso('aviso', res.error.message);
        return;
    }
    filasDashboard = res.data || [];
    filasDashboardActuales = filasDashboard;
    paginaDashboard = 1;
    pintarTablaDashboard();
}

// Pinta SOLO las filas de la página actual y actualiza los controles de paginación
function pintarTablaDashboard() {
    var tbody = document.getElementById('tabla-ordenes-body');
    if (!tbody) return;

    var totalFilas = filasDashboardActuales.length;
    var totalPaginas = Math.max(1, Math.ceil(totalFilas / POR_PAGINA_DASHBOARD));
    if (paginaDashboard > totalPaginas) paginaDashboard = totalPaginas;
    if (paginaDashboard < 1) paginaDashboard = 1;

    var inicio = (paginaDashboard - 1) * POR_PAGINA_DASHBOARD;
    var filasPagina = filasDashboardActuales.slice(inicio, inicio + POR_PAGINA_DASHBOARD);

    if (totalFilas === 0) {
        var hayBusqueda = ($id('search-dashboard').value || '').trim() !== '';
        tbody.innerHTML = '<tr><td colspan="7" class="px-6 py-8 text-center text-sm text-slate-400">' +
            (hayBusqueda ? 'Sin resultados para tu búsqueda.' : 'No hay órdenes registradas.') +
            '</td></tr>';
    } else {
        tbody.innerHTML = filasPagina.map(filaHTML).join('');
        // Handlers fuera del HTML: botones con data-* y listeners.
        tbody.querySelectorAll('.btn-descargar[data-detalle-id]').forEach(function (btn) {
            btn.addEventListener('click', function () { descargarPDF(Number(btn.dataset.detalleId)); });
        });
        tbody.querySelectorAll('.btn-imprimir[data-detalle-id]').forEach(function (btn) {
            btn.addEventListener('click', function () { imprimirPDF(Number(btn.dataset.detalleId)); });
        });
        tbody.querySelectorAll('.btn-nota[data-orden-id]').forEach(function (btn) {
            btn.addEventListener('click', function () { verNotaDigital(Number(btn.dataset.ordenId)); });
        });
    }
    pintarPaginacion(totalPaginas);
}

function pintarPaginacion(totalPaginas) {
    var info = document.getElementById('pagin-info');
    if (!info) return;
    info.textContent = paginaDashboard + ' / ' + totalPaginas;
    var primera = document.getElementById('pagin-primera');
    var anterior = document.getElementById('pagin-anterior');
    var siguiente = document.getElementById('pagin-siguiente');
    var ultima = document.getElementById('pagin-ultima');
    if (primera) primera.disabled = paginaDashboard === 1;
    if (anterior) anterior.disabled = paginaDashboard === 1;
    if (siguiente) siguiente.disabled = paginaDashboard === totalPaginas;
    if (ultima) ultima.disabled = paginaDashboard === totalPaginas;
}

function cambiarPaginaDashboard(delta) {
    paginaDashboard += delta;
    pintarTablaDashboard();
}

function irAPaginaDashboard(numero) {
    paginaDashboard = numero;
    pintarTablaDashboard();
}

function filaHTML(f) {
    var bEstado = estadoBadge(f);

    var botonImprimir = f.estadoDetalle === 'verificado'
        ? '<button class="p-1.5 text-slate-400 hover:text-biomedin-teal hover:bg-teal-50 rounded transition-all btn-imprimir" title="Imprimir" data-detalle-id="' + escaparHtml(f.detalleId) + '">' + SVG_IMPRESORA + '</button>'
        : '<button class="p-1.5 text-slate-300 cursor-not-allowed btn-impresora" title="Imprimir" disabled>' + SVG_IMPRESORA + '</button>';

    var botonDescargar = f.estadoDetalle === 'verificado'
        ? '<button class="p-1.5 text-slate-400 hover:text-biomedin-teal hover:bg-teal-50 rounded transition-all btn-descargar" title="Descargar" data-detalle-id="' + escaparHtml(f.detalleId) + '">' + SVG_DESCARGAR + '</button>'
        : '<button class="p-1.5 text-slate-300 cursor-not-allowed btn-descargar" title="Descargar" disabled>' + SVG_DESCARGAR + '</button>';

    var botonNota = '<button class="p-1.5 text-slate-400 hover:text-biomedin-teal hover:bg-teal-50 rounded transition-all btn-nota" title="Ver nota digital" data-orden-id="' + escaparHtml(f.ordenId) + '">' + SVG_OJO + '</button>';

    // El dashboard ya no maneja dinero: no se muestra el saldo ni el boton
    // de "marcar como pagado". El pago se registra en el punto de venta.
    return '<tr class="hover:bg-slate-50/50 transition-colors" data-orden-id="' + escaparHtml(f.ordenId) + '" data-detalle-id="' + escaparHtml(f.detalleId) + '">' +
        '<td class="px-6 py-4 text-sm whitespace-nowrap text-slate-500">' + formatoFecha(f.fecha) + '</td>' +
        '<td class="px-6 py-4 text-sm font-semibold text-biomedin-blue">' + escaparHtml(f.paciente) + '</td>' +
        '<td class="px-6 py-4 text-sm">' + escaparHtml(f.estudio) + '</td>' +
        '<td class="px-6 py-4 text-sm text-slate-500">' + escaparHtml(f.doctor) + '</td>' +
        '<td class="px-6 py-4 text-sm">' + entregaBadge(f.tipoEntrega) + '</td>' +
        '<td class="px-6 py-4"><div class="flex justify-center items-center gap-3">' + botonImprimir + botonDescargar + botonNota + '</div></td>' +
        '<td class="px-6 py-4 estado-badge"><span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ' + bEstado.clases + '">' + escaparHtml(bEstado.texto) + '</span></td>' +
        '</tr>';
}

// Cómo se entrega el resultado: digital, impresos o ambos.
function entregaBadge(tipoEntrega) {
    var etiquetas = {
        digital: { texto: 'Digital', clases: 'bg-violet-100 text-violet-800' },
        impresos: { texto: 'Impresos', clases: 'bg-slate-100 text-slate-700' },
        digital_impresos: { texto: 'Digital + impresos', clases: 'bg-amber-100 text-amber-800' }
    };
    var e = etiquetas[tipoEntrega] || etiquetas.impresos;
    return '<span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium whitespace-nowrap ' + e.clases + '">' + e.texto + '</span>';
}

// El estado se ve POR PRUEBA, no por orden: en un perfil de 4 pruebas
// cada una se entrega por separado.
function estadoBadge(f) {
    if (f.impreso) return { texto: 'Impreso', clases: 'bg-emerald-100 text-emerald-800' };
    if (f.estadoDetalle === 'verificado') return { texto: 'Para imprimir', clases: 'bg-sky-100 text-sky-800' };
    if (f.estadoDetalle === 'capturado') return { texto: 'Capturado', clases: 'bg-sky-100 text-sky-800' };
    if (f.estadoDetalle === 'procesando') return { texto: 'Procesando', clases: 'bg-indigo-100 text-indigo-800' };
    return { texto: 'Pendiente', clases: 'bg-amber-100 text-amber-800' };
}

function formatoFecha(fecha) {
    if (!fecha) return '';
    var d = new Date(fecha);
    var dd = String(d.getDate()).padStart(2, '0');
    var mm = String(d.getMonth() + 1).padStart(2, '0');
    var yy = String(d.getFullYear()).slice(-2);
    return dd + '-' + mm + '-' + yy;
}

function filtrarDashboard(termino) {
    var t = (termino || '').toLowerCase().trim();
    filasDashboardActuales = filasDashboard.filter(function (f) {
        return !t ||
            f.paciente.toLowerCase().indexOf(t) !== -1 ||
            f.estudio.toLowerCase().indexOf(t) !== -1 ||
            f.doctor.toLowerCase().indexOf(t) !== -1 ||
            (f.tipoEntregaTexto || '').toLowerCase().indexOf(t) !== -1 ||
            String(f.ordenId).indexOf(t) !== -1;
    });
    paginaDashboard = 1;
    pintarTablaDashboard();
}

// ------------------------------------------------------------
// VISTA PREVIA DEL RESULTADO
// El boton de la impresora NO manda directo a otra pestaña: primero
// se abre aquí el PDF para revisarlo y desde aquí imprimir o bajar.
// ------------------------------------------------------------
var vistaPrevia = { detalleId: null, url: null, nombre: '' };

// Boton de la impresora del dashboard -> abre la vista previa.
async function imprimirPDF(detalleId) {
    await abrirVistaPrevia(detalleId);
}

// Boton de descargar del dashboard -> tambien pasa por la vista previa,
// para que se vea el PDF antes de mandarlo al paciente.
async function descargarPDF(detalleId, nombreArchivo) {
    await abrirVistaPrevia(detalleId);
}

async function abrirVistaPrevia(detalleId) {
    var res = await db.pdfPorDetalle(detalleId);
    if (res.error) { mostrarAviso('aviso', 'No se pudo consultar el PDF de este análisis: ' + res.error.message); return; }

    // El laboratorio publica el PDF desde "PDF de resultados" después de
    // verificar. Si aún no aparece, hay que pedir que lo publiquen o lo
    // reintenten desde esa pantalla.
    if (!res.data) {
        mostrarAviso('aviso', 'Este análisis está verificado, pero su PDF todavía no llegó.\n\nPídele al laboratorio que lo vuelva a publicar desde "PDF de resultados".');
        return;
    }

    var urlRes = db.urlPDF(res.data.archivo_ruta);
    var url = urlRes.data ? urlRes.data.publicUrl : null;
    if (!url) { mostrarAviso('aviso', 'No se pudo obtener la URL del PDF.'); return; }

    var idSelector = String(detalleId).replace(/\\/g, '\\\\').replace(/"/g, '\\"');
    var fila = document.querySelector('tr[data-detalle-id="' + idSelector + '"]');
    var datos = { detalleId: detalleId, url: url, nombre: res.data.archivo_nombre || 'resultado.pdf' };

    vistaPrevia = datos;

    $id('vp-titulo').textContent = fila
        ? (fila.children[2] ? fila.children[2].textContent.trim() : 'Resultado')
        : 'Resultado';

    $id('vp-datos').textContent = fila
        ? [fila.children[1] && fila.children[1].textContent.trim(),
           fila.children[0] && fila.children[0].textContent.trim(),
           'Orden #' + (fila.dataset.ordenId || '')].filter(Boolean).join('   ·   ')
        : '';

    $id('vp-iframe').src = url;
    $id('modal-vista-previa').classList.remove('hidden');
}

function cerrarVistaPrevia() {
    $id('modal-vista-previa').classList.add('hidden');
    $id('vp-iframe').src = '';
}

// Cerrar la vista previa con la tecla Esc.
document.addEventListener('keydown', function (ev) {
    if (ev.key !== 'Escape') return;

    var modal = $id('modal-vista-previa');
    if (modal && !modal.classList.contains('hidden')) cerrarVistaPrevia();
});

// Abrir en otra pestaña: NO marca como impreso (solo se mira).
function abrirPdfEnPestana() {
    if (vistaPrevia.url) window.open(vistaPrevia.url, '_blank');
}

async function imprimirDesdeVistaPrevia() {
    if (!vistaPrevia.url) return;

    // El PDF vive en Supabase (otro dominio), asi que el navegador no deja
    // llamar a print() desde aqui: se abre en su propia pestaña, que es
    // donde el visor de PDF trae el botón de imprimir.
    var hoja = window.open(vistaPrevia.url, '_blank');

    if (!hoja) {
        mostrarAviso('aviso', 'El navegador bloqueó la ventana nueva. Allowá los pop-ups para este sitio e intentá de nuevo.');
        return;
    }

    await marcarImpresoPorDetalle(vistaPrevia.detalleId);
    cerrarVistaPrevia();
}

async function descargarDesdeVistaPrevia() {
    if (!vistaPrevia.url) return;

    var a = document.createElement('a');
    a.href = vistaPrevia.url;
    a.download = vistaPrevia.nombre;
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);

    await marcarImpresoPorDetalle(vistaPrevia.detalleId);
    cerrarVistaPrevia();
}

// Al imprimir/descargar una PRUEBA se marca esa prueba, no toda la orden.
// La orden pasa a 'impreso' solo cuando todas sus pruebas se entregaron.
async function marcarImpresoPorDetalle(detalleId) {
    var idSelector = String(detalleId).replace(/\\/g, '\\\\').replace(/"/g, '\\"');
    var fila = document.querySelector('tr[data-detalle-id="' + idSelector + '"]');
    if (!fila) return;
    var ordenId = fila.dataset.ordenId;

    var res = await db.actualizarImpresoDetalle(detalleId);
    if (res.error) {
        console.error('No se pudo marcar la prueba como impresa:', res.error);
        return;
    }

    await negocioDashboard.recalcularEstadoImpresion(ordenId);

    var badge = fila.querySelector('.estado-badge span');
    if (badge) {
        badge.className = 'inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-emerald-100 text-emerald-800';
        badge.textContent = 'Impreso';
    }
}

// ------------------------------------------------------------
// NOTA DIGITAL (ventana flotante al guardar una orden)
// ------------------------------------------------------------

function abrirModalNota(datos) {
    var modal = $id('modal-nota');
    var numeroEl = $id('nota-numero');
    var cont = $id('nota-contenido');

    var pruebasHTML = (datos.pruebas || []).map(function (p) {
        return '<li class="text-sm text-gray-700 mb-1">' + escaparHtml(p) + '</li>';
    }).join('');

    var estadoPago;
    if (datos.saldo <= 0) {
        estadoPago = '<span class="text-emerald-700 font-bold">Completado</span>';
    } else {
        estadoPago = '<span class="text-rose-700 font-bold">Falta por liquidar: $' + datos.saldo.toFixed(2) + '</span>';
    }

    var fechaTexto = datos.fechaNacimiento
        ? datos.fechaNacimiento
        : 'No registrada';

    numeroEl.textContent = 'Orden # ' + (datos.numeroOrden || '—');
    cont.innerHTML =
        '<div class="space-y-4">' +
        '<div class="grid grid-cols-1 md:grid-cols-2 gap-4 border-b border-gray-100 pb-4">' +
            '<div><p class="text-xs text-gray-500 uppercase font-semibold">Paciente</p><p class="text-base font-semibold text-gray-900">' + escaparHtml(datos.paciente) + '</p></div>' +
            '<div><p class="text-xs text-gray-500 uppercase font-semibold">Sexo</p><p class="text-base text-gray-700">' + escaparHtml(datos.sexo) + '</p></div>' +
            '<div><p class="text-xs text-gray-500 uppercase font-semibold">Fecha de nacimiento</p><p class="text-base text-gray-700">' + escaparHtml(fechaTexto) + '</p></div>' +
            '<div><p class="text-xs text-gray-500 uppercase font-semibold">Teléfono</p><p class="text-base text-gray-700 whitespace-nowrap">' + escaparHtml(datos.telefono) + '</p></div>' +
        '</div>' +
        '<div class="border-b border-gray-100 pb-4 mb-2">' +
            '<p class="text-xs text-gray-500 uppercase font-semibold">Lista de pruebas</p>' +
            '<ul class="space-y-1">' + pruebasHTML + '</ul>' +
        '</div>' +
        '<div class="grid grid-cols-1 md:grid-cols-2 gap-4 border-b border-gray-100 pb-4 mb-2">' +
            '<div><p class="text-xs text-gray-500 uppercase font-semibold">Tipo de pago</p><p class="text-base text-gray-700">' + escaparHtml(datos.tipoPago) + '</p></div>' +
            '<div><p class="text-xs text-gray-500 uppercase font-semibold">Tipo de entrega</p><p class="text-base text-gray-700">' + escaparHtml(datos.tipoEntrega) + '</p></div>' +
        '</div>' +
        '<div class="space-y-1.5">' +
            '<p class="text-xs text-gray-500 uppercase font-semibold">Monto total</p>' +
            '<p class="text-lg font-bold text-gray-900">$' + datos.total.toFixed(2) + '</p>' +
            '<p class="text-xs text-gray-500 uppercase font-semibold">Estado del pago</p>' +
            '<p class="text-base text-gray-700">' + estadoPago + '</p>' +
        '</div>' +
        '</div>';

    // Pie con botones (se construye aqui para poder incluir "Saldar" solo cuando aplica).
    var btnSaldar = '';
    if (datos.saldo > 0 && datos.ordenId) {
        btnSaldar = '<button type="button" class="px-6 py-2.5 bg-rose-600 text-white rounded-lg font-bold hover:bg-rose-700 transition-all" data-orden-id="' + escaparHtml(datos.ordenId) + '" data-saldo="' + escaparHtml(String(datos.saldo)) + '">Saldar</button>';
    }

    cont.innerHTML +=
        '<div class="flex flex-col md:flex-row md:items-center justify-end gap-3 px-6 py-4 border-t border-slate-200">' +
            '<button type="button" class="px-4 py-2.5 bg-white border border-gray-300 rounded-lg text-gray-700 font-semibold hover:bg-gray-50 transition-all inline-flex items-center gap-2" onclick="copiarNota()"><svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 16H6a2 2 0 01-2-2V6a2 2 0 012-2h8a2 2 0 012 2v2m-6 12h8a2 2 0 002-2v-8a2 2 0 00-2-2h-8a2 2 0 00-2 2v8a2 2 0 002 2z"></path></svg>Copiar nota</button>' +
            btnSaldar +
            '<button type="button" class="px-6 py-2.5 bg-biomedin-blue text-white rounded-lg font-bold hover:bg-biomedin-blue/90 transition-all" onclick="cerrarModalNota()">Listo</button>' +
        '</div>';

    var btnSaldarEl = cont.querySelector('button[data-saldo]');
    if (btnSaldarEl) {
        btnSaldarEl.addEventListener('click', function () {
            saldarOrden(Number(this.dataset.ordenId), Number(this.dataset.saldo));
        });
    }

    modal.classList.remove('hidden');
}

function cerrarModalNota() {
    $id('modal-nota').classList.add('hidden');
    showScreen('dashboard');
}

// Copiar la nota digital al portapapeles del dispositivo
function copiarNota() {
    var cont = document.getElementById('nota-contenido');
    if (!cont) return;

    var numeroEl = $id('nota-numero');
    var numero = numeroEl ? numeroEl.textContent.trim() : '';
    var texto = (cont.innerText || cont.textContent || '').trim();
    if (numero) texto = numero + '\n' + texto;

    if (!texto) {
        mostrarAviso('aviso', 'No hay contenido para copiar.');
        return;
    }

    function alCopiar() {
        mostrarAviso('exito', 'Nota copiada al portapapeles.');
    }

    function alFallar() {
        mostrarAviso('aviso', 'No se pudo copiar automáticamente. Selecciona el texto y cópialo manualmente.');
    }

    if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(texto).then(alCopiar).catch(function () {
            if (copiarConFallback(texto)) alCopiar(); else alFallar();
        });
    } else {
        if (copiarConFallback(texto)) alCopiar(); else alFallar();
    }
}

// Respaldo para navegadores sin Clipboard API o contextos no seguros (http)
function copiarConFallback(texto) {
    var ta = document.createElement('textarea');
    ta.value = texto;
    ta.setAttribute('readonly', '');
    ta.style.position = 'fixed';
    ta.style.top = '0';
    ta.style.left = '0';
    ta.style.opacity = '0';
    document.body.appendChild(ta);
    ta.select();
    ta.setSelectionRange(0, texto.length);
    var ok = false;
    try {
        ok = document.execCommand('copy');
    } catch (e) {
        ok = false;
    }
    document.body.removeChild(ta);
    return ok;
}

// Saldar una orden desde la nota digital: registra el pago del saldo restante.
async function saldarOrden(ordenId, saldo) {
    if (!confirm('¿Registrar el pago de $' + saldo.toFixed(2) + ' para marcar esta orden como completada?')) return;

    try {
        var res = await db.insertarPago({
            orden_id: ordenId,
            monto: saldo,
            abono: 0,
            metodo_pago: 'efectivo',
            referencia: null,
        });
        if (res.error) {
            mostrarAviso('aviso', 'No se pudo saldar la orden: ' + res.error.message);
            return;
        }

        mostrarAviso('exito', 'Orden saldada correctamente.');
        await cargarDashboard(); // Refresca el dashboard para que se vea como Pagado
        cerrarModalNota();
    } catch (ex) {
        console.error('Error al saldar la orden:', ex);
        mostrarAviso('aviso', 'No se pudo saldar la orden: ' + (ex && ex.message ? ex.message : 'error desconocido'));
    }
}

// Ver nota digital de una orden desde el dashboard (boton del ojo).
// Carga paciente, pruebas, pagos y abre el modal flotante.
async function verNotaDigital(ordenId) {
    try {
        var resOrden = await db.ordenPorId(ordenId);
        if (resOrden.error) throw new Error(resOrden.error.message);
        var orden = resOrden.data;

        var resPaciente = await db.pacientePorId(orden.paciente_id);
        if (resPaciente.error) throw new Error(resPaciente.error.message);
        var paciente = resPaciente.data;

        var resDetalles = await db.detallesPorOrden(ordenId);
        var detalles = resDetalles.data || [];

        var resPagos = await db.pagosPorOrden(ordenId);
        var pagos = resPagos.data || [];

        // Lista de pruebas (solo pruebas, sin detalles padre de perfiles)
        var idsPerfiles = new Set(
            (detalles || []).filter(function (d) { return d.detalle_padre_id; }).map(function (d) { return d.detalle_padre_id; })
        );
        var pruebas = (detalles || []).filter(function (d) { return !idsPerfiles.has(d.id); });
        var pruebasNombres = pruebas.map(function (d) {
            return d.analisis && d.analisis.nombre ? d.analisis.nombre : (d.nombre || 'Prueba');
        });

        // Total pagado y metodo de pago (ultimo metodo registrado)
        var totalPagado = 0;
        var metodoPagoCodigo = '';
        (pagos || []).forEach(function (p) {
            totalPagado += Number(p.monto || 0);
            if (p.metodo_pago) metodoPagoCodigo = p.metodo_pago;
        });

        var textoTipoPago = '';
        switch (metodoPagoCodigo) {
            case 'efectivo': textoTipoPago = 'Efectivo'; break;
            case 'credito': textoTipoPago = 'T. Crédito'; break;
            case 'debito': textoTipoPago = 'T. Débito'; break;
            case 'transferencia': textoTipoPago = 'Transferencia'; break;
            default: textoTipoPago = '—';
        }

        var sexoTexto = 'No especificado';
        if (paciente.sexo === 'M') sexoTexto = 'Masculino';
        else if (paciente.sexo === 'F') sexoTexto = 'Femenino';

        var saldo = Number(orden.total || 0) - totalPagado;

        abrirModalNota({
            ordenId: orden.id,
            numeroOrden: orden.numero_orden || '—',
            paciente: ((paciente.nombre || '') + ' ' + (paciente.apellidos || '')).trim() || '—',
            sexo: sexoTexto,
            fechaNacimiento: paciente.fecha_nacimiento || 'No registrada',
            telefono: paciente.telefono || '—',
            tipoEntrega: Orden.textoTipoEntrega(orden.tipo_entrega),
            tipoPago: textoTipoPago,
            total: Number(orden.total || 0),
            pruebas: pruebasNombres,
            pagado: totalPagado,
            saldo: saldo,
        });
    } catch (ex) {
        console.error('Error al cargar nota digital:', ex);
        mostrarAviso('aviso', 'No se pudo cargar la nota digital: ' + (ex && ex.message ? ex.message : 'error desconocido'));
    }
}

// ------------------------------------------------------------
// PANTALLA ANÁLISIS CLÍNICOS (catálogo dinámico)
// ------------------------------------------------------------

async function cargarCatalogoAnalisisScreen() {
    var perfil = auth.perfilGuardado();
    if (!perfil) return;
    var tbody = document.getElementById('tabla-analisis-body');
    if (tbody) tbody.innerHTML = '<tr><td colspan="6" class="px-6 py-8 text-center text-sm text-slate-400">Cargando catálogo...</td></tr>';
    var res = await Analisis.cargarCatalogo(auth.sucursalActual());
    if (res.error) {
        if (tbody) tbody.innerHTML = '<tr><td colspan="6" class="px-6 py-8 text-center text-sm text-red-400">Error al cargar: ' + escaparHtml(res.error.message) + '</td></tr>';
        return;
    }
    analisisCatalogoCompleto = res.data || [];
    analisisFiltrados = analisisCatalogoCompleto.slice();
    paginaAnalisis = 1;
    pintarTablaAnalisis();
}

function filtrarAnalisis(termino) {
    var t = (termino || '').toLowerCase().trim();
    analisisFiltrados = analisisCatalogoCompleto.filter(function (a) {
        return !t || a.nombre.toLowerCase().indexOf(t) !== -1 || a.proveedor.toLowerCase().indexOf(t) !== -1;
    });
    paginaAnalisis = 1;
    pintarTablaAnalisis();
}

function pintarTablaAnalisis() {
    var tbody = document.getElementById('tabla-analisis-body');
    if (!tbody) return;
    var totalFilas = analisisFiltrados.length;
    var totalPaginas = Math.max(1, Math.ceil(totalFilas / POR_PAGINA_ANALISIS));
    if (paginaAnalisis > totalPaginas) paginaAnalisis = totalPaginas;
    if (paginaAnalisis < 1) paginaAnalisis = 1;

    var inicio = (paginaAnalisis - 1) * POR_PAGINA_ANALISIS;
    var filasPagina = analisisFiltrados.slice(inicio, inicio + POR_PAGINA_ANALISIS);

    if (totalFilas === 0) {
        var hayBusqueda = ($id('search-analisis').value || '').trim() !== '';
        tbody.innerHTML = '<tr><td colspan="6" class="px-6 py-8 text-center text-sm text-slate-400">' +
            (hayBusqueda ? 'Sin resultados para tu búsqueda.' : 'No hay análisis disponibles.') +
            '</td></tr>';
    } else {
        tbody.innerHTML = filasPagina.map(filaAnalisisHTML).join('');
    }

    // Info
    var infoEl = document.getElementById('analisis-info');
    if (infoEl) {
        var fin = Math.min(inicio + POR_PAGINA_ANALISIS, totalFilas);
        infoEl.textContent = 'Mostrando ' + (totalFilas > 0 ? inicio + 1 : 0) + ' a ' + fin + ' de ' + totalFilas + ' estudios';
    }

    // Paginación
    var pagActual = document.getElementById('analisis-pagina');
    var pagTotal = document.getElementById('analisis-total-paginas');
    if (pagActual) pagActual.textContent = paginaAnalisis;
    if (pagTotal) pagTotal.textContent = totalPaginas;

    var btnPrimera = document.getElementById('analisis-primera');
    var btnAnterior = document.getElementById('analisis-anterior');
    var btnSiguiente = document.getElementById('analisis-siguiente');
    var btnUltima = document.getElementById('analisis-ultima');
    if (btnPrimera) btnPrimera.disabled = paginaAnalisis === 1;
    if (btnAnterior) btnAnterior.disabled = paginaAnalisis === 1;
    if (btnSiguiente) btnSiguiente.disabled = paginaAnalisis === totalPaginas;
    if (btnUltima) btnUltima.disabled = paginaAnalisis === totalPaginas;
}

function filaAnalisisHTML(a) {
    return '<tr class="hover:bg-secondary/5 transition-colors">' +
        '<td class="px-6 py-4 text-sm font-semibold text-primary">' + escaparHtml(a.proveedor || '-') + '</td>' +
        '<td class="px-6 py-4 text-sm font-medium text-gray-700">' + escaparHtml(a.nombre) + '</td>' +
        '<td class="px-6 py-4 text-sm text-gray-500">' + escaparHtml(a.tipo_muestra || '-') + '</td>' +
        '<td class="px-6 py-4 text-sm text-gray-600 text-center"><span class="bg-secondary/10 text-secondary px-2 py-0.5 rounded text-xs font-bold">' + escaparHtml(a.dias_entrega || '-') + '</span></td>' +
        '<td class="px-6 py-4 text-sm font-bold text-primary text-right">' + escaparHtml(a.precioFormateado) + '</td>' +
        '<td class="px-6 py-4 text-sm text-gray-400 italic">' + escaparHtml(a.observaciones || '-') + '</td>' +
        '</tr>';
}

function cambiarPaginaAnalisis(delta) {
    if (delta === -100) { paginaAnalisis = 1; }
    else if (delta === 100) {
        paginaAnalisis = Math.max(1, Math.ceil(analisisFiltrados.length / POR_PAGINA_ANALISIS));
    } else {
        paginaAnalisis += delta;
    }
    pintarTablaAnalisis();
}

// ------------------------------------------------------------
// REGISTRO DE PACIENTE
// ------------------------------------------------------------
var analisisCatalogo = [];   // Array de Analisis (catálogo cargado una vez)
var ordenActual = null;       // Instancia de Orden (se reinicia al entrar a registro)

function $id(id) { return document.getElementById(id); }

// Calcula la edad usando la clase Paciente
function calcularEdad() {
    var fecha = $id('fecha-nacimiento').value;
    if (!fecha) {
        $id('edad').value = '';
        $id('edad-anios').value = '';
        return;
    }
    var temp = new Paciente({ fecha_nacimiento: fecha });
    var edad = temp.calcularEdad();
    $id('edad').value = edad.texto;
    $id('edad-anios').value = edad.anios === null ? '' : edad.anios;
}

// El selector de fecha no debe permitir fechas futuras.
function limitarFechaNacimiento() {
    var fecha = $id('fecha-nacimiento');
    if (!fecha) return;
    var hoy = new Date();
    fecha.max = hoy.getFullYear() + '-' +
        String(hoy.getMonth() + 1).padStart(2, '0') + '-' +
        String(hoy.getDate()).padStart(2, '0');
}

document.addEventListener('DOMContentLoaded', limitarFechaNacimiento);
limitarFechaNacimiento();

// Carga una sola vez el catálogo de análisis activos como instancias de Analisis
async function cargarCatalogoRegistro() {
    if (analisisCatalogo.length) return;
    var res = await Analisis.cargarCatalogo(auth.sucursalActual());
    if (res.error) { mostrarAviso('aviso', res.error.message); return; }
    analisisCatalogo = res.data || [];
}

// Escapa texto para insertarlo en HTML sin romper las etiquetas
function escaparHtml(texto) {
    if (texto === null || texto === undefined) return '';
    return String(texto)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&#39;');
}

// Catálogo de perfiles: qué análisis son perfiles y qué pruebas incluye cada uno.
// Se carga una vez (son 16 paneles) y se reparte a cada orden nueva.
var perfilesCatalogo = null;   // { [idPerfil]: [{id, nombre, orden}, ...] }

async function cargarPerfilesCatalogo() {
    if (perfilesCatalogo) return;

    var res = await negocio.catalogoDePerfiles();

    if (res.error) {
        console.error('No se pudo cargar el catálogo de perfiles:', res.error);
        perfilesCatalogo = {};
        marcarIndicadorPerfiles(0, 'ERROR');
        return;
    }

    perfilesCatalogo = res.perfiles || {};

    var cuantos = Object.keys(perfilesCatalogo).length;
    console.log('Perfiles cargados:', cuantos);
    marcarIndicadorPerfiles(cuantos);
}

// Muestra en pantalla cuántos perfiles se cargaron (para no depender de la consola).
function marcarIndicadorPerfiles(cuantos, texto) {
    var el = $id('indicador-perfiles');
    if (!el) return;

    if (cuantos === null) {
        el.textContent = 'Perfiles: ' + (texto || 'cargando...');
        el.className = 'ml-auto text-[11px] font-semibold px-2.5 py-1 rounded-full bg-gray-100 text-gray-500';
        return;
    }

    if (texto) {
        el.textContent = 'Perfiles: ' + texto;
        el.className = 'ml-auto text-[11px] font-semibold px-2.5 py-1 rounded-full bg-red-100 text-red-600';
        return;
    }

    el.textContent = 'Perfiles: ' + cuantos;

    if (cuantos > 0) {
        el.className = 'ml-auto text-[11px] font-semibold px-2.5 py-1 rounded-full bg-emerald-100 text-emerald-700';
    } else {
        el.className = 'ml-auto text-[11px] font-semibold px-2.5 py-1 rounded-full bg-amber-100 text-amber-700';
    }
}

// Pasa el catálogo de perfiles a la orden del carrito.
function aplicarPerfilesAOrden() {
    if (!ordenActual) return;

    if (typeof ComponentesDePerfiles === 'undefined') return;
    if (!perfilesCatalogo) {
        // Sin catálogo de perfiles aún: se deja vacío, la orden se guarda igual.
        ordenActual.componentes = new ComponentesDePerfiles();
        return;
    }

    ordenActual.componentes = new ComponentesDePerfiles();
    Object.keys(perfilesCatalogo).forEach(function (idPerfil) {
        ordenActual.componentes.cargar(Number(idPerfil), perfilesCatalogo[idPerfil]);
    });
}

// Busca y muestra los análisis en la lista de resultados
function buscarAnalisis(termino) {
    var resultados = Analisis.buscar(analisisCatalogo, termino);
    var cont = $id('search-results-registro');
    if (!resultados.length) {
        cont.innerHTML = '<div class="px-4 py-3 text-sm text-gray-400">Sin resultados.</div>';
        return;
    }
    cont.innerHTML = resultados.map(function (a) {
        var ya = ordenActual && ordenActual.tieneAnalisis(a.id);
        var accion = ya
            ? '<span class="text-xs font-semibold text-emerald-600">Agregado</span>'
            : '<button class="px-3 py-1 text-xs font-bold text-white bg-biomedin-teal rounded-lg hover:bg-biomedin-teal-dark transition-all" data-analisis-id="' + escaparHtml(a.id) + '">Agregar</button>';
        return '<div class="flex items-center justify-between px-4 py-3 hover:bg-gray-50 transition-colors">' +
            '<p class="text-sm font-medium text-gray-800">' + escaparHtml(a.nombre) + '</p>' +
            accion + '</div>';
    }).join('');
    cont.querySelectorAll('button[data-analisis-id]').forEach(function (btn) {
        btn.addEventListener('click', function () { agregarAlCarrito(Number(btn.dataset.analisisId)); });
    });
}

function agregarAlCarrito(analisisId) {
    if (!ordenActual || ordenActual.tieneAnalisis(analisisId)) return;
    var analisis = analisisCatalogo.find(function (a) { return a.id === analisisId; });
    if (!analisis) return;

    // Aviso: esta prueba (o el perfil que la contiene) ya está en el carrito.
    // Evita cobrar dos veces lo mismo o repetir trabajo en el laboratorio.
    var conflicto = ordenActual.conflictoSiYaEstaIncluida(analisis);
    if (conflicto) {
        var lista = conflicto.nombresPerfiles.join(', ');
        var articulo = ordenActual.esPerfil(analisisId) ? 'lo' : 'la';
        var mensaje = '“' + analisis.nombre + '” ya viene incluido dentro de: ' + lista + '.\n\n' +
            '¿Agregar' + articulo + ' de todos modos?\n\n' +
            'Se cobrará aparte y el laboratorio tendrá que repetir' +
            (articulo === 'lo' ? 'lo' : 'la') + ' en otra captura.';

        if (!confirm(mensaje)) return;
    }

    // Aviso inverso: el perfil que se agrega ya incluye pruebas sueltas
    // que están en el carrito (se cobrarían y capturarían dos veces).
    var repeticion = ordenActual.conflictoSiPerfilRepitePruebas(analisis);
    if (repeticion) {
        var yaHay = repeticion.repetidas.join(', ');
        var avisoPerfil = 'El perfil “' + repeticion.perfil + '” ya incluye: ' + yaHay + '.\n\n' +
            'Esa' + (repeticion.repetidas.length === 1 ? ' prueba está' : 's pruebas están') +
            ' en el carrito aparte, así que se cobrarían y capturarían dos veces.' +
            '\n\n¿Quitar ' + (repeticion.repetidas.length === 1 ? 'la prueba duplicada' : 'las pruebas duplicadas') +
            ' y agregar el perfil?';

        if (confirm(avisoPerfil)) {
            repeticion.repetidas.forEach(function (nombre) {
                var repetida = ordenActual.analisis.find(function (a) { return a.nombre === nombre; });
                if (repetida) ordenActual.quitarAnalisis(repetida.id);
            });
        } else {
            return;
        }
    }

    ordenActual.agregarAnalisis(analisis);
    pintarCarrito();
    if ($id('search-registro').value) buscarAnalisis($id('search-registro').value);
}

function quitarDelCarrito(analisisId) {
    if (!ordenActual) return;
    ordenActual.quitarAnalisis(analisisId);
    pintarCarrito();
    if ($id('search-registro').value) buscarAnalisis($id('search-registro').value);
}

function pintarCarrito() {
    var tbody = $id('carrito-body');
    var analisis = ordenActual ? ordenActual.analisis : [];

    if (!analisis.length) {
        tbody.innerHTML = '<tr><td colspan="3" class="px-6 py-4 text-center text-sm text-gray-400">Sin análisis agregados.</td></tr>';
    } else {
        tbody.innerHTML = analisis.map(function (a) {
            var esPerfil = ordenActual.esPerfil(a.id);
            var componentes = esPerfil ? ordenActual.componentesDe(a.id) : [];
            var detalle = '';

            // Un perfil muestra sus pruebas: el precio se cobra una sola vez.
            if (esPerfil) {
                detalle = '<div class="mt-2 pl-3 border-l-2 border-teal-100 space-y-0.5">' +
                    '<p class="text-[11px] font-semibold text-biomedin-teal uppercase tracking-wide">' +
                    'Incluye ' + componentes.length + ' prueba' + (componentes.length === 1 ? '' : 's') +
                    '</p>' +
                    componentes.map(function (c) {
                        return '<p class="text-xs text-gray-500">· ' + escaparHtml(c.nombre) + '</p>';
                    }).join('') +
                    '</div>';
            }

            return '<tr>' +
                '<td class="px-6 py-4 text-sm text-gray-800">' + escaparHtml(a.nombre) + detalle + '</td>' +
                '<td class="px-6 py-4 text-sm font-semibold text-gray-900 text-right whitespace-nowrap">' +
                    escaparHtml(a.precioFormateado) +
                    (esPerfil ? '<p class="text-[11px] font-normal text-gray-400">precio del perfil</p>' : '') +
                '</td>' +
                '<td class="px-6 py-4 text-right">' +
                    '<button class="text-xs font-semibold text-red-500 hover:text-red-700 transition-colors" ' +
                    'data-analisis-id="' + escaparHtml(a.id) + '">Quitar</button></td>' +
                '</tr>';
        }).join('');
        tbody.querySelectorAll('button[data-analisis-id]').forEach(function (btn) {
            btn.addEventListener('click', function () { quitarDelCarrito(Number(btn.dataset.analisisId)); });
        });
    }
    pintarPago();
}

// ------------------------------------------------------------
// PAGO (estilo punto de venta: total, monto entregado, cambio o saldo)
// ------------------------------------------------------------

// Recálculo en vivo usando la instancia de Orden
function pintarPago() {
    var total = ordenActual ? ordenActual.total : 0;
    var recibido = Number($id('monto-recibido').value) || 0;
    $id('total-a-pagar').textContent = '$' + total.toFixed(2);
    var cambio = recibido >= total ? recibido - total : 0;
    var saldo = recibido < total ? total - recibido : 0;
    $id('cambio').textContent = '$' + cambio.toFixed(2);
    $id('saldo-pendiente').textContent = '$' + saldo.toFixed(2);
}

// Auto-rellenar monto recibido con el total al seleccionar tarjeta (crédito/débito)
var selTipoPago = $id('tipo-pago');
if (selTipoPago) {
    selTipoPago.addEventListener('change', function () {
        var metodo = this.value;
        if (metodo === 'T. Crédito' || metodo === 'T. Débito') {
            var total = ordenActual ? ordenActual.total : 0;
            $id('monto-recibido').value = total.toFixed(2);
            pintarPago();
        }
    });
}

// Muestra un aviso flotante en la esquina superior derecha.
// tipo: 'exito' (verde, se cierra solo) o 'aviso' (rojo, requiere cerrar).
function mostrarAviso(tipo, mensaje) {
    var contenedor = $id('toast-container');
    if (!contenedor) { alert(mensaje); return; }

    var esExito = tipo === 'exito';
    var titulo = esExito ? 'Listo' : 'Aviso';
    var icono = esExito
        ? '<path d="M5 13l4 4L19 7" stroke-linecap="round" stroke-linejoin="round" stroke-width="2"></path>'
        : '<path d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z" stroke-linecap="round" stroke-linejoin="round" stroke-width="2"></path>';

    var borde = esExito
        ? 'border-emerald-200 border-l-emerald-500'
        : 'border-rose-200 border-l-rose-500';
    var iconoBg = esExito
        ? 'bg-emerald-100 text-emerald-600'
        : 'bg-rose-100 text-rose-600';
    var tituloColor = esExito ? 'text-emerald-800' : 'text-rose-800';

    // Una sola ventana a la vez para no saturar la pantalla.
    contenedor.innerHTML = '';

    var tarjeta = document.createElement('div');
    tarjeta.className = 'pointer-events-auto w-full rounded-xl border border-l-4 bg-white shadow-2xl p-4 transition-all duration-200 opacity-0 -translate-y-2 ' + borde;
    tarjeta.setAttribute('role', 'alert');
    tarjeta.innerHTML =
        '<div class="flex items-start gap-3">' +
            '<div class="w-9 h-9 rounded-full flex items-center justify-center shrink-0 ' + iconoBg + '">' +
                '<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">' + icono + '</svg>' +
            '</div>' +
            '<div class="min-w-0 flex-1">' +
                '<p class="text-sm font-bold ' + tituloColor + '">' + titulo + '</p>' +
                '<p class="text-sm text-gray-600 mt-0.5 whitespace-pre-line break-words"></p>' +
            '</div>' +
            '<button type="button" class="p-1 -m-1 text-gray-400 hover:text-gray-600 rounded transition-colors" aria-label="Cerrar aviso">' +
                '<svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path d="M6 18L18 6M6 6l12 12" stroke-linecap="round" stroke-linejoin="round" stroke-width="2"></path></svg>' +
            '</button>' +
        '</div>';

    tarjeta.querySelector('p.text-gray-600').textContent = mensaje == null ? '' : String(mensaje);
    tarjeta.querySelector('button').addEventListener('click', function () { cerrarAviso(tarjeta); });
    contenedor.appendChild(tarjeta);

    // Animación de entrada.
    requestAnimationFrame(function () {
        tarjeta.classList.remove('opacity-0', '-translate-y-2');
    });

    if (esExito) {
        setTimeout(function () { cerrarAviso(tarjeta); }, 4000);
    } else {
        // Los avisos (errores) desaparecen solos sin pulsar la X: 8 s.
        setTimeout(function () { cerrarAviso(tarjeta); }, 8000);
    }
}

function cerrarAviso(tarjeta) {
    if (!tarjeta || !tarjeta.parentNode) return;
    tarjeta.classList.add('opacity-0', '-translate-y-2');
    setTimeout(function () { tarjeta.remove(); }, 200);
}

// Valida usando las clases Paciente y Orden
function errorValidacionRegistro() {
    var paciente = new Paciente({
        nombre: $id('paciente-nombre').value.trim(),
        apellidos: $id('paciente-apellidos').value.trim(),
        telefono: $id('paciente-telefono').value.trim(),
        fecha_nacimiento: $id('fecha-nacimiento').value || null,
        sexo: Paciente.mapearSexo($id('paciente-sexo').value),
    });
    var valPaciente = paciente.validar();
    if (!valPaciente.valido) return valPaciente.error;

    if (!ordenActual || ordenActual.analisis.length === 0) return 'Agrega al menos un análisis al carrito.';
    if (!$id('tipo-entrega').value) return 'Selecciona el tipo de entrega de los resultados.';
    if (!$id('tipo-pago').value) return 'Selecciona la forma de pago.';
    if ((Number($id('monto-recibido').value) || 0) <= 0) return 'Indica el monto entregado por el cliente.';
    return '';
}

// Al pulsar Guardar: valida primero; si todo está bien muestra el modal de confirmación
function confirmarGuardar() {
    var err = errorValidacionRegistro();
    if (err) { mostrarAviso('aviso', err); return; }
    mostrarModalConfirmar();
}

function mostrarModalConfirmar() {
    $id('modal-confirmar').classList.remove('hidden');
}

function cerrarModalConfirmar() {
    $id('modal-confirmar').classList.add('hidden');
}

async function guardarConfirmado() {
    cerrarModalConfirmar();
    await guardarOrden();
}

// Guarda: construye instancias Paciente y Orden, luego llama a negocio.crearOrden(orden, perfil)
async function guardarOrden() {
    var btn = $id('btn-guardar-orden');
    var perfil = auth.perfilGuardado();
    if (!perfil) { mostrarAviso('aviso', 'Inicia sesión primero.'); return; }
    if (!sesionPermitida()) { mostrarAviso('aviso', 'Tu rol no tiene acceso a este módulo.'); return; }

    var sucursalId = auth.sucursalActual();
    if (!sucursalId) { mostrarAviso('aviso', 'Selecciona una sucursal antes de guardar.'); return; }

    var err = errorValidacionRegistro();
    if (err) { mostrarAviso('aviso', err); return; }

    // Activar estado de carga
    btn.disabled = true;
    btn.textContent = 'Guardando...';
    btn.classList.add('opacity-60', 'cursor-not-allowed');

    try {
        // 1. Construir la instancia de Paciente
        var paciente = new Paciente({
            nombre: $id('paciente-nombre').value.trim(),
            apellidos: $id('paciente-apellidos').value.trim(),
            telefono: $id('paciente-telefono').value.trim() || null,
            fecha_nacimiento: $id('fecha-nacimiento').value || null,
            sexo: Paciente.mapearSexo($id('paciente-sexo').value),
            sucursal_id: sucursalId,
        });

        // 2. Registrar el paciente en Supabase
        var resPaciente = await negocio.registrarPaciente(paciente.toJSON(), sucursalId);
        if (resPaciente.error) { mostrarAviso('aviso', resPaciente.error.message); return; }

        // Asignar el id generado por BD a la instancia
        paciente.id = resPaciente.data.id;

        // 3. Construir la instancia de Orden con el paciente registrado
        var doctor = $id('paciente-doctor').value.trim();
        var observaciones = $id('paciente-observaciones').value.trim();
        var tipoEntrega = Orden.mapearTipoEntrega($id('tipo-entrega').value);
        var tipoPago = $id('tipo-pago').value;
        var recibido = Number($id('monto-recibido').value) || 0;
        var total = ordenActual.total;

        ordenActual.paciente = paciente;
        ordenActual.doctor = doctor || 'A quien Corresponda';
        ordenActual.observaciones = observaciones || null;
        ordenActual.tipo_entrega = tipoEntrega || 'impresos';
        ordenActual.sucursal_id = sucursalId;
        ordenActual.usuario_recepcion_id = perfil.id;

        // Agregar el pago (completo o abono parcial)
        ordenActual.agregarPago({
            monto: Math.min(recibido, total),
            metodo_pago: Orden.mapearMetodoPago(tipoPago),
            abono: recibido < total ? recibido : 0,
        });

        // 4. Crear la orden en Supabase
        var resOrden = await negocio.crearOrden(ordenActual, perfil);
        if (!resOrden || resOrden.error) {
            mostrarAviso('aviso', (resOrden && resOrden.error && resOrden.error.message) || 'No se pudo crear la orden.');
            return;
        }

        mostrarAviso('exito', 'Orden ' + resOrden.data.orden.numero_orden + ' guardada correctamente.');
        limpiarRegistro();
        setTimeout(function () { showScreen('dashboard'); }, 1500);
    } catch (ex) {
        // Antes el error se perdia aqui: la orden no se guardaba y no se
        // mostraba nada. Ahora se dice que paso.
        console.error('Error al guardar la orden:', ex);
        mostrarAviso('aviso', 'No se pudo crear la orden: ' + (ex && ex.message ? ex.message : 'error desconocido'));
    } finally {
        btn.disabled = false;
        btn.textContent = 'Guardar';
        btn.classList.remove('opacity-60', 'cursor-not-allowed');
    }
}

function limpiarRegistro() {
    ['paciente-nombre', 'paciente-apellidos', 'paciente-telefono', 'paciente-doctor',
     'paciente-observaciones', 'tipo-entrega', 'tipo-pago', 'monto-recibido', 'edad', 'edad-anios', 'fecha-nacimiento'].forEach(function (i) {
        var el = $id(i);
        if (el) el.value = '';
    });
    var sexo = $id('paciente-sexo');
    if (sexo) sexo.value = '';
    iniciarOrdenActual();
    aplicarPerfilesAOrden();
    pintarCarrito();
    pintarPago();
    $id('search-results-registro').innerHTML = '';
}

// ------------------------------------------------------------
// INICIO: si ya hay sesión Y el rol es válido, entrar directo
// al dashboard. Si el rol no tiene acceso, se cierra la sesión.
// ------------------------------------------------------------
document.addEventListener('DOMContentLoaded', async function () {
    var perfil = await auth.proteger();
    if (!perfil) {
        aplicarPerfil();
        showScreen('login');
        return;
    }
    aplicarPerfil();
    showScreen('dashboard');
});

