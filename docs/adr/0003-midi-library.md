# ADR 0003: librería MIDI — `react-native-midi-api`

- Estado: aceptada (elegida por Claude con la delegación de Juan; revisar al tener un teclado Bluetooth)
- Fecha: 2026-12-07

## Contexto

RF-04 pide leer un teclado MIDI por USB y Bluetooth en Android e iOS. Revisé las
opciones publicadas en npm en diciembre de 2026:

| Opción                                 | Última versión   | USB Android             | USB iOS     | BLE         | Web         | Notas                                                    |
| -------------------------------------- | ---------------- | ----------------------- | ----------- | ----------- | ----------- | -------------------------------------------------------- |
| `react-native-midi-api` (Odisei Music) | 0.2.0, sep. 2026 | ✅ `android.media.midi` | ✅ CoreMIDI | 🔜 planeado | ✅ Web MIDI | Módulo Expo, MIT, API Web MIDI estándar                  |
| `@motiz88/react-native-midi`           | 0.0.6, nov. 2023 | ✅                      | ✅          | ❌          | ✅          | Abandonada; la anterior es su reemplazo                  |
| `react-native-midi` (ShavaShav)        | 0.0.3, may. 2022 | ✅                      | ❌          | parcial     | ❌          | Abandonada, peer `react@^16`                             |
| MIDI de Software Mansion               | —                | —                       | —           | —           | —           | Solo anunciada en el roadmap de `react-native-audio-api` |
| Módulo Expo propio (Kotlin + Swift)    | —                | ✅                      | ✅          | ✅          | —           | Más trabajo y mantenimiento propio                       |

## Decisión

Usamos `react-native-midi-api` (fijada a `~0.2.0`):

- es un módulo Expo: autolinking en el development build, sin config plugin;
- expone la API Web MIDI estándar (`requestMIDIAccess`, `onmidimessage`,
  `onstatechange`), igual en Android, iOS y web, así que el adaptador
  `src/adapters/midi-input` es uno solo;
- MIT y con mantenimiento activo.

Solo convertimos Note On (velocidad > 0) a `NoteEvent` con `source: 'midi'`
(`core/audio/note-sources.ts`). La reconexión se hace en `onstatechange`: cada cambio
vuelve a enganchar las entradas conectadas.

## Contras y riesgos

- **Bluetooth (BLE-MIDI) aún no está en la librería.** En iOS, un teclado BLE emparejado
  desde otra app (por ejemplo GarageBand) aparece en CoreMIDI y debería funcionar; en
  Android no. RF-04 queda **parcial** para Bluetooth en Android.
- Versión 0.x de un solo equipo: puede cambiar su API. Por eso está detrás del adaptador.
- Web MIDI solo existe en navegadores basados en Chromium (no en Safari).

## Alternativas para Bluetooth

1. Esperar el soporte BLE de esta librería o la librería MIDI de Software Mansion.
2. Agregar `react-native-ble-manager` y decodificar BLE-MIDI en `core` (el formato es simple).
3. Escribir un módulo Expo pequeño con `MidiManager.openBluetoothDevice` en Android.

Recomendación: medir primero con USB en la Fase 0 y decidir 1, 2 o 3 en un ADR nuevo.
