# Pruebas manuales en un celular real

Lo que las pruebas automáticas no cubren. Hazlas en el Android real (y en el iPhone cuando aplique) antes de cerrar la Fase 0.

## Hito 3 — Micrófono y afinador (RF-02, RF-03)

1. Primera vez en el afinador: aparece Tono pidiendo el micrófono; al aceptar, el sistema pide permiso.
2. Rechaza el permiso: Tono triste y botón "Intentar de nuevo". Acéptalo luego desde Ajustes y vuelve a entrar.
3. Calibración: 1,5 s en silencio con la barra circular; después el afinador escucha.
4. Toca cada cuerda al aire (6 → 1): la nota correcta (Mi, La, Re, Sol, Si, Mi), la cuerda resaltada y vibrando, y el texto "Sube/Baja un poco".
5. Afina una cuerda: al quedar en ±5 cents durante medio segundo aparece "¡Afinada!", la zona verde brilla, Tono salta y el teléfono vibra.
6. Compara con un afinador de confianza (u otra app) en 3 cuerdas: la diferencia debe ser ≤ 5 cents.
7. Habla o haz ruido sin tocar: no deben aparecer notas falsas de forma sostenida.
8. En modo debug, mira la insignia de latencia: anota "latencia" y "p95" (meta < 100 ms).
9. Modo avión: todo funciona igual.
