# ADR 0001 — Flutter para la app

Fecha: 2026-12-07 · Estado: aceptada · Reemplaza a la versión React Native + Expo (sus ADR siguen en el historial de git).

## Contexto

Tónica necesita animaciones ricas (personaje, juegos, instrumentos que reaccionan al sonido), latencia baja entre tocar y ver la respuesta (< 100 ms) y las mismas pantallas en Android, iOS y web. La Fase 0 en React Native funcionó, pero el dibujo con SVG y el puente de audio hacían costoso ir más allá en lo visual.

## Decisión

Flutter estable (3.50) con Dart 3.14. Todo se dibuja con el motor propio de Flutter (`CustomPainter` + `AnimationController`), sin depender de componentes nativos. Material viene del paquete `material_ui` (Flutter lo separó del SDK en 3.47) y las transiciones de iOS de `cupertino_ui`.

- Rutas: `go_router`. Textos: `gen-l10n` con `lib/l10n/app_es.arb`.
- Lint: `very_good_analysis` (estricto) con `public_member_api_docs` y `unnecessary_type_name_in_constructor` desactivados (ver `analysis_options.yaml`).
- Fuente: Nunito (OFL) empaquetada en `assets/fonts/`, para que la app no la descargue (modo avión).
- Web: compilar con `--no-web-resources-cdn` para que CanvasKit venga dentro del build y funcione sin internet.
- Estado compartido: `Inject<T>` (un `InheritedWidget` genérico en `lib/ui/inject.dart`) + `ValueNotifier`, hasta que dos features compartan estado (entonces Riverpod).

## Consecuencias

- Una sola base de código dibuja igual en las tres plataformas; las animaciones corren a 60–120 fps sin puente.
- Juan aprende Dart: los PR explican en una línea lo que no sea obvio.
- El código React Native quedó en `legacy/react-native/` hasta cerrar la Fase 0 en Flutter y luego se borró (2026-12-07); el historial de git lo conserva.
