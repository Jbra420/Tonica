Vamos a construir la Fase 0 de Tónica en Flutter. Lee primero `CLAUDE.md`: es la fuente de verdad sobre stack, arquitectura, nomenclatura y reglas. Si algo de este mensaje lo contradice, avísame antes de seguir.

## Objetivo de la Fase 0

Una app instalable en Android y usable en web, donde:
- un guitarrista afina con el micrófono y juega "Atrapa la nota";
- un pianista conecta su teclado MIDI, o usa el teclado en pantalla, y juega "Encuentra la tecla";
- ambos juegan "¿Sube o baja?";
- todo se guarda en el dispositivo y funciona sin internet.

Cubre RF-01 a RF-08 de `CLAUDE.md`. Nada de fases posteriores.

## Hitos (en este orden; detente al final de cada uno)

**Hito 1 — Base del proyecto**
- Crea el proyecto Flutter (Android, iOS y web) con la estructura de carpetas de `CLAUDE.md`, `go_router`, `gen-l10n` con `app_es.arb` y el linter.
- Crea `test/architecture_test.dart` con las reglas de importación.
- Agrega un workflow de GitHub Actions que corra `dart format --set-exit-if-changed`, `flutter analyze` y `flutter test`.
- Escribe `docs/adr/0001-flutter.md` (media página).
- Listo cuando: la app arranca en Android y web, y los tres comandos pasan.

**Hito 2 — Núcleo de dominio (Dart puro, sin UI)**
- `core/models`: `NoteEvent`, `Instrument`, `ExerciseDefinition` (con los 4 `ExerciseKind`), `Attempt` y `Profile`, con `fromJson`/`toJson` a mano.
- `core/music`: conversiones midi ↔ frecuencia ↔ nombre (inglés y Do-Re-Mi), cents de desvío, intervalos y afinación estándar de guitarra.
- `core/exercises`: `evaluateAttempt()` para `playNote` y `chooseAnswer`, y un generador de preguntas que reciba un `Random` con semilla, para que las pruebas sean deterministas.
- `core/audio/note_bus.dart`: `Stream` broadcast de `NoteEvent`.
- `test/content/content_test.dart`, más los dos JSON de ejercicios de la Fase 0 en `content/exercises/`.
- Listo cuando: todo tiene pruebas unitarias y `core/` no importa Flutter (lo verifica la prueba de arquitectura).

**Hito 3 — Prueba técnica de audio (RF-02, RF-03)**
- `core/audio/yin_detector.dart`: YIN en Dart puro. Recibe muestras y frecuencia de muestreo, y devuelve frecuencia y confianza.
- `platform/mic_input.dart`: captura PCM con `record`, pasa ventanas al detector, filtra por confianza y nivel de ruido, y publica `NoteEvent` en el bus.
- Calibración del ruido de fondo al dar el permiso del micrófono.
- Pantalla del afinador: nota, aguja de cents y guía cuerda por cuerda (vista `fretboard` mínima en `instruments/`).
- Pruebas del detector con `.wav` de `fixtures/audio/`. Genera 3 tonos sintéticos con un script; yo agregaré grabaciones reales.
- `tools/evaluate_detection.py`: compara la salida del detector (exportada por una prueba de Dart a JSON) contra los resultados esperados, y reporta precisión en cents y porcentaje de acierto.
- Log de latencia (de la captura al evento) visible en modo debug.
- Listo cuando: el afinador funciona en mi Android y las pruebas pasan. Dime qué medir a mano.

**Hito 4 — Entradas de piano (RF-04, RF-05)**
- `platform/midi_input.dart` con `flutter_midi_command`: lista de dispositivos, conexión USB y Bluetooth, note-on → `NoteEvent` (`source: midi`) y reconexión al desconectar.
- `instruments/piano_keyboard.dart` con `CustomPainter`: rango configurable, resaltado de teclas, multitáctil. Más `TouchInput`, que publica en el bus.
- Sonido al tocar en pantalla: propón 2 paquetes de baja latencia, con pros y contras, y espera mi elección. Síntesis simple, sin samples por ahora.
- Listo cuando: el teclado MIDI y el de pantalla producen los mismos eventos en el bus.

**Hito 5 — Ejercicios y juegos (RF-06, RF-07)**
- `ExerciseRunner` en `core/exercises`: recibe una definición, emite el estímulo, escucha el bus o las respuestas y produce un `Attempt`.
- Pantalla genérica `features/exercise`. Elige la vista del instrumento (`fretboard` o `piano_keyboard`) según el perfil, nunca según el ejercicio.
- Animación de "nota que cae" con `AnimationController`, sin Flame.
- Listo cuando: los dos juegos funcionan con micrófono, MIDI y pantalla, sin código específico por fuente.

**Hito 6 — Persistencia y primer uso (RF-01, RF-08)**
- `data/` con `drift`: tablas `profile` y `attempt`, migración inicial y repositorios simples.
- Onboarding: instrumento, nivel y permiso del micrófono.
- Pantalla de inicio: acceso al afinador, a los dos juegos y un resumen de aciertos calculado desde `attempt`.
- Listo cuando: los datos sobreviven al cerrar la app y todo funciona en modo avión.

## Al final de la Fase 0

Entrega un resumen con:
- qué requisitos quedaron cumplidos;
- resultados de las pruebas de detección;
- latencia medida;
- deuda técnica conocida;
- lista de pruebas manuales para hacer en un celular real.

Empieza por el Hito 1: muéstrame el plan antes de crear archivos.
