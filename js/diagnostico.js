// ============================================================
// BioMedin - Diagnóstico del inicio de sesión (Recepción)
// Archivo: js/diagnostico.js
// ============================================================
// Muestra en el login una tarjeta con:
//   - errores de ejecución (window.onerror / promesas rechazadas)
//   - errores de configuración (URL / llave de Supabase)
//   - errores de conexión con Supabase Auth
//   - el detalle técnico del último intento de login
//
// La tarjeta NO pide ni guarda la contraseña. El botón "Copiar
// diagnóstico" sirve para enviar el detalle a soporte.
// ============================================================

var diagnosticoLogin = (function () {
    var estado = {
        error: null,
        conexion: null,
        probando: false,
        ultimaRevision: null
    };

    // --------------------------------------------------------
    // Utilidades
    // --------------------------------------------------------
    function $id(id) {
        return document.getElementById(id);
    }

    function loginVisible() {
        var pantalla = $id('screen-login');
        return !!pantalla && pantalla.classList.contains('active');
    }

    function fecha(valor) {
        if (!valor) return '—';
        try {
            return new Date(valor).toLocaleString('es-MX', { hour12: false });
        } catch (e) {
            return String(valor);
        }
    }

    function mensajeDe(error) {
        if (!error) return 'Error desconocido.';
        if (typeof error === 'string') return error;
        return error.mensaje || error.message || error.error_description || error.msg || String(error);
    }

    // Mensaje corto en español para la tarjeta; el detalle conserva el
    // mensaje original del servidor para diagnóstico.
    function mensajeVisible(error) {
        var mensaje = mensajeDe(error);
        var texto = mensaje.toLowerCase();

        if (texto.indexOf('invalid login credentials') >= 0) return 'Usuario o contraseña incorrectos.';
        if (texto.indexOf('email not confirmed') >= 0) return 'El correo todavía no está confirmado.';
        if (texto.indexOf('invalid api key') >= 0 || texto.indexOf('invalid apikey') >= 0) {
            return 'La llave pública de Supabase no es válida.';
        }
        if (texto.indexOf('failed to fetch') >= 0 || texto.indexOf('networkerror') >= 0) {
            return 'No se pudo conectar con Supabase. Revisa la conexión a internet.';
        }
        if (texto.indexOf('rate limit') >= 0 || texto.indexOf('too many requests') >= 0) {
            return 'Demasiados intentos. Espera un momento e inténtalo de nuevo.';
        }

        return ocultarSecretos(mensaje);
    }

    function configValida() {
        return typeof SUPABASE_URL === 'string' &&
            /^https?:\/\//i.test(SUPABASE_URL) &&
            typeof SUPABASE_ANON_KEY === 'string' &&
            SUPABASE_ANON_KEY.length > 10;
    }

    function keyEnmascarada() {
        if (typeof SUPABASE_ANON_KEY !== 'string' || !SUPABASE_ANON_KEY) return 'ausente';
        if (SUPABASE_ANON_KEY.length <= 16) return 'presente';
        return SUPABASE_ANON_KEY.slice(0, 10) + '…' + SUPABASE_ANON_KEY.slice(-4);
    }

    // Evita que un mensaje de error incluya una cadena de conexión o una
    // llave completa al copiar el diagnóstico.
    function ocultarSecretos(texto) {
        if (!texto) return texto;

        return String(texto)
            .replace(/(password|pwd|contrasena|contraseña|apikey|api_key)\s*[:=]\s*[^;,\r\n]+/gi, '$1=***')
            .replace(/(postgres(?:ql)?:\/\/[^:\s/]+:)[^@\s]+@/gi, '$1***@');
    }

    // Clasifica el error para elegir color y consejos.
    function clasificar(error) {
        if (!error) return 'sistema';

        if (error.tipo === 'base_datos') return 'datos';
        if (error.tipo === 'configuracion') return 'config';

        var texto = (mensajeDe(error) + ' ' + (error.name || error.nombre || '') + ' ' + (error.code || error.codigo || '')).toLowerCase();
        var status = Number(error.status || error.statusCode || 0);

        if (status >= 500) return 'servicio';

        if (/failed to fetch|networkerror|network error|load failed|timeout|abort|sin conexión|sin conexion|no se pudo conectar|tiempo de espera/.test(texto)) {
            return 'conexion';
        }

        if (/apikey|api key|supabase_url|supabase_anon_key|no configurad|configuración/.test(texto)) {
            return 'config';
        }

        if (/supabaseclient|supabase is not defined|auth is not defined|cdn|failed to load/.test(texto)) {
            return 'config';
        }

        if (/invalid login|invalid credentials|credenciales|password|contraseña|email not confirmed|correo|usuario|rol|acceso|sucursal|perfil/.test(texto)) {
            return 'acceso';
        }

        return 'sistema';
    }

    function sugerencias(error, conexion) {
        var tipo = error ? clasificar(error) : '';
        var lista = [];

        if (conexion && conexion.ok === false) {
            lista.push('Revisa que el equipo tenga internet.');
            lista.push('Confirma que la URL de Supabase sea la correcta (js/supabase_client.js).');
            lista.push('Revisa firewall, VPN o proxy de la red de la sucursal.');
            lista.push('Confirma que el proyecto de Supabase no esté pausado.');
        }

        if (tipo === 'acceso') {
            lista.push('Revisa usuario y contraseña.');
            lista.push('Confirma que el correo esté confirmado en Supabase Auth.');
            lista.push('Verifica que tu usuario tenga rol recepcion o admin en public.usuarios.');
            lista.push('Si eres recepcionista, confirma que tengas una sucursal asignada.');
            lista.push('Si el usuario existe, revisa las políticas RLS de public.usuarios.');
        }

        if (tipo === 'config' || !configValida()) {
            lista.push('Revisa js/supabase_client.js: SUPABASE_URL y SUPABASE_ANON_KEY.');
            lista.push('Comprueba que el CDN de supabase-js y los archivos js/ carguen sin errores en la consola.');
        }

        if (error && error.tipo === 'base_datos') {
            lista.push('Revisa que exista la tabla public.usuarios y que las políticas RLS permitan leer tu perfil.');
            lista.push('Comprueba que la migración del catálogo/schema de Recepción ya esté ejecutada.');
        }

        if (tipo === 'servicio') {
            lista.push('Revisa el estado del proyecto en Supabase.');
            lista.push('Vuelve a intentar en unos minutos.');
        }

        if (error || (conexion && conexion.ok === false)) {
            lista.push('Copia este diagnóstico y compártelo con soporte.');
        }

        if (lista.length === 0) {
            lista.push('Sin errores detectados.');
        }

        return lista;
    }

    function textoDiagnostico() {
        var error = estado.error;
        var conexion = estado.conexion;
        var lineas = [];

        lineas.push('DIAGNÓSTICO DE INICIO DE SESIÓN');
        lineas.push('Fecha: ' + fecha(new Date()));
        lineas.push('Página: ' + window.location.href);
        lineas.push('Navegador: ' + (navigator.userAgent || 'desconocido'));
        lineas.push('En línea: ' + (navigator.onLine ? 'sí' : 'no'));
        lineas.push('');
        lineas.push('CONFIGURACIÓN');
        lineas.push('Supabase URL: ' + (typeof SUPABASE_URL === 'string' ? SUPABASE_URL : '(sin definir)'));
        lineas.push('Llave pública: ' + keyEnmascarada());
        lineas.push('Configuración: ' + (configValida() ? 'OK' : 'INCOMPLETA'));
        lineas.push('');
        lineas.push('CONEXIÓN CON SUPABASE AUTH');
        lineas.push('Última revisión: ' + fecha(estado.ultimaRevision));

        if (estado.probando) {
            lineas.push('Estado: probando…');
        } else if (!conexion) {
            lineas.push('Estado: sin probar.');
        } else if (conexion.ok) {
            lineas.push('Estado: OK');
            lineas.push('Respuesta: ' + conexion.mensaje);
        } else {
            lineas.push('Estado: ERROR');
            lineas.push('Detalle: ' + conexion.mensaje);

            if (conexion.detalle) {
                lineas.push('Respuesta del servidor: ' + conexion.detalle);
            }
        }

        if (error) {
            lineas.push('');
            lineas.push('ÚLTIMO ERROR');
            lineas.push('Contexto: ' + (error.contexto || 'inicio de sesión'));
            lineas.push('Fecha: ' + fecha(error.capturado));
            lineas.push('Tipo: ' + clasificar(error));
            lineas.push('Mensaje: ' + mensajeDe(error));

            if (error.name) lineas.push('Nombre: ' + error.name);
            else if (error.nombre) lineas.push('Nombre: ' + error.nombre);
            if (error.code) lineas.push('Código: ' + error.code);
            else if (error.codigo) lineas.push('Código: ' + error.codigo);
            if (error.status) lineas.push('HTTP/estado: ' + error.status);
            if (error.details) lineas.push('Detalles: ' + error.details);
            if (error.hint) lineas.push('Sugerencia del servidor: ' + error.hint);
            if (error.stack) lineas.push('Traza: ' + String(error.stack).slice(0, 2000));
        }

        lineas.push('');
        lineas.push('SUGERENCIAS');
        sugerencias(error, conexion).forEach(function (s) {
            lineas.push('- ' + s);
        });

        return ocultarSecretos(lineas.join('\n'));
    }

    // --------------------------------------------------------
    // Pintado de la tarjeta
    // --------------------------------------------------------
    function aplicarTono(tono) {
        var caja = $id('diag-caja');
        var icono = $id('diag-icono');

        if (!caja || !icono) return;

        var clasesCaja = 'rounded-custom border overflow-hidden ';
        var clasesIcono = 'w-9 h-9 rounded-full flex items-center justify-center shrink-0 ';

        if (tono === 'emerald') {
            caja.className = clasesCaja + 'border-emerald-200 bg-emerald-50';
            icono.className = clasesIcono + 'bg-emerald-100 text-emerald-600';
        } else if (tono === 'amber') {
            caja.className = clasesCaja + 'border-amber-200 bg-amber-50';
            icono.className = clasesIcono + 'bg-amber-100 text-amber-600';
        } else {
            caja.className = clasesCaja + 'border-rose-200 bg-rose-50';
            icono.className = clasesIcono + 'bg-rose-100 text-rose-600';
        }
    }

    function pintarFila(id, texto, tono) {
        var fila = $id(id);
        if (!fila) return;

        fila.textContent = texto;

        var clases = 'text-[11px] ';
        if (tono === 'emerald') clases += 'text-emerald-700';
        else if (tono === 'amber') clases += 'text-amber-700';
        else if (tono === 'rose') clases += 'text-rose-700';
        else clases += 'text-slate-500';

        fila.className = clases;
    }

    function render() {
        if (!$id('login-diagnostico')) return;

        var error = estado.error;
        var conexion = estado.conexion;
        var tipo = error ? clasificar(error) : '';
        var tono = 'emerald';
        var titulo = 'Estado del sistema';
        var resumen = 'Revisando configuración y conexión…';

        if (error) {
            tono = tipo === 'acceso' ? 'amber' : 'rose';

            if (tipo === 'conexion') titulo = 'Problema de conexión';
            else if (tipo === 'datos') titulo = 'Error de base de datos';
            else if (tipo === 'servicio') titulo = 'Error del servicio';
            else if (tipo === 'acceso') titulo = 'No se pudo iniciar sesión';
            else titulo = 'Error detectado';

            resumen = mensajeVisible(error);
        } else if (conexion && conexion.ok === false) {
            tono = 'rose';
            titulo = 'Problema de conexión';
            resumen = ocultarSecretos(conexion.mensaje);
        } else if (conexion && conexion.ok) {
            resumen = 'Supabase Auth responde correctamente.';
        }

        aplicarTono(tono);

        var lblTitulo = $id('diag-titulo');
        var lblResumen = $id('diag-resumen');

        if (lblTitulo) lblTitulo.textContent = titulo;
        if (lblResumen) lblResumen.textContent = resumen;

        // Fila de configuración
        if (configValida()) {
            pintarFila('diag-config', '● Configuración: URL y llave pública presentes', 'emerald');
        } else {
            pintarFila('diag-config', '● Configuración: faltan SUPABASE_URL o SUPABASE_ANON_KEY', 'rose');
        }

        // Fila de conexión
        if (estado.probando) {
            pintarFila('diag-conexion', '● Supabase Auth: probando…', 'slate');
        } else if (!conexion) {
            pintarFila('diag-conexion', '● Supabase Auth: sin probar', 'slate');
        } else if (conexion.ok) {
            pintarFila('diag-conexion', '● Supabase Auth: correcta (' + conexion.mensaje + ')', 'emerald');
        } else {
            pintarFila('diag-conexion', '● Supabase Auth: ' + conexion.mensaje, 'rose');
        }

        // Fila del navegador / red local
        if (navigator.onLine) {
            pintarFila('diag-navegador',
                '● Navegador: en línea' +
                (estado.ultimaRevision ? ' · revisado ' + fecha(estado.ultimaRevision) : ''),
                'emerald');
        } else {
            pintarFila('diag-navegador', '● Navegador: sin internet', 'rose');
        }

        var detalle = $id('diag-texto');
        if (detalle) detalle.textContent = textoDiagnostico();
    }

    // --------------------------------------------------------
    // Mostrar / ocultar
    // --------------------------------------------------------
    function alternarDetalle(forzar) {
        var detalle = $id('diag-detalle');
        var boton = $id('diag-ver');

        if (!detalle) return;

        var abrir = typeof forzar === 'boolean'
            ? forzar
            : detalle.classList.contains('hidden');

        detalle.classList.toggle('hidden', !abrir);

        if (boton) {
            boton.textContent = abrir ? 'Ocultar detalle' : 'Ver detalle';
            boton.setAttribute('aria-expanded', abrir ? 'true' : 'false');
        }
    }

    function mostrar(abrirDetalle) {
        var tarjeta = $id('login-diagnostico');
        if (!tarjeta) return;

        var estabaOculta = tarjeta.classList.contains('hidden');

        render();
        tarjeta.classList.remove('hidden');

        if (abrirDetalle === true) {
            alternarDetalle(true);
        } else if (estabaOculta) {
            alternarDetalle(false);
        }
    }

    function ocultar() {
        var tarjeta = $id('login-diagnostico');
        if (tarjeta) tarjeta.classList.add('hidden');
    }

    function limpiar() {
        estado.error = null;
        ocultar();
    }

    // --------------------------------------------------------
    // Prueba de conexión (GoTrue /auth/v1/health)
    // --------------------------------------------------------
    function probarConexion(mostrarAlTerminar) {
        if (estado.probando) return Promise.resolve();

        if (!configValida()) {
            estado.conexion = {
                ok: false,
                tipo: 'configuracion',
                mensaje: 'Falta configuración de Supabase (URL o llave pública).',
                detalle: 'Revisa js/supabase_client.js.',
                fecha: new Date()
            };
            estado.ultimaRevision = new Date();
            render();
            if (loginVisible()) mostrar(false);
            return Promise.resolve();
        }

        estado.probando = true;
        render();

        var control = typeof AbortController !== 'undefined' ? new AbortController() : null;
        var terminar = setTimeout(function () {
            if (control) control.abort();
        }, 8000);

        var inicio = Date.now();
        var url = SUPABASE_URL.replace(/\/+$/, '') + '/auth/v1/health';
        var peticion;

        try {
            peticion = fetch(url, {
                method: 'GET',
                cache: 'no-store',
                headers: {
                    apikey: SUPABASE_ANON_KEY,
                    Authorization: 'Bearer ' + SUPABASE_ANON_KEY
                },
                signal: control ? control.signal : undefined
            });
        } catch (error) {
            clearTimeout(terminar);
            estado.probando = false;
            estado.conexion = {
                ok: false,
                mensaje: 'No se pudo iniciar la conexión con Supabase.',
                detalle: mensajeDe(error),
                fecha: new Date()
            };
            estado.ultimaRevision = new Date();
            render();
            if (loginVisible()) mostrar(false);
            return Promise.resolve();
        }

        return peticion.then(function (respuesta) {
            return respuesta.text().catch(function () {
                return '';
            }).then(function (texto) {
                var ms = Date.now() - inicio;
                var mensaje;

                if (respuesta.ok) {
                    mensaje = 'HTTP ' + respuesta.status +
                        (respuesta.statusText ? ' ' + respuesta.statusText : '') +
                        ' · ' + ms + ' ms';
                } else if (respuesta.status === 401 || respuesta.status === 403) {
                    mensaje = 'Supabase rechazó la llave pública (HTTP ' + respuesta.status + ').';
                } else if (respuesta.status === 404) {
                    mensaje = 'La URL de Supabase no responde (HTTP 404).';
                } else {
                    mensaje = 'Supabase respondió HTTP ' + respuesta.status +
                        (respuesta.statusText ? ' ' + respuesta.statusText : '') + '.';
                }

                estado.conexion = {
                    ok: respuesta.ok,
                    status: respuesta.status,
                    ms: ms,
                    mensaje: mensaje,
                    detalle: texto ? texto.slice(0, 500) : '',
                    fecha: new Date()
                };
            });
        }).catch(function (error) {
            var ms = Date.now() - inicio;
            var abortado = error && (error.name === 'AbortError' || /abort/i.test(error.message || ''));

            estado.conexion = {
                ok: false,
                mensaje: abortado
                    ? 'Tiempo de espera agotado al conectar con Supabase (8 s).'
                    : 'No se pudo conectar con Supabase.',
                detalle: mensajeDe(error) + (error && error.name ? ' (' + error.name + ')' : ''),
                ms: ms,
                fecha: new Date()
            };
        }).then(function () {
            clearTimeout(terminar);
            estado.probando = false;
            estado.ultimaRevision = new Date();
            render();

            if (loginVisible() &&
                (mostrarAlTerminar || (estado.conexion && estado.conexion.ok === false))) {
                mostrar(false);
            }
        });
    }

    // --------------------------------------------------------
    // Registrar un error de ejecución o de login
    // --------------------------------------------------------
    function registrarError(error, contexto) {
        var original = error;

        if (typeof error === 'string') {
            original = { message: error };
        }

        estado.error = {
            mensaje: mensajeDe(original),
            nombre: original && original.name ? original.name : '',
            codigo: original && (original.code || original.error_code) ? (original.code || original.error_code) : '',
            status: original && (original.status || original.statusCode) ? (original.status || original.statusCode) : '',
            details: original && original.details ? original.details : '',
            hint: original && original.hint ? original.hint : '',
            stack: original && original.stack ? original.stack : '',
            tipo: original && original.tipo ? original.tipo : '',
            contexto: contexto || 'inicio de sesión',
            capturado: new Date()
        };

        mostrar(false);

        // Refresca la prueba de conexión: si el login falló por red, la
        // tarjeta muestra el estado real en lugar de solo el mensaje.
        probarConexion(false);
    }

    // --------------------------------------------------------
    // Copiar al portapapeles
    // --------------------------------------------------------
    function copiar() {
        var texto = textoDiagnostico();
        var boton = $id('diag-copiar');

        function listo() {
            if (!boton) return;
            boton.textContent = 'Copiado';
            setTimeout(function () {
                boton.textContent = 'Copiar diagnóstico';
            }, 1600);
        }

        if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(texto).then(listo).catch(copiarRespaldo);
            return;
        }

        copiarRespaldo();

        function copiarRespaldo() {
            var area = document.createElement('textarea');
            area.value = texto;
            area.setAttribute('readonly', 'readonly');
            area.style.position = 'fixed';
            area.style.left = '-9999px';
            document.body.appendChild(area);
            area.select();

            try {
                document.execCommand('copy');
                listo();
            } catch (e) {
                window.alert('No se pudo copiar el diagnóstico. Selecciona el texto y cópialo manualmente.');
            } finally {
                document.body.removeChild(area);
            }
        }
    }

    // --------------------------------------------------------
    // Arranque y errores globales
    // --------------------------------------------------------
    document.addEventListener('DOMContentLoaded', function () {
        // La conexión se prueba al abrir. Si falla, la tarjeta aparece sola.
        setTimeout(function () {
            if (loginVisible()) probarConexion(false);
        }, 250);

        window.addEventListener('online', function () {
            if (loginVisible()) probarConexion(false);
        });

        window.addEventListener('offline', function () {
            if (!loginVisible()) return;

            estado.conexion = {
                ok: false,
                mensaje: 'El navegador está sin internet.',
                detalle: 'Evento offline',
                fecha: new Date()
            };
            estado.ultimaRevision = new Date();
            mostrar(false);
        });

        window.addEventListener('error', function (evento) {
            if (!loginVisible()) return;
            if (!evento || (!evento.error && !evento.message)) return;

            registrarError(evento.error || { message: evento.message }, 'Error de ejecución');
        });

        window.addEventListener('unhandledrejection', function (evento) {
            if (!loginVisible()) return;
            if (!evento || !evento.reason) return;

            registrarError(evento.reason, 'Promesa rechazada');
        });
    });

    return {
        mostrar: mostrar,
        ocultar: ocultar,
        limpiar: limpiar,
        alternarDetalle: alternarDetalle,
        probarConexion: probarConexion,
        registrarError: registrarError,
        copiar: copiar,
        textoDiagnostico: textoDiagnostico
    };
})();
