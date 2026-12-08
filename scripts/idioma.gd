extends RefCounted
## Idiomas del juego. El texto se escribe en español en el código y esa misma
## frase es la clave de la traducción (scripts/textos.gd). Los Label y Button
## se traducen solos (auto_translate de Godot) cuando su texto coincide
## entero con una clave; lo que lleva números o nombres dentro se traduce
## antes de rellenarlo: tr("Nivel %d") % n. En funciones estáticas, Idioma.t().
##
## Solo se carga la tabla del idioma elegido: así una frase que falte sale en
## español y no en el idioma de reserva de Godot (inglés).
##
## El servidor no llama a apply(): sus textos (errores, nombres de liga) viajan
## en español y cada teléfono los traduce al mostrarlos.

const Settings = preload("res://scripts/settings.gd")

const LANGS := ["es", "en", "pt", "fr"]
## Cada idioma escrito en su propia lengua, para el botón de Ajustes.
const NAMES := ["Español", "English", "Português", "Français"]

static var _loaded: Translation = null


## Idioma en uso: el elegido en Ajustes o, si no se eligió, el del teléfono.
## Si el teléfono está en un idioma que el juego no tiene, inglés.
static func code() -> String:
	var c := str(Settings.profile.lang)
	if c in LANGS:
		return c
	var os_lang := OS.get_locale_language()
	return os_lang if os_lang in LANGS else "en"


static func apply() -> void:
	if _loaded != null:
		TranslationServer.remove_translation(_loaded)
		_loaded = null
	var c := code()
	TranslationServer.set_locale(c)
	if c == "es":
		return
	# load() y no preload: la tabla es grande y el servidor no la necesita.
	var table: Dictionary = load("res://scripts/textos.gd").T
	var col := LANGS.find(c) - 1
	var tr_obj := Translation.new()
	tr_obj.locale = c
	for key: String in table.keys():
		var row: Array = table[key]
		if col < row.size() and str(row[col]) != "":
			tr_obj.add_message(key, row[col])
	TranslationServer.add_translation(tr_obj)
	_loaded = tr_obj


## Pasa al siguiente idioma de la lista y lo guarda.
static func cycle() -> void:
	Settings.profile.lang = LANGS[(LANGS.find(code()) + 1) % LANGS.size()]
	Settings.save()
	apply()


static func name() -> String:
	return NAMES[LANGS.find(code())]


static func t(s: String) -> String:
	return TranslationServer.translate(s)


## Traduce palabra a palabra: para los nombres de liga que manda el servidor
## en español ("Oro II", "Maestro").
static func words(s: String) -> String:
	var out := PackedStringArray()
	for w in s.split(" "):
		out.append(TranslationServer.translate(w))
	return " ".join(out)
