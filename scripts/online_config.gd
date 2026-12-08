extends RefCounted
## Configuración del juego en línea. Es el único sitio donde hay que tocar si
## el servidor cambia de dirección.

## Dirección del servidor de salas para jugar a distancia (el de Render).
## Con esto puesto, los jugadores no escriben ninguna dirección: uno pulsa
## "Crear sala" y los demás solo ponen el código.
## Si se deja vacía (""), la pantalla vuelve a pedir la dirección a mano.
const SERVER_URL := "crazy-dominoes.onrender.com"
## Versión web del juego, para el enlace de "Invitar por WhatsApp".
const WEB_URL := "https://crazy-dominoes-web.onrender.com"
## Enlace de invitación a una sala (%s = código). Con la app instalada, Android
## lo abre en la app (android/build: intent-filter de la actividad, y
## web/.well-known/assetlinks.json); si no, web/invitar.html lleva al juego web.
const INVITE_URL := WEB_URL + "/invitar.html?sala=%s"
