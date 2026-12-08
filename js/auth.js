// ============================================================
// BioMedin - Autenticación y control de acceso (Supabase Auth)
// Archivo: js/auth.js
// ============================================================
// El LOGIN usa Supabase Auth (auth.users).
// public.usuarios guarda rol + sucursal y se vincula por EMAIL.
// ============================================================
// Esta es la web de RECEPCIÓN. El rol se valida en el login:
//   - 'recepcion'  → entra, trabaja en SU sucursal
//   - 'admin'      → entra, puede ELEGIR sucursal
//   - 'laboratorio'→ RECHAZADO (usa la app de escritorio WinForms)
// ============================================================

// Roles con acceso a este módulo
const ROLES_RECEPCION = ["recepcion", "admin"];

// Etiquetas legibles por rol
const ETIQUETA_ROL = {
  recepcion: "Recepcionista",
  admin: "Administrador",
  laboratorio: "Laboratorista",
};

const auth = {
  // Iniciar sesión con email y contraseña
  async login(email, password) {
    const { data, error } = await supabaseClient.auth.signInWithPassword({ email, password });
    if (error) return { error };

    const perfil = await this.obtenerPerfil(data.user.email);
    if (!perfil) {
      await this.cerrarSesionRemota();

      // Si la consulta del perfil falló por red/BD, se conserva el error
      // real para que el login muestre el detalle en la tarjeta de
      // diagnóstico en lugar de un genérico "no tiene perfil".
      if (this.ultimoErrorPerfil) {
        const causa = this.ultimoErrorPerfil;
        const error = new Error(
          "No se pudo consultar tu perfil en la base de datos. " +
          "Revisa la conexión o los permisos de la tabla public.usuarios."
        );

        error.tipo = "base_datos";
        error.code = causa.code || "";
        error.status = causa.status || "";
        error.details = [causa.message, causa.details, causa.hint]
          .filter(Boolean)
          .join(" · ");
        error.hint = causa.hint || "";
        return { error };
      }

      return { error: new Error("Este email no tiene perfil de usuario en el sistema.") };
    }

    // --- CONTROL DE ACCESO POR ROL -------------------------------
    if (!ROLES_RECEPCION.includes(perfil.rol)) {
      await this.cerrarSesionRemota();
      return { error: this.errorRol(perfil.rol) };
    }

    // Un recepcionista siempre necesita sucursal asignada
    if (perfil.rol === "recepcion" && !perfil.sucursal_id) {
      await this.cerrarSesionRemota();
      return { error: new Error("Tu cuenta no tiene sucursal asignada. Contacta al administrador.") };
    }

    // El admin arranca en su sucursal (puede ser null) o en la primera disponible
    if (perfil.rol === "admin") {
      const guardada = this.sucursalActualGuardada();
      const inicial = guardada || perfil.sucursal_id || (await this.primeraSucursalId());
      this.guardarSucursalActual(inicial);
    }

    localStorage.setItem("bm_perfil", JSON.stringify(perfil));
    return { data, perfil };
  },

  // Mensaje de rechazo según el rol que intentó entrar
  errorRol(rol) {
    if (rol === "laboratorio") {
      return new Error(
        "Tu cuenta es de Laboratorio. Para capturar y verificar resultados debes entrar desde la app de escritorio."
      );
    }
    return new Error(`Tu rol (${rol || "desconocido"}) no tiene acceso a este módulo de Recepción.`);
  },

  // Cerrar sesión (limpia también la sucursal elegida por el admin)
  async logout() {
    localStorage.removeItem("bm_perfil");
    localStorage.removeItem("bm_sucursal_actual");

    // Si no hay red, la sesión local ya quedó limpia; no se deja que un
    // error de signOut impida volver al login.
    await this.cerrarSesionRemota();
  },

  // Cierra la sesión en Supabase sin romper el flujo si no hay red.
  async cerrarSesionRemota() {
    try {
      await supabaseClient.auth.signOut();
    } catch (e) {
      // Sin conexión: se ignora el error del cierre remoto.
    }
  },

  // Obtener el perfil (rol, sucursal) del usuario autenticado
  async obtenerPerfil(email) {
    this.ultimoErrorPerfil = null;

    if (!email) return null;

    const { data, error } = await supabaseClient
      .from("usuarios")
      .select("id, nombre, email, rol, sucursal_id, activo, sucursal:sucursales(id, nombre)")
      .eq("email", email)
      .eq("activo", true)
      .maybeSingle();

    if (error) {
      // Se guarda para que el login pueda explicar si falló la red, la
      // tabla o una política RLS en lugar de decir "no tiene perfil".
      this.ultimoErrorPerfil = error;
      return null;
    }

    this.ultimoErrorPerfil = null;
    return data || null;
  },

  // Email del usuario con sesión de Supabase activa
  async emailSesion() {
    const { data } = await supabaseClient.auth.getUser();
    return data?.user?.email || null;
  },

  // ¿Hay sesión activa?
  async tieneSesion() {
    const { data } = await supabaseClient.auth.getSession();
    return !!data.session;
  },

  // Perfil guardado en localStorage (para uso inmediato en la UI)
  perfilGuardado() {
    try {
      return JSON.parse(localStorage.getItem("bm_perfil") || "null");
    } catch {
      return null;
    }
  },

  // ----------------------------------------------------------
  // CONTROL DE ACCESO
  // ----------------------------------------------------------

  // ¿El perfil actual tiene un rol permitido?
  tieneRol(perfil, rolesPermitidos = ROLES_RECEPCION) {
    return !!perfil && rolesPermitidos.includes(perfil.rol);
  },

  // Etiqueta legible del rol ("Recepcionista", "Administrador"...)
  etiquetaRol(perfil) {
    const rol = perfil ? perfil.rol : null;
    return ETIQUETA_ROL[rol] || "Usuario";
  },

  // ----------------------------------------------------------
  // VALIDAR ACCESO A UNA PANTALLA
  // ----------------------------------------------------------
  // Valida sesión + rol. Si algo falla, limpia la sesión y manda
  // al login. Devuelve el perfil o null.
  async proteger(rolPermitido = ROLES_RECEPCION) {
    if (!(await this.tieneSesion())) {
      this.limpiarYIrAlLogin();
      return null;
    }

    // Se relee el perfil desde la BD (no confiar solo en localStorage:
    // el rol o el estado 'activo' pudieron cambiar en el servidor).
    const perfil = await this.obtenerPerfil(await this.emailSesion());

    if (!perfil) {
      const causa = this.ultimoErrorPerfil;

      await this.logout();
      window.location.hash = "#login";

      if (causa && window.diagnosticoLogin) {
        diagnosticoLogin.registrarError({
          message: "No se pudo leer tu perfil en la base de datos. Revisa la conexión o los permisos de public.usuarios.",
          tipo: "base_datos",
          code: causa.code || "",
          status: causa.status || "",
          details: [causa.message, causa.details, causa.hint].filter(Boolean).join(" · "),
          hint: causa.hint || ""
        }, "Validación de sesión");
      }

      return null;
    }

    if (!this.tieneRol(perfil, rolPermitido)) {
      await this.logout();
      window.location.hash = "#login";
      this.aviso(this.errorRol(perfil.rol));
      return null;
    }

    // Refresca el perfil en localStorage con los datos actuales
    localStorage.setItem("bm_perfil", JSON.stringify(perfil));
    return perfil;
  },

  limpiarYIrAlLogin() {
    localStorage.removeItem("bm_perfil");
    localStorage.removeItem("bm_sucursal_actual");
    window.location.hash = "#login";
  },

  aviso(mensaje) {
    if (!mensaje) return;
    // Usa la ventana flotante de app.js cuando está disponible.
    if (typeof mostrarAviso === 'function') {
      mostrarAviso('aviso', mensaje);
      return;
    }
    alert(mensaje);
  },

  // ----------------------------------------------------------
  // SUCURSAL
  // ----------------------------------------------------------
  // El recepcionista SIEMPRE usa su sucursal asignada.
  // El admin puede elegir cualquiera.
  sucursalActualGuardada() {
    try {
      return JSON.parse(localStorage.getItem("bm_sucursal_actual") || "null");
    } catch {
      return null;
    }
  },

  guardarSucursalActual(sucursalId) {
    localStorage.setItem("bm_sucursal_actual", JSON.stringify(sucursalId ?? null));
  },

  // Id de sucursal con el que se filtra todo en esta sesión
  sucursalActual() {
    const perfil = this.perfilGuardado();
    if (!perfil) return null;
    if (perfil.rol === "admin") {
      return this.sucursalActualGuardada() ?? perfil.sucursal_id ?? null;
    }
    return perfil.sucursal_id ?? null;
  },

  async primeraSucursalId() {
    const { data } = await db.sucursales();
    return data && data.length ? data[0].id : null;
  },
};
