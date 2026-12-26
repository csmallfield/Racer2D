class_name StageBackdrop
extends RefCounted
## Sky, sun and skyline for a stage with a StageLook. Drawn first each frame,
## onto the renderer's own canvas.

const HAZE := 0.09           # height of the horizon haze band, of frame height

static var _stars := PackedVector3Array()   # x 0..1, y 0..1, brightness


static func draw(ci: CanvasItem, w: float, h: float, horizon: float,
		look: StageLook, scroll: float) -> void:
	var k := h / 1080.0
	var top := horizon - h * 0.5         # where the gradient starts
	_draw_sky(ci, w, h, top, look.sky)
	if look.stars > 0:
		_draw_stars(ci, w, h, top, look.stars, scroll)
	if look.sun != "":
		var r := look.sun_radius * h
		var c := Vector2(w * look.sun_x, horizon - look.sun_rise * h)
		var halo := Vector2(r, r) * 2.1
		ci.draw_texture_rect(SpriteCatalog.art("sky_halo"), Rect2(c - halo, halo * 2.0), false,
				Color(look.sky.sample(1.0), 0.5))
		ci.draw_texture_rect(SpriteCatalog.art(look.sun),
				Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), false)
	for layer in look.layers:
		var tex := SpriteCatalog.art(String(layer.art))
		var size := Vector2(1920.0, 1920.0 * tex.get_height() / tex.get_width()) \
				* k * float(layer.get("scale", 1.0))
		var y := horizon + float(layer.get("drop", 0.0)) * k - size.y
		var x := -fposmod(scroll * float(layer.get("parallax", 0.1)) + size.x * 0.37, size.x)
		while x < w:
			# One pixel of overlap hides the seam between tiles.
			ci.draw_texture_rect(tex, Rect2(x, y, size.x + 1.0, size.y), false)
			x += size.x
	# Haze welds the skyline to the fogged ground below it.
	var clear := Color(look.fog, 0.0)
	var haze := Color(look.fog, 0.8)
	_band(ci, w, horizon - h * HAZE, horizon + 2.0, clear, haze)
	ci.draw_rect(Rect2(0, horizon, w, h - horizon), look.fog)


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
