/** @type {import('tailwindcss').Config} */
// Equivalente a js/config.js (que ya no se carga en index.html).
// Los colores de marca se mantienen iguales a los del mockup.
module.exports = {
  content: ['./index.html', './js/**/*.js'],
  theme: {
    extend: {
      colors: {
        brand: {
          primary: '#1d428a',
          secondary: '#40c1ac',
          surface: '#f8f9fa',
          border: '#d9dadb',
          text: '#1a1c1e'
        },
        primary: '#1d4189',
        secondary: '#36c5b9',
        'secondary-container': '#ccfbf1',
        surface: '#f4f7f9',
        'surface-container': '#ffffff',
        'surface-dim': '#e2e8f0',
        'biomedin-blue': '#1a3a8a',
        'biomedin-teal': '#2dd4bf',
        'biomedin-teal-dark': '#0d9488',
        'biomedin-teal-light': '#f0fdfa'
      },
      fontFamily: {
        sans: ['Inter', 'sans-serif']
      },
      borderRadius: {
        custom: '4px'
      }
    }
  },
  plugins: [
    require('@tailwindcss/forms'),
    require('@tailwindcss/container-queries')
  ]
};
