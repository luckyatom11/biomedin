// ============================================================
// BioMedin - Configuración de Tailwind (OBSOLETO)
// Archivo: js/config.js
//
// Ya NO se carga desde index.html. Los colores de marca viven en
// tailwind.config.js y el CSS se compila con `npm run css:build`.
// Se conserva solo como referencia del tema original.
// ============================================================
tailwind.config = {
  theme: {
    extend: {
      colors: {
        brand: { primary: '#1d428a', secondary: '#40c1ac', surface: '#f8f9fa', border: '#d9dadb', text: '#1a1c1e' },
        primary: '#1d4189',
        secondary: '#36c5b9',
        surface: '#f4f7f9',
        'surface-container': '#ffffff',
        'surface-dim': '#e2e8f0',
        'biomedin-blue': '#1a3a8a',
        'biomedin-teal': '#2dd4bf',
        'biomedin-teal-dark': '#0d9488',
        'biomedin-teal-light': '#f0fdfa',
      },
      fontFamily: { sans: ['Inter', 'sans-serif'] },
      borderRadius: { 'custom': '4px' }
    }
  }
}
