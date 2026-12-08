# Grabaciones reales para el benchmark de detección

Hoy `fixtures/audio/` solo tiene tonos sintéticos. La Puerta 1 pide medir el detector con instrumentos reales: **95 % de lecturas en la nota correcta y error de ±5 cents** (CLAUDE.md). Esta guía dice qué grabar y cómo agregarlo.

## Qué grabar

Una nota por archivo, de 2 a 3 segundos, dejándola sonar. El afinador del teléfono o un afinador comercial confirma que está afinada (si a propósito está desafinada, anota cuántos cents con `--cents`).

**Guitarra** (las 6 cuerdas al aire y 4 notas pisadas):

| Nota | Cómo | Comando `--note` |
|---|---|---|
| Mi grave | 6.ª al aire | `E2` |
| La | 5.ª al aire | `A2` |
| Re | 4.ª al aire | `D3` |
| Sol | 3.ª al aire | `G3` |
| Si | 2.ª al aire | `B3` |
| Mi agudo | 1.ª al aire | `E4` |
| Do | 5.ª cuerda, traste 3 | `C3` |
| Fa# | 4.ª cuerda, traste 4 | `F#3` |
| Do | 2.ª cuerda, traste 1 | `C4` |
| La | 1.ª cuerda, traste 5 | `A4` |

**Piano** (teclado acústico o digital por su parlante, no por cable): `C3`, `G3`, `C4`, `E4`, `A4`, `C5`, `G5`.

**Con ruido** (el riesgo que más preocupa): repite 3 notas de cada instrumento con ruido de fondo normal (TV baja, conversación lejos, ventilador) y agrega `--label ruido`.

Si los testers tienen otros instrumentos o micrófonos malos, sus grabaciones también sirven: agrega `--label` con algo que los distinga (`--label celular-viejo`).

## Cómo grabar

- Con la app de grabadora del celular o con QuickTime en el Mac (Archivo → Nueva grabación de audio). El celular a unos 30–50 cm del instrumento.
- WAV es ideal. Si sale `.m4a` o `.mp3`, instala ffmpeg una vez en el Mac: `brew install ffmpeg`.
- Nada de audio de personas hablando en primer plano: los archivos quedan en el repo, que es público.

## Cómo agregarlas

```bash
python tools/import_recording.py ~/Desktop/mi-grave.m4a --note E2 --instrument guitar
python tools/import_recording.py ~/Desktop/do4-ruido.wav --note Do4 --instrument piano --label ruido
```

El script corta el silencio, deja como máximo 3 s, convierte a WAV mono de 16 bits y escribe `fixtures/audio/real-<instrumento>-<nota>[-<etiqueta>].wav` con su `.json`.

Después:

```bash
flutter test test/core/audio          # corre el detector de la app sobre cada archivo
python tools/evaluate_detection.py    # reporte: % de aciertos y error en cents
```

Si un archivo falla, no lo borres: es justo lo que hay que mejorar. Súbelo en una rama `feature-real-recordings` y lo revisamos.
