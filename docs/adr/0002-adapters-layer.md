# ADR 0002: capa `adapters/` para entradas y salidas de audio

- Estado: aceptada
- Fecha: 2026-12-07

## Contexto

El micrófono, el teclado MIDI y el sintetizador usan librerías nativas
(`react-native-audio-api`, la librería MIDI). Los usan varias funciones visibles: el
afinador, los juegos y el onboarding. `CLAUDE.md` define estas capas: `app`, `features`,
`instruments`, `ui`, `core` y `data`. Ninguna encaja:

- `core` debe ser TypeScript puro y probado sin React ni módulos nativos;
- en `features/x` no se pueden compartir, porque las features no se importan entre sí;
- `ui` e `instruments` son vistas, no deben abrir el micrófono.

## Decisión

Agregamos `src/adapters/`, al mismo nivel que `data/`: envuelve una API nativa y
traduce sus datos a tipos de `core` (por ejemplo, muestras del micrófono → `NoteEvent`
en el bus). Reglas, aplicadas por ESLint y probadas en `src/architecture.test.ts`:

- `adapters` solo importa de `core` (y de librerías externas);
- pueden importarlo `features`; no `app`, `ui`, `instruments`, `data` ni `core`.

La lógica que se puede probar sin hardware (ventana deslizante, filtros de nivel y
claridad, latencia) vive en `core/audio/`; el adaptador solo conecta la fuente.

Variantes por plataforma usan la extensión `.web.ts` de Metro (por ejemplo,
`mic-capture.web.ts` usa `getUserMedia`, porque `react-native-audio-api` no trae
`AudioRecorder` en web).

## Alternativas descartadas

- Ponerlos en `core/audio/`: rompe la regla de `core` sin módulos nativos.
- Una feature `note-input` usada por las demás: viola "features no se importan entre sí".

## Consecuencias

- Una capa más que recordar; se documenta en `CLAUDE.md`.
- Las pruebas de adaptadores simulan el módulo nativo con `jest.mock`.
