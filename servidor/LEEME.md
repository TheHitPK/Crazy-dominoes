# Servidor para jugar a distancia

Para jugar **en línea** (con amigos, en salas públicas o en el ranked) hace
falta un servidor encendido en internet al que todos se conecten. Es el mismo
juego arrancado sin ventana, con `--server`.

La sala en la misma wifi (un teléfono hace de servidor) sigue en `net.gd`, pero
ya no sale en la pantalla: solo se usa en las pruebas por argumentos
(`--net-host`).

La forma preparada para tenerlo en internet es **Render**: los pasos están en
[RENDER.md](RENDER.md).

## Probarlo en este PC

Ejecuta `iniciar_servidor.bat`. Deja la ventana abierta: ahí verás las salas que
se crean y cómo va cada mano.

El juego lleva dentro la dirección del servidor de Render
(`scripts/online_config.gd`), así que en el teléfono no se puede escribir otra.
Para probar contra el servidor de este PC, abre el juego en el mismo PC con:

    godot --path . -- --online --server-addr=localhost:8910

y pulsa **Crear sala**. Otra ventana igual puede unirse con el código de 4
letras. Para el ranked, `--ranked` en vez de `--online`.

Si existe `servidor/supabase.env`, el .bat carga las claves de Supabase y las
cuentas del ranked se guardan en la nube (ver [SUPABASE.md](SUPABASE.md)).

## Subirlo a internet

Hace falta una máquina Linux con IP pública (un VPS de los baratos sobra: el
dominó manda mensajes mínimos).

1. En Godot: `Proyecto → Exportar → Añadir → Linux`, activa **Exportar como
   servidor dedicado** y exporta. Salen un ejecutable y un `.pck`.
2. Sube los dos archivos al servidor y arráncalo:

       ./crazy_dominoes.x86_64 --headless -- --server --port=8910

3. Abre el puerto **8910 TCP** en el cortafuegos del servidor.
4. Pon su IP o dominio (por ejemplo `midominio.com`) en `SERVER_URL` de
   `scripts/online_config.gd` y vuelve a exportar el APK y la web.
5. Para el ranked, arráncalo con las variables `SUPABASE_URL` y
   `SUPABASE_SERVICE_KEY` (ver [SUPABASE.md](SUPABASE.md)).

Conviene dejarlo como servicio (systemd o similar) para que se reinicie solo.

## Conexión cifrada (necesaria para publicar en iPhone)

Tal cual, la conexión va sin cifrar (`ws://`). Para cifrarla (`wss://`) se pone
delante un proxy con certificado, por ejemplo Caddy o nginx, que reciba en el
443 y reenvíe al 8910. Entonces en `SERVER_URL` va la dirección completa:

    wss://midominio.com

Cómo interpreta el juego la dirección (`SERVER_URL` o `--server-addr`):

- una IP (`192.168.1.20`): conexión directa sin cifrar, puerto 8910;
- una IP con puerto (`192.168.1.20:10000`): igual, con ese puerto;
- un nombre de dominio (`midominio.com`): conexión cifrada (`wss://`);
- algo con `://`: se usa tal cual.

## Qué hace el servidor

- Guarda las salas (código de 4 letras) y quién ocupa cada asiento.
- Reparte, valida cada jugada y manda a cada jugador solo sus fichas.
- Mueve las CPU de los asientos vacíos.
- Si alguien se desconecta, una CPU sigue jugando por él.
- Cuando se va el último jugador, la sala se cierra.

- Lleva la cola del ranked y guarda las cuentas en Supabase.

No guarda partidas: al reiniciarlo se pierden las salas abiertas.
