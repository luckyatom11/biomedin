// ============================================================
// BioMedin - MODELO: PACIENTE
// Archivo: js/modelos/paciente.js
// ============================================================

class Paciente {
  constructor({ id, nombre, apellidos, telefono, fecha_nacimiento, sexo, sucursal_id }) {
    this.id = id || null;
    this.nombre = nombre || '';
    this.apellidos = apellidos || '';
    this.telefono = telefono || '';
    this.fecha_nacimiento = fecha_nacimiento || null;
    this.sexo = sexo || null;
    this.sucursal_id = sucursal_id || null;
  }

  // Nombre completo
  get nombreCompleto() {
    return (this.nombre + ' ' + this.apellidos).trim();
  }

  // Sexo en texto legible
  get sexoTexto() {
    if (this.sexo === 'M') return 'Masculino';
    if (this.sexo === 'F') return 'Femenino';
    return 'No especificado';
  }

  // Mapea texto del formulario a código de BD: 'Masculino' → 'M'
  static mapearSexo(texto) {
    if (texto === 'Masculino') return 'M';
    if (texto === 'Femenino') return 'F';
    return null;
  }

  // Calcula la edad a partir de la fecha de nacimiento
  calcularEdad() {
    if (!this.fecha_nacimiento) {
      return { anios: null, meses: null, dias: null, texto: '' };
    }
    var hoy = new Date();
    var nac = new Date(this.fecha_nacimiento + 'T00:00:00');

    // Una fecha futura o mal formada no produce una edad valida.
    if (isNaN(nac.getTime()) || nac > hoy) {
      return { anios: null, meses: null, dias: null, texto: '' };
    }

    var anios = hoy.getFullYear() - nac.getFullYear();
    var meses = hoy.getMonth() - nac.getMonth();
    var dias = hoy.getDate() - nac.getDate();
    if (dias < 0) {
      meses--;
      dias += new Date(hoy.getFullYear(), hoy.getMonth(), 0).getDate();
    }
    if (meses < 0) {
      anios--;
      meses += 12;
    }
    return {
      anios: anios,
      meses: meses,
      dias: dias,
      texto: anios + ' años, ' + meses + ' meses, ' + dias + ' días',
    };
  }

  // Valida los campos obligatorios y reglas
  validar() {
    var reLetras = /^[A-Za-zÁÉÍÓÚÜáéíóúüñÑ\s]+$/;

    if (!this.nombre || !this.apellidos) {
      return { valido: false, error: 'Nombre y apellidos son obligatorios.' };
    }
    if (!reLetras.test(this.nombre) || !reLetras.test(this.apellidos)) {
      return { valido: false, error: 'El nombre y los apellidos solo pueden contener letras y espacios.' };
    }
    if (!this.fecha_nacimiento) {
      return { valido: false, error: 'La fecha de nacimiento es obligatoria para calcular la edad.' };
    }
    var nacimiento = new Date(this.fecha_nacimiento + 'T00:00:00');
    if (isNaN(nacimiento.getTime())) {
      return { valido: false, error: 'La fecha de nacimiento no es válida.' };
    }
    if (nacimiento > new Date()) {
      return { valido: false, error: 'La fecha de nacimiento no puede ser una fecha futura.' };
    }
    if (!this.sexo) {
      return { valido: false, error: 'Selecciona el sexo del paciente.' };
    }
    if (this.telefono && !/^\d{10}$/.test(this.telefono)) {
      return { valido: false, error: 'El teléfono debe tener exactamente 10 dígitos.' };
    }
    return { valido: true, error: '' };
  }

  // Objeto listo para enviar a Supabase (insert)
  toJSON() {
    return {
      nombre: this.nombre,
      apellidos: this.apellidos,
      telefono: this.telefono || null,
      fecha_nacimiento: this.fecha_nacimiento || null,
      sexo: this.sexo || null,
      sucursal_id: this.sucursal_id,
    };
  }

  // Crea una instancia desde una fila de Supabase
  static desdeSupabase(row) {
    return new Paciente(row);
  }
}
