# CSS de Recepción (Tailwind compilado)

`css/tailwind.css` ya **no** es el CDN: es CSS real generado con Tailwind CLI a partir de
`index.html` y `js/**/*.js`. Pesa ~30 KB y no ejecuta JavaScript en el navegador.

## Cuando agregues o cambies clases en el HTML/JS

Hay que recompilar, si no las clases nuevas no existen en el CSS:

```powershell
cd C:\Proyecto_BioMedin\Recepcion
npm run css:build
```

La primera vez (o si borras `node_modules`):

```powershell
npm install
```

Durante desarrollo, para que se recompile solo al guardar:

```powershell
npm run css:watch
```

## Dónde está la configuración

- Colores de marca, tipografía y bordes: `tailwind.config.js`
  (antes en `js/config.js`, que quedó como referencia y ya no se carga).
- Archivo de entrada: `src/tailwind-entrada.css`
  (solo los `@tailwind base/components/utilities`).
- Estilos propios que no son Tailwind: `css/styles.css`.

## Nota

El respaldo del archivo equivocado que estaba antes (el JS del CDN guardado como `.css`)
quedó en `css/tailwind-play-cdn.bak.js`. Se puede borrar.

## Pendiente si se quiere trabajar sin internet

Todavía se cargan desde CDN:

- `https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2` (index.html)
- `https://fonts.googleapis.com/...` (tipografía Inter)

Tailwind ya es 100 % local.
