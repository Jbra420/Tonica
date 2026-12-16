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

## Hito 4 — Teclado MIDI y teclado en pantalla (RF-04, RF-05)

1. Teclado en pantalla: toca teclas blancas y negras; suena la nota, la tecla se ilumina con su color y sube una burbuja con el nombre.
2. Toca con dos o tres dedos a la vez: suenan todas. Desliza un dedo: suena cada tecla que cruzas.
3. Mide a ojo la demora entre tocar y oír (meta < 100 ms). Anota si se siente lenta.
4. Teclado MIDI por USB (Android con OTG): "Conectar MIDI" → aparece en la lista → al tocarlo queda "conectado". Cada tecla real ilumina la tecla en pantalla y muestra "desde MIDI".
5. Desconecta el cable y vuelve a conectarlo: se reconecta solo.
6. Bluetooth: "Buscar por Bluetooth" pide permiso; el teclado BLE aparece y se conecta.
7. iPhone: sonido al tocar con el micrófono activo en otra pantalla (sesión de audio compartida).

## Hito 5 — Juegos "Atrapa la nota", "Encuentra la tecla" y "¿Sube o baja?" (RF-06, RF-07)

1. "Encuentra la tecla" (piano): suena la nota y cae una burbuja con su nombre; toca la tecla correcta antes de que llegue al piso. Acierto: confeti, "+XP", Tono feliz y la barra de progreso en verde.
2. Toca una tecla equivocada: la pantalla tiembla, el teléfono vibra, la tecla tocada se pinta de rojo y la correcta de verde, suena la nota correcta y aparece "Era …".
3. No toques nada: la burbuja tiembla cerca del piso, el piso se pone rojo y al llegar aparece "¡Se acabó el tiempo!".
4. Con teclado MIDI conectado: la misma partida se juega desde el teclado real.
5. "Atrapa la nota" (guitarra): primera vez pide micrófono y calibra. La nota de ejemplo NO debe contar como respuesta (el juego espera ~1 s tras el sonido). Toca la nota en cualquier octava: acierto. Tras responder, el mástil muestra en verde dónde estaba.
6. "¿Sube o baja?": escuchas dos notas, eliges "Sube" o "Baja"; la correcta queda verde y la elegida (si falló) roja. "Escuchar otra vez" repite las notas.
7. Racha: 3 aciertos seguidos hacen que Tono celebre y la llama se agrande.
8. Al terminar: estrellas una a una, aciertos, XP y mejor racha. "Otra vez" empieza con preguntas nuevas; "Salir" vuelve al inicio.
9. Mide a ojo la demora entre tocar y ver el resultado (meta < 100 ms).

## Hito 6 — Perfil, onboarding e inicio (RF-01, RF-02, RF-08)

1. Instala la app desde cero: aparece Tono saludando ("¡Hola! Soy Tono"). Los pasos se deslizan con animación y los puntos de arriba avanzan.
2. Elige instrumento (la tarjeta elegida crece y brilla) y nivel; "Continuar" solo se activa tras elegir.
3. Micrófono: "Activar micrófono" pide permiso y calibra 1,5 s en silencio. Prueba también "Ahora no".
4. "¡A jugar!" lleva al inicio: Nivel 1, 0 XP, "Sin racha", anillo de meta vacío y solo los juegos de tu instrumento (guitarra: "Atrapa la nota" y Afinador; piano: "Encuentra la tecla").
5. Juega unas preguntas y sal con la X: el anillo, la XP y "1 día" se actualizan al volver (lo respondido se guarda aunque no termines).
6. Cierra la app por completo y ábrela: sigue en el inicio con el mismo progreso; el afinador no vuelve a calibrar si ya lo hiciste.
7. Modo avión: todo lo anterior funciona igual.
8. Botón de ajustes (arriba a la derecha): cambia instrumento o nivel; el inicio muestra los juegos del nuevo instrumento y la caída de notas cambia de velocidad según el nivel.
9. Al día siguiente juega otra vez: la racha pasa a "2 días".

## Fase 1 — Racha flexible (RF-10)

1. Toca la llama del inicio: un globo dice cuántos días de descanso te quedan esta semana (2 al empezar la semana).
2. Salta un día y juega al siguiente: la racha sigue (no cuenta el día de descanso) y el globo dice "Te queda 1 día de descanso".
3. Saltar 3 días en la misma semana (de lunes a domingo) rompe la racha: vuelve a "Sin racha" o a los días jugados después.
4. Para probarlo sin esperar días: cambia la fecha del teléfono (Ajustes → Fecha y hora, sin automático) y vuelve a abrir la app.

## Fase 1 — Sesión diaria (RF-09)

1. En el inicio, la tarjeta amarilla "Sesión de hoy" late suave. Tócala: Tono presenta los pasos (guitarra: Afinar, Oído, Técnica; piano: Oído, Técnica).
2. "¡Empezar!": guitarra abre el afinador con "Ya afiné" arriba a la derecha; tócalo para seguir.
3. Cada juego tiene 6 preguntas y termina con "Siguiente"; el paso siguiente entra deslizándose.
4. Cierre: "¡Sesión completa!", aciertos, XP y racha. "Otra sesión" arma otra; "Salir" vuelve al inicio con la XP sumada.
5. Falla a propósito en un juego y abre otra sesión: ese juego debe aparecer en su bloque si hay más de uno (hoy hay uno por bloque).
6. Sal a mitad de la sesión con la X: lo respondido queda guardado.

## Fase 1 — Recordatorio diario (RF-11)

1. En el inicio, debajo de "Sesión de hoy", toca "Activar recordatorio diario". Activa el interruptor: Android 13+ e iOS piden permiso de notificaciones.
2. Con el permiso, queda a las 19:00 y el inicio muestra "Recordatorio a las 19:00". Cambia la hora a 2–3 minutos en el futuro y cierra la app por completo: la notificación "¿Unos minutos de música?" llega (puede tardar unos minutos: no usa alarma exacta).
3. Reinicia el teléfono: el recordatorio sigue programado.
4. Niega el permiso: aparece el mensaje para activarlo en los ajustes y el interruptor sigue apagado.
5. Apágalo: no vuelve a llegar.
6. En la web no aparece la opción.
7. Actualizar desde v0.1.0 conserva el perfil y la racha (migración de la base de datos a la versión 2).

## Fase 1 — "Confiar en mí" (Puerta 1)

1. Guitarra, "Atrapa la nota": toca una nota equivocada a propósito. Aparece "La toqué bien" en lugar de "Escuchar otra vez" durante unos 3 segundos.
2. Tócalo: la pregunta pasa a verde, Tono se alegra, suma XP y la racha sigue como si hubieras acertado.
3. Sal y vuelve al inicio: la XP incluye esa respuesta.
4. Con piano (toque o MIDI) el botón no aparece: ahí no hay micrófono que se equivoque.

## Fase 1 — Compartir mis datos (retención sin analytics)

1. Al final del inicio, toca "Compartir mis datos": se abre una hoja que explica qué contiene y muestra el resumen (formato `tonica-usage-1`). Revisa que no haya nombre, fechas ni audio.
2. "Compartir" abre el menú del teléfono (WhatsApp, correo…). Envíatelo a ti mismo.
3. En el computador: guarda los archivos de los testers en una carpeta y ejecuta `python tools/usage_report.py carpeta/` para ver la retención del día 2 y del día 7.

## Fase 1 — "¿Mayor o menor?" (RF-12)

1. En el inicio, abre "¿Mayor o menor?". Suena un acorde (sus tres notas casi juntas, como un rasgueo suave) y arriba hay 3 corazones.
2. Con el altavoz del teléfono se distingue bien un acorde mayor de uno menor. "Escuchar otra vez" lo repite.
3. Cada error rompe un corazón con una pequeña animación. Al perder el tercero, el juego termina con "Te quedaste sin vidas".
4. En la "Sesión de hoy" puede salir como juego de oído, con 6 preguntas y las mismas 3 vidas.

## Fase 1 — Lecciones de 1 minuto (RF-14)

1. En el inicio, en "Aprende en 1 minuto", hay 3 lecciones con guitarra (la de la cejilla solo con guitarra) y 2 con piano.
2. Abre "¿Qué es una octava?": la primera tarjeta suena sola y "Escuchar" la repite. "Siguiente" pasa de tarjeta con animación.
3. Al final hay una pregunta con las opciones en orden distinto cada vez. Al responder, la correcta se pone verde y la elegida, si es otra, roja.
4. Con la respuesta correcta, al volver al inicio la lección muestra un check verde. Con la incorrecta, no, y puedes repetirla.
5. Funciona en modo avión.

## Fase 1 — Duelo de afinación (RF-13)

1. Con guitarra, abre "Duelo de afinación". Tono toca una nota y en el anillo aparece su nombre.
2. Toca esa nota (en cualquier cuerda u octava) y déjala sonar: el anillo se llena en verde y debajo se ven los cents. A los 3 s cuenta como acierto.
3. Desafínala girando la clavija o tocando otra nota: el anillo vuelve a cero y abajo dice "Oigo …" con la nota que escucha.
4. Si no la sostienes, a los 10 s termina la ronda con "Aguantaste X s". "Tu mejor" muestra el récord de la partida.
5. En nivel avanzado el margen es de ±5 cents en vez de ±10.
6. Actualizar desde la versión anterior conserva todo (migración de la base de datos a la versión 4).

## Fase 1 — Lectura rápida (RF-15)

1. Con piano, abre "Lectura rápida". Aparece un pentagrama con clave de sol y una nota que avanza de derecha a izquierda.
2. Toca esa tecla (en pantalla o con el teclado MIDI) antes de que llegue a la clave: la nota se pone verde.
3. Con una tecla equivocada, o si llega a la clave, la nota se pone roja, suena la correcta y abajo dice "Era Sol4". En el teclado se marca la tecla correcta.
4. Salen solo teclas blancas de Do4 a Sol5. Do4 lleva una línea adicional debajo.
5. Los adornos del fondo no se confunden con notas: el pentagrama tiene su propio fondo.
