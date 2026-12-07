# Tónica — instrucciones del proyecto

Tónica es una app gratuita para aprender música con guitarra y piano: sesiones diarias de 5 minutos, juegos de oído y técnica que escuchan al instrumento real, y práctica de canciones propias. Funciona sin internet y sin servidor propio.

## Stack (no cambiar sin un ADR)

- React Native + Expo (SDK actual), TypeScript en modo `strict`, navegación con `expo-router`.
- Requiere **development build** (no Expo Go), porque `react-native-audio-api` trae código nativo.
- Audio: `react-native-audio-api` (micrófono y síntesis). Detección de una nota: `pitchy`. Teoría musical: `tonal`.
- MIDI: librería por decidir en el hito de MIDI; investigar opciones actuales antes de elegir.
- Gráficos de instrumentos y juegos: `react-native-svg` al inicio; `react-native-skia` solo si el rendimiento lo exige.
- Datos locales: `expo-sqlite`. Validación y tipos: `zod`.
- Pruebas: Jest con `jest-expo`. Lint: ESLint + Prettier.
- Herramientas fuera de la app: Python 3.11+ en `tools/` (`numpy`, `librosa`, `jsonschema`, `pytest`).

Antes de usar una librería, revisa su documentación actual (versión, API, compatibilidad con Expo). No escribas su API de memoria.

## Arquitectura

Capas. Cada una importa solo de las de abajo:

```
app/          pantallas y navegación; solo compone piezas de features/
features/     una carpeta por función visible; no se importan entre sí
instruments/  vistas reutilizables: fretboard, piano-keyboard, staff
ui/           componentes genéricos y tema
core/         TypeScript sin React; con pruebas
data/         expo-sqlite: esquema, migraciones, repositorios
```

Prohibido: `core` → `features`/`app`/`ui`; `features/x` → `features/y`; `app` → `data` directo. Configura `import/no-restricted-paths` en ESLint para hacer cumplir esta regla.

### Las tres piezas que evitan duplicar código

1. **`NoteEvent`**: toda entrada de notas (micrófono, MIDI, pantalla) se convierte en este tipo y se publica en `core/audio/note-bus.ts`. Los juegos solo escuchan el bus y nunca saben de qué fuente viene la nota.

```ts
type NoteSource = 'mic' | 'midi' | 'touch';
type NoteEvent = {
  midi: number;        // 0–127
  offsetCents: number; // 0 en midi y touch
  confidence: number;  // 0–1
  velocity?: number;
  source: NoteSource;
  timestampMs: number;
};
```

2. **Ejercicios como datos.** Cada juego es un JSON en `content/exercises/` que valida contra `ExerciseDefinitionSchema`. Un solo `exercise-runner` los ejecuta y una función pura, `evaluateAttempt()`, decide si el intento es correcto. Tipos (`kind`): `play-note`, `choose-answer`, `play-sequence`, `play-chord`. No agregues un `kind` nuevo si uno existente sirve.

3. **Un esquema por formato.** Los esquemas zod de `core/schemas/` son la única definición de cada tipo. Los tipos se obtienen con `z.infer`, y un script exporta JSON Schema a `content/schema/` para que Python valide.

## Estructura de carpetas

```
app/  src/core/{music,audio,exercises,progress,schemas}  src/features/  src/instruments/
src/ui/  src/data/  src/i18n/es.json  content/  fixtures/audio/  tools/  workers/  docs/adr/
```

## Nomenclatura

- Código, archivos, tablas y commits en **inglés**. Textos de la interfaz en **español**, siempre en `src/i18n/es.json` (nunca escritos directo en un componente).
- Archivos y carpetas en kebab-case. Componentes en PascalCase. Hooks con `useX`. Funciones con camelCase y un verbo al inicio. Tipos en PascalCase, sin prefijo `I`. Constantes en UPPER_SNAKE_CASE. Booleanos con `is`/`has`/`can`.
- Valores con unidad llevan la unidad en el nombre: `latencyMs`, `offsetCents`, `frequencyHz`, `bpm`.
- Una nota siempre es `midi: number`. El nombre ("C4"/"Do4") solo se calcula al mostrarla.
- IDs de ejercicios: `categoria.nombre-kebab` (`ear.note-catch`). Claves i18n: `pantalla.elemento`. Tablas SQLite en snake_case singular.
- Python sigue PEP 8. Ramas: `feat/…`, `fix/…`. Commits: Conventional Commits con el ID del requisito: `feat(tuner): RF-03 string guide`.

## Reglas contra la sobreingeniería

- Regla de tres: no abstraigas hasta ver el mismo código tres veces.
- No agregues dependencias que el hito actual no necesita. En particular, no instales Zustand, Redux, Drizzle, React Query, i18n frameworks, Basic Pitch ni librerías de animación antes de su fase.
- Sin backend, cuentas ni IA en la Fase 0.
- Sin clases, salvo donde haga falta mantener estado de audio. Prefiere funciones y módulos.
- XP, nivel y racha se calculan; no se guardan.
- Si dudas entre dos soluciones, elige la más simple y anota la alternativa en el PR.

## Requisitos de la Fase 0

- RF-01: elegir instrumento y nivel la primera vez.
- RF-02: permiso de micrófono y calibración de ruido.
- RF-03: afinador cromático (nota, cents, guía por cuerda).
- RF-04: teclado MIDI por USB/Bluetooth.
- RF-05: teclado de piano en pantalla.
- RF-06: "Atrapa la nota" / "Encuentra la tecla" (mismo ejercicio `play-note`).
- RF-07: "¿Sube o baja?" (`choose-answer`).
- RF-08: guardar intentos localmente, sin internet.

Metas no funcionales: afinador ±5 cents; 95% de acierto en grabaciones limpias; menos de 100 ms entre tocar y ver la respuesta; todo funciona en modo avión; el audio nunca sale del dispositivo.

## Comandos

Mantén actualizados en `package.json` y aquí: `npm run lint`, `npm run typecheck`, `npm test`, `npm run schemas:export`, `python -m pytest tools/`.

| Comando | Qué hace |
|---|---|
| `npm run lint` | ESLint (incluye las reglas de capas) y `prettier --check` |
| `npm run format` | Formatea todo con Prettier |
| `npm run typecheck` | `tsc --noEmit` |
| `npm test` | Jest con `jest-expo` |
| `npm run web` | Servidor de desarrollo en el navegador |
| `npm run android` / `npm run ios` | Compila e instala el development build (`expo run:*`) |
| `npm start` | Servidor de desarrollo para un development build ya instalado |
| `npm run schemas:export` | (Hito 2) Exporta JSON Schema a `content/schema/` |
| `python -m pytest tools/` | (Hito 3) Pruebas de las herramientas Python |

Notas: el proyecto usa Expo SDK 58; `app/` está en la raíz (no en `src/app`). Las reglas de capas tienen una prueba en `src/architecture.test.ts`. Además de las capas de arriba existe `src/adapters/` (micrófono, MIDI, síntesis), que solo importa de `core` y solo usan las features (ver `docs/adr/0002-adapters-layer.md`).

Herramientas Python: `pip install -r tools/requirements.txt`; `python tools/generate_synthetic_fixtures.py` regenera los audios sintéticos; `python tools/evaluate_detection.py` corre el banco de detección sobre `fixtures/audio/`.

Ramas: `main` (versiones), `develop`, `feature` (integración). Cada actividad va en `feature-<actividad>` con PR hacia `feature`; al cerrar un hito, PR de `feature` hacia `develop`. El CI corre en cada PR hacia esas ramas.

## Definición de terminado

Un cambio está terminado solo si:
- cumple el RF que cita;
- la lógica de `core/` tiene pruebas;
- lint, typecheck y pruebas pasan;
- los textos están en `es.json`;
- no duplica algo de `core/`, `instruments/` o `ui/`;
- dejaste anotado qué debe probarse a mano en un Android real.

## Cómo trabajar

- Antes de cada hito, presenta un plan corto (archivos que vas a crear o tocar) y espera mi aprobación.
- Trabaja en pasos pequeños; haz un commit por cada paso que pase las verificaciones.
- Al terminar un hito, detente y resume: qué se hizo, cómo probarlo en el celular y qué quedó pendiente.
- Si un requisito es ambiguo o una librería no funciona como se esperaba, pregunta en vez de inventar.
