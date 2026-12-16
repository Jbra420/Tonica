# Tónica — instrucciones del proyecto

Tónica es una app gratuita para aprender música con guitarra y piano: sesiones diarias de 5 minutos, juegos de oído y técnica que escuchan al instrumento real, y práctica de canciones propias. Funciona sin internet y sin servidor propio.

Soy Juan, el desarrollador. Manejo Python y TypeScript y estoy aprendiendo Dart. Cuando uses algo propio de Dart o Flutter que no sea obvio, explícalo en una línea en el PR o en un comentario.

## Stack (no cambiar sin un ADR)

- Flutter estable y Dart con null safety. Plataformas: Android, iOS y web.
- Navegación: `go_router`. Textos: localización oficial (`gen-l10n`, archivo `lib/l10n/app_es.arb`).
- Micrófono: `record` (flujo PCM). Detección de una nota: algoritmo YIN propio en Dart puro.
- MIDI: `flutter_midi_command` (USB y Bluetooth).
- Sonido de notas: un paquete de audio de baja latencia, a elegir en el hito de audio. Propón opciones antes de instalar.
- Dibujo de instrumentos: `CustomPainter`. Flame solo cuando un juego lo justifique (ver "Decisiones diferidas").
- Datos locales: `drift` (SQLite; también funciona en web).
- Calidad: `flutter_lints` o `very_good_analysis`, `dart format`, `flutter test`.
- Herramientas fuera de la app: Python 3.11+ en `tools/` (`numpy`, `librosa`, `pytest`).

Antes de usar un paquete, revisa en pub.dev su versión actual, su API y las plataformas que soporta. No escribas su API de memoria.

## Arquitectura

Todo depende del núcleo, y el núcleo no depende de nada.

```
lib/app/          arranque, rutas, tema; solo compone piezas de features/
lib/features/     una carpeta por función visible; no se importan entre sí
lib/instruments/  fretboard, piano_keyboard, staff (CustomPainter) + TouchInput
lib/ui/           widgets genéricos y tema
lib/data/         drift: tablas, migraciones, repositorios
lib/platform/     MicInput, MidiInput, síntesis: únicos que usan plugins de audio
lib/core/         Dart puro: models, music, audio (NoteBus, YIN), exercises, progress
```

Reglas de importación:
- `core/` no importa `package:flutter`, plugins ni otra carpeta de `lib/`.
- `features/x` no importa `features/y`.
- `app/` no importa `data/` directo.
- `instruments/`, `ui/`, `data/` y `platform/` pueden importar `core/`.

Crea `test/architecture_test.dart` para que revise los `import` de cada carpeta y falle si se rompe alguna regla.

### Las tres piezas que evitan duplicar código

1. **`NoteEvent`**: toda entrada de notas (micrófono, MIDI, pantalla) se convierte en este tipo y se publica en `core/audio/note_bus.dart`, un `Stream` broadcast. Los juegos solo escuchan el bus y nunca saben de qué fuente viene la nota.

```dart
enum NoteSource { mic, midi, touch }

class NoteEvent {
  const NoteEvent({required this.midi, required this.offsetCents, required this.confidence,
      required this.source, required this.timestampMs, this.velocity});
  final int midi;           // 0–127
  final double offsetCents; // 0 en midi y touch
  final double confidence;  // 0–1
  final int? velocity;
  final NoteSource source;
  final int timestampMs;
}
```

2. **Ejercicios como datos.** Cada juego es un JSON en `content/exercises/` que se lee con `ExerciseDefinition.fromJson`. Un solo `ExerciseRunner` los ejecuta y una función pura, `evaluateAttempt()`, decide si el intento es correcto. Tipos (`ExerciseKind`): `playNote`, `chooseAnswer`, `playSequence`, `playChord`. No agregues un tipo nuevo si uno existente sirve.

3. **Un modelo por formato.** Cada formato tiene un solo modelo en `core/models/`, con `fromJson`/`toJson` escritos a mano. `test/content/content_test.dart` carga todos los JSON de `content/` con esos modelos. Las herramientas en Python no definen el formato: después de generar contenido, ejecutan esa prueba.

El detector YIN vive en `core/audio` y recibe muestras (`List<double>`), no el micrófono. Así se prueba con los `.wav` de `fixtures/audio/` sin celular.

## Nomenclatura (Effective Dart)

- Código, archivos, tablas y commits en **inglés**. Textos de la interfaz en **español**, solo en `app_es.arb`.
- Archivos y carpetas en snake_case. Clases, enums y widgets en UpperCamelCase. Funciones, variables y constantes en lowerCamelCase (en Dart las constantes no van en MAYÚSCULAS). Miembros privados con `_`. Booleanos con `is`/`has`/`can`.
- Valores con unidad llevan la unidad en el nombre: `latencyMs`, `offsetCents`, `frequencyHz`, `bpm`.
- Una nota siempre es `int midi`. El nombre ("C4"/"Do4") solo se calcula al mostrarla.
- IDs de ejercicios: `categoria.nombre-kebab` (`ear.note-catch`). Claves ARB en lowerCamelCase: `tunerTitle`. Tablas en snake_case singular.
- Python sigue PEP 8. Ramas: `main` (versiones), `develop` y `feature` (integración); cada actividad en `feature-<actividad>` con PR hacia `feature`, y al cerrar un hito PR de `feature` hacia `develop`. Commits: Conventional Commits con el ID del requisito: `feat(tuner): RF-03 string guide`.

## Reglas contra la sobreingeniería

- Regla de tres: no abstraigas hasta ver el mismo código tres veces.
- No agregues paquetes que el hito actual no necesita.
- Sin backend, cuentas ni IA en las Fases 0 y 1.
- XP, nivel y racha se calculan; no se guardan.
- Si dudas entre dos soluciones, elige la más simple y anota la alternativa en el PR.

### Decisiones diferidas (no instalar antes de su señal)

- **Riverpod**: cuando dos features compartan estado. Antes: `ValueNotifier` + `InheritedWidget`.
- **Flame**: cuando un juego necesite bucle de juego o colisiones. Antes: `AnimationController` + `CustomPainter`.
- **`freezed` / `json_serializable`**: con más de 8 modelos.
- **Basic Pitch (TFLite)**: al empezar RF-16.
- **Rust (`flutter_rust_bridge`)**: solo si YIN en Dart no cumple la precisión o la latencia.

## Requisitos de la Fase 0

- RF-01: elegir instrumento y nivel la primera vez.
- RF-02: permiso de micrófono y calibración de ruido.
- RF-03: afinador cromático (nota, cents, guía por cuerda).
- RF-04: teclado MIDI por USB/Bluetooth.
- RF-05: teclado de piano en pantalla.
- RF-06: "Atrapa la nota" / "Encuentra la tecla" (mismo ejercicio `playNote`).
- RF-07: "¿Sube o baja?" (`chooseAnswer`).
- RF-08: guardar intentos localmente, sin internet.

Metas no funcionales: afinador ±5 cents; 95% de acierto en grabaciones limpias; menos de 100 ms entre tocar y ver la respuesta; todo funciona en modo avión; el audio nunca sale del dispositivo.

## Requisitos de la Fase 1 — Hábito diario

Se definen en detalle en el camino; este bloque se actualiza al cerrar cada hito.

- RF-09: sesión diaria de 5 minutos que encadena ejercicios y repite los que fallaste.
- RF-10: racha flexible (hasta 2 días de descanso por semana sin perderla); se calcula, no se guarda.
- RF-11: recordatorio diario local, a la hora que elija la persona.
- RF-12: "¿Mayor o menor?" (`chooseAnswer`, `questionType: chordQuality`): tríada mayor o menor con 3 vidas (`lives`, campo opcional de cualquier ejercicio).
- RF-13: duelo de afinación.
- RF-14: lecciones de 1 minuto: JSON en `content/lessons/` (modelo `Lesson`), 3–5 tarjetas con ejemplos que suenan y una pregunta final que se guarda como intento.
- RF-15: lectura rápida en pentagrama.
- RF-16: reto de cambios de acordes (detección de acordes).
- RF-17: escalas con metrónomo.

Retención: sin analytics. La persona puede exportar un resumen anónimo con "Compartir mis datos". Versiones de prueba: web en GitHub Pages y APK en un Release, publicados desde `main`.

## Comandos

`dart format .` · `flutter analyze` · `flutter test` · `dart run build_runner build` (drift) · `python -m pytest tools/`

## Definición de terminado

Un cambio está terminado solo si:
- cumple el RF que cita;
- la lógica de `core/` tiene pruebas;
- `flutter analyze` no muestra advertencias y las pruebas pasan;
- los textos están en `app_es.arb`;
- no duplica algo de `core/`, `instruments/` o `ui/`;
- dejaste anotado qué debe probarse a mano en un Android real.

## Cómo trabajar

- Antes de cada hito, presenta un plan corto (archivos que vas a crear o tocar) y espera mi aprobación.
- Trabaja en pasos pequeños; haz un commit por cada paso que pase las verificaciones.
- Al terminar un hito, detente y resume: qué se hizo, cómo probarlo en el celular y qué quedó pendiente.
- Si un requisito es ambiguo o un paquete no funciona como se esperaba, pregunta en vez de inventar.
