# Crazy Dominoes

Dominó en parejas (doble seis, 2 contra 2) hecho en **Godot 4.7.2** con GDScript.
Se juega contra la CPU o en línea a través de un servidor de salas. Está en
español, inglés, portugués y francés. Sale para Android (APK), para navegador (web) y, preparado
pero sin publicar, para iOS.

## Qué tiene

- **Modos de juego**: Clásico, Por rivales (solo cuentan las fichas de los
  rivales) y Capicúa (+25 al dominar con una ficha que casa en los dos
  extremos). Meta de 50, 100, 150 o 200 puntos. En red los elige el anfitrión.
- **Jugadores** (contra la CPU): parejas, todos contra todos (4 sin
  compañero, premio x1,75) o 1 contra 1 con pozo para robar. En red, parejas.
- **Monedas y apuestas**: contra la CPU se apuesta (de 50 a 2.500) y al ganar
  se cobra x1,8, x2,2 o x2,8 según la dificultad. Regalo cada 24 horas con
  racha, ayuda si te quedas sin monedas, niveles que desbloquean apuestas y
  dificultades, y tienda de fichas y mesas. Por ahora se guarda en el teléfono.
- **Doble nueve** (55 fichas, 10 por jugador) y modo **Cincos** (los
  extremos múltiplo de 5 puntúan al momento), contra la CPU.
- **Partida rápida** (a 50, sin apuesta, más deprisa) y **partida guiada** con
  consejos paso a paso; la primera vez se ofrece sola y da 200 monedas.
- **Torneo**: cuadro de 8 (tú y 7 CPU) con cuartos, semifinal y final a 1
  contra 1. Tres copas con entrada y premio según hasta dónde llegues.
- **Ranked en línea**: 2 contra 2 contra otras personas (si en 30 s no hay
  4, se rellena con CPU), ligas de Bronce a Maestro con puntos (PR),
  temporadas de un mes con premio y tabla de clasificación. Las cuentas viven
  en Supabase (ver [servidor/SUPABASE.md](servidor/SUPABASE.md)).
- **Desafío del día**: el mismo reparto para todos, con racha de días.
- **Interacción**: pista (la jugada de la CPU difícil), reacciones con emojis
  tocando la placa de un jugador (la CPU contesta), vibración, invitar por
  WhatsApp con el código de la sala y pantalla de récords.
- **Anuncios y compras** (en modo prueba, ver
  [servidor/ANUNCIOS_Y_PAGOS.md](servidor/ANUNCIOS_Y_PAGOS.md)): doblar el
  premio, monedas gratis, paquetes de monedas, sin anuncios y VIP.
- **Contra la CPU**, en tres niveles. El difícil deduce qué números le faltan a
  cada rival por sus pases y simula la mano cientos de veces (Monte Carlo).
- **En línea**: servidor dedicado en Render con salas de código de 4 letras y
  salas públicas. Si alguien se sale, una CPU juega por esa persona hasta que
  vuelve a su asiento.
- **Chat de sala**: emojis, frases hechas y texto libre, con filtro de
  groserías, límite de mensajes por jugador y opción de silenciar.
- **Personalización**: avatar (icono o foto), manos, fichas, mesa y bebida.
  Los demás jugadores te ven con tu aspecto.
- **Sonido**: efectos sintetizados por código, música de fondo y frases
  venezolanas con voz grabada (al pasar, al trancar...).
- **Idiomas**: español, inglés, portugués y francés. Sale el del teléfono
  (si no lo tiene, inglés) y se cambia en Ajustes. Los textos están en
  [scripts/textos.gd](scripts/textos.gd).

## Cómo está construido

**Casi no hay escenas ni imágenes.** [scenes/main.tscn](scenes/main.tscn) es un
solo nodo con [scripts/main.gd](scripts/main.gd), y todo lo demás (pantallas,
mesa, fichas, manos, botones) se crea y se dibuja desde código con `_draw()`.
Los únicos recursos son los audios de `audio/`, los emoji de `emoji/` y las
texturas de `assets/ui/` (generadas con `tools/generar_ui.py` y
`tools/generar_kit.py`). El estilo visual común está en [DISEÑO.md](DISEÑO.md).

```
project.godot          Configuración: 720x1280 vertical, renderizador Compatibility, 60 fps
scenes/main.tscn       Escena raíz (un nodo)
scripts/
  main.gd              Raíz: lee argumentos, cambia de pantalla con fundido, arranca el servidor con --server
  menu.gd              Menú principal: modo y meta, Contra la CPU (dificultad) o En línea, reglas y Personalizar
  mode_carousel.gd     Carrusel de tarjetas de modos de juego (se desliza con el dedo)
  wallet.gd            Monedas, nivel y experiencia, regalo diario, ayuda y tienda (user://wallet.cfg)
  fancy_button.gd      Botón común: color plano con relieve (o textura en el menú), crece al pasar el ratón y se hunde al pulsar
  ui_skin.gd           Texturas de assets/ui/, fuente serif de las tarjetas y degradado dorado del título
  coin_icon.gd         Moneda del juego (assets/ui/coin_domino.png)
  popup.gd             Base de los paneles del menú (capa, marco, título, animación)
  shop.gd, store.gd    Tienda (panel) y catálogo de compras con dinero (modo prueba)
  ads.gd               Anuncios con premio y entre partidas, con sus reglas de frecuencia (modo prueba)
  tournament.gd, tournament_panel.gd   Torneo de 8 y su cuadro
  ranked.gd, ranked_panel.gd           Ligas, PR y temporadas (cálculo puro) y pantalla del ranked en línea
  cloud.gd             Servidor: cuentas en Supabase (o en un archivo, para probar)
  daily_challenge.gd, challenge_panel.gd   Desafío del día
  stats.gd, stats_panel.gd             Récords (user://stats.cfg)
  online.gd            "Jugar con amigos": entrar, salas públicas y sala de espera
  game.gd              La partida: turnos, animaciones, arrastre de fichas, marcador, HUD (local y en red)
  domino_state.gd      Reglas puras del dominó (sin nodos): reparto, jugadas legales, tranca, puntos
  domino_ai.gd         IA de la CPU: fácil, intermedio (heurística) y difícil (Monte Carlo)
  net.gd               Red: cliente, servidor de salas, wifi (UDP) y chat
  online_config.gd     Dirección fija del servidor de Render
  settings.gd          Ajustes y perfil guardados en user://settings.cfg
  idioma.gd, textos.gd Idioma elegido y tabla de traducciones (la clave es el texto en español)
  dichos.gd, sfx.gd    Frases venezolanas de la partida y sonidos
  intro.gd             Entrada animada con la marca del estudio
  chat.gd              Panel de chat y filtro de groserías
  avatar.gd            Círculo de avatar: foto o icono dibujado
  customize.gd         Panel de personalización con vista previa
  table.gd, tile.gd, hand.gd, glass.gd, chalk_board.gd   Mesa, fichas, manos, vasos y pizarras, dibujados por código
  ui_theme.gd, signal_meter.gd                           Medidas y colores comunes, indicador de señal
assets/ui/             Texturas del menú y kit común kit_* (marco de panel, botón, campo, círculos)
assets/brand/          Marca: icono de la app, iconos adaptables de Android y pantalla de carga
tools/generar_marca.py Genera assets/brand/ con Pillow
tools/generar_ui.py    Genera las texturas del menú con Pillow; la moneda se recorta de una imagen de referencia
tools/generar_kit.py   Genera el kit común (assets/ui/kit_*): marco, botón, campo, círculos e iconos
audio/pass/            Audios que suenan al pasar si la frase elegida no tiene voz grabada
audio/dichos/          Voces grabadas de cada frase (audio/dichos/<id>/, ver dichos.gd)
audio/tranca/          El "¡cerraooo!" de la tranca
audio/drinks/          Audios que suenan al beber (uno al azar; en .ogg Vorbis, Godot no lee Opus)
audio/music/           Música de fondo de la partida
emoji/                 Emojis del chat (Twemoji)
web/                   Export web ya generado (lo publica Render como sitio estático)
servidor/              Guías de despliegue y .bat para probar el servidor en este PC
Dockerfile, render.yaml   Servidor en Render y sitio web estático
export_presets.cfg     Perfiles de export: Android, iOS y Web
```

### Las tres capas

1. **Reglas** ([domino_state.gd](scripts/domino_state.gd)): una ficha es el
   entero `a*8+b` con `a<=b`, y una jugada es `ficha*2+lado`. Las parejas son
   0-2 contra 1-3. No depende de nodos, así que la usan igual la partida local,
   el servidor y la IA.
2. **IA** ([domino_ai.gd](scripts/domino_ai.gd)): nunca mira manos ajenas. En
   Android y en el servidor piensa en un hilo aparte (`WorkerThreadPool`). En
   la web no hay hilos: piensa en el hilo principal con menos tiempo (160 ms en
   vez de 450 ms).
3. **Presentación** ([game.gd](scripts/game.gd) y los scripts de dibujo): para
   que vaya fluido en teléfonos modestos, la mesa y cada cara de ficha se pintan
   una vez en un `SubViewport` y luego se muestran como imagen. Además el
   proyecto usa `low_processor_mode` y un máximo de 60 fps.

### Red

Siempre hay un servidor con autoridad: reparte, valida cada jugada, mueve las
CPU y manda a cada jugador solo sus fichas. Los clientes solo muestran lo que
pasa y piden jugadas.

- **Wifi** (solo en pruebas por argumentos, ya no sale en pantalla): el teléfono anfitrión abre un `WebSocketMultiplayerPeer` en el
  puerto 8910 y se anuncia por UDP en el 8911.
- **En línea**: el mismo proyecto arrancado sin ventana con `--server`, en
  Docker sobre Render. La conexión es `wss://` y el puerto sale de la variable
  `PORT`.
- Las RPC viven en `/root/Main/Net` y, las añadidas después de la primera
  versión, en `/root/Main/Net/Lobby` (salas públicas y chat) y
  `/root/Main/Net/Modes` (modos y metas). Esas rutas tienen que ser iguales en
  todos los equipos.

## Ejecutar

Abre la carpeta en Godot 4.7.2 y pulsa F5. Para pruebas hay argumentos de línea
de comandos, que van después de `--` (la lista completa está en
[main.gd](scripts/main.gd)):

```
godot --path . -- --play --diff=2          # partida directa en difícil
godot --path . -- --auto --speed=4         # la CPU juega sola, x4
godot --path . -- --shot=captura.png       # captura y cierra
godot --path . -- --lang=en                # prueba otro idioma (es, en, pt, fr; no se guarda)
godot --headless --path . -- --server --port=8910     # servidor de salas local
godot --headless --path . -- --net-create=localhost:8910 --net-humans=1   # cliente de prueba
```

## Compilar y publicar

| Qué | Cómo | Guía |
|---|---|---|
| APK Android | Godot → Proyecto → Exportar → Android | — |
| Web | `godot --headless --path . --export-release "Web" web/index.html` y subir `web/` | [servidor/WEB.md](servidor/WEB.md) |
| Servidor en línea | `git push` a la rama conectada a Render (Docker) | [servidor/RENDER.md](servidor/RENDER.md) |
| Cuentas y ranked | Proyecto de Supabase + 2 variables en Render | [servidor/SUPABASE.md](servidor/SUPABASE.md) |
| Servidor en un VPS o en este PC | `servidor/iniciar_servidor.bat` o export Linux dedicado | [servidor/LEEME.md](servidor/LEEME.md) |

**El servidor y los clientes tienen que llevar la misma versión de las reglas y
la red.** Cuando cambies algo en `scripts/`, publica a la vez el servidor, la
web y un APK nuevo.

## Créditos y licencias

- Emojis: [Twemoji](https://github.com/twitter/twemoji), CC-BY 4.0 (ver
  [emoji/CREDITOS.txt](emoji/CREDITOS.txt)).
- `audio/music/jazz_de_la_casa.ogg`: generada por código, libre.
- Las pistas comerciales que haya en `audio/music/` no se publican en la web
  (están excluidas en el perfil "Web") y no deben ir en una versión pública.
