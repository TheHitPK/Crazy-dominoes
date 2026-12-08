# Poner el servidor en Render

Con esto el juego se puede jugar en línea sin depender de este PC: el servidor
de salas queda en Render con una dirección fija, y la misma cuenta de Render
publica también la versión web.

Los archivos que Render necesita ya están en la raíz del proyecto:

- `Dockerfile`: cómo construir el servidor (descarga Godot para Linux y arranca
  el proyecto con `--server`).
- `render.yaml`: los dos servicios (el servidor `crazy-dominoes` y la web
  `crazy-dominoes-web`), en el plan gratis.
- `.dockerignore`: la imagen solo lleva `project.godot`, `scenes/`, `scripts/`,
  `emoji/` (los emojis del chat) y `assets/brand/` (el icono y la pantalla de
  carga que nombra `project.godot`).
- `.gitignore`: qué no se sube a GitHub (el APK, la caché de Godot, las notas
  de voz originales, las claves de Supabase de este PC).

## 1. Subir el proyecto a GitHub

Render toma el código de un repositorio de GitHub. Si el proyecto ya está en
GitHub, salta al paso 2.

1. Entra en https://github.com/new y crea un repositorio. Ponlo **privado**:
   el proyecto lleva tus audios. No marques "Add a README".
2. Abre una terminal en la carpeta del proyecto y ejecuta, cambiando
   `TU_USUARIO` y `TU_REPO` por los tuyos:

       git init
       git add .
       git commit -m "Crazy Dominoes"
       git branch -M main
       git remote add origin https://github.com/TU_USUARIO/TU_REPO.git
       git push -u origin main

   La primera vez Git te pedirá iniciar sesión en GitHub.

## 2. Crear los servicios en Render

1. Entra en https://dashboard.render.com y crea la cuenta (puedes entrar con
   GitHub).
2. Pulsa **New → Blueprint**.
3. Conecta tu cuenta de GitHub y elige el repositorio. Si no aparece, pulsa
   "Configure account" y dale permiso a Render sobre ese repositorio.
4. Render lee `render.yaml` y propone dos servicios: `crazy-dominoes` (el
   servidor) y `crazy-dominoes-web` (la web, ver [WEB.md](WEB.md)).
5. Te pide `SUPABASE_URL` y `SUPABASE_SERVICE_KEY`: son las cuentas del
   ranked. Los pasos para sacarlas están en [SUPABASE.md](SUPABASE.md). Si
   aún no las tienes, déjalas vacías: el juego funciona igual, pero las cuentas
   del ranked se pierden cada vez que el servidor se reinicia.
6. Pulsa **Apply** y espera a que termine la construcción (unos minutos la
   primera vez). En los registros ("Logs") del servidor debe aparecer:

       [servidor] escuchando en el puerto 10000

7. Arriba de la página del servicio sale su dirección, del estilo
   `https://crazy-dominoes.onrender.com`.

## 3. Comprobar que el juego apunta a tu servidor

Los jugadores no escriben ninguna dirección: el juego la lleva dentro, en
[scripts/online_config.gd](../scripts/online_config.gd):

    const SERVER_URL := "crazy-dominoes.onrender.com"
    const WEB_URL := "https://crazy-dominoes-web.onrender.com"

Si Render le dio otro nombre a tus servicios (porque ese ya estaba cogido),
cambia esas dos líneas por las direcciones que te muestre, sin el `https://`
en `SERVER_URL`, y vuelve a exportar el APK y la web.

## 4. Jugar

En el juego, en la tarjeta de un modo, pulsa **En línea** y luego **Continuar**:
se abre "Jugar con amigos".

- Uno pulsa **Crear sala** y le sale un código de 4 letras. Con **Invitar**
  manda el enlace por WhatsApp.
- Los demás tocan el enlace, o escriben el código y pulsan **Unirse**.
- **Ver salas públicas** muestra las salas abiertas para cualquiera.
- El ranked también va por este servidor.

## Lo que hay que saber del plan gratis

- **El servidor se duerme** tras unos 15 minutos sin uso. El primero que entre
  después espera cerca de un minuto; el juego reintenta solo durante ese rato y
  muestra "Conectando…". La web no se duerme.
- **Las salas no se guardan.** Si Render reinicia o duerme el servicio, las
  salas abiertas se pierden y hay que crear otra. Las cuentas del ranked sí se
  guardan, si pusiste las variables de Supabase.
- Cada vez que hagas `git push` a la rama conectada, Render vuelve a construir
  el servidor. Las salas abiertas en ese momento se cierran.

## Cuando cambies el juego

Servidor, web y teléfonos tienen que llevar la misma versión de las reglas y
de la red. Si cambias algo en `scripts/`:

1. Exporta el APK nuevo e instálalo en los teléfonos.
2. Vuelve a exportar la web (ver [WEB.md](WEB.md)).
3. Sube los cambios para que Render actualice el servidor y la web:

       git add .
       git commit -m "lo que cambiaste"
       git push

Si un script que carga el servidor empieza a hacer `preload` de una carpeta
nueva (imágenes, audios), añade esa carpeta al `Dockerfile` y al
`.dockerignore`; si no, el servidor no compila en Render.

## Si algo falla

- **La construcción falla en Render**: abre los registros ("Logs") del
  despliegue; el error suele estar al final. Si dice que no encuentra un
  recurso (`res://...`), es el caso de la carpeta nueva de arriba.
- **El despliegue se queda en "In progress" y acaba fallando por tiempo**:
  Render no ha detectado el puerto abierto. Comprueba en los registros que
  aparece la línea "escuchando en el puerto".
- **Sale `[nube] sin SUPABASE_URL`** en los registros: faltan las variables de
  Supabase o están mal escritas (Environment del servicio).
- **"No se pudo conectar" en el juego**: si el servidor estaba dormido puede
  necesitar un segundo intento. Si sigue, revisa que `SERVER_URL` coincide con
  la dirección del servicio.
- En los registros verás de vez en cuando `Missing or invalid header 'upgrade'`.
  Es normal: son visitas que no vienen del juego (por ejemplo, abrir la
  dirección en un navegador) y el servidor las rechaza.

## Probar la imagen en este PC (opcional)

Con Docker Desktop abierto, desde la carpeta del proyecto:

    docker build -t crazy-dominoes-server .
    docker run --rm -p 10000:10000 crazy-dominoes-server

Para que el juego use ese servidor en vez del de Render, arráncalo con:

    godot --path . -- --online --server-addr=localhost:10000
