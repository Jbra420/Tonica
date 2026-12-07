# Guía visual de Tónica

La app es un **escenario de noche** iluminado por notas de colores, con **Tono** como guía. Todo sale de `lib/ui/`; ninguna pantalla define colores ni animaciones propias si ya existen aquí.

## Paleta (`lib/ui/theme/tonica_colors.dart`)

| Uso | Color |
| --- | --- |
| Fondo (degradado) | `dusk #1D1550` → `night #0E0B2B` |
| Superficies | `surface #241C5C`, `surfaceHigh #332A80` |
| Acción principal y Tono | `amber #FFC23C`, `amberDeep #FF9A1F` |
| Acierto / error / escuchando | `correct #3DDC97`, `wrong #FF6B6B`, `listening #6FD3FF` |

**Color por nota** (`noteColor(midi)`): Do es rojo y cada semitono gira 30° en la rueda de color hasta Si (violeta). Las octavas comparten color. Teclas, trastes, notas que caen y partículas usan esta función, para que el color enseñe la nota.

## Tipografía

Nunito (redondeada), pesos 400, 600, 800 y 900, empaquetada en la app.

## Tono (`lib/ui/mascot/`)

Una corchea con cara: cabeza ámbar inclinada, plica y banderín que se mueve como pelo. Se dibuja con `CustomPainter`, sin imágenes.

| Estado (`MascotMood`) | Cuándo | Cómo se ve |
| --- | --- | --- |
| `idle` | Por defecto | Respira, parpadea, sonrisa suave |
| `listening` | El micrófono oye sonido | Ojos grandes, ondas azules junto a la cabeza, banderín rápido |
| `happy` | Acierto | Salta, ojos felices, boca abierta |
| `sad` | Error | Se encoge, banderín caído, mira abajo |
| `celebrate` | Racha o fin de sesión | Saltos grandes y estrellas de colores |
| `thinking` | Esperando una respuesta | Mira arriba a un lado |

Las pantallas solo eligen el estado; el widget mezcla poses en 380 ms (`easeOutBack`).

## Movimiento

- Fondo: notas tenues que suben (`StageBackground`), en todas las pantallas vía `TonicaScaffold`.
- Botones: `BouncyButton`, se hunde al presionar y vibra suave.
- Respuesta a una nota en el mismo cuadro: color de la nota, vibración y cambio de Tono.
