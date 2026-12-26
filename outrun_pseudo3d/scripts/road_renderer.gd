class_name RoadRenderer
extends Node2D
## Pseudo-3D road renderer.
##
## Uses the "true 3d-projected segments" method (Lou's Pseudo 3D Page /
## codeincomplete's JavaScript racer): the track is a strip of horizontal
## 3D segments that only ever move toward the camera. Curves are faked by
## accumulating a per-segment x-offset (dx += curve) while projecting, which
## produces the classic OutRun road-swing. Hills are real projected geometry.
##
## Everything is drawn immediate-mode in _draw() each frame: road polygons
## front-to-back with a clip line (maxy), then sprites back-to-front
## (painter's algorithm) clipped against each segment's stored clip line.
##
## Per view, bottom to top: this node (sky and road), _smooth (road edges),
## _billboards (every sprite, through sprite_lit.gdshader), _glow. _billboards
## has no script: its commands are issued from _draw() here,
## because segments cache their projection and split-screen views share them,
## so a view must finish with a segment before the next view reprojects it.

const ROAD_WIDTH := 2000.0     # half-width of the road in world units
## Camera/view tunables come from resources/camera_settings.tres.
## ROAD_WIDTH and LANES are structural (sprite world sizes are calibrated
## against them), so they stay constants.
const LANES := 3

var cs: CameraSettings = GameConfig.camera

var main: Node2D                 # set by main.gd
var player: PlayerCar            # the player this view's camera follows
var draw_distance: int = GameConfig.camera.draw_distance   # per-view (split screen shrinks it)
var player_index := 0            # which player_N sprite to draw locally
var camera_depth: float = 1.0 / tan(deg_to_rad(cs.fov_deg * 0.5))
var hill_offset := 0.0           # background parallax scroll (driven by main)
var last_cam_y := 0.0            # camera altitude this frame (projects the player)
var _aim_offset := 0.0           # smoothed aim deviation from terrain-following
var _shake_t := 0.0              # boost-ignition camera shake remaining
## Camera pitch, in the same units as scale*camera.y — i.e. a uniform screen
## offset, which in this projection IS a small-angle pitch. Positive = nose
## down (looking into a descent). See _update_pitch().
var _pitch := 0.0
## How far the visible ground stops short of the horizon, in frame heights.
## Above 0 when looking down a descent. See _draw_background().
var _valley := 0.0
var _ref_w := 1920.0             # aspect-locked width (16:9 of height): ALL
								 # world scaling uses this, so wide viewports
								 # (2P split) keep the 1P composition and the
								 # extra width becomes pure peripheral view.

## Per-draw weights for sprite_lit.gdshader, carried in modulate:
## r = palette grade, g = edge light, b = edge light width, a = fog.
## Cars take less grade than scenery so liveries stay recognisable.
const PROP_LIGHT := Color(1.0, 1.0, 1.0, 0.0)
const CAR_LIGHT := Color(0.3, 0.6, 1.0, 0.0)
const PLAYER_LIGHT := Color(0.3, 0.7, 1.0, 0.0)
const RIM_FULL_WIDTH := 1100.0   # wider sprites get a proportionally thinner edge
const FOG_CULL := 0.97           # a prop this deep in the haze is invisible

var _billboards := Node2D.new()
var _canvas: RID                 # _billboards' canvas item
var _light := ShaderMaterial.new()
var _smooth := ColorRect.new()
var _glow := ColorRect.new()
var _glow_copy := BackBufferCopy.new()
var _look: StageLook             # what this view is showing, blends included
var _blend := StageLook.new()    # reused while a transition is under way
var _step := {}                  # LookTimeline.at() for this view
var _theme: Dictionary = {}      # flat road colours, rebuilt when _step changes
## The road is drawn as three batches of flat quads, in this order. A polygon
## per slice, kerb and lane line came to hundreds of draws per view, which was
## most of the frame in split screen.
var _road := QuadBatch.new()
var _ground := QuadBatch.new()   # grid and checker
var _bore := QuadBatch.new()     # tunnel ceiling and walls
var _fog := PackedFloat32Array() # fog by distance in segments
var _shades: Array = []          # slice colours by distance and stripe; see _road_colors()
var _last_pole := {}             # farther telegraph pole, waiting for its wire


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_light.shader = load("res://assets/shaders/sprite_lit.gdshader")
	_add_pass(_smooth, "res://assets/shaders/road_smooth.gdshader")
	_billboards.material = _light
	add_child(_billboards)
	_canvas = _billboards.get_canvas_item()
	# The engine grabs the screen once per canvas; without a second grab the
	# glow would see the frame as it was before the sprites went on.
	_glow_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(_glow_copy)
	_add_pass(_glow, "res://assets/shaders/glow.gdshader")


func _add_pass(rect: ColorRect, shader: String) -> void:
	var m := ShaderMaterial.new()
	m.shader = load(shader)
	rect.material = m
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)


func _place_passes(vp: Vector2) -> void:
	_smooth.visible = Settings.finish
	_glow.visible = Settings.finish and _look.glow > 0.0
	_glow_copy.visible = _glow.visible
	for rect: ColorRect in [_smooth, _glow]:
		rect.position = -position      # stay put while the view shakes
		rect.size = vp


## Work out this view's look. Per view, not per level, because a leader can be
## in the sunset while someone else is still in daylight.
func _sync_look() -> void:
	var step: Dictionary = main.look_timeline.at(main.find_segment(player.position_z).index)
	if not _theme.is_empty() and step.hash() == _step.hash():
		return
	_step = step
	_look = step.from
	if step.to != null:
		StageLook.mix(step.from, step.to, step.t, _blend)
		_look = _blend
	_theme = main.level.theme.duplicate()
	_theme.merge(_look.theme(), true)
	_shades.clear()
	_light.set_shader_parameter("fog_color", _rgb(_look.fog))
	_light.set_shader_parameter("grade_shadow", _rgb(_look.grade_shadow))
	_light.set_shader_parameter("grade_light", _rgb(_look.grade_light))
	_light.set_shader_parameter("grade_amount", _look.grade_amount)
	_light.set_shader_parameter("rim_color", _rgb(_look.rim_color))
	_light.set_shader_parameter("rim_amount", _look.rim_amount)
	(_glow.material as ShaderMaterial).set_shader_parameter("glow", _look.glow)


static func _rgb(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


## Aim the camera along the road instead of dead level.
##
## The camera has altitude but no pitch, so it always looks at the horizontal.
## On a constant gradient the projection term scale*camera.y converges to
## gradient * camera_depth, which puts the road's vanishing point at
##     h * 0.5 * (1 + gradient * camera_depth)
## On level_01's closing descent (add_hill(SHORT, -HILL.HIGH) = a 12000-unit
## drop over 75 segments, gradient about -0.8) at the shipped 100 degree FOV
## that is 0.84h: the whole road squeezed into the bottom sixth of the frame,
## and worse through the eased middle of the hill.
##
## Cancelling that convergence term restores the vanishing point to mid-frame.
## Doing it FULLY would be wrong — a dive that never reframes stops reading as
## a dive at all — so pitch_strength keeps a fraction of the drop, and
## pitch_max stops a freak gradient from throwing the horizon off-screen.
##
## The gradient is averaged over several samples rather than taken end to end:
## a crest immediately followed by a dip would otherwise cancel to zero and
## leave the worst framing untouched.
func _update_pitch() -> void:
	var look: float = cs.pitch_lookahead * TrackBuilder.SEGMENT_LENGTH
	if look <= 0.0 or cs.pitch_strength <= 0.0:
		_pitch = 0.0
		return
	var z0: float = player.position_z
	var y0: float = main.ground_y(z0)
	var grad := 0.0
	var samples := 4
	for k in range(1, samples + 1):
		var d: float = look * float(k) / float(samples)
		grad += (main.ground_y(z0 + d) - y0) / d
	grad /= float(samples)
	var target: float = clampf(-grad * camera_depth * cs.pitch_strength,
			-cs.pitch_max, cs.pitch_max)
	_pitch = lerpf(_pitch, target,
			1.0 - exp(-get_process_delta_time() / maxf(cs.pitch_delay, 0.001)))


## Distance from camera to the player car along z.
func player_z() -> float:
	return cs.height * camera_depth


func _process(_delta: float) -> void:
	if _shake_t > 0.0:
		_shake_t = maxf(0.0, _shake_t - _delta)
		var a := cs.shake_strength * (_shake_t / maxf(cs.shake_time, 0.001))
		position = Vector2(randf_range(-a, a), randf_range(-a, a))
	elif position != Vector2.ZERO:
		position = Vector2.ZERO
	queue_redraw()


## Kick the boost-ignition camera shake.
func shake() -> void:
	_shake_t = cs.shake_time


func _draw() -> void:
	# `player` is null for a beat between _build_views() and the player
	# assignment in _load_level(). Nothing drew in that gap before, but the
	# deferred relayout path means a frame can now land there.
	if (main == null or player == null or main.track == null
			or main.track.segments.is_empty()):
		return
	var vp := get_viewport_rect().size
	_ref_w = minf(vp.x, vp.y * 16.0 / 9.0)
	_sync_look()
	_update_pitch()
	_place_passes(vp)
	_draw_background(vp.x, vp.y)
	_draw_road_and_sprites(vp.x, vp.y, _theme)


func _draw_background(w: float, h: float) -> void:
	# Clamped to the frame: the sky and ground fills are drawn as rects from
	# it, so an off-screen horizon would produce inverted rectangles rather
	# than simply scrolling out of view.
	var horizon := clampf(h * 0.5 - _pitch * h * 0.5, 0.0, h)
	# Down a descent the road runs out well below the horizon, which would leave
	# the skyline hanging over a blank slab of fog. Sink it most of the way.
	var sink := _valley * 0.7
	StageBackdrop.draw(self, w, h, minf(horizon + sink * h, h), _valley - sink,
			_look, hill_offset, _step.from, _step.to, _step.t)


# === ROAD + SPRITES ===

## Screen position of a slice edge. cam_x already includes the curve so far.
func _project(p: Dictionary, cam_x: float, cam_y: float, z: float, w: float, h: float) -> void:
	var screen: Dictionary = p.screen
	var sc := camera_depth / maxf(z, 0.0001)
	screen.scale = sc
	# Rounding avoids sub-pixel seam lines between adjacent road slices.
	screen.x = roundf(w * 0.5 - sc * cam_x * _ref_w * 0.5)
	screen.y = roundf(h * 0.5 - (sc * (p.world.y - cam_y) + _pitch) * h * 0.5)
	screen.w = roundf(sc * ROAD_WIDTH * _ref_w * 0.5)


## Per-distance tables, rebuilt only when the draw distance or the look moves.
func _sync_tables() -> void:
	if _fog.size() != draw_distance:
		_fog.resize(draw_distance)
		for n in range(draw_distance):
			var d := float(n) / float(draw_distance)
			_fog[n] = 1.0 - 1.0 / exp(d * d * cs.fog_density)
		_shades.clear()
	if _shades.is_empty():
		_shades.resize(draw_distance * 2)


func _draw_road_and_sprites(w: float, h: float, th: Dictionary) -> void:
	var track: TrackBuilder = main.track
	var segments: Array = track.segments
	var seg_count := segments.size()
	var seg_len: float = TrackBuilder.SEGMENT_LENGTH
	var track_len: float = track.track_length()
	var player: PlayerCar = player

	var base: Dictionary = main.find_segment(player.position_z)
	var base_percent := fposmod(player.position_z, seg_len) / seg_len

	# Camera altitude: terrain-following is INSTANT (smoothing the absolute
	# altitude makes the camera trail the ground on every sustained slope —
	# underground on climbs, sky-high on descents). Only the aim component,
	# the deviation toward the car's altitude, is smoothed with the chase
	# lag. The car sprite is projected at its true world altitude.
	var free_alt: float = lerpf(base.p1.world.y, base.p2.world.y, base_percent) \
			+ cs.height
	var locked_alt: float = player.y_pos + cs.height
	var offset_target := (locked_alt - free_alt) * cs.aim_strength
	_aim_offset = lerpf(_aim_offset, offset_target,
			1.0 - exp(-get_process_delta_time() / cs.aim_delay))
	var cam_y := free_alt + _aim_offset
	last_cam_y = cam_y

	# --- Pass 1: road polygons, front to back, tracking the clip line. ---
	var maxy := h
	var x := 0.0
	# Pull the frontmost segment into line as we traverse it, so the curve
	# keeps its shape while scrolling (codeincomplete's dx trick).
	var dx: float = -(base.curve * base_percent)
	var apron_drawn := false
	# Visible tunnel slices, collected near->far here, drawn far->near in a
	# dedicated pass AFTER the road so the enclosure paints over any exterior
	# grass that bleeds in near the exit (kills the flashing mouth) and nearer
	# slices correctly overlap farther ones.
	var tunnel_slices: Array = []
	var tunnel_fog: Array[float] = []
	_road.clear()
	_ground.clear()
	_bore.clear()
	_sync_tables()

	var cam_x := player.x * ROAD_WIDTH
	var base_index: int = base.index
	var looped := false
	for n in range(draw_distance):
		var i := base_index + n
		if i >= seg_count:
			i -= seg_count
			looped = true
		var seg: Dictionary = segments[i]
		seg.looped = looped
		seg.clip = maxy
		var cam_z := player.position_z - (track_len if looped else 0.0)
		var z1 := i * seg_len - cam_z

		if n == 0 or i == 0:      # otherwise the last slice already did this edge
			_project(seg.p1, cam_x - x, cam_y, z1, w, h)
		_project(seg.p2, cam_x - x - dx, cam_y, z1 + seg_len, w, h)
		x += dx
		dx += seg.curve

		var y2: float = seg.p2.screen.y
		if z1 <= camera_depth or y2 >= maxy or y2 >= seg.p1.screen.y:
			continue

		var c := _road_colors(seg, n, th)
		if not apron_drawn:
			_draw_apron(seg, w, h, c)
			apron_drawn = true
		_draw_segment(seg, w, _fog[n], c)
		if seg.tunnel:
			tunnel_slices.append(seg)
			tunnel_fog.append(_fog[n])
		maxy = y2

	# Tunnel enclosures go far->near, on top of the road pass so exterior grass
	# can't overpaint the bore.
	for i in range(tunnel_slices.size() - 1, -1, -1):
		_draw_tunnel(tunnel_slices[i], h, tunnel_fog[i], th)

	var ci := get_canvas_item()
	_road.submit(ci)
	_ground.submit(ci)
	_bore.submit(ci)

	# Eased, because a crest coming into view can move the far edge in steps.
	var gap := clampf(maxy / h - 0.5 + _pitch * 0.5, 0.0, 0.4)
	_valley = lerpf(_valley, gap, 1.0 - exp(-get_process_delta_time() * 6.0))

	# --- Pass 2: sprites and cars, back to front (painter's algorithm).
	# The local player is interleaved at his TRUE depth (player_z() ahead
	# of the camera), so a car spatially between the camera and the player
	# correctly draws on top of him instead of vanishing behind. ---
	var player_rel: int = int(fposmod(float(main.find_segment(fposmod(
			player.position_z + player_z(), track_len)).index - base.index),
			float(seg_count)))
	var player_drawn := false
	RenderingServer.canvas_item_clear(_canvas)
	_last_pole = {}
	for n in range(draw_distance - 1, 0, -1):
		var seg: Dictionary = segments[(base_index + n) % seg_count]
		var bare: bool = seg.decor.is_empty() and seg.sprites.is_empty()
		if n != player_rel and bare and seg.cars.is_empty() and seg.pickups.is_empty():
			continue
		var fog := _fog[n]
		var car_light := Color(CAR_LIGHT, fog)
		var prop_light := Color(PROP_LIGHT, fog)

		if n == player_rel:
			var pdist := player_z()
			for car in seg.cars:
				if int(car.get("pidx", -1)) == player_index:
					continue
				if fposmod(float(car.z) - player.position_z, track_len) > pdist:
					_draw_world_car(car, seg, car_light, w, h)
			_draw_player(w, h)
			player_drawn = true
			for car in seg.cars:
				if int(car.get("pidx", -1)) == player_index:
					continue
				if fposmod(float(car.z) - player.position_z, track_len) <= pdist:
					_draw_world_car(car, seg, car_light, w, h)
		else:
			for car in seg.cars:
				if int(car.get("pidx", -1)) == player_index:
					continue   # this view's own player is drawn locally
				_draw_world_car(car, seg, car_light, w, h)

		for pu in seg.pickups:
			if bool(pu.taken):
				continue
			var psc: float = seg.p1.screen.scale
			var px: float = seg.p1.screen.x \
					+ psc * float(pu.offset) * ROAD_WIDTH * _ref_w * 0.5
			var hover: float = 150.0 + sin(Time.get_ticks_msec() * 0.004
					+ float(seg.index)) * 60.0
			var py: float = seg.p1.screen.y - hover * psc * h * 0.5
			_draw_sprite(SpriteCatalog.get_def("boost_pickup"), psc, px, py, seg.clip, w, prop_light)

		# No roadside billboards inside a tunnel.
		if not bare and fog < FOG_CULL and not seg.tunnel:
			_draw_props(seg.decor, seg, w, prop_light)
			_draw_props(seg.sprites, seg, w, prop_light)

	if not player_drawn:
		_draw_player(w, h)


## Roadside props for one segment, each at its own depth within it. This is the
## busiest loop in the game: _draw_sprite() with everything a prop never needs
## taken out.
func _draw_props(props: Array, seg: Dictionary, w: float, light: Color) -> void:
	if props.is_empty():
		return
	var near: Dictionary = seg.p1.screen
	var far: Dictionary = seg.p2.screen
	var sc1: float = near.scale
	var sc2: float = far.scale
	var x1: float = near.x
	var x2: float = far.x
	var y1: float = near.y
	var y2: float = far.y
	var clip_y: float = seg.clip
	var half := _ref_w * 0.5
	for spr in props:
		var t: float = spr.t
		var k := lerpf(sc1, sc2, t) * half        # pixels per world unit here
		var x := lerpf(x1, x2, t) + k * float(spr.offset) * ROAD_WIDTH
		if spr.has("wired"):
			_draw_wires(spr, x, lerpf(y1, y2, t), k, clip_y, light.a)
		# Reject on x before anything else: with scenery this wide, most nearby
		# props are off to the side of the frame.
		var dw: float = spr.w * k
		if x + dw * 0.5 < 0.0 or x - dw * 0.5 > w or dw < 1.5:
			continue
		var dh: float = spr.h * k
		var top := lerpf(y1, y2, t) - dh
		if dh < 1.5 or (clip_y > 0.0 and top >= clip_y):
			continue
		var def: Dictionary = spr.def
		var tex: Texture2D = def.texture
		light.b = minf(1.0, RIM_FULL_WIDTH / float(def.world_w))
		var left := x - dw * 0.5
		if spr.flip:
			dw = -dw          # a negative width mirrors in place
		if clip_y > 0.0 and top + dh > clip_y:     # standing behind a nearer crest
			var shown := (clip_y - top) / dh
			RenderingServer.canvas_item_add_texture_rect_region(_canvas,
					Rect2(left, top, dw, dh * shown), tex.get_rid(),
					Rect2(0, 0, tex.get_width(), tex.get_height() * shown), light)
		else:
			RenderingServer.canvas_item_add_texture_rect(_canvas,
					Rect2(left, top, dw, dh), tex.get_rid(), false, light)


## Telegraph wires. Poles arrive far to near, so each one hangs a pair from
## its own crossarm back to the pole before it. `k` is pixels per world unit.
func _draw_wires(pole: Dictionary, x: float, y: float, k: float, clip_y: float, fog: float) -> void:
	const HEAD := 1970.0         # crossarm height and half-span on the artwork
	const ARM := 290.0
	const SAG := 260.0
	const STEPS := 8
	var head := y - HEAD * k
	if pole.wired and not _last_pole.is_empty() and (clip_y <= 0.0 or y < clip_y + 4.0):
		var far := _last_pole
		var pts := PackedVector2Array()
		var uvs := PackedVector2Array()
		var cols := PackedColorArray()
		var idx := PackedInt32Array()
		for arm: float in [-ARM, ARM]:
			var first := pts.size()
			for i in range(STEPS + 1):
				# Squared: perspective bunches the wire up at the far end.
				var u := pow(float(i) / STEPS, 2.0)
				var p := Vector2(lerpf(far.x + arm * far.k, x + arm * k, u),
						lerpf(far.y, head, u) + sin(u * PI) * SAG * k)
				var half := Vector2(0.0, maxf(lerpf(far.k, k, u) * 7.0, 0.9))
				pts.append_array([p - half, p + half])
				uvs.append_array([Vector2(0.5, 0.5), Vector2(0.5, 0.5)])
				cols.append_array([Color(0, 0, 0, fog), Color(0, 0, 0, fog)])
				if i < STEPS:
					var q := first + i * 2
					idx.append_array([q, q + 1, q + 2, q + 1, q + 3, q + 2])
		RenderingServer.canvas_item_add_triangle_array(_canvas, idx, pts, cols, uvs,
				PackedInt32Array(), PackedFloat32Array(), SpriteCatalog.art("wire").get_rid())
	_last_pole = {"x": x, "y": head, "k": k}


## One world car (traffic, rival, or another player's mirror).
func _draw_world_car(car: Dictionary, seg: Dictionary, light: Color,
		w: float, h: float) -> void:
	var seg_len := TrackBuilder.SEGMENT_LENGTH
	var percent := fposmod(float(car.z), seg_len) / seg_len
	var sc := lerpf(seg.p1.screen.scale, seg.p2.screen.scale, percent)
	var sx: float = lerpf(seg.p1.screen.x, seg.p2.screen.x, percent) \
			+ sc * float(car.offset) * ROAD_WIDTH * _ref_w * 0.5
	var sy := lerpf(seg.p1.screen.y, seg.p2.screen.y, percent)
	var air_px: float = minf(float(car.air) * sc * h * 0.5, h * 0.35)
	_draw_sprite(SpriteCatalog.get_def(car.sprite), sc, sx, sy, seg.clip, w, light, air_px)


## Fogged [grass, road, rumble, lane] for a slice `n` segments away. Plain
## slices come from a table: only two stripes exist at any distance.
func _road_colors(seg: Dictionary, n: int, th: Dictionary) -> PackedColorArray:
	var stripe: int = seg.color
	var plain: bool = seg.special == "" and not seg.tunnel
	if plain and _shades[n * 2 + stripe] != null:
		return _shades[n * 2 + stripe]

	var light := stripe == 0
	var grass: Color = th.grass_light if light else th.grass_dark
	var road: Color = th.road_light if light else th.road_dark
	var rumble: Color = th.rumble_light if light else th.rumble_dark
	if seg.special == "start":
		road = th.start
		rumble = th.start
	elif seg.special == "finish":
		road = th.finish
		rumble = th.finish
	elif seg.special == "checkpoint":
		road = th.checkpoint if th.has("checkpoint") else th.start
		rumble = th.checkpoint if th.has("checkpoint") else th.start
	# Tunnel interior: sink the surface toward the dark as the mouth fades in.
	if seg.tunnel and seg.tunnel_shade > 0.0:
		var sh: float = seg.tunnel_shade
		grass = grass.lerp(th.get("tunnel_floor", Color(0.07, 0.07, 0.09)), sh)
		road = road.lerp(th.get("tunnel_road", Color(0.14, 0.14, 0.17)), sh)
		rumble = rumble.lerp(th.get("tunnel_rumble", Color(0.32, 0.10, 0.10)), sh)
	var haze: Color = th.fog
	var fog := _fog[n]
	var out := PackedColorArray([grass.lerp(haze, fog), road.lerp(haze, fog),
			rumble.lerp(haze, fog), (th.lane as Color).lerp(haze, fog)])
	if plain:
		_shades[n * 2 + stripe] = out
	return out


## The gap between the first drawn slice and the screen bottom (opens up on
## climbs, where near road projects up-screen) — without this the car sits
## on a featureless band visibly above the road. Extrudes the nearest
## segment's near edge straight down to the bottom of the frame.
func _draw_apron(seg: Dictionary, w: float, h: float, c: PackedColorArray) -> void:
	var s: Dictionary = seg.p1.screen
	if s.y >= h:
		return
	_road.quad(0.0, w, h, 0.0, w, s.y, c[0])
	_draw_ribbon(s.x, h, s.w, s.x, s.y, s.w, c, false)


func _draw_segment(seg: Dictionary, w: float, fog: float, c: PackedColorArray) -> void:
	var near: Dictionary = seg.p1.screen
	var far: Dictionary = seg.p2.screen
	var x1: float = near.x
	var y1: float = near.y
	var w1: float = near.w
	var x2: float = far.x
	var y2: float = far.y
	var w2: float = far.w

	# Grass strip for this slice. (Inside a tunnel _road_colors has already
	# turned this into the dark floor, and it sits BELOW the slice's far edge,
	# so it never covers the bright exit further down the bore.)
	_road.quad(0.0, w, y1, 0.0, w, y2, c[0])
	if not seg.tunnel:
		if _look.sea_from > 0.0:
			_draw_sea(seg.index, w, fog, x1, y1, w1, x2, y2, w2)
		if _look.grid:
			_add_grid(seg.index, w, fog, x1, y1, w1, x2, y2, w2)
		if _look.checker:
			_add_checker(seg.index, fog, x1, y1, w1, x2, y2, w2)

	_draw_ribbon(x1, y1, w1, x2, y2, w2, c, seg.color == 0 and seg.special == "")


## The shoreline wanders with segment index; both edges of a slice ask for
## their own so neighbouring slices meet.
func _shore(index: int) -> float:
	return _look.sea_from + 0.16 * sin(index * 0.13) + 0.08 * sin(index * 0.37)


func _draw_sea(index: int, w: float, fog: float, x1: float, y1: float, w1: float,
		x2: float, y2: float, w2: float) -> void:
	var a := x1 + _shore(index) * w1
	var b := x2 + _shore(index + 1) * w2
	if minf(a, b) > w:
		return
	var foam: Color = _look.foam.lerp(_look.fog, fog)
	# Water keeps a little colour at the horizon, or it turns into sky.
	var water: Color = (_look.sea_light if (index >> 1) % 2 else _look.sea_dark) \
			.lerp(_look.fog, fog * 0.8)
	_road.quad(a - 0.16 * w1, maxf(w, a), y1, b - 0.16 * w2, maxf(w, b), y2, foam)
	_road.quad(a, maxf(w, a), y1, b, maxf(w, b), y2, water)
	if index % 5 < 2:      # glints
		var g := 0.5 + fposmod(index * 0.618, 1.0) * 5.0
		_road.quad(a + g * w1, a + (g + 0.9) * w1, y1, b + g * w2, b + (g + 0.9) * w2, y2,
				water.lerp(foam, 0.55))


## Neon grid lines for one slice.
func _add_grid(index: int, w: float, fog: float, x1: float, y1: float, w1: float,
		x2: float, y2: float, w2: float) -> void:
	if fog > 0.95:
		return
	var col: Color = _look.grid_color.lerp(_look.fog, fog)
	var t1 := maxf(w1 * 0.022, 1.0)
	var t2 := maxf(w2 * 0.022, 1.0)
	for k in range(_look.grid_lines):
		var o := 1.5 + k * _look.grid_spacing
		for side: float in [-o, o]:
			var a := x1 + side * w1
			var b := x2 + side * w2
			if maxf(a, b) > -t1 and minf(a, b) < w + t1:
				_ground.quad(a - t1, a + t1, y1, b - t2, b + t2, y2, col)
	if index % _look.grid_every == 0:
		var y := y1 - clampf((y1 - y2) * 0.22, 1.5, 9.0)
		var kerb := w1 * 1.17
		_ground.quad(0.0, maxf(x1 - kerb, 0.0), y1, 0.0, maxf(x1 - kerb, 0.0), y, col)
		_ground.quad(minf(x1 + kerb, w), w, y1, minf(x1 + kerb, w), w, y, col)


## Two rows of tiles along each verge.
func _add_checker(index: int, fog: float, x1: float, y1: float, w1: float,
		x2: float, y2: float, w2: float) -> void:
	if fog > 0.9:
		return
	const FROM := 1.25
	const TILE := 0.62
	var a: Color = _look.checker_a.lerp(_look.fog, fog)
	var b: Color = _look.checker_b.lerp(_look.fog, fog)
	var row := index / TrackBuilder.RUMBLE_LENGTH
	for side: float in [-1.0, 1.0]:
		for k in range(2):
			var o := side * (FROM + k * TILE)
			var p := side * (FROM + (k + 1) * TILE)
			_ground.quad(x1 + o * w1, x1 + p * w1, y1, x2 + o * w2, x2 + p * w2, y2,
					a if (row + k) % 2 == 0 else b)


## Roof and walls for one tunnel slice. The ceiling is the road quad mirrored
## up by the projected ceiling height; the walls join the road edges to the
## ceiling edges. Everything converges to the vanishing point exactly like the
## road, so nearer slices frame the bright opening at the far end for free.
func _draw_tunnel(seg: Dictionary, h: float, fog: float, th: Dictionary) -> void:
	var near: Dictionary = seg.p1.screen
	var far: Dictionary = seg.p2.screen
	var x1: float = near.x
	var y1: float = near.y
	var w1: float = near.w
	var x2: float = far.x
	var y2: float = far.y
	var w2: float = far.w
	var hgt: float = seg.tunnel_h
	var sh: float = seg.tunnel_shade
	# World height -> screen rise uses the same factor as elevation projection.
	var cd1: float = seg.p1.screen.scale * hgt * h * 0.5
	var cd2: float = seg.p2.screen.scale * hgt * h * 0.5

	# Fade from the exterior fog at the mouth (sh=0) to the dark interior
	# (sh=1), then apply distance fog on top.
	var wall: Color = th.get("tunnel_wall", Color(0.11, 0.11, 0.14))
	var ceil: Color = th.get("tunnel_ceiling", Color(0.06, 0.06, 0.08))
	wall = th.fog.lerp(wall, sh).lerp(th.fog, fog)
	ceil = th.fog.lerp(ceil, sh).lerp(th.fog, fog)

	_bore.quad(x1 - w1, x1 + w1, y1 - cd1, x2 - w2, x2 + w2, y2 - cd2, ceil)
	# Walls: road edge up to ceiling edge.
	for side: float in [-1.0, 1.0]:
		var a := x1 + side * w1
		var b := x2 + side * w2
		_bore.quad4(Vector2(a, y1), Vector2(b, y2), Vector2(b, y2 - cd2), Vector2(a, y1 - cd1), wall)


## One road ribbon: rumble strips, surface, lane lines.
func _draw_ribbon(x1: float, y1: float, w1: float, x2: float, y2: float,
		w2: float, c: PackedColorArray, draw_lanes: bool) -> void:
	# Rumble strips: one quad, with the road laid over its middle.
	var r1 := w1 / maxf(6.0, 2.0 * LANES) * _look.kerb_width
	var r2 := w2 / maxf(6.0, 2.0 * LANES) * _look.kerb_width
	_road.quad(x1 - w1 - r1, x1 + w1 + r1, y1, x2 - w2 - r2, x2 + w2 + r2, y2, c[2])
	_road.quad(x1 - w1, x1 + w1, y1, x2 - w2, x2 + w2, y2, c[1])

	# Lane lines on light stripes only (classic dashed look).
	if draw_lanes:
		var l1 := w1 / maxf(32.0, 8.0 * LANES) * 0.5
		var l2 := w2 / maxf(32.0, 8.0 * LANES) * 0.5
		for lane in range(1, LANES):
			var o := lane * 2.0 / LANES - 1.0
			_road.quad(x1 + o * w1 - l1, x1 + o * w1 + l1, y1,
					x2 + o * w2 - l2, x2 + o * w2 + l2, y2, c[3])


## Flat-coloured quads collected into one draw call. Triangles in a call are
## drawn in order, so later quads still cover earlier ones.
class QuadBatch:
	static var _order := PackedInt32Array()   # 0 1 2, 0 2 3, 4 5 6, ... shared by all
	var _pts := PackedVector2Array()
	var _cols := PackedColorArray()

	func clear() -> void:
		_pts.clear()
		_cols.clear()

	## Level near and far edges: (near left, near right, y), (far left, far right, y).
	func quad(l1: float, r1: float, y1: float, l2: float, r2: float, y2: float, c: Color) -> void:
		_pts.append(Vector2(l1, y1))
		_pts.append(Vector2(r1, y1))
		_pts.append(Vector2(r2, y2))
		_pts.append(Vector2(l2, y2))
		_cols.append(c)
		_cols.append(c)
		_cols.append(c)
		_cols.append(c)

	func quad4(a: Vector2, b: Vector2, c: Vector2, d: Vector2, col: Color) -> void:
		_pts.append_array([a, b, c, d])
		_cols.append_array([col, col, col, col])

	func submit(ci: RID) -> void:
		var quads := _pts.size() / 4
		if quads == 0:
			return
		for q in range(_order.size() / 6, quads):
			_order.append_array([q * 4, q * 4 + 1, q * 4 + 2, q * 4, q * 4 + 2, q * 4 + 3])
		RenderingServer.canvas_item_add_triangle_array(ci, _order.slice(0, quads * 6), _pts, _cols)


## Draws one billboard sprite bottom-anchored at (x, y), scaled by the
## segment's projection scale, clipped against the road's crest line.
## air_px >= 0 marks a car: a soft ground shadow is drawn at road level
## (shrinking with height) and the sprite is raised by the air offset.
func _draw_sprite(def: Dictionary, scale_factor: float, x: float, y: float,
		clip_y: float, w: float, light: Color, air_px: float = -1.0) -> void:
	var dest_w: float = def.world_w * scale_factor * _ref_w * 0.5
	var dest_h: float = def.world_h * scale_factor * _ref_w * 0.5
	if dest_w < 1.5 or dest_h < 1.5 or x + dest_w * 0.5 < 0.0 or x - dest_w * 0.5 > w:
		return
	if air_px >= 0.0:
		# Shadow stays on the road; skip it when a nearer crest hides the
		# ground line.
		if clip_y <= 0.0 or y < clip_y:
			_draw_shadow(x, y, dest_w * clampf(1.0 - air_px / 90.0, 0.55, 1.0), light.a)
		y -= air_px
	var dest_y := y - dest_h

	# Clip the bottom of sprites hidden behind a nearer hill crest.
	var clip_h := 0.0
	if clip_y > 0.0:
		clip_h = maxf(0.0, dest_y + dest_h - clip_y)
	if clip_h >= dest_h:
		return
	var visible_ratio := 1.0 - clip_h / dest_h

	var tex: Texture2D = def.texture
	light.b = minf(1.0, RIM_FULL_WIDTH / float(def.world_w))
	RenderingServer.canvas_item_add_texture_rect_region(_canvas,
			Rect2(x - dest_w * 0.5, dest_y, dest_w, dest_h * visible_ratio),
			tex.get_rid(),
			Rect2(0, 0, tex.get_width(), tex.get_height() * visible_ratio), light)


func _draw_shadow(x: float, y: float, car_w: float, fog: float) -> void:
	var sw := car_w * 1.08
	RenderingServer.canvas_item_add_texture_rect(_canvas,
			Rect2(x - sw * 0.5, y - sw * 0.13, sw, sw * 0.2),
			SpriteCatalog.art("shadow").get_rid(), false, Color(0, 0, 0, fog))


# === PLAYER ===

func _draw_player(w: float, h: float) -> void:
	var player: PlayerCar = player
	var def: Dictionary = SpriteCatalog.get_def("player_%d" % player_index)
	var sc := 1.0 / cs.height   # projection scale at the player's z
	var dw: float = def.world_w * sc * _ref_w * 0.5
	var dh: float = def.world_h * sc * _ref_w * 0.5
	var cx := w * 0.5
	# True projection of the car's world altitude against the camera. On
	# flat ground this lands exactly on the classic 0.92h anchor (the
	# cs.aesthetic_lift keeps that framing); over a crest, where the camera is
	# still behind on higher ground, the car correctly drops low in the
	# frame — briefly toward the bottom edge — until the camera follows.
	var ground_world: float = player.y_pos - player.air
	# These two inline the same projection as _project(), so they take the
	# same pitch — otherwise the car would stay pinned to the bottom of the
	# frame while the road it is standing on lifted away from it.
	var pitch_px := _pitch * h * 0.5
	var car_bottom := h * 0.5 + (last_cam_y - player.y_pos) * sc * h * 0.5 \
			- cs.aesthetic_lift * h - pitch_px
	var shadow_y := h * 0.5 + (last_cam_y - ground_world) * sc * h * 0.5 \
			- cs.aesthetic_lift * h - pitch_px
	var air_px: float = player.air * sc * h * 0.5
	if shadow_y < h + 20.0:
		_draw_shadow(cx, shadow_y, dw * clampf(1.0 - air_px / 120.0, 0.55, 1.0), 0.0)
	var cy := car_bottom - dh * 0.5 + player.bounce
	var tilt: float = 0.06 * player.steer_dir * (player.speed / GameConfig.player.max_speed)
	RenderingServer.canvas_item_add_set_transform(_canvas, Transform2D(tilt, Vector2(cx, cy)))
	RenderingServer.canvas_item_add_texture_rect(_canvas, Rect2(-dw * 0.5, -dh * 0.5, dw, dh),
			def.texture.get_rid(), false, PLAYER_LIGHT)
	RenderingServer.canvas_item_add_set_transform(_canvas, Transform2D.IDENTITY)


## Snap the camera on the next frame (level loads, restarts).
func reset_camera() -> void:
	_valley = 0.0
	_aim_offset = 0.0
