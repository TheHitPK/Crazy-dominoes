extends Node2D
## Mesa de dominó dibujada por código: superficie (tablas con veta o tapete),
## borde de madera y un posavasos empotrado en cada esquina. El acabado sale
## de los ajustes.

const Settings = preload("res://scripts/settings.gd")

## Diseño base en vertical (teléfono de pie).
const SCREEN := Vector2(720, 1280)
## Margen extra arriba y abajo en pantallas más altas que 16:9 (casi todos los
## teléfonos). El contenido central sigue en y 0..1280; la mesa crece de -pad a 1280+pad.
static var pad := 0.0
## Margen extra a izquierda y derecha. Es 0 en el teléfono; la versión web en un
## ordenador lo usa para ensanchar la mesa hasta hacerla cuadrada (ver main.gd).
## El contenido central sigue en x 0..720; la mesa crece de -side a 720+side.
static var side := 0.0
## Los posavasos de abajo van por encima de las fichas del jugador.
const CUP_BOTTOM_RAISE := 196.0
const FLOOR := Color(0.07, 0.055, 0.045)
const RIM := 44.0
const CUP_R := 38.0
const CUP_INSET := 60.0
## Acabados: superficie, borde, veta, si es tapete, nudos y ancho de las juntas.
## "marble": losa de piedra con vetas. "night": tapete de noche con estrellas
## y rayos (Catatumbo).
const STYLES := [
	{"wood": Color(0.64, 0.41, 0.2), "rim": Color(0.27, 0.14, 0.07), "grain": Color(0.25, 0.12, 0.04), "felt": false, "knots": 4, "gap": 2.0},
	{"wood": Color(0.36, 0.22, 0.12), "rim": Color(0.14, 0.08, 0.05), "grain": Color(0.1, 0.05, 0.02), "felt": false, "knots": 3, "gap": 2.0},
	{"wood": Color(0.86, 0.68, 0.42), "rim": Color(0.55, 0.36, 0.17), "grain": Color(0.55, 0.35, 0.15), "felt": false, "knots": 7, "gap": 2.0},
	{"wood": Color(0.55, 0.2, 0.12), "rim": Color(0.25, 0.07, 0.05), "grain": Color(0.2, 0.04, 0.02), "felt": false, "knots": 2, "gap": 2.0},
	{"wood": Color(0.1, 0.42, 0.24), "rim": Color(0.27, 0.14, 0.07), "grain": Color(0.02, 0.15, 0.08), "felt": true, "knots": 0, "gap": 0.0},
	{"wood": Color(0.52, 0.46, 0.38), "rim": Color(0.25, 0.2, 0.16), "grain": Color(0.2, 0.17, 0.13), "felt": false, "knots": 11, "gap": 5.0},
	{"wood": Color(0.1, 0.27, 0.52), "rim": Color(0.2, 0.12, 0.07), "grain": Color(0.02, 0.08, 0.2), "felt": true, "knots": 0, "gap": 0.0},
	{"wood": Color(0.55, 0.07, 0.1), "rim": Color(0.12, 0.08, 0.06), "grain": Color(0.2, 0.02, 0.03), "felt": true, "knots": 0, "gap": 0.0},
	{"wood": Color(0.84, 0.74, 0.46), "rim": Color(0.45, 0.36, 0.17), "grain": Color(0.5, 0.42, 0.2), "felt": false, "knots": 0, "gap": 3.5},
	{"wood": Color(0.13, 0.1, 0.09), "rim": Color(0.62, 0.46, 0.16), "grain": Color(0.35, 0.27, 0.12), "felt": false, "knots": 2, "gap": 2.0},
	{"wood": Color(0.09, 0.09, 0.1), "rim": Color(0.2, 0.19, 0.2), "grain": Color(0.85, 0.72, 0.4), "felt": false, "knots": 0, "gap": 0.0, "marble": true},
	{"wood": Color(0.15, 0.08, 0.28), "rim": Color(0.07, 0.05, 0.13), "grain": Color(0.75, 0.55, 1.0), "felt": true, "knots": 0, "gap": 0.0, "night": true},
	# Tapete morado y tapete negro con borde dorado.
	{"wood": Color(0.32, 0.12, 0.42), "rim": Color(0.16, 0.09, 0.07), "grain": Color(0.12, 0.03, 0.18), "felt": true, "knots": 0, "gap": 0.0},
	{"wood": Color(0.1, 0.1, 0.11), "rim": Color(0.55, 0.4, 0.14), "grain": Color(0.0, 0.0, 0.0), "felt": true, "knots": 0, "gap": 0.0},
	# Mármol blanco con vetas grises.
	{"wood": Color(0.9, 0.89, 0.86), "rim": Color(0.36, 0.34, 0.33), "grain": Color(0.4, 0.4, 0.45), "felt": false, "knots": 0, "gap": 0.0, "marble": true},
	# Cuero marrón con costura.
	{"wood": Color(0.45, 0.25, 0.13), "rim": Color(0.18, 0.1, 0.06), "grain": Color(0.95, 0.82, 0.55), "felt": true, "knots": 0, "gap": 0.0, "stitch": true},
	# Arena de playa con ondas que deja el viento.
	{"wood": Color(0.87, 0.74, 0.5), "rim": Color(0.42, 0.3, 0.17), "grain": Color(0.55, 0.42, 0.25), "felt": true, "knots": 0, "gap": 0.0, "sand": true},
	# Tricolor: las franjas de la bandera, apagadas para que las fichas se lean.
	{"wood": Color(0.0, 0.2, 0.6), "rim": Color(0.12, 0.09, 0.07), "grain": Color(1, 1, 1), "felt": true, "knots": 0, "gap": 0.0, "flag": true},
]
## Franjas del tapete tricolor (amarillo, azul, rojo), ya oscurecidas.
const FLAG := [Color(0.62, 0.5, 0.06), Color(0.04, 0.17, 0.45), Color(0.52, 0.08, 0.12)]


static func outer() -> Rect2:
	return Rect2(10.0 - side, 10.0 - pad, 700.0 + side * 2.0, 1260.0 + pad * 2.0)


static func style() -> Dictionary:
	return STYLES[clampi(Settings.data.table_style, 0, STYLES.size() - 1)]


static func cup_centers() -> Array:
	var r := outer().grow(-RIM - CUP_INSET)
	var bottom := r.end.y - CUP_BOTTOM_RAISE
	return [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, bottom), Vector2(r.end.x, bottom)]


## Con `cached` (lo normal) la mesa se pinta una sola vez en una imagen y lo que
## se muestra es esa imagen. Pintarla directamente cuesta miles de llamadas de
## dibujo por fotograma (veta, nudos, juntas...), demasiado para un teléfono
## modesto, y la mesa nunca se mueve.
var cached := true
## Margen alrededor de la mesa que entra en la imagen (para la sombra).
const CACHE_MARGIN := 40.0

var _viewport: SubViewport
var _painter: Node2D
## Acabado de esta mesa si no es el elegido en los ajustes (miniaturas de la
## tienda). Con -1, el de los ajustes.
var style_index := -1


## Acabado que dibuja esta mesa.
func _st() -> Dictionary:
	if style_index >= 0:
		return STYLES[clampi(style_index, 0, STYLES.size() - 1)]
	return style()


func _ready() -> void:
	if cached:
		_build_cache()


## Vuelve a pintar la mesa (al cambiar de acabado en Personalizar).
func refresh() -> void:
	if _painter != null:
		_painter.queue_redraw()
		_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	else:
		queue_redraw()


func _build_cache() -> void:
	var region := outer().grow(CACHE_MARGIN)
	# La imagen se pinta a la resolución real de la pantalla, para que no se vea borrosa.
	var k := clampf(get_viewport().get_final_transform().get_scale().x * global_scale.x, 0.1, 3.0)
	_viewport = SubViewport.new()
	_viewport.size = Vector2i((region.size * k).ceil())
	_viewport.disable_3d = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	# El pintor es otra mesa igual, pero que dibuja de verdad.
	_painter = (get_script() as GDScript).new()
	_painter.cached = false
	_painter.style_index = style_index
	_painter.position = -region.position * k
	_painter.scale = Vector2(k, k)
	_viewport.add_child(_painter)
	add_child(_viewport)
	var sprite := Sprite2D.new()
	sprite.centered = false
	sprite.texture = _viewport.get_texture()
	sprite.position = region.position
	sprite.scale = Vector2.ONE / k
	add_child(sprite)


func _draw() -> void:
	if cached:
		# Lo que se ve es la imagen; fuera de ella, el color de fondo de la ventana.
		return
	var st := _st()
	var rim: Color = st.rim
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261005
	var ci := get_canvas_item()
	var inner := outer().grow(-RIM)

	draw_rect(Rect2(-2000, -2000, 5280, 4720), FLOOR)

	var body := StyleBoxFlat.new()
	body.bg_color = rim
	body.set_corner_radius_all(40)
	body.shadow_color = Color(0, 0, 0, 0.65)
	body.shadow_size = 22
	body.draw(ci, outer())

	if st.get("marble", false):
		_draw_marble(inner, st, rng)
	elif st.get("flag", false):
		_draw_flag(inner, st, rng)
	elif st.felt:
		_draw_felt(inner, st, rng)
		if st.get("night", false):
			_draw_night(inner, st, rng)
		elif st.get("stitch", false):
			_draw_stitch(inner, st)
		elif st.get("sand", false):
			_draw_sand(inner, st, rng)
	else:
		# Las tablas corren a lo largo de la mesa: se dibujan "tumbadas" con los
		# ejes intercambiados.
		var swap := Transform2D(Vector2(0, 1), Vector2(1, 0), inner.position)
		draw_set_transform_matrix(swap)
		_draw_planks(Rect2(0, 0, inner.size.y, inner.size.x), st, rng, swap)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	_draw_vignette(inner)

	var frame := StyleBoxFlat.new()
	frame.draw_center = false
	frame.border_color = rim
	frame.set_border_width_all(int(RIM))
	frame.set_corner_radius_all(40)
	frame.draw(ci, outer())
	_draw_rim_grain(inner, rng)
	_outline(outer().grow(-2.0), 2, Color(1.0, 0.8, 0.55, 0.22), 38)
	_outline(inner.grow(3.0), 3, Color(0, 0, 0, 0.5), 5)
	_outline(inner.grow(6.0), 1, Color(1.0, 0.85, 0.6, 0.2), 7)

	for c: Vector2 in cup_centers():
		_draw_cup(c)


func _outline(rect: Rect2, width: int, color: Color, radius: int) -> void:
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = color
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(radius)
	sb.draw(get_canvas_item(), rect)


## `base` es la transformación ya activa (ejes intercambiados), para los nudos.
func _draw_planks(r: Rect2, st: Dictionary, rng: RandomNumberGenerator, base: Transform2D) -> void:
	var wood: Color = st.wood
	var grain: Color = st.grain
	var gap: float = st.gap
	var planks := 8
	var ph := r.size.y / planks
	var steps := int(r.size.x / 36.0) + 1
	for i in planks:
		var tint := rng.randf_range(-0.05, 0.05)
		var col := wood.lightened(tint) if tint > 0.0 else wood.darkened(-tint)
		var pr := Rect2(r.position.x, r.position.y + i * ph, r.size.x, ph)
		draw_rect(pr, col)
		# Veta: líneas onduladas a lo largo de la tabla.
		for j in 24:
			var y0 := pr.position.y + rng.randf_range(3.0, ph - 3.0)
			var amp := rng.randf_range(0.6, 3.2)
			var f := rng.randf_range(0.004, 0.012)
			var phase := rng.randf() * TAU
			var pts := PackedVector2Array()
			for q in steps + 1:
				var x := r.position.x + r.size.x * q / steps
				var y := y0 + sin(x * f + phase) * amp + sin(x * f * 2.7 + phase) * amp * 0.4
				pts.append(Vector2(x, clampf(y, pr.position.y + 1.0, pr.end.y - 1.0)))
			draw_polyline(pts, Color(grain, rng.randf_range(0.05, 0.2)), rng.randf_range(1.0, 2.2), true)
		# Junta entre tablas y una unión a tope por tabla.
		if i > 0:
			draw_line(pr.position, Vector2(pr.end.x, pr.position.y), Color(grain.darkened(0.4), 0.8), gap)
			draw_line(pr.position + Vector2(0, gap), Vector2(pr.end.x, pr.position.y + gap), Color(1, 0.9, 0.7, 0.1), 1.0)
		var jx := rng.randf_range(pr.position.x + 150.0, pr.end.x - 150.0)
		draw_line(Vector2(jx, pr.position.y), Vector2(jx, pr.end.y), Color(grain.darkened(0.4), 0.6), maxf(1.5, gap * 0.7))
	# Nudos.
	var knots: int = st.knots
	for kn in knots:
		var pos := Vector2(rng.randf_range(r.position.x + 180.0, r.end.x - 180.0),
				rng.randf_range(r.position.y + 60.0, r.end.y - 60.0))
		draw_set_transform_matrix(base * Transform2D(rng.randf_range(-0.2, 0.2), Vector2(2.0, 1.0), 0.0, pos))
		for ring in 5:
			draw_arc(Vector2.ZERO, 2.0 + ring * 2.4, 0.0, TAU, 24,
					Color(grain.darkened(0.2), 0.42 - ring * 0.07), 1.6, true)
		draw_set_transform_matrix(base)


func _draw_felt(r: Rect2, st: Dictionary, rng: RandomNumberGenerator) -> void:
	var felt: Color = st.wood
	draw_rect(r, felt)
	# Pelusa del paño.
	for i in 1400:
		var p := Vector2(rng.randf_range(r.position.x, r.end.x), rng.randf_range(r.position.y, r.end.y))
		var d := Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4))
		draw_line(p, p + d, Color(1, 1, 1, 0.045) if i % 2 == 0 else Color(0, 0, 0, 0.07), 1.0)
	_outline(r.grow(-16.0), 2, Color(1.0, 0.95, 0.7, 0.16), 10)


## Losa de mármol: fondo liso y vetas finas que la cruzan en diagonal.
func _draw_marble(r: Rect2, st: Dictionary, rng: RandomNumberGenerator) -> void:
	draw_rect(r, st.wood)
	var vein: Color = st.grain
	for i in 9:
		var p := Vector2(rng.randf_range(r.position.x - 100.0, r.end.x), r.position.y)
		var pts := PackedVector2Array()
		while p.y < r.end.y:
			pts.append(p)
			p += Vector2(rng.randf_range(-20.0, 50.0), rng.randf_range(30.0, 70.0))
		pts.append(p)
		draw_polyline(pts, Color(vein, rng.randf_range(0.12, 0.35)), rng.randf_range(1.0, 2.6), true)
		draw_polyline(pts, Color(1, 1, 1, 0.05), rng.randf_range(4.0, 8.0), true)


## Noche del Catatumbo sobre el tapete: estrellas y dos rayos tenues.
func _draw_night(r: Rect2, st: Dictionary, rng: RandomNumberGenerator) -> void:
	for i in 160:
		var p := Vector2(rng.randf_range(r.position.x, r.end.x), rng.randf_range(r.position.y, r.end.y))
		draw_circle(p, rng.randf_range(0.8, 2.0), Color(1, 1, 1, rng.randf_range(0.15, 0.5)))
	var light: Color = st.grain
	for k in 2:
		var p := Vector2(r.position.x + r.size.x * (0.25 + 0.5 * k), r.position.y + 60.0)
		var pts := PackedVector2Array([p])
		for q in 10:
			p += Vector2(rng.randf_range(-40.0, 40.0), r.size.y * 0.07)
			pts.append(p)
		draw_polyline(pts, Color(light, 0.12), 9.0, true)
		draw_polyline(pts, Color(light, 0.35), 2.5, true)


## Cuero: costura punteada alrededor y algunas arrugas suaves.
func _draw_stitch(r: Rect2, st: Dictionary) -> void:
	var line := r.grow(-26.0)
	var thread := Color(st.grain, 0.75)
	var corners := [line.position, Vector2(line.end.x, line.position.y), line.end, Vector2(line.position.x, line.end.y)]
	for k in 4:
		var a: Vector2 = corners[k]
		var b: Vector2 = corners[(k + 1) % 4]
		var n := int(a.distance_to(b) / 18.0)
		for i in n:
			draw_line(a.lerp(b, (i + 0.15) / n), a.lerp(b, (i + 0.65) / n), thread, 3.0, true)
	for i in 5:
		var y := r.position.y + r.size.y * (0.15 + 0.17 * i)
		draw_line(Vector2(r.position.x + 60.0, y), Vector2(r.end.x - 60.0, y + 30.0), Color(0, 0, 0, 0.06), 14.0, true)


## Arena: granos claros y oscuros y ondas curvas.
func _draw_sand(r: Rect2, st: Dictionary, rng: RandomNumberGenerator) -> void:
	for i in 900:
		var p := Vector2(rng.randf_range(r.position.x, r.end.x), rng.randf_range(r.position.y, r.end.y))
		draw_circle(p, rng.randf_range(0.6, 1.6), Color(1, 1, 1, 0.12) if i % 2 == 0 else Color(st.grain, 0.18))
	var y := r.position.y + 40.0
	while y < r.end.y:
		# Cada onda: la sombra y, justo encima, el lado al que le da el sol.
		var shade := PackedVector2Array()
		var lit := PackedVector2Array()
		for q in 25:
			var x := r.position.x + r.size.x * q / 24.0
			var wy := y + sin(x * 0.02 + y) * 10.0
			shade.append(Vector2(x, wy))
			lit.append(Vector2(x, wy - 3.0))
		draw_polyline(shade, Color(st.grain, 0.22), 3.0, true)
		draw_polyline(lit, Color(1, 1, 1, 0.1), 1.5, true)
		y += rng.randf_range(70.0, 110.0)


## Tricolor: tres franjas de tapete a lo alto de la mesa y el arco de ocho
## estrellas en la azul.
func _draw_flag(r: Rect2, st: Dictionary, rng: RandomNumberGenerator) -> void:
	var band := r.size.y / 3.0
	for k in 3:
		draw_rect(Rect2(r.position.x, r.position.y + band * k, r.size.x, band), FLAG[k])
	# Pelusa del paño, como en los otros tapetes.
	for i in 1400:
		var p := Vector2(rng.randf_range(r.position.x, r.end.x), rng.randf_range(r.position.y, r.end.y))
		var d := Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4))
		draw_line(p, p + d, Color(1, 1, 1, 0.04) if i % 2 == 0 else Color(0, 0, 0, 0.07), 1.0)
	var c := Vector2(r.get_center().x, r.position.y + band * 1.72)
	for k in 8:
		var a := PI + PI * (k + 0.5) / 8.0
		var p := c + Vector2(cos(a) * r.size.x * 0.3, sin(a) * band * 0.5)
		var star := PackedVector2Array()
		for q in 10:
			star.append(p + Vector2.from_angle(-PI * 0.5 + PI * q / 5.0) * (16.0 if q % 2 == 0 else 6.5))
		draw_colored_polygon(star, Color(st.grain, 0.45))
	_outline(r.grow(-16.0), 2, Color(1.0, 0.95, 0.7, 0.16), 10)


func _draw_vignette(r: Rect2) -> void:
	var d := 110.0
	var dark := Color(0.05, 0.02, 0.0, 0.42)
	var clear := Color(0.05, 0.02, 0.0, 0.0)
	var a := r.position
	var b := Vector2(r.end.x, r.position.y)
	var c := r.end
	var e := Vector2(r.position.x, r.end.y)
	var cols := PackedColorArray([dark, dark, clear, clear])
	draw_polygon(PackedVector2Array([a, b, b + Vector2(-d, d), a + Vector2(d, d)]), cols)
	draw_polygon(PackedVector2Array([b, c, c + Vector2(-d, -d), b + Vector2(-d, d)]), cols)
	draw_polygon(PackedVector2Array([c, e, e + Vector2(d, -d), c + Vector2(-d, -d)]), cols)
	draw_polygon(PackedVector2Array([e, a, a + Vector2(d, d), e + Vector2(d, -d)]), cols)


func _draw_rim_grain(inner: Rect2, rng: RandomNumberGenerator) -> void:
	for j in 14:
		var col := Color(0.0, 0.0, 0.0, rng.randf_range(0.15, 0.35))
		var t := rng.randf_range(5.0, RIM - 5.0)
		var x0 := outer().position.x + 46.0
		var x1 := outer().end.x - 46.0
		var y0 := outer().position.y + 46.0
		var y1 := outer().end.y - 46.0
		match j % 4:
			0: draw_line(Vector2(x0, outer().position.y + t), Vector2(x1, outer().position.y + t), col, 1.2)
			1: draw_line(Vector2(x0, inner.end.y + t), Vector2(x1, inner.end.y + t), col, 1.2)
			2: draw_line(Vector2(outer().position.x + t, y0), Vector2(outer().position.x + t, y1), col, 1.2)
			3: draw_line(Vector2(inner.end.x + t, y0), Vector2(inner.end.x + t, y1), col, 1.2)


## Posavasos empotrado (el vaso es un nodo aparte, ver glass.gd).
func _draw_cup(c: Vector2) -> void:
	draw_circle(c + Vector2(0, 3), CUP_R + 8.0, Color(0, 0, 0, 0.35), true, -1.0, true)
	draw_circle(c, CUP_R + 5.0, Color(0.66, 0.63, 0.58), true, -1.0, true)
	draw_circle(c, CUP_R + 2.5, Color(0.36, 0.34, 0.32), true, -1.0, true)
	draw_circle(c, CUP_R, Color(0.09, 0.055, 0.035), true, -1.0, true)
	draw_circle(c + Vector2(2, 3), CUP_R - 5.0, Color(0.17, 0.1, 0.06), true, -1.0, true)
	draw_arc(c, CUP_R + 3.7, PI * 1.05, PI * 1.6, 24, Color(1, 1, 1, 0.6), 2.0, true)
