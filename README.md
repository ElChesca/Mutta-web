# MUTTÖ Sunset

Landing web de **MUTTÖ Sunset** (sábado 19 de diciembre, Boxes Potrero de los Funes, San Luis). Paleta del afiche: fondo `#141118`, agua `#2C2336`, sol `#F6A34C`, crema `#F6F2E7` y gris cálido `#B7AFA6`, con Montserrat e Inter.

## Requisitos

- Flutter stable (el entorno de desarrollo de este repo usó 3.47).
- Chrome, para `flutter run -d chrome`.

## Cómo correrlo

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d chrome
```

La ruta de la landing es `/` con path URL strategy (sin `#`).

Build de producción:

```bash
flutter build web --release
```

La salida queda en `build/web`. Se puede servir con cualquier hosting estático.

## Tests

```bash
flutter analyze
flutter test
```

Hay tests de texto del JSON, el countdown y el FAQ.

## Arquitectura

- `lib/core`: `ThemeData`, `ColorScheme` y `MuttaTokens` (`ThemeExtension`) con color, spacing, radios y glow. Los widgets leen el tema; no hardcodean la paleta.
- `lib/data`: `assets/content/event.v2.json`, modelos `json_serializable` y `EventRepository`.
- `lib/features/landing`: presentación, notifiers de Riverpod (countdown, FAQ, menú móvil, newsletter) y navegación por scroll.
- `go_router` publica la landing en `/`.

Breakpoints con `LayoutBuilder`: móvil &lt; 768, tablet 768–1024, desktop &gt; 1024, ancho máximo 1320.

## Despliegue en Vercel

El build corre **en Vercel**. No hace falta subir `build/web`.

1. Entrá a [vercel.com/new](https://vercel.com/new) e importá el repositorio de GitHub `ElChesca/Mutta-web`.
2. Framework preset: **Other** (el `vercel.json` ya fija los comandos).
3. Production Branch: **`main`**. Los pushes a `main` despliegan producción. El resto de las ramas, incluido el PR, generan preview.
4. No hace falta definir variables de entorno para la landing estática.
5. Deploy. Vercel ejecuta:
   - `installCommand`: `bash scripts/vercel-build.sh install` — clona Flutter stable (`git clone --depth 1 -b stable`), `flutter config --enable-web`, `flutter pub get` y `build_runner` si el proyecto lo declara.
   - `buildCommand`: `bash scripts/vercel-build.sh build` — `flutter build web --release`.
6. `outputDirectory` es `build/web`. El rewrite `/(.*) → /index.html` deja funcionar la path URL strategy: un refresh en cualquier ruta sirve la app. Los archivos que sí existen (`assets/`, `canvaskit/`, JS) se sirven antes del rewrite.
7. Caché: las imágenes bajo `assets/` y `canvaskit/` salen con `Cache-Control: public, max-age=31536000, immutable`. El evento se publica como `event.v2.json` porque `event.json` quedó guardado un año como `immutable` y el navegador no lo vuelve a pedir. `event.v2.json`, `event.json`, `AssetManifest.bin`, `AssetManifest.bin.json` y `AssetManifest.json` salen con `no-cache, no-store, must-revalidate`. Igual `index.html`, `/`, `flutter_bootstrap.js`, `flutter_service_worker.js`, `flutter.js`, `main.dart.js` y `version.json`. Vercel usa el header más específico.
8. El `<link rel="manifest">` lleva `crossorigin="use-credentials"` para que el manifest cargue en los previews con Deployment Protection.

En local, el mismo pipeline completo es:

```bash
bash scripts/vercel-build.sh
```

La primera vez clona Flutter en `$HOME/flutter` (o en `$FLUTTER_HOME` si está definido). Si `flutter` ya está en el `PATH`, lo reutiliza.

Los assets bajo `assets/` no llevan hash en el nombre. Si cambiás una imagen y el CDN sigue sirviendo la anterior, purgá la caché de ese deployment en Vercel.

## Pendientes

- Golden tests de componentes. Por ahora solo hay tests de comportamiento.
- Venta de entradas: «Comprar entradas», el header y la barra móvil abren `event.ticketsUrl` (TuEntrada) en una pestaña nueva. No hay grilla de entradas ni pulsera. La Experiencia General y el plano del predio están en la landing.
- El isotipo provisorio vive en `assets/brand/isotipo.svg`. El wordmark es texto Montserrat Black.
- Newsletter: valida el email y deja el estado en pendiente de integración. No envía datos a ningún servicio.
- La muestra sonora del lineup solo alterna play/pausa. El mockup no incluye un archivo de audio.
- Términos de admisión y políticas de privacidad no tienen página en el mockup.
- No hay sección Galería: el ítem del header lleva al lineup, que es el bloque fotográfico.

## Desvíos respecto del mockup

- El fondo es el violeta casi negro del afiche (`#141118`), no el negro neutro anterior.
- El acento es el sol del afiche (`#F6A34C`).
- El countdown apunta al sábado 19 de diciembre de 2026 a las 17:00 (ART), no al temporizador de demostración del HTML (`hoy + 24 días`).
- Las tarjetas usan radio 24 y los anidados 16, según la sección de formas del design system.
- Los labels y los botones van en mayúsculas. Los títulos quedan en la caja del texto.
- La compra sigue siendo un placeholder.
- A pedido de Fede, no se muestran la grilla de entradas ni la pulsera del mockup. El plano del predio y el texto de la Experiencia General se sumaron después, desde las publicaciones.
- El isotipo es un SVG provisorio, fácil de reemplazar en `assets/brand/isotipo.svg`.
