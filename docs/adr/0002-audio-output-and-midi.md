# ADR 0002 — Sonido de notas y MIDI

Fecha: 2026-12-07 · Estado: aceptada

## Sonido de notas

CLAUDE.md pide elegir un paquete de baja latencia en el hito de audio. Juan pidió avanzar sin detenerse, así que elegí yo y dejo la alternativa aquí.

| Opción | A favor | En contra |
| --- | --- | --- |
| **`flutter_soloud` 5.5** (elegida) | Motor C++ (miniaudio) con modo de baja latencia (AAudio en Android); mezcla muchas voces; Android, iOS y web (WASM); se mantiene activo | Paquete grande; en web necesita una línea en `index.html` |
| `flutter_pcm_sound` 3.3 | Pequeño; empujas PCM directo | Una sola voz: habría que mezclar en Dart; sin web oficial; última versión de 2025 |

Las notas no son samples: `core/audio/tone_synth.dart` las calcula en Dart (Karplus–Strong para guitarra, aditiva para piano), se cargan una vez como WAV en memoria y luego suenan al instante. Las pruebas verifican con YIN que cada nota sintetizada esté afinada ±5 cents.

## MIDI

`flutter_midi_command` 1.4 (lo fija CLAUDE.md) cubre USB en Android, iOS y web (Web MIDI). Para **Bluetooth** hace falta su paquete hermano `flutter_midi_command_ble` (escaneo y conexión BLE en Android e iOS). En web el Bluetooth depende del navegador y se usa Web MIDI.

- Android: los permisos de Bluetooth los agrega el paquete; el permiso se pide al tocar "Buscar por Bluetooth".
- iOS: `NSBluetoothAlwaysUsageDescription` en `Info.plist`.
- Web: el navegador pide permiso MIDI (con SysEx). Si se niega, la app sigue sin MIDI y sin errores (zona protegida en `MidiInput.start`).
