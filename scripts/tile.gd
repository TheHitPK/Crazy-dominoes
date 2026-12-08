extends Node2D
## Ficha de dominó dibujada por código. Mide 40x80 y está centrada en el origen;
## `top` es la mitad superior y `bottom` la inferior. El material sale de los ajustes.

const Settings = preload("res://scripts/settings.gd")

const W := 40.0
const H := 80.0
enum { IVORY, WOOD, CERAMIC, EBONY, COLORS, STONE, MARBLE, CARIBE, RUBY, GOLD, NEON, CATATUMBO,
		PEARL, JADE, ICE, CARBON, TRICOLOR, DIAMOND }
## Bandas de la bandera (amarillo, azul, rojo) para el estilo Tricolor.
const FLAG := [Color(1.0, 0.8, 0.0), Color(0.0, 0.2, 0.6), Color(0.81, 0.07, 0.15)]
## Paleta de cada material: cuerpo, borde, puntos, divisor, dorso y dibujo del
## dorso. "dark": cuerpo oscuro (el velo de ficha no jugable va en gris).
const STYLES := [
	{"body": Color(0.97, 0.95, 0.88), "edge": Color(0.62, 0.57, 0.46), "pip": Color(0.09, 0.09, 0.11),
		"line": Color(0.45, 0.42, 0.36), "back": Color(0.13, 0.2, 0.36), "motif": Color(0.86, 0.7, 0.32)},
	{"body": Color(0.78, 0.57, 0.33), "edge": Color(0.42, 0.26, 0.12), "pip": Color(0.16, 0.08, 0.03),
		"line": Color(0.4, 0.24, 0.1), "back": Color(0.52, 0.33, 0.17), "motif": Color(0.3, 0.17, 0.07)},
	{"body": Color(0.98, 0.98, 1.0), "edge": Color(0.6, 0.68, 0.82), "pip": Color(0.1, 0.25, 0.65),
		"line": Color(0.45, 0.58, 0.82), "back": Color(0.12, 0.3, 0.68), "motif": Color(1, 1, 1)},
	{"body": Color(0.1, 0.1, 0.12), "edge": Color(0.34, 0.32, 0.3), "pip": Color(0.95, 0.93, 0.86),
		"line": Color(0.78, 0.62, 0.26), "back": Color(0.07, 0.07, 0.08), "motif": Color(0.8, 0.65, 0.25)},
	{"body": Color(0.97, 0.95, 0.88), "edge": Color(0.62, 0.57, 0.46), "pip": Color(0.09, 0.09, 0.11),
		"line": Color(0.45, 0.42, 0.36), "back": Color(0.5, 0.14, 0.2), "motif": Color(0.98, 0.85, 0.4)},
	{"body": Color(0.63, 0.61, 0.56), "edge": Color(0.36, 0.34, 0.3), "pip": Color(0.14, 0.13, 0.12),
		"line": Color(0.33, 0.31, 0.28), "back": Color(0.3, 0.3, 0.33), "motif": Color(0.62, 0.6, 0.55)},
	# Mármol: blanco con vetas grises.
	{"body": Color(0.95, 0.95, 0.94), "edge": Color(0.62, 0.62, 0.64), "pip": Color(0.18, 0.2, 0.26),
		"line": Color(0.55, 0.56, 0.6), "back": Color(0.16, 0.3, 0.26), "motif": Color(0.9, 0.9, 0.88)},
	# Caribe: turquesa con dorso coral.
	{"body": Color(0.6, 0.88, 0.86), "edge": Color(0.2, 0.55, 0.58), "pip": Color(0.05, 0.2, 0.35),
		"line": Color(0.2, 0.5, 0.55), "back": Color(0.95, 0.45, 0.38), "motif": Color(1, 0.9, 0.75)},
	# Rubí: rojo con brillo y puntos dorados.
	{"body": Color(0.62, 0.07, 0.12), "edge": Color(0.32, 0.02, 0.05), "pip": Color(1.0, 0.84, 0.45),
		"line": Color(0.95, 0.7, 0.35), "back": Color(0.3, 0.03, 0.06), "motif": Color(1.0, 0.8, 0.4), "dark": true},
	# Oro: metal dorado con reflejos.
	{"body": Color(0.93, 0.75, 0.3), "edge": Color(0.58, 0.42, 0.1), "pip": Color(0.26, 0.15, 0.03),
		"line": Color(0.6, 0.43, 0.12), "back": Color(0.08, 0.07, 0.06), "motif": Color(0.95, 0.78, 0.32)},
	# Neón: negro con puntos que brillan.
	{"body": Color(0.07, 0.07, 0.12), "edge": Color(0.1, 0.75, 0.85), "pip": Color(0.25, 1.0, 0.95),
		"line": Color(1.0, 0.25, 0.75), "back": Color(0.1, 0.04, 0.16), "motif": Color(1.0, 0.3, 0.8), "dark": true},
	# Catatumbo: noche violeta con estrellas, puntos de rayo y un rayo en el dorso.
	{"body": Color(0.24, 0.13, 0.4), "edge": Color(0.12, 0.06, 0.22), "pip": Color(1.0, 0.86, 0.35),
		"line": Color(0.75, 0.6, 1.0), "back": Color(0.06, 0.05, 0.16), "motif": Color(1.0, 0.86, 0.35), "dark": true},
	# Perla: blanco nacarado con reflejos rosa y azul.
	{"body": Color(0.97, 0.95, 0.97), "edge": Color(0.72, 0.66, 0.74), "pip": Color(0.32, 0.18, 0.4),
		"line": Color(0.74, 0.68, 0.8), "back": Color(0.86, 0.74, 0.84), "motif": Color(1, 1, 1)},
	# Jade: piedra verde con nubes más claras y puntos crema.
	{"body": Color(0.27, 0.6, 0.43), "edge": Color(0.12, 0.34, 0.22), "pip": Color(0.97, 0.94, 0.8),
		"line": Color(0.78, 0.9, 0.72), "back": Color(0.1, 0.3, 0.2), "motif": Color(0.88, 0.76, 0.4), "dark": true},
	# Hielo: azul muy claro con escarcha.
	{"body": Color(0.84, 0.94, 0.99), "edge": Color(0.5, 0.72, 0.86), "pip": Color(0.08, 0.33, 0.6),
		"line": Color(0.55, 0.76, 0.92), "back": Color(0.36, 0.62, 0.84), "motif": Color(0.95, 0.99, 1.0)},
	# Carbono: tejido de fibra negra con puntos rojos.
	{"body": Color(0.16, 0.16, 0.17), "edge": Color(0.05, 0.05, 0.05), "pip": Color(0.97, 0.22, 0.2),
		"line": Color(0.6, 0.6, 0.62), "back": Color(0.1, 0.1, 0.11), "motif": Color(0.97, 0.22, 0.2), "dark": true},
	# Tricolor: marfil con la franja amarilla, azul y roja, y el dorso de la bandera.
	{"body": Color(0.98, 0.96, 0.9), "edge": Color(0.6, 0.55, 0.45), "pip": Color(0.0, 0.18, 0.5),
		"line": Color(0.81, 0.07, 0.15), "back": Color(0.0, 0.2, 0.6), "motif": Color(1, 1, 1)},
	# Diamante: tallado en facetas, con puntos azules que brillan.
	{"body": Color(0.86, 0.94, 1.0), "edge": Color(0.45, 0.62, 0.8), "pip": Color(0.1, 0.42, 0.95),
		"line": Color(0.55, 0.72, 0.95), "back": Color(0.05, 0.1, 0.24), "motif": Color(0.6, 0.88, 1.0)},
]
## Color de los puntos según el número, para el estilo "Puntos de colores".
const PIP_COLORS := [Color.BLACK, Color(0.1, 0.4, 0.85), Color(0.12, 0.6, 0.25), Color(0.85, 0.15, 0.15),
		Color(0.55, 0.2, 0.7), Color(0.92, 0.5, 0.08), Color(0.05, 0.6, 0.62), Color(0.75, 0.1, 0.45),
		Color(0.35, 0.3, 0.25), Color(0.1, 0.25, 0.55)]

var code: int = 0
var top: int = 0
var bottom: int = 0
## Posición y giro en coordenadas del tablero una vez jugada.
var board_pos := Vector2.ZERO
var board_rot := 0.0

## 1 = boca arriba, 0 = boca abajo.
var flip: float = 1.0:
	set(v):
		flip = v
		queue_redraw()
## Halo dorado (ficha jugable / última jugada).
var glow: float = 0.0:
	set(v):
		glow = v
		queue_redraw()
## Oscurecido (ficha no jugable).
var dim: float = 0.0:
	set(v):
		dim = v
		queue_redraw()

## Rendimiento: cada cara (y el dorso) se pinta una sola vez en una imagen
## pequeña y las fichas muestran esa imagen. Dibujarlas punto a punto en cada
## fotograma eran cientos de llamadas de dibujo, demasiadas para un teléfono
## modesto. Clave -> {"tex": ViewportTexture, "ready": bool}.
static var _baked := {}
static var _baked_style := -1
static var _bake_holder: Node
## Fichas que se dibujaron "a mano" mientras su imagen se preparaba.
static var _waiting: Array = []
## Píxeles por unidad de las imágenes: nítidas incluso en tu mano, que es la ficha más grande.
const BAKE_SCALE := 2.6
## Margen alrededor de la ficha dentro de la imagen, para que quepa la sombra.
const BAKE_MARGIN := 7.0
## true en las fichas que solo sirven para pintar esas imágenes (y en las
## miniaturas de la tienda, que se dibujan directamente).
var painter := false
## Material de esta ficha si no es el elegido en los ajustes (miniaturas de la
## tienda). Con -1, el de los ajustes.
var style_index := -1

var _style := 0
var _tw: Tween
var _flip_tw: Tween
var _mark_tw: Tween
var _body := StyleBoxFlat.new()
var _back := StyleBoxFlat.new()
var _halo := StyleBoxFlat.new()
var _shade := StyleBoxFlat.new()


func _init() -> void:
	for sb: StyleBoxFlat in [_body, _back]:
		sb.set_corner_radius_all(7)
		sb.set_border_width_all(1)
		sb.border_width_bottom = 3
		sb.shadow_color = Color(0, 0, 0, 0.4)
		sb.shadow_size = 5
	_halo.draw_center = false
	_halo.set_corner_radius_all(9)
	_halo.set_border_width_all(3)
	_halo.shadow_size = 10
	_shade.set_corner_radius_all(7)
	refresh_style()


## Vuelve a leer el material elegido en los ajustes.
func refresh_style() -> void:
	_style = clampi(style_index if style_index >= 0 else int(Settings.data.tile_style), 0, STYLES.size() - 1)
	var st: Dictionary = STYLES[_style]
	_body.bg_color = st.body
	_body.border_color = st.edge
	_back.bg_color = st.back
	_back.border_color = st.back.darkened(0.5)
	var r := 4 if _style == STONE or _style == MARBLE else 7
	_body.set_corner_radius_all(r)
	_back.set_corner_radius_all(r)
	_shade.set_corner_radius_all(r)
	queue_redraw()


func set_values(t: int, b: int) -> void:
	top = t
	bottom = b
	queue_redraw()


func fly_to(pos: Vector2, rot: float, scl: float, dur: float = 0.35, delay: float = 0.0) -> Tween:
	_kill(_tw)
	_tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tw.tween_property(self, "position", pos, dur).set_delay(delay)
	_tw.tween_property(self, "rotation", _nearest(rot), dur).set_delay(delay)
	_tw.tween_property(self, "scale", Vector2(scl, scl), dur).set_delay(delay)
	return _tw


## Vuelo de jugada: la ficha se levanta, viaja y cae de golpe sobre la mesa.
func play_to(pos: Vector2, rot: float, scl: float, dur: float = 0.45) -> Tween:
	_kill(_tw)
	_tw = create_tween().set_parallel(true)
	_tw.tween_property(self, "position", pos, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_tw.tween_property(self, "rotation", _nearest(rot), dur * 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tw.tween_property(self, "scale", Vector2(scl, scl) * 1.4, dur * 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tw.chain().tween_property(self, "scale", Vector2(scl, scl), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	return _tw


func flip_to(v: float, dur: float = 0.3, delay: float = 0.0) -> void:
	_kill(_flip_tw)
	_flip_tw = create_tween()
	_flip_tw.tween_property(self, "flip", v, dur).set_delay(delay)


func tween_marks(g: float, d: float) -> void:
	_kill(_mark_tw)
	_mark_tw = create_tween().set_parallel(true)
	_mark_tw.tween_property(self, "glow", g, 0.18)
	_mark_tw.tween_property(self, "dim", d, 0.18)


## Sacudida de "esa ficha no se puede jugar".
func wiggle() -> void:
	var base := rotation
	var tw := create_tween()
	for off in [0.12, -0.1, 0.06, 0.0]:
		tw.tween_property(self, "rotation", base + off, 0.05)


func hit(global_point: Vector2) -> bool:
	var l := to_local(global_point)
	return absf(l.x) <= W * 0.5 + 3.0 and absf(l.y) <= H * 0.5 + 3.0


func _kill(tw: Tween) -> void:
	if tw != null and tw.is_valid():
		tw.kill()


func _nearest(rot: float) -> float:
	return rotation + wrapf(rot - rotation, -PI, PI)


func _draw() -> void:
	if painter:
		_draw_face(flip >= 0.5)
		return
	var sx := maxf(absf(cos(flip * PI)), 0.03)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(sx, 1.0))
	var rect := Rect2(-W * 0.5, -H * 0.5, W, H)
	var ci := get_canvas_item()
	if glow > 0.01:
		_halo.border_color = Color(1.0, 0.82, 0.2, glow)
		_halo.shadow_color = Color(1.0, 0.72, 0.1, 0.55 * glow)
		_halo.draw(ci, rect.grow(3.0))
	var face_up := flip >= 0.5
	var entry: Dictionary = _baked.get(_face_key(face_up), {})
	if entry.get("ready", false):
		# La imagen se pinta con los valores de menor a mayor (arriba, abajo):
		# si esta ficha los lleva al revés, se gira media vuelta.
		var turned := face_up and top > bottom
		draw_set_transform(Vector2.ZERO, PI if turned else 0.0, Vector2(sx, 1.0))
		draw_texture_rect(entry.tex, rect.grow(BAKE_MARGIN), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(sx, 1.0))
	else:
		_bake.call_deferred(face_up)
		if not _waiting.has(self):
			_waiting.append(self)
		_draw_face(face_up)
	if dim > 0.01:
		# Sobre las fichas oscuras un velo negro no se nota: se usa gris.
		var dark: bool = _style == EBONY or STYLES[_style].get("dark", false)
		_shade.bg_color = Color(0.5, 0.5, 0.5, 0.5 * dim) if dark else Color(0, 0, 0, 0.42 * dim)
		_shade.draw(ci, rect)


## Clave de la imagen de una cara: material, valores y ficha (la textura de
## madera o piedra cambia de una ficha a otra). El dorso solo depende del material.
func _face_key(face_up: bool) -> String:
	if not face_up or code < 0:
		return "b%d" % _style
	return "f%d_%d_%d_%d" % [_style, mini(top, bottom), maxi(top, bottom), code]


## Prepara la imagen de esta cara si aún no existe.
func _bake(face_up: bool) -> void:
	if _style != _baked_style:
		# Cambió el material: las imágenes de antes ya no sirven.
		_clear_baked()
		_baked_style = _style
	var key := _face_key(face_up)
	if _baked.has(key):
		return
	var tree := Engine.get_main_loop() as SceneTree
	if _bake_holder == null or not is_instance_valid(_bake_holder):
		_bake_holder = Node.new()
		_bake_holder.name = "TileFaces"
		tree.root.add_child(_bake_holder)
	var vp := SubViewport.new()
	vp.transparent_bg = true
	vp.disable_3d = true
	vp.size = Vector2i(((Vector2(W, H) + Vector2.ONE * BAKE_MARGIN * 2.0) * BAKE_SCALE).ceil())
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var p: Node2D = (get_script() as GDScript).new()
	p.painter = true
	p.code = code
	p.set_values(mini(top, bottom), maxi(top, bottom))
	p.flip = 1.0 if face_up else 0.0
	p.position = Vector2(vp.size) * 0.5
	p.scale = Vector2.ONE * BAKE_SCALE
	vp.add_child(p)
	_bake_holder.add_child(vp)
	_baked[key] = {"tex": vp.get_texture(), "ready": false, "viewport": vp}
	# Un par de fotogramas después ya está pintada: las fichas que esperaban la usan.
	tree.create_timer(0.08, true, false, true).timeout.connect(_baked_ready.bind(key))


static func _baked_ready(key: String) -> void:
	if not _baked.has(key):
		return
	_baked[key].ready = true
	for t in _waiting:
		if is_instance_valid(t):
			t.queue_redraw()
	_waiting.clear()


static func _clear_baked() -> void:
	for entry: Dictionary in _baked.values():
		if is_instance_valid(entry.viewport):
			entry.viewport.queue_free()
	_baked.clear()


## La cara de verdad, punto a punto. La usan los pintores de imágenes, y una
## ficha normal solo mientras su imagen aún no está lista.
func _draw_face(face_up: bool) -> void:
	var st: Dictionary = STYLES[_style]
	var rect := Rect2(-W * 0.5, -H * 0.5, W, H)
	var ci := get_canvas_item()
	if face_up:
		_body.draw(ci, rect)
		_draw_material(st)
		draw_line(Vector2(-W * 0.5 + 5.0, 0), Vector2(W * 0.5 - 5.0, 0), st.line, 1.5, true)
		_draw_pips(top, -H * 0.25, st)
		_draw_pips(bottom, H * 0.25, st)
		draw_circle(Vector2.ZERO, 3.2, Color(0.72, 0.55, 0.2), true, -1.0, true)
		draw_circle(Vector2(-0.8, -0.8), 1.2, Color(1.0, 0.9, 0.6), true, -1.0, true)
	else:
		_back.draw(ci, rect)
		var motif: Color = st.motif
		if _style == CATATUMBO:
			# El rayo del estudio.
			var bolt := PackedVector2Array([Vector2(3, -26), Vector2(-9, 3), Vector2(-1, 3), Vector2(-5, 26),
					Vector2(9, -5), Vector2(1, -5), Vector2(7, -26)])
			draw_colored_polygon(bolt, Color(motif, 0.3))
			draw_colored_polygon(bolt, motif)
			return
		if _style == TRICOLOR:
			# La bandera: tres franjas y el arco de ocho estrellas en la azul.
			var band := (H - 8.0) / 3.0
			for k in 3:
				draw_rect(Rect2(-W * 0.5 + 3.0, -H * 0.5 + 4.0 + band * k, W - 6.0, band), FLAG[k])
			for k in 8:
				var a := PI + PI * (k + 0.5) / 8.0
				draw_circle(Vector2(cos(a) * 13.0, 9.0 + sin(a) * 11.0), 1.5, Color.WHITE, true, -1.0, true)
			return
		if _style == DIAMOND:
			# Una gema tallada.
			var gem := PackedVector2Array([Vector2(-13, -6), Vector2(-7, -14), Vector2(7, -14), Vector2(13, -6), Vector2(0, 14)])
			draw_colored_polygon(gem, Color(motif, 0.85))
			draw_colored_polygon(PackedVector2Array([Vector2(-7, -14), Vector2(7, -14), Vector2(0, -6)]), Color(1, 1, 1, 0.6))
			draw_polyline(PackedVector2Array([Vector2(-13, -6), Vector2(13, -6)]), Color(1, 1, 1, 0.7), 1.0, true)
			var outline := gem.duplicate()
			outline.append(gem[0])
			draw_polyline(outline, Color(1, 1, 1, 0.8), 1.0, true)
			for p: Vector2 in [Vector2(-12, -24), Vector2(11, 20), Vector2(-10, 26)]:
				draw_circle(p, 1.2, Color(1, 1, 1, 0.7), true, -1.0, true)
			return
		if _style == NEON:
			draw_polyline(PackedVector2Array([Vector2(0, -24), Vector2(11, 0), Vector2(0, 24),
					Vector2(-11, 0), Vector2(0, -24)]), Color(motif, 0.3), 5.0, true)
		draw_polyline(PackedVector2Array([Vector2(0, -24), Vector2(11, 0), Vector2(0, 24),
				Vector2(-11, 0), Vector2(0, -24)]), motif, 1.5, true)
		draw_circle(Vector2.ZERO, 3.0, motif, true, -1.0, true)


## Textura propia de cada material, distinta en cada ficha.
func _draw_material(st: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = code * 7919 + 13
	match _style:
		WOOD:
			var grain: Color = st.edge
			for i in 8:
				var x := rng.randf_range(-W * 0.5 + 3.0, W * 0.5 - 3.0)
				var amp := rng.randf_range(0.5, 2.0)
				var ph := rng.randf() * TAU
				var pts := PackedVector2Array()
				for q in 9:
					var y := -H * 0.5 + 3.0 + (H - 6.0) * q / 8.0
					pts.append(Vector2(clampf(x + sin(y * 0.08 + ph) * amp, -W * 0.5 + 2.0, W * 0.5 - 2.0), y))
				draw_polyline(pts, Color(grain, rng.randf_range(0.12, 0.32)), 1.2, true)
		CERAMIC:
			# Brillo de esmalte.
			draw_colored_polygon(PackedVector2Array([Vector2(-17, -36), Vector2(-6, -36),
					Vector2(-17, -14)]), Color(0.7, 0.85, 1.0, 0.35))
			draw_line(Vector2(13, 10), Vector2(16, 34), Color(0.6, 0.75, 1.0, 0.25), 2.0, true)
		EBONY:
			draw_line(Vector2(-14, -36), Vector2(14, -36), Color(1, 1, 1, 0.16), 1.5, true)
		STONE:
			for i in 34:
				var p := Vector2(rng.randf_range(-17, 17), rng.randf_range(-37, 37))
				var light := rng.randf() < 0.45
				draw_circle(p, rng.randf_range(0.6, 1.5),
						Color(1, 1, 1, 0.16) if light else Color(0, 0, 0, 0.16))
			# Vetas y desconchones.
			for i in 2:
				var a := Vector2(rng.randf_range(-17, 17), rng.randf_range(-36, 36))
				draw_line(a, a + Vector2(rng.randf_range(-12, 12), rng.randf_range(-10, 10)), Color(0, 0, 0, 0.14), 1.0, true)
		MARBLE:
			# Vetas grises que cruzan la ficha.
			for i in 3:
				var pts := PackedVector2Array()
				var p := Vector2(rng.randf_range(-18, 18), -38)
				for q in 7:
					pts.append(p)
					p += Vector2(rng.randf_range(-7, 7), 12.5)
				draw_polyline(pts, Color(0.45, 0.46, 0.5, rng.randf_range(0.2, 0.4)), rng.randf_range(0.6, 1.4), true)
		CARIBE:
			# Olas suaves.
			for y in [-30.0, 30.0]:
				var pts := PackedVector2Array()
				for q in 9:
					var x := -16.0 + q * 4.0
					pts.append(Vector2(x, y + sin(q * 1.3 + code) * 1.6))
				draw_polyline(pts, Color(1, 1, 1, 0.35), 1.2, true)
		RUBY:
			draw_colored_polygon(PackedVector2Array([Vector2(-17, -36), Vector2(-5, -36),
					Vector2(-17, -12)]), Color(1, 0.75, 0.75, 0.3))
			draw_line(Vector2(13, 12), Vector2(16, 34), Color(1, 0.7, 0.7, 0.22), 2.0, true)
		GOLD:
			# Reflejos del metal: dos franjas en diagonal.
			draw_colored_polygon(PackedVector2Array([Vector2(-18, -14), Vector2(-18, -26), Vector2(18, 6),
					Vector2(18, 18)]), Color(1, 0.97, 0.8, 0.35))
			draw_colored_polygon(PackedVector2Array([Vector2(-18, 22), Vector2(-18, 16), Vector2(18, 38),
					Vector2(18, 40)]), Color(1, 0.97, 0.8, 0.25))
			draw_colored_polygon(PackedVector2Array([Vector2(-18, 0), Vector2(-18, -6), Vector2(18, 24),
					Vector2(18, 30)]), Color(0.55, 0.38, 0.05, 0.18))
		NEON:
			var glow := StyleBoxFlat.new()
			glow.draw_center = false
			glow.border_color = Color(st.edge, 0.55)
			glow.set_border_width_all(1)
			glow.set_corner_radius_all(5)
			glow.draw(get_canvas_item(), Rect2(-W * 0.5 + 3.0, -H * 0.5 + 3.0, W - 6.0, H - 6.0))
		CATATUMBO:
			# Cielo de noche: más claro abajo y estrellas.
			draw_rect(Rect2(-W * 0.5 + 2.0, 6.0, W - 4.0, H * 0.5 - 9.0), Color(0.55, 0.3, 0.75, 0.25))
			for i in 9:
				var p := Vector2(rng.randf_range(-16, 16), rng.randf_range(-36, 36))
				draw_circle(p, rng.randf_range(0.4, 0.9), Color(1, 1, 1, rng.randf_range(0.4, 0.8)))
		PEARL:
			# Nácar: franjas diagonales rosa y azul muy suaves.
			for k in 4:
				var y := -40.0 + k * 22.0 + rng.randf_range(-4, 4)
				var col := Color(1.0, 0.75, 0.85, 0.16) if k % 2 == 0 else Color(0.7, 0.85, 1.0, 0.16)
				# Sin salirse de la ficha por arriba ni por abajo.
				var band := PackedVector2Array()
				for v: Vector2 in [Vector2(-18, y), Vector2(-18, y + 9), Vector2(18, y + 21), Vector2(18, y + 12)]:
					band.append(Vector2(v.x, clampf(v.y, -37.0, 37.0)))
				draw_colored_polygon(band, col)
		JADE:
			# Nubes más claras dentro de la piedra.
			for i in 6:
				draw_circle(Vector2(rng.randf_range(-14, 14), rng.randf_range(-33, 33)), rng.randf_range(4, 9),
						Color(0.7, 0.95, 0.75, rng.randf_range(0.06, 0.14)), true, -1.0, true)
		ICE:
			# Escarcha: grietas blancas finas y un brillo arriba.
			for i in 4:
				var a := Vector2(rng.randf_range(-16, 16), rng.randf_range(-36, 36))
				var b := a + Vector2(rng.randf_range(-9, 9), rng.randf_range(-9, 9))
				draw_line(a, b, Color(1, 1, 1, 0.55), 0.8, true)
				draw_line(b, b + Vector2(rng.randf_range(-5, 5), rng.randf_range(-5, 5)), Color(1, 1, 1, 0.4), 0.6, true)
			draw_colored_polygon(PackedVector2Array([Vector2(-17, -36), Vector2(-4, -36), Vector2(-17, -16)]),
					Color(1, 1, 1, 0.4))
		CARBON:
			# Tejido de fibra: cuadritos que alternan claro y oscuro.
			var q := 4.0
			for gy in range(-9, 9):
				for gx in range(-4, 4):
					if (gx + gy) % 2 == 0:
						draw_rect(Rect2(gx * q + 1.0, gy * q + 1.0, q, q * 0.5), Color(1, 1, 1, 0.07))
					else:
						draw_rect(Rect2(gx * q + 1.0, gy * q + 1.0 + q * 0.5, q * 0.5, q * 0.5), Color(0, 0, 0, 0.18))
		TRICOLOR:
			# La franja de la bandera en el pie de la ficha.
			for k in 3:
				draw_rect(Rect2(-W * 0.5 + 4.0, H * 0.5 - 9.0 + k * 1.8, W - 8.0, 1.8), FLAG[k])
		DIAMOND:
			# Facetas: triángulos claros y oscuros.
			# Puntos del borde en orden, dando la vuelta a la ficha.
			var pts := [Vector2(-18, -38), Vector2(0, -38), Vector2(18, -38), Vector2(18, 0),
					Vector2(18, 38), Vector2(0, 38), Vector2(-18, 38), Vector2(-18, 0)]
			var mid := Vector2(rng.randf_range(-4, 4), rng.randf_range(-6, 6))
			for k in pts.size():
				var a: Vector2 = pts[k]
				var b: Vector2 = pts[(k + 1) % pts.size()]
				draw_colored_polygon(PackedVector2Array([mid, a, b]),
						Color(1, 1, 1, 0.22) if k % 2 == 0 else Color(0.3, 0.5, 0.8, 0.1))


func _draw_pips(n: int, cy: float, st: Dictionary) -> void:
	var g := 10.5
	var pts: Array = []
	if n % 2 == 1:
		pts.append(Vector2.ZERO)
	if n >= 2:
		pts.append(Vector2(-g, -g))
		pts.append(Vector2(g, g))
	if n >= 4:
		pts.append(Vector2(g, -g))
		pts.append(Vector2(-g, g))
	if n >= 6:
		pts.append(Vector2(-g, 0))
		pts.append(Vector2(g, 0))
	if n >= 8:
		# Doble nueve: rejilla de 3x3 (el 8 sin el centro, que ya pone el impar).
		pts.append(Vector2(0, -g))
		pts.append(Vector2(0, g))
	var col: Color = PIP_COLORS[n] if _style == COLORS else st.pip
	# Con 7 o más los puntos van más juntos: un poco más pequeños.
	var r := 3.9 if n < 7 else 3.4
	for p: Vector2 in pts:
		var c := p + Vector2(0, cy)
		if _style == STONE or _style == WOOD:
			# Puntos tallados: un reborde más claro abajo.
			draw_circle(c + Vector2(0.6, 0.9), r + 0.2, Color(1, 1, 1, 0.22), true, -1.0, true)
		elif _style == NEON or _style == CATATUMBO or _style == DIAMOND:
			# Puntos que brillan.
			draw_circle(c, r + 2.6, Color(col, 0.25), true, -1.0, true)
		draw_circle(c, r, col, true, -1.0, true)
		draw_circle(c + Vector2(-1.1, -1.1), 1.0, Color(1, 1, 1, 0.28), true, -1.0, true)
