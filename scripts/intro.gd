extends Control
## Entrada al abrir la app: el logo del estudio Super Yoggos y luego el de
## Crazy Dominoes mientras se cargan las texturas del menú.
##
## El logo del estudio se anima por capas (las recorta tools/generar_estudio.py
## del logo original en assets/brand/): sobre el degradado de cielo a arena
## se abre el aro, el cartel salta con un rebote elástico, el personaje asoma
## por detrás del cartel y se aplasta al llegar, brillan unas estrellitas y
## un destello recorre las letras.
##
## El fondo (intro_fondo.png) es también la pantalla de arranque de Godot
## (project.godot, boot_splash), así que el paso del arranque a la animación
## no se nota. Un toque salta al logo del juego.

signal finished

const Settings = preload("res://scripts/settings.gd")
const UISkin = preload("res://scripts/ui_skin.gd")

## Tiempos (s): se abre el aro, salta el cartel, asoma el personaje, brillan
## las estrellas, pasa el destello; luego entra el logo del juego y, como
## mínimo, cuánto se queda a la vista.
const RING_AT := 0.1
const POP_AT := 0.3
const POP_TIME := 0.6
const RISE_AT := 0.85
const RISE_TIME := 0.32
const SQUASH_TIME := 0.35
const SPARKLE_AT := 1.3
const SHINE_AT := 1.45
const SHINE_TIME := 0.65
const GAME_AT := 2.9
const GAME_FADE := 0.45
const GAME_HOLD := 1.1
## Color de arriba del degradado, para los bordes.
const SKY := Color(0.58, 0.851, 0.976)
## Ancho del logo respecto a la pantalla y altura de su centro (la misma que el
## resplandor de intro_fondo.png, ver gradient() en generar_estudio.py).
const LOGO_WIDTH := 0.84
const LOGO_Y := 0.42
## Estrellitas alrededor del logo: posición (en anchos de logo desde su centro),
## tamaño y desfase del parpadeo.
const SPARKLES := [
	[Vector2(-0.40, -0.26), 1.0, 0.0], [Vector2(0.44, -0.30), 0.85, 0.35],
	[Vector2(0.50, 0.16), 0.7, 0.7], [Vector2(-0.50, 0.12), 0.8, 0.2],
	[Vector2(-0.12, -0.50), 0.6, 0.55], [Vector2(0.24, 0.47), 0.65, 0.85],
]
const GOLD := Color(1.0, 0.84, 0.36)

const SHINE_SHADER := """
shader_type canvas_item;
// Franja de luz en diagonal que cruza el cartel (pos va de -0.4 a 1.4).
uniform float pos = -1.0;
void fragment() {
	vec4 t = texture(TEXTURE, UV);
	float d = abs(UV.x + UV.y * 0.35 - pos);
	COLOR = vec4(1.0, 1.0, 0.95, t.a * smoothstep(0.1, 0.0, d) * 0.6);
}
"""

var _t := 0.0
var _bg: Texture2D
var _plate: Texture2D
var _mascot: Texture2D
var _game: Texture2D
## Filas del personaje dentro de su capa: arriba y abajo (el corte con el cartel).
var _m_top := 0
var _m_bottom := 0
## Capa encima de todo con el material del destello (dibuja el cartel otra vez).
var _shine: Control
var _shine_mat: ShaderMaterial
## Efectos de sonido (main.gd lo pasa).
var sfx: Node
var _played := {}
## Texturas del menú que faltan por cargar (unas pocas por fotograma).
var _to_load: Array = []
var _done := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	# load() y no preload: el servidor compila main.gd sin estas imágenes.
	_bg = load("res://assets/brand/intro_fondo.png")
	_plate = load("res://assets/brand/intro_cartel.png")
	_mascot = load("res://assets/brand/intro_mascota.png")
	_game = load("res://assets/brand/splash.png")
	var used := _mascot.get_image().get_used_rect()
	_m_top = used.position.y
	_m_bottom = used.end.y
	_shine_mat = ShaderMaterial.new()
	_shine_mat.shader = Shader.new()
	_shine_mat.shader.code = SHINE_SHADER
	_shine = Control.new()
	_shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shine.material = _shine_mat
	_shine.draw.connect(_draw_shine)
	add_child(_shine)
	for file in ResourceLoader.list_directory("res://assets/ui/"):
		if file.ends_with(".png"):
			_to_load.append(file.get_basename())


func _process(delta: float) -> void:
	_t += delta
	# Dentro de un CanvasLayer las anclas no siguen al tamaño de la ventana.
	position = Vector2.ZERO
	size = get_viewport_rect().size
	_cue(POP_AT, "pop", 30)
	_cue(RISE_AT, "boing", 0)
	_cue(SPARKLE_AT, "sparkle", 0)
	# Mientras se ve el logo del juego, se cargan las texturas del menú: así el
	# menú no da tirones la primera vez que dibuja botones y paneles.
	if _t >= GAME_AT and not _to_load.is_empty():
		for i in 4:
			if _to_load.is_empty():
				break
			UISkin.tex(_to_load.pop_back())
	if not _done and _t >= GAME_AT + GAME_FADE + GAME_HOLD and _to_load.is_empty():
		_done = true
		finished.emit()
	var k := (_t - SHINE_AT) / SHINE_TIME
	_shine.visible = k > 0.0 and k < 1.0
	if _shine.visible:
		_shine_mat.set_shader_parameter("pos", lerpf(-0.4, 1.4, k))
		_shine.queue_redraw()
	queue_redraw()


## Suena (y vibra, si `buzz` > 0) una sola vez cuando el reloj pasa de `at`.
func _cue(at: float, id: String, buzz: int) -> void:
	if _t < at or _played.has(id):
		return
	_played[id] = true
	if _t > GAME_AT:
		return
	if sfx != null:
		sfx.play(id)
	if buzz > 0 and Settings.audio.get("vibrate", 1) != 0 and OS.has_feature("mobile"):
		Input.vibrate_handheld(buzz)


func _gui_input(event: InputEvent) -> void:
	# Un toque salta al logo del juego (no se salta la carga).
	if event is InputEventMouseButton and event.pressed and _t < GAME_AT:
		_t = GAME_AT
		for id in ["pop", "boing", "sparkle"]:
			_played[id] = true


## Rectángulo que cubre la pantalla entera con la imagen sin deformarla.
func _cover(tex: Texture2D, zoom := 1.0) -> Rect2:
	var area := size
	var k := maxf(area.x / tex.get_width(), area.y / tex.get_height()) * zoom
	var s := tex.get_size() * k
	return Rect2((area - s) * 0.5, s)


## Rectángulo del logo (cartel y personaje comparten tamaño) ya colocado.
func _logo_rect() -> Rect2:
	var bg := _cover(_bg)
	var w := minf(size.x * LOGO_WIDTH, size.y * 0.6)
	var s := Vector2(w, w * _plate.get_height() / _plate.get_width())
	var c := Vector2(size.x * 0.5, bg.position.y + bg.size.y * LOGO_Y)
	return Rect2(c - s * 0.5, s)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), SKY)
	var studio := 1.0 - clampf((_t - GAME_AT) / GAME_FADE, 0.0, 1.0)
	if studio > 0.0:
		_draw_studio(studio)
	if _t > GAME_AT:
		var k := clampf((_t - GAME_AT) / GAME_FADE, 0.0, 1.0)
		var ease := 1.0 - pow(1.0 - k, 3.0)
		draw_texture_rect(_game, _cover(_game, lerpf(1.08, 1.0, ease)), false, Color(1, 1, 1, k))


func _draw_studio(alpha: float) -> void:
	draw_texture_rect(_bg, _cover(_bg), false, Color(1, 1, 1, alpha))
	var rect := _logo_rect()
	var c := rect.get_center()
	# El aro claro del fondo se abre desde el centro.
	var rk := clampf((_t - RING_AT) / 0.7, 0.0, 1.0)
	if rk > 0.0:
		var e := 1.0 - pow(1.0 - rk, 3.0)
		draw_arc(c, lerpf(rect.size.x * 0.2, size.x * 0.47, e), 0.0, TAU, 96,
				Color(1, 1, 1, 0.35 * rk * alpha), maxf(size.x * 0.007, 2.0), true)
	# Onda que sale del cartel cuando salta.
	var wk := clampf((_t - POP_AT - 0.08) / 0.5, 0.0, 1.0)
	if wk > 0.0 and wk < 1.0:
		draw_arc(c, rect.size.x * lerpf(0.3, 0.75, 1.0 - pow(1.0 - wk, 2.0)), 0.0, TAU, 96,
				Color(1, 1, 1, 0.55 * (1.0 - wk) * alpha), maxf(size.x * 0.012 * (1.0 - wk), 1.0), true)
	# El cartel salta: escala elástica (se pasa un poco y rebota) con un leve giro.
	var pk := clampf((_t - POP_AT) / POP_TIME, 0.0, 1.0)
	if pk <= 0.0:
		return
	var s := 1.0 - exp(-5.0 * pk) * cos(9.0 * pk)
	var rot := -0.12 * exp(-5.0 * pk) * sin(9.0 * pk)
	draw_set_transform(c, rot, Vector2(s, s))
	var local := Rect2(rect.position - c, rect.size)
	var white := Color(1, 1, 1, clampf(pk * 5.0, 0.0, 1.0) * alpha)
	_draw_mascot(local, white)
	draw_texture_rect(_plate, local, false, white)
	draw_set_transform(Vector2.ZERO)
	_draw_sparkles(rect, alpha)


## El personaje sube desde detrás del cartel (solo se ve lo que queda por
## encima del corte) y al llegar se aplasta y se estira, anclado por abajo.
func _draw_mascot(local: Rect2, color: Color) -> void:
	var k := clampf((_t - RISE_AT) / RISE_TIME, 0.0, 1.0)
	if k <= 0.0:
		return
	var px := local.size.y / _mascot.get_height()
	var tall := float(_m_bottom - _m_top)
	# Cuánto le falta por subir, en píxeles de la capa.
	var down := tall * pow(1.0 - k, 3.0)
	var shown := tall - down
	if shown < 1.0:
		return
	var src := Rect2(0, _m_top, _mascot.get_width(), shown)
	var dst := Rect2(local.position.x, local.position.y + (_m_top + down) * px, local.size.x, shown * px)
	# Aplastar y estirar al llegar, con el borde de abajo quieto (sin abrir hueco con el cartel).
	var q := clampf((_t - RISE_AT - RISE_TIME) / SQUASH_TIME, 0.0, 1.0)
	var squash := 0.0 if q <= 0.0 else exp(-6.0 * q) * sin(q * PI * 3.0) * 0.08
	if squash != 0.0:
		var base := Vector2(dst.get_center().x, dst.end.y)
		dst.size = Vector2(dst.size.x * (1.0 + squash), dst.size.y * (1.0 - squash))
		dst.position = Vector2(base.x - dst.size.x * 0.5, base.y - dst.size.y)
	draw_texture_rect_region(_mascot, dst, src, color)


## Estrellitas de cuatro puntas que aparecen y parpadean alrededor del logo.
func _draw_sparkles(rect: Rect2, alpha: float) -> void:
	var since := _t - SPARKLE_AT
	if since <= 0.0:
		return
	var c := rect.get_center()
	var w := rect.size.x
	for sp: Array in SPARKLES:
		var local := since - float(sp[2]) * 0.4
		if local <= 0.0:
			continue
		var grow := minf(local / 0.25, 1.0)
		var twinkle := 0.75 + 0.25 * sin(local * 9.0 + float(sp[2]) * 6.0)
		var r: float = w * 0.07 * float(sp[1]) * grow * twinkle
		var p: Vector2 = c + (sp[0] as Vector2) * w
		_star(p, r, local * 1.5, Color(GOLD, alpha))
		_star(p, r * 0.45, local * 1.5, Color(1, 1, 1, alpha))


func _star(p: Vector2, r: float, rot: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		var a := rot + i * PI / 4.0
		var d := r if i % 2 == 0 else r * 0.28
		pts.append(p + Vector2(cos(a), sin(a)) * d)
	draw_colored_polygon(pts, color)


## El destello: el cartel otra vez con el material que solo deja ver la franja.
func _draw_shine() -> void:
	_shine.draw_texture_rect(_plate, _logo_rect(), false)
