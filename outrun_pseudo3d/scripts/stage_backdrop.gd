class_name StageBackdrop
extends RefCounted
## Sky, sun, horizon features and skyline. Drawn first each frame, onto the
## renderer's own canvas.

const HAZE := 0.09           # height of the horizon haze band, of frame height

static var _stars := PackedVector3Array()   # x 0..1, y 0..1, brightness


## `look` supplies every colour and position. Mid-transition, `from` and `to`
## are the two looks being blended and `t` how far along; their artwork is
## cross-faded. `gap` is how much bare distance shows between the skyline and
## the nearest ground, in frame heights: the haze thickens to fill it.
static func draw(ci: CanvasItem, w: float, h: float, horizon: float, gap: float,
		look: StageLook, scroll: float, from: StageLook, to: StageLook, t: float) -> void:
	var top := horizon - h * 0.5         # where the gradient starts
	_draw_sky(ci, w, h, top, look.sky)
	if look.stars > 0:
		_draw_stars(ci, w, h, top, look.stars, scroll)
	if look.aurora:
		_draw_aurora(ci, w, h, top)
	if look.sun != "":
		_draw_sun(ci, w, h, horizon, look, from.sun, 1.0)
		if to != null and to.sun != from.sun:
			_draw_sun(ci, w, h, horizon, look, to.sun, t)
	_draw_features(ci, w, h, horizon, from.features, scroll)
	for i in range(from.layers.size()):
		# The incoming strip fades in OVER the outgoing one at full strength:
		# fading both would let the sky show through solid hills halfway.
		_draw_layer(ci, w, h, horizon, from.layers[i], scroll, 1.0)
		if to != null and i < to.layers.size() and to.layers[i].art != from.layers[i].art:
			_draw_layer(ci, w, h, horizon, to.layers[i], scroll, t)
	# Haze welds the skyline to the fogged ground below it.
	var clear := Color(look.fog, 0.0)
	var haze := Color(look.fog, minf(0.8 + gap * 6.0, 1.0))
	_band(ci, w, horizon - h * (HAZE + gap * 0.5), horizon + 2.0, clear, haze)
	ci.draw_rect(Rect2(0, horizon, w, h - horizon), look.fog)


static func _draw_sun(ci: CanvasItem, w: float, h: float, horizon: float,
		look: StageLook, art: String, alpha: float) -> void:
	var r := look.sun_radius * h
	var c := Vector2(w * look.sun_x, horizon - look.sun_rise * h)
	if alpha >= 1.0:
		var halo := Vector2(r, r) * 2.1
		ci.draw_texture_rect(SpriteCatalog.art("sky_halo"), Rect2(c - halo, halo * 2.0), false,
				Color(look.sky.sample(1.0), 0.5))
	ci.draw_texture_rect(SpriteCatalog.art(art), Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0),
			false, Color(1, 1, 1, alpha))


static func _draw_features(ci: CanvasItem, w: float, h: float, horizon: float,
		features: Array[Dictionary], scroll: float) -> void:
	for f in features:
		var tex := SpriteCatalog.art(String(f.art))
		var fh: float = float(f.size) * h
		var fw := fh * tex.get_width() / tex.get_height()
		# Wrap with room to spare, so it leaves the frame before coming back.
		var x := fposmod(w * float(f.x) - scroll * float(f.get("parallax", 0.05)) + fw, w + fw * 2.0) - fw
		ci.draw_texture_rect(tex, Rect2(x - fw * 0.5, horizon - float(f.rise) * h - fh, fw, fh), false)


static func _draw_layer(ci: CanvasItem, w: float, h: float, horizon: float,
		layer: Dictionary, scroll: float, alpha: float) -> void:
	var tex := SpriteCatalog.art(String(layer.art))
	var k := h / 1080.0
	var size := Vector2(1920.0, 1920.0 * tex.get_height() / tex.get_width()) \
			* k * float(layer.get("scale", 1.0))
	var y := horizon + float(layer.get("drop", 0.0)) * k - size.y
	var x := -fposmod(scroll * float(layer.get("parallax", 0.1)) + size.x * 0.37, size.x)
	while x < w:
		# One pixel of overlap hides the seam between tiles.
		ci.draw_texture_rect(tex, Rect2(x, y, size.x + 1.0, size.y), false, Color(1, 1, 1, alpha))
		x += size.x


## Three soft curtains, one triangle batch.
static func _draw_aurora(ci: CanvasItem, w: float, h: float, top: float) -> void:
	const STEPS := 56
	var k := h / 1080.0
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var hues: Array[Color] = [Color(0.36, 1.0, 0.82), Color(0.48, 0.6, 1.0), Color(1.0, 0.54, 0.88)]
	for band in range(3):
		var first := pts.size()
		for i in range(STEPS + 1):
			var u := 6.0 * i / STEPS + band * 1.7
			var y := top + h * (0.13 + band * 0.045) + (sin(u) * 34.0 + sin(u * 2.3) * 15.0) * k
			pts.append(Vector2(w * i / STEPS, y - (90.0 + 50.0 * sin(u * 3.1 + band)) * k))
			pts.append(Vector2(w * i / STEPS, y))
			cols.append(Color(hues[band], 0.0))
			cols.append(Color(hues[band], 0.5))
			if i < STEPS:
				var q := first + i * 2
				idx.append_array([q, q + 1, q + 2, q + 1, q + 3, q + 2])
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), idx, pts, cols)


static func _draw_sky(ci: CanvasItem, w: float, h: float, top: float, g: Gradient) -> void:
	ci.draw_rect(Rect2(0, 0, w, maxf(top, 0.0) + 1.0), g.get_color(0))
	for i in range(g.get_point_count() - 1):
		_band(ci, w, top + g.get_offset(i) * h * 0.5, top + g.get_offset(i + 1) * h * 0.5,
				g.get_color(i), g.get_color(i + 1))


static func _band(ci: CanvasItem, w: float, y0: float, y1: float, a: Color, b: Color) -> void:
	if y1 - y0 < 0.01:
		return
	ci.draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(w, y0), Vector2(w, y1), Vector2(0, y1)]),
			PackedColorArray([a, a, b, b]))


static func _draw_stars(ci: CanvasItem, w: float, h: float, top: float, count: int,
		scroll: float) -> void:
	if _stars.size() < count:
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		_stars.clear()
		for i in range(count):
			_stars.append(Vector3(rng.randf(), pow(rng.randf(), 1.5), rng.randf_range(0.35, 1.0)))
	for i in range(count):
		var s := _stars[i]
		ci.draw_circle(Vector2(fposmod(s.x * w - scroll * 0.02, w), top + s.y * h * 0.38),
				(3.0 if i % 7 == 0 else 1.7) * h / 1080.0, Color(1, 1, 1, s.z))
