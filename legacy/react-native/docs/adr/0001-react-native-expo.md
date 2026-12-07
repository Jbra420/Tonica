# ADR 0001: React Native + Expo como plataforma de la app

- Estado: aceptada
- Fecha: 2026-12-07

## Contexto

Tónica debe funcionar en Android, iOS y web con un solo código, sin servidor propio y
sin internet. Necesita escuchar el micrófono con baja latencia (afinador y juegos de
oído, menos de 100 ms entre tocar y ver la respuesta) y leer teclados MIDI por USB y
Bluetooth. Safari no soporta Web MIDI, así que una PWA sola no sirve para el piano en
iPhone. El autor ya domina TypeScript.

## Decisión

Usamos React Native con Expo (SDK 58, React Native 0.88) en TypeScript `strict` y
`expo-router`. El audio va con `react-native-audio-api`, que ofrece la Web Audio API en
iOS, Android y web; así `pitchy` y `tonal` corren igual en todas las plataformas. Como
esa librería trae código nativo, la app se ejecuta con un **development build**
(`expo-dev-client`), no con Expo Go. La web se exporta como sitio estático
(`web.output: "static"`).

## Alternativas descartadas

- **PWA sola**: lo más simple, pero sin Web MIDI en iPhone. Queda como versión web.
- **Flutter**: buen rendimiento gráfico, pero obliga a aprender Dart y su ecosistema de
  audio y MIDI no permite compartir el código de detección con la web.
- **Kotlin / Compose nativo**: el mejor audio en Android, pero sin iOS ni web.

## Consecuencias

- Hay que compilar la app nativa (Android Studio o EAS Build) cada vez que cambia una
  dependencia nativa; los cambios de JavaScript recargan en caliente.
- Cada SDK de Expo trae cambios incompatibles: revisar la documentación de la versión
  antes de usar una API.
- Si el dibujo de instrumentos con `react-native-svg` no da el rendimiento necesario, se
  evalúa `react-native-skia` en un ADR nuevo.
