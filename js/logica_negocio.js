// ============================================================
// BioMedin - ENSAMBLADOR DE LÓGICA DE NEGOCIO
// Archivo: js/logica_negocio.js
// ============================================================
// Cada pantalla define su pedazo de lógica en un archivo JS.
// Aquí se combinan en UN solo objeto `negocio` para que las
// pantallas llamen siempre `negocio.operacion()`.
//
// Cargar DESPUÉS de los archivos de lógica:
//   <script src="js/logica/comun.js"></script>
//   <script src="js/logica/analisis.js"></script>
//   <script src="js/logica/registro.js"></script>
//   <script src="js/logica/menu_Principal.js"></script>
//   <script src="js/logica_negocio.js"></script>
// ============================================================

const negocio = Object.assign(
  {},
  negocioComun,
  negocioAnalisis,
  negocioRegistro,
  negocioDashboard
);
