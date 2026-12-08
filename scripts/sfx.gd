extends Node
## Efectos de sonido. Casi todos se sintetizan por código; además, los audios
## grabados que haya en res://audio/<id>/ sustituyen al efecto de ese nombre
## ("pass": al pasar suena uno al azar de esa carpeta; "drink": al beber, de
## res://audio/drinks/).

## La música de fondo depende de la pantalla (ver music()): menú en
## res://audio/menu/, partidas en res://audio/music/ y torneo y ranked en
## res://audio/event/.

const Settings = preload("res://scripts/settings.gd")

const RATE := 22050
const CLIP_DIR := "res://audio/"
## Volumen de la música, por debajo de los efectos para que no los tape.
const MUSIC_DB := -15.0
## Efectos con audios grabados (voces): los silencia el ajuste "Audios de voz".
## Las frases de dichos.gd ("dicho_<id>") también lo son.
const VOICE_IDS := ["pass", "drink", "blocked"]
const Dichos = preload("res://scripts/dichos.gd")

var _streams := {}
## Audios grabados por id de efecto.
var _clips := {}
var _last_clip := {}
var _voice: AudioStreamPlayer
var _music: AudioStreamPlayer
## Pistas por tipo de música ("menu", "game", "event").
var _sets := {}
var _kind := "game"
var _tracks: Array = []
var _last_track := -1
var _music_wanted := false
var _players: Array = []
var _next := 0
var _rng := RandomNumberGenerator.new()
## El que suena en el juego, para que los botones (fancy_button.gd,
## round_button.gd) suenen solos sin que cada pantalla lo conecte.
static var main: Node
## Último momento en que sonó cada efecto: el mismo efecto dos veces en menos
## de SAME_GAP_MS suena una sola (un botón que ya tenía su sonido conectado y
## además el automático).
var _last_at := {}
const SAME_GAP_MS := 60


## Sonido de interfaz desde cualquier sitio (no hace nada en el servidor).
static func ui(id: String, pitch: float = 1.0) -> void:
	if main != null and is_instance_valid(main):
		main.play(id, pitch)


func _ready() -> void:
	main = self
	_rng.seed = 7
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.volume_db = -6.0
		add_child(p)
		_players.append(p)
	_voice = AudioStreamPlayer.new()
	add_child(_voice)
	_streams["clack"] = _wav(_mix([_noise(0.09, 70.0, 0.8), _tone(1800.0, 0.09, 90.0, 0.4), _tone(320.0, 0.09, 40.0, 0.6)]))
	_streams["tick"] = _wav(_mix([_noise(0.035, 160.0, 0.5), _tone(2400.0, 0.035, 160.0, 0.3)]))
	# Sonidos de interfaz suaves: un "pop" redondo para los botones, un soplo
	# al abrir y cerrar paneles, un roce al pasar tarjetas y un clic doble para
	# los interruptores. Bajos de volumen: acompañan, no molestan.
	_streams["click"] = _wav(_mix([_sweep(760.0, 430.0, 0.055, 75.0, 0.32), _noise(0.012, 400.0, 0.05)]))
	_streams["open"] = _wav(_whoosh(0.16, true, 0.16))
	_streams["close"] = _wav(_whoosh(0.13, false, 0.12))
	_streams["swipe"] = _wav(_whoosh(0.12, true, 0.1))
	_streams["toggle"] = _wav(_mix([_sweep(1050.0, 820.0, 0.04, 90.0, 0.22),
			_delay(_sweep(1300.0, 1000.0, 0.04, 90.0, 0.18), 0.05)]))
	_streams["lift"] = _wav(_sweep(520.0, 680.0, 0.05, 70.0, 0.18))
	# Entrada del logo del estudio (intro.gd): el cartel salta, el personaje asoma
	# y las estrellitas brillan.
	_streams["pop"] = _wav(_mix([_sweep(260.0, 880.0, 0.1, 28.0, 0.45), _noise(0.02, 220.0, 0.08)]))
	_streams["boing"] = _wav(_sweep(420.0, 980.0, 0.16, 14.0, 0.3))
	_streams["sparkle"] = _wav(_mix([_seq([1568.0, 2093.0, 2637.0, 3136.0], 0.06, 30.0), _tone(4186.0, 0.3, 12.0, 0.05)]))
	_streams["bad"] = _wav(_tone(150.0, 0.14, 18.0, 0.6))
	_streams["pass"] = _wav(_seq([420.0, 300.0], 0.11, 22.0))
	_streams["shuffle"] = _wav(_shuffle())
	_streams["win"] = _wav(_seq([523.0, 659.0, 784.0, 1047.0], 0.13, 9.0))
	_streams["lose"] = _wav(_seq([392.0, 311.0, 262.0], 0.2, 7.0))
	_streams["point"] = _wav(_seq([880.0, 1320.0], 0.07, 25.0))
	_streams["gulp"] = _wav(_seq([210.0, 150.0, 200.0, 140.0], 0.11, 16.0))
	_streams["chalk"] = _wav(_mix([_noise(0.35, 5.0, 0.35), _tone(2900.0, 0.35, 9.0, 0.05)]))
	# Trueno de la entrada (tools/generar_trueno.py). Es un efecto, no una voz:
	# lo silencia el ajuste de efectos, como los demás.
	var thunder := _load_folder(CLIP_DIR + "thunder")
	if not thunder.is_empty():
		_streams["thunder"] = thunder[0]
	_clips["pass"] = _load_folder(CLIP_DIR + "pass")
	_clips["drink"] = _load_folder(CLIP_DIR + "drinks")
	# Tranca: el "¡cerraooo!" grabado de res://audio/tranca/; sin grabaciones (o
	# con las voces apagadas), un golpe seco de mano sobre la mesa.
	_clips["blocked"] = _load_folder(CLIP_DIR + "tranca")
	_streams["blocked"] = _wav(_mix([_tone(85.0, 0.4, 7.0, 0.7), _noise(0.12, 35.0, 0.55),
			_tone(170.0, 0.22, 14.0, 0.3)]))
	# Frases de la partida: una carpeta por frase. Sin audios, solo el bocadillo.
	for id: String in Dichos.LIST.keys():
		_clips["dicho_" + id] = _load_folder(CLIP_DIR + "dichos/" + id)
	_sets = {"game": _load_folder(CLIP_DIR + "music"), "menu": _load_folder(CLIP_DIR + "menu"),
			"event": _load_folder(CLIP_DIR + "event")}
	_tracks = _sets.game
	_music = AudioStreamPlayer.new()
	_music.volume_db = MUSIC_DB
	add_child(_music)
	_music.finished.connect(_next_track)


## Enciende o apaga la música de fondo. `kind`: "menu", "game" (partidas) o
## "event" (torneo y ranked, más movida). Si cambia el tipo, cambia la pista.
## Suena solo si hay pistas de ese tipo y la música está activada en los ajustes.
func music(on: bool, kind: String = "game") -> void:
	# La pantalla que se va apaga su música después de que la nueva encienda la
	# suya (queue_free va diferido): si ya suena otro tipo, no se toca.
	if not on and kind != _kind:
		return
	_music_wanted = on
	if on and kind != _kind:
		_kind = kind
		_tracks = _sets.get(kind, [])
		_last_track = -1
		_music.stop()
	refresh_audio()



## Aplica los ajustes de sonido que acaban de cambiar.
func refresh_audio() -> void:
	var should: bool = _music_wanted and Settings.audio.music != 0 and not _tracks.is_empty()
	if should and not _music.playing:
		_next_track()
	elif not should and _music.playing:
		_music.stop()
	if Settings.audio.pass_voice == 0:
		_voice.stop()


func _next_track() -> void:
	if not _music_wanted or Settings.audio.music == 0 or _tracks.is_empty():
		return
	# Al terminar una pista sigue otra distinta; con una sola, se repite.
	var pick := _rng.randi_range(0, _tracks.size() - 1)
	if _tracks.size() > 1 and pick == _last_track:
		pick = (pick + 1) % _tracks.size()
	_last_track = pick
	var stream: AudioStream = _tracks[pick]
	# Una sola pista: se repite sin corte (las generadas son bucles exactos).
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = _tracks.size() == 1
	_music.stream = stream
	_music.play()


## Hay audios grabados para `id` y el ajuste de voces está activado.
func has_voice(id: String) -> bool:
	return not _clips.get(id, []).is_empty() and Settings.audio.pass_voice != 0


func play(id: String, pitch: float = 1.0) -> void:
	var now := Time.get_ticks_msec()
	if now - int(_last_at.get(id, -1000)) < SAME_GAP_MS:
		return
	_last_at[id] = now
	var stream: AudioStream = _streams.get(id)
	var clips: Array = _clips.get(id, [])
	# Los audios grabados y el resto de efectos se silencian por separado (ver Settings.audio).
	if (id in VOICE_IDS or id.begins_with("dicho_")) and Settings.audio.pass_voice == 0:
		clips = []
	if clips.is_empty() and Settings.audio.sfx == 0:
		return
	if not clips.is_empty():
		# Audio grabado: uno al azar, sin repetir el anterior, y a su tono real.
		var pick := _rng.randi_range(0, clips.size() - 1)
		if clips.size() > 1 and pick == _last_clip.get(id, -1):
			pick = (pick + 1) % clips.size()
		_last_clip[id] = pick
		# Los audios grabados duran varios segundos: van por un canal propio y
		# el nuevo corta al anterior, para que dos pases seguidos no se pisen.
		_voice.stream = clips[pick]
		_voice.play()
		return
	if stream == null:
		return
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = stream
	p.pitch_scale = pitch
	p.play()


## Carga todos los audios (.wav, .ogg, .mp3) de una carpeta del proyecto.
func _load_folder(dir_path: String) -> Array:
	var out: Array = []
	var seen := {}
	for file in DirAccess.get_files_at(dir_path):
		# En el juego exportado solo quedan los ".import"; el audio se carga por su nombre original.
		var fname := file.trim_suffix(".import")
		if seen.has(fname) or not fname.get_extension().to_lower() in ["wav", "ogg", "mp3"]:
			continue
		seen[fname] = true
		var path := dir_path.path_join(fname)
		var stream: AudioStream = null
		if ResourceLoader.exists(path):
			stream = load(path)
		else:
			# Archivo recién copiado que el editor aún no ha importado.
			match fname.get_extension().to_lower():
				"wav": stream = AudioStreamWAV.load_from_file(path)
				"ogg": stream = AudioStreamOggVorbis.load_from_file(path)
				"mp3": stream = AudioStreamMP3.load_from_file(path)
		if stream != null:
			out.append(stream)
	return out


func _tone(freq: float, dur: float, decay: float, vol: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var n := int(dur * RATE)
	out.resize(n)
	for i in n:
		var t := float(i) / RATE
		out[i] = sin(TAU * freq * t) * exp(-t * decay) * vol
	return out


## Tono que se desliza de f0 a f1 (un "pop" si baja, un "tic" que sube si sube).
func _sweep(f0: float, f1: float, dur: float, decay: float, vol: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var n := int(dur * RATE)
	out.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / RATE
		phase += TAU * lerpf(f0, f1, t / dur) / RATE
		# Ataque de 3 ms para que no chasquee al empezar.
		out[i] = sin(phase) * exp(-t * decay) * vol * minf(1.0, t / 0.003)
	return out


## Soplo de aire filtrado que sube (rising) o baja de tono.
func _whoosh(dur: float, rising: bool, vol: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var n := int(dur * RATE)
	out.resize(n)
	var last := 0.0
	for i in n:
		var t := float(i) / n
		var cut := lerpf(0.04, 0.35, t if rising else 1.0 - t)
		last = lerpf(last, _rng.randf_range(-1.0, 1.0), cut)
		out[i] = last * sin(PI * t) * vol
	return out


## Silencio de `secs` delante de un sonido (para encadenar dos en un _mix).
func _delay(samples: PackedFloat32Array, secs: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(secs * RATE))
	out.fill(0.0)
	out.append_array(samples)
	return out


func _noise(dur: float, decay: float, vol: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var n := int(dur * RATE)
	out.resize(n)
	var last := 0.0
	for i in n:
		var t := float(i) / RATE
		last = lerpf(last, _rng.randf_range(-1.0, 1.0), 0.55)
		out[i] = last * exp(-t * decay) * vol
	return out


func _mix(parts: Array) -> PackedFloat32Array:
	var longest := 0
	for k in parts.size():
		if parts[k].size() > parts[longest].size():
			longest = k
	var out := PackedFloat32Array()
	out.resize(parts[longest].size())
	out.fill(0.0)
	parts = [out] + parts
	for k in range(1, parts.size()):
		var part: PackedFloat32Array = parts[k]
		for i in mini(out.size(), part.size()):
			out[i] += part[i]
	return out


func _seq(freqs: Array, note: float, decay: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for f in freqs:
		out.append_array(_mix([_tone(f, note, decay, 0.45), _tone(f * 2.0, note, decay * 1.5, 0.15)]))
	return out


func _shuffle() -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(0.3 * RATE))
	out.fill(0.0)
	for c in 9:
		var burst := _noise(0.03, 150.0, _rng.randf_range(0.25, 0.55))
		var at := _rng.randi_range(0, out.size() - burst.size() - 1)
		for i in burst.size():
			out[at + i] += burst[i]
	return out


func _wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = data
	return s
