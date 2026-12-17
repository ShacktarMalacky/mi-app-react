# Mi App React

Aplicación frontend experimental construida con React 18, Vite y JavaScript. La interfaz actual es pequeña; el paquete no incluye backend, autenticación, pagos, moderación, marketplace, contenedores, Kubernetes ni dashboards de Grafana. El README anterior enumeraba sistemas y carpetas que no existen en este repositorio; esta guía describe el contenido real.

## Requisitos

- Node.js 18 o posterior.
- npm.

## Desarrollo

```sh
npm ci
npm run dev
```

Vite muestra la dirección local en la terminal. Para generar el bundle y revisarlo localmente:

```sh
npm run build
npm run preview
```

El paquete define `dev`, `build` y `preview`; no define `start`, `test`, `lint`, `format` ni scripts de contenedor. La CI verifica actualmente el build de Vite.

## Estructura real

- `src/App.jsx` y `src/main.jsx`: punto de entrada React.
- `index.html`: documento que carga Vite.
- `game.js`, `style.css` y `scripts/mods-unificado.sh`: utilidades/experimentos independientes de la aplicación React.
- `style-native-sample.js.txt`: archivo de ejemplo, no integrado por Vite.

El script Android de `scripts/mods-unificado.sh` requiere Termux, Java/Javac, `zip`, `inotifywait` y carpetas de mods locales. Está separado de la app web y debe revisarse antes de ejecutarlo. Aunque su comentario menciona `--config`, el script actual no procesa el contenido del archivo de configuración; las rutas se toman de variables de entorno y valores por defecto.

## Seguridad y alcance

No hay backend de usuarios ni procesamiento de pagos en el código incluido. No añadas claves privadas a archivos `VITE_*`: cualquier valor usado por el bundle del navegador puede ser público. El mod builder escribe archivos en ubicaciones configurables bajo el entorno local; confirma `MODSRC`, `MINDU_MODS` y `PKGNAME` antes de iniciarlo.

## Contribuir

Haz los cambios en una rama y valida `npm ci` y `npm run build` antes de abrir un pull request.
