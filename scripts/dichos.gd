extends RefCounted
## Frases de dominó venezolano que sueltan los jugadores en la partida: salen
## en un bocadillo junto a quien la dice y, si hay audios grabados en
## res://audio/dichos/<id>/, suena uno al azar (sfx.gd los carga como
## "dicho_<id>"). Las silencia el ajuste "Audios de voz"; el bocadillo sale igual.
##
## Solo es presentación: cada teléfono las saca al ver la jugada, sin mandar
## nada por la red, así que no cambia nada con las versiones viejas.
##
## Para añadir una frase: una entrada aquí, su carpeta de audios y, si es un
## momento nuevo de la partida, la llamada en game.gd (_say).

## id (carpeta de audio) -> texto del bocadillo y momento en que sale.
## Momentos: "uno" (pone una ficha con un 1), "cochina" (el doble seis),
## "doble" (otro doble), "ahorcado" (deja un doble sin sitio), "capicua",
## "domino", "zapatero" (gana la partida y el rival se queda en 0) y "pase"
## (sale siempre, sin esperar entre frases: game.gd, _announce_pass). La tranca
## tiene su propio audio ("¡cerraooo!", res://audio/tranca/, efecto "blocked").
const LIST := {
	"pua": {"text": "¡La púa en el ojo duele!", "on": "uno"},
	"cochina": {"text": "¡Ahí va la cochina!", "on": "cochina"},
	"doble": {"text": "¡Ahí te va ese doble!", "on": "doble"},
	"ahorcado": {"text": "¡Doble ahorcado!", "on": "ahorcado"},
	"capicua": {"text": "¡Capicúa, mi pana!", "on": "capicua"},
	"pegue": {"text": "¡Me pegué!", "on": "domino"},
	"pa_la_casa": {"text": "¡Dominó, pa' la casa!", "on": "domino"},
	"zapatero": {"text": "¡Zapatero! ¡Sin un punto!", "on": "zapatero"},
	# Formas de pasar: sale una al azar cada vez que alguien pasa. Si esa no
	# tiene audio, suena el pase de res://audio/pass/ (o el pitido).
	"paso": {"text": "¡Paso!", "on": "pase"},
	"pelao": {"text": "¡Toy pelao!", "on": "pase"},
	"no_llevo": {"text": "¡No llevo nada!", "on": "pase"},
}
## Probabilidad de que alguien la diga, por momento: las de cada jugada no
## salen siempre, para que no cansen.
const CHANCE := {"uno": 0.35, "cochina": 0.9, "doble": 0.3, "ahorcado": 0.8}
## Separación mínima entre dos frases de jugada (las de fin de mano salen siempre).
const GAP_MS := 5000


## Frase para ese momento (id de LIST), o "" si esta vez no toca.
static func pick(moment: String, rng: RandomNumberGenerator) -> String:
	if rng.randf() > float(CHANCE.get(moment, 1.0)):
		return ""
	var ids: Array = []
	for id: String in LIST.keys():
		if LIST[id].on == moment:
			ids.append(id)
	return ids[rng.randi() % ids.size()] if not ids.is_empty() else ""


static func text(id: String) -> String:
	return str(LIST.get(id, {}).get("text", ""))
