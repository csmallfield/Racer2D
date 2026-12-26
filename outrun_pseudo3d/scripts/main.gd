extends Node2D
## Game orchestrator: discovers levels, builds tracks, runs the game loop
## for 1-4 local players across split-screen viewports. Each player is
## mirrored as a world car entity in the segment lists, which gives
## player-vs-player collisions, mutual slipstream, and AI avoidance of
## every player through the same code paths as traffic and rivals.

const LEVELS_DIR := "res://scripts/levels"
const AI_LOOKAHEAD := 20        # segments traffic scans ahead for avoidance
const MP_FINISH_GRACE := 20.0   # after the first finish, others get this long
const PLAYER_LABELS: Array[String] = ["P1", "P2", "P3", "P4"]

## MENU now covers the whole front end (the MenuFlow wizard renders every
## pre-race screen); LEADERBOARD and SETTINGS remain distinct leaf screens.
## All menu-family states stay below COUNTDOWN so the `state >= COUNTDOWN`
## in-race guards elsewhere keep working.
enum State { MENU, LEADERBOARD, SETTINGS, RACER_SELECT, INITIALS, STANDINGS, COUNTDOWN, RUNNING, STAGE_CLEAR, GAME_OVER, PAUSED }
## In-sim race kind. The higher-level menu branch (tournament vs quick race)
## lives in `play_mode`; the sim only needs to know circuit / tour / time trial.
enum Mode { TOUR, CIRCUIT, TIME_TRIAL }

## Settings rows: {label, property (on the Settings autoload), type, step, min, max}
const SETTINGS_ROWS: Array = [
	{"label": "DISPLAY MODE", "prop": "window_mode", "type": "list",
			"labels": ["FULLSCREEN", "EXCLUSIVE", "WINDOWED"]},
	{"label": "  MONITOR", "prop": "monitor", "type": "monitor"},
	{"label": "  WINDOW SIZE", "prop": "window_size_idx", "type": "reslist"},
	{"label": "ASPECT", "prop": "aspect_mode", "type": "list",
			"labels": ["AUTO (WIDE)", "PILLARBOX 16:9"]},
	{"label": "RENDER SCALE", "prop": "render_scale", "type": "pct",
			"step": 0.25, "min": 0.5, "max": 1.0},
	{"label": "VSYNC", "prop": "vsync", "type": "bool"},
	{"label": "GLOW + SMOOTHING", "prop": "finish", "type": "bool"},
	{"label": "MUSIC VOLUME", "prop": "music_volume", "type": "pct", "step": 0.1},
	{"label": "SFX VOLUME", "prop": "sfx_volume", "type": "pct", "step": 0.1},
	{"label": "RETRO FILTER", "prop": "crt_enabled", "type": "bool"},
	{"label": "  SCANLINES", "prop": "crt_scanlines", "type": "float", "step": 0.05, "min": 0.0, "max": 0.8},
	{"label": "  COLOR FRINGE", "prop": "crt_fringe", "type": "float", "step": 0.2, "min": 0.0, "max": 5.0},
	{"label": "  DISTORTION", "prop": "crt_curvature", "type": "float", "step": 0.01, "min": 0.0, "max": 0.2},
	{"label": "  VIGNETTE", "prop": "crt_vignette", "type": "float", "step": 0.05, "min": 0.0, "max": 0.8},
	{"label": "  NOISE", "prop": "crt_noise", "type": "float", "step": 0.01, "min": 0.0, "max": 0.25},
]
var level_paths: Array = []
var level_names: Array = []
var level_musics: Array = []
var level_laps: Array = []      # per level: 0 = tour, >0 = circuit lap count
var laps: Array[int] = []       # per player: completed laps this race
var lap_start_time: Array[float] = []  # race clock at the current lap's start
var best_lap: Array[float] = []        # best lap this race, 0 = none yet
var level_index := 0
var level: TrackLevel
var track: TrackBuilder
var palette_timeline: PaletteTimeline   # resolved theme over track position
var cars: Array = []
var rivals: RivalManager

# --- Players and views ---
var player_count := 1
var players: Array[PlayerCar] = []
var views: Array = []           # [{container, viewport, renderer, hud}]
var mirrors: Array = []         # per-player world car entities in seg.cars
var next_cp: Array[int] = []
var finished: Array[bool] = []
var finish_time: Array[float] = []
var finish_order: Array[int] = []   # order index at the line, -1 = racing
var _prev_air: Array[float] = []
var _prev_boosting: Array[bool] = []
var _finishers := 0
var _finish_deadline := -1.0

var state: State = State.MENU
var mode: Mode = Mode.TOUR
var menu: MenuLayer
var menu_flow: MenuFlow
var racer_select: RacerSelectLayer
var initials_entry: InitialsEntryLayer
var standings_layer: StandingsLayer
## Tournament in progress, or null outside one. Session-only.
var series: SeriesState
## Selections gathered by the menu flow. Phase 1 plumbing: play_mode/difficulty/
## selected_racers/current_cup are stored and made sticky but not yet read by
## the sim — they wire into gameplay, records, and tournaments in later phases.
## lap_override IS live (feeds total_laps) so Quick Race lap counts work now.
var play_mode := "QUICK_RACE"   # TOURNAMENT / QUICK_RACE / TIME_TRIAL
var difficulty := 1             # 0 Easy, 1 Normal, 2 Hard
var selected_racers: Array = [] # racer id per player slot
var lap_override := 0           # >0 overrides level.laps (Quick Race circuits)
var board_filter := 1           # leaderboard bucket index into Records.BUCKETS
var _pending_records: Array = []  # qualifying times awaiting initials
var _record_rank := -1          # P1's rank this race, for the results title
var current_cup := -1           # index into GameConfig.race.cups, -1 = not a tournament
var menu_sel := 0
var select_sel := 0
var paused_from: State = State.RUNNING
var time_left := 0.0
var countdown_t := 0.0
var _last_count := -1
var race_time := 0.0
var section_time := 0.0
var cp_zs: Array[float] = []
var _board_title := ""
var _view_titles: Array[String] = []
var _last_beep_second := -1
var pickups: Array = []
var _bump_cd: Array[float] = []  # per-player contact-sound cooldown


func _ready() -> void:
	randomize()
	_discover_levels()
	get_viewport().size_changed.connect(_on_viewport_resized)
	menu = MenuLayer.new()
	_build_views(1)
	add_child(menu)   # menu draws over every viewport
	racer_select = RacerSelectLayer.new()
	racer_select.main = self
	racer_select.visible = false
	add_child(racer_select)
	initials_entry = InitialsEntryLayer.new()
	initials_entry.main = self
	initials_entry.visible = false
	add_child(initials_entry)
	standings_layer = StandingsLayer.new()
	standings_layer.main = self
	standings_layer.visible = false
	add_child(standings_layer)
	menu_flow = MenuFlow.new(self, menu)
	_load_level(0)    # idle stage 1 as the menu backdrop
	_enter_menu()


func solo() -> bool:
	return player_count == 1


## The furthest race progress among players (finished players count as
## past the line). Rivals reference this for rubber-banding and attacks.
func lead_progress() -> float:
	var best := 0.0
	for i in range(players.size()):
		best = maxf(best, _effective_progress(i))
	return best


func _effective_progress(i: int) -> float:
	if finished[i]:
		return race_length() + float(100 - finish_order[i]) * 10.0
	return float(laps[i]) * track.track_length() + players[i].position_z


func total_laps() -> int:
	return lap_override if lap_override > 0 else maxi(level.laps, 1)


func race_length() -> float:
	return float(total_laps()) * track.track_length()


func total_cps() -> int:
	return cp_zs.size() * total_laps()


## Absolute race progress of checkpoint index k (indices run through laps).
func cp_progress_z(k: int) -> float:
	var per_lap := cp_zs.size()
	return float(k / per_lap) * track.track_length() + cp_zs[k % per_lap]


func player_z() -> float:
	return views[0].renderer.player_z()


# === VIEWS ===

## Build the split-screen layout: SubViewport per player, each with its own
## renderer and HUD. 1P: full frame. 2P: stacked halves. 4P: quadrants.
## Draw distance shrinks with player count to keep four immediate-mode
## renderers inside the frame budget.
## Split-screen rects for `count` players, in whatever the logical frame
## currently is. Never hardcode 1920x1080 here: with the adaptive viewport an
## ultrawide 1P frame is wider than that, and the rects have to follow or the
## views cover only part of the window.
func _view_rects(count: int) -> Array:
	var base := get_viewport_rect().size
	match count:
		1: return [Rect2(Vector2.ZERO, base)]
		2: return [Rect2(0, 0, base.x, base.y / 2),
				Rect2(0, base.y / 2, base.x, base.y / 2)]
		3: return [Rect2(0, 0, base.x / 2, base.y / 2),
				Rect2(base.x / 2, 0, base.x / 2, base.y / 2),
				Rect2(0, base.y / 2, base.x, base.y / 2)]
		_: return [Rect2(0, 0, base.x / 2, base.y / 2),
				Rect2(base.x / 2, 0, base.x / 2, base.y / 2),
				Rect2(0, base.y / 2, base.x / 2, base.y / 2),
				Rect2(base.x / 2, base.y / 2, base.x / 2, base.y / 2)]


## Per-view draw distance by view size: full frame 100%, wide halves 66%,
## quadrants 45% (3P mixes both). Keyed off the frame width, not a constant,
## so it stays correct on any aspect.
func _draw_distance_for(rect: Rect2, count: int) -> int:
	var dd_base: int = GameConfig.camera.draw_distance
	if count <= 1:
		return dd_base
	return int(dd_base * (0.66 if rect.size.x >= get_viewport_rect().size.x else 0.45))


## Resize the existing views in place after a window / logical-frame change.
## Deliberately not a rebuild: rebuilding would drop the stage name, lap
## counter, progress bar and results board that are set once per race.
func _relayout_views() -> void:
	if views.is_empty():
		return
	var rects := _view_rects(views.size())
	for i in range(views.size()):
		views[i].container.position = rects[i].position
		views[i].container.size = rects[i].size
		# Do NOT touch views[i].viewport.size here: the container has stretch
		# enabled and owns the SubViewport's size. Writing it directly is
		# refused with a warning and the two get out of step.
		views[i].renderer.draw_distance = _draw_distance_for(rects[i], views.size())
		views[i].hud.relayout()


func _on_viewport_resized() -> void:
	# Deferred: a window resize can raise this twice, once for the OS size and
	# again when Settings re-derives content_scale_size from it.
	_relayout_views.call_deferred()


func _build_views(count: int) -> void:
	player_count = count
	for v in views:
		v.container.queue_free()
	views.clear()

	var rects := _view_rects(count)
	for i in range(count):
		var dd := _draw_distance_for(rects[i], count)
		var container := SubViewportContainer.new()
		container.stretch = true
		container.position = rects[i].position
		container.size = rects[i].size
		add_child(container)
		move_child(container, 0)   # keep the menu layer on top
		var vp := SubViewport.new()
		vp.size = Vector2i(rects[i].size)
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		container.add_child(vp)
		var renderer := RoadRenderer.new()
		renderer.main = self
		renderer.player_index = i
		renderer.draw_distance = dd
		vp.add_child(renderer)
		var hud := HudLayer.new()
		vp.add_child(hud)
		views.append({"container": container, "viewport": vp,
				"renderer": renderer, "hud": hud})


# === LEVEL FLOW ===

## Levels are auto-discovered: drop a new .gd file into res://scripts/levels/
## and it becomes a stage (played in filename order).
func _discover_levels() -> void:
	level_paths.clear()
	var dir := DirAccess.open(LEVELS_DIR)
	if dir != null:
		for f in dir.get_files():
			var fname: String = f
			# In exported builds scripts show up as .gd.remap; strip that.
			if fname.ends_with(".remap"):
				fname = fname.trim_suffix(".remap")
			if fname.ends_with(".gd"):
				var path := LEVELS_DIR + "/" + fname
				if not level_paths.has(path):
					level_paths.append(path)
	level_paths.sort()
	level_names.clear()
	level_musics.clear()
	level_laps.clear()
	for path in level_paths:
		var script: GDScript = load(path)
		var inst: TrackLevel = script.new()
		level_names.append(inst.level_name)
		level_laps.append(inst.laps)
		if not inst.music.is_empty() and not level_musics.has(inst.music):
			level_musics.append(inst.music)
	if level_paths.is_empty():
		push_error("No levels found in %s" % LEVELS_DIR)


func _load_level(idx: int) -> void:
	if level_paths.is_empty():
		return
	# Rebuild the difficulty-scaled tuning first: PlayerCar and RivalManager
	# both cache GameConfig.player / GameConfig.race at construction below.
	GameConfig.apply_difficulty(difficulty)
	level_index = ((idx % level_paths.size()) + level_paths.size()) % level_paths.size()
	var script: GDScript = load(level_paths[level_index])
	level = script.new()
	if level.look != null:
		level.theme.merge(level.look.theme(), true)
		SpriteCatalog.set_reflections(level.look.reflect_top, level.look.reflect_low)
	else:
		SpriteCatalog.set_reflections(level.theme.sky_bottom.lightened(0.2), level.theme.sun)
	# A cup manifest is just a track list, so a round's type comes from its
	# level rather than a cup-wide flag — mixed cups work for free.
	if series != null:
		mode = Mode.CIRCUIT if level.laps > 0 else Mode.TOUR

	track = TrackBuilder.new()
	level.build(track)
	track.finalize()
	# Built after finalize() so build() can author keyframes by segment count.
	palette_timeline = PaletteTimeline.build(level.theme, level.palette_keyframes)

	cp_zs = track.mark_checkpoints(level.checkpoint_count)
	_init_pickups()
	section_time = level.time_limit * GameConfig.difficulty.time_limit_scale \
			/ float(level.checkpoint_count + 1)
	race_time = 0.0
	_finishers = 0
	_finish_deadline = -1.0

	players.clear()
	mirrors.clear()
	next_cp.clear()
	finished.clear()
	finish_time.clear()
	finish_order.clear()
	_prev_air.clear()
	_prev_boosting.clear()
	_bump_cd.clear()
	laps.clear()
	lap_start_time.clear()
	best_lap.clear()
	for i in range(player_count):
		laps.append(0)
		lap_start_time.append(0.0)
		best_lap.append(0.0)
		var profile := _player_profile(i)
		if profile != null:
			SpriteCatalog.register_player_from_profile(i, profile)
		else:
			SpriteCatalog.register_player(i)
		var p := PlayerCar.new()
		p.apply_profile(profile)
		p.input_prefix = "p%d_" % i
		# Side-by-side grid for multiple players, staggered slightly.
		p.x = 0.0 if player_count == 1 else lerpf(-0.5, 0.5,
				float(i) / float(player_count - 1))
		# Forward stagger (never negative: fposmod would wrap a negative
		# start to the end of the track — an instant finish).
		p.position_z = float(i) * 120.0
		players.append(p)
		next_cp.append(0)
		finished.append(false)
		finish_time.append(0.0)
		finish_order.append(-1)
		_prev_air.append(0.0)
		_prev_boosting.append(false)
		_bump_cd.append(0.0)
		mirrors.append({"z": 0.0, "offset": p.x, "speed": 0.0,
				"sprite": "player_%d" % i, "y": 0.0, "vy": 0.0, "air": 0.0,
				"pidx": i, "tiebreak": i})
	_spawn_traffic()
	for i in range(player_count):
		_sync_mirror(i, true)
	rivals = RivalManager.new()
	# A tournament fields the cast fixed at cup start, so the same rivals
	# contest every round; single races derive theirs as usual.
	rivals.spawn(self, level.rival_count if mode != Mode.TIME_TRIAL else 0,
			_excluded_racers(),
			series.rival_indices if series != null else [])

	time_left = section_time
	_last_beep_second = -1
	for v in views:
		v.renderer.reset_camera()
		v.renderer.player = players[v.renderer.player_index]
		v.hud.set_stage(level.level_name)
		v.hud.set_message("")
		v.hud.hide_leaderboard()
		v.hud.clear_race_ui()
		v.hud.set_race_time(0.0)
	Audio.stop_engine()


## Keep a player's world mirror entity in sync (position, segment lists).
## The mirror sits where the car SPRITE sits: player_z() ahead of the camera.
func _sync_mirror(i: int, force_seg: bool = false) -> void:
	var m: Dictionary = mirrors[i]
	var p := players[i]
	var new_z := fposmod(p.position_z + player_z(), track.track_length())
	var old_seg := find_segment(float(m.z))
	m.z = new_z
	m.offset = p.x
	m.speed = p.speed
	m.air = p.air
	m.y = p.y_pos
	var new_seg := find_segment(new_z)
	if force_seg:
		new_seg.cars.append(m)
	elif old_seg.index != new_seg.index:
		old_seg.cars.erase(m)
		new_seg.cars.append(m)


func _start_race(idx: int) -> void:
	_load_level(idx)
	menu.hide_menu()
	var fractions: Array = []
	for z in cp_zs:
		fractions.append(z / track.track_length())
	for v in views:
		v.hud.setup_progress(fractions)
	state = State.COUNTDOWN
	countdown_t = 3.0
	_last_count = -1
	var music_name := level.music
	if music_name.is_empty() or not Audio.has_sound(music_name):
		var available: Array = level_musics.filter(
				func(m): return Audio.has_sound(String(m)))
		if not available.is_empty():
			music_name = available.pick_random()
	Audio.play_music(music_name)


func _enter_menu() -> void:
	state = State.MENU
	menu_sel = 0
	series = null   # session-only: quitting out abandons the cup
	for v in views:
		v.hud.set_message("")
		v.hud.hide_leaderboard()
		v.hud.clear_race_ui()
	Audio.stop_engine()
	Audio.play_music("music_menu")
	menu_flow.reset()


# === SHARED HELPERS (unchanged logic) ===

## Ballistic vertical step for an NPC car dict. Grounded motion sets
## vertical velocity from terrain slope x speed, so hill crests launch cars
## naturally — the faster, the bigger the air. (Player has the same model
## inside PlayerCar.update.)
func _step_air(car: Dictionary, g_prev: float, dt: float) -> void:
	var g_new := ground_y(float(car.z))
	car.vy = float(car.vy) - GameConfig.player.gravity * dt
	car.y = float(car.y) + float(car.vy) * dt
	if float(car.y) <= g_new:
		car.y = g_new
		car.vy = minf(maxf(float(car.vy), (g_new - g_prev) / maxf(dt, 0.0001)),
				GameConfig.player.max_launch_vy)
	car.air = float(car.y) - g_new


## Interpolated road altitude (world units) at any track position.
func ground_y(z: float) -> float:
	var seg := find_segment(z)
	var t := fposmod(z, TrackBuilder.SEGMENT_LENGTH) / TrackBuilder.SEGMENT_LENGTH
	return lerpf(seg.p1.world.y, seg.p2.world.y, t)


## Gather level-authored boost canisters; if the level placed none,
## scatter a random set (avoiding the grid and the final run-in).
func _init_pickups() -> void:
	pickups.clear()
	for seg in track.segments:
		for pu in seg.pickups:
			pickups.append(pu)
	if not pickups.is_empty():
		return
	# Sparse by design: one canister per ~450 segments (roughly one per
	# checkpoint section). Plentiful boost hands the leader an insurmountable
	# edge — scarcity is what makes taking one a decision.
	var count: int = maxi(GameConfig.race.auto_pickup_count,
			track.segments.size() / 450)
	var lanes: Array = [-0.66, 0.0, 0.66]
	var seg_count := track.segments.size()
	for i in range(count):
		var frac := (float(i) + randf_range(0.25, 0.75)) / float(count)
		var idx := clampi(int(frac * float(seg_count)), 30, seg_count - 40)
		track.add_boost_pickup(idx, lanes.pick_random())
		pickups.append(track.segments[idx].pickups[-1])


## Traffic spawns with RHYTHM, not uniformity: loose packs (mixed lanes and
## pace), occasional 3-abreast rolling roadblocks that demand a real
## decision, some loners, and breathing room in between.
func _spawn_traffic() -> void:
	cars.clear()
	for seg in track.segments:
		seg.cars.clear()
	var lanes := [-0.66, 0.0, 0.66]
	var sprites := ["car_blue", "car_yellow", "car_green"]
	var rc: RaceSettings = GameConfig.race
	var budget: int = level.traffic_count
	var lo := 3000.0
	var hi := track.track_length() - 3000.0
	while budget > 0:
		var roll := randf()
		if roll < rc.single_car_chance or budget < 3:
			_place_traffic_car(randf_range(lo, hi), float(lanes.pick_random()),
					randf_range(0.12, 0.5), sprites)
			budget -= 1
		elif roll < rc.single_car_chance + rc.roadblock_chance:
			# Rolling roadblock: all three lanes, staggered, matched pace —
			# thread it, boost around it, or brake and draft.
			var z := randf_range(lo, hi)
			var pace := randf_range(0.16, 0.3)
			for k in range(3):
				_place_traffic_car(z + float(k) * randf_range(120.0, 260.0),
						float(lanes[k]), pace + randf_range(-0.02, 0.02), sprites)
			budget -= 3
		else:
			var size: int = mini(randi_range(rc.traffic_cluster_min,
					rc.traffic_cluster_max), budget)
			var z2 := randf_range(lo, hi)
			for k in range(size):
				_place_traffic_car(z2 + randf_range(0.0, 1500.0),
						float(lanes.pick_random()), randf_range(0.12, 0.5), sprites)
			budget -= size


func _place_traffic_car(z: float, offset: float, pace: float, sprites: Array) -> void:
	z = clampf(z, 2500.0, track.track_length() - 500.0)
	var car := {
		"z": z,
		"offset": offset,
		"speed": GameConfig.player.max_speed * pace,
		"sprite": sprites.pick_random(),
		"y": ground_y(z), "vy": 0.0, "air": 0.0,
		# Stable parity used to break dead-level dodge ties (see _dodge_dir).
		"tiebreak": cars.size(),
	}
	cars.append(car)
	find_segment(z).cars.append(car)


func find_segment(z: float) -> Dictionary:
	var seg_count := track.segments.size()
	var i := int(floor(fposmod(z, track.track_length()) / TrackBuilder.SEGMENT_LENGTH))
	return track.segments[i % seg_count]



func _process(dt: float) -> void:
	if track == null:
		return

	# Restart and level-skip are debug/convenience affordances; a tournament
	# round has to stand or the DNF rule means nothing.
	if state >= State.COUNTDOWN and series == null:
		if Input.is_action_just_pressed("restart"):
			_start_race(level_index)
			return
		if Input.is_action_just_pressed("next_level"):
			_start_race(_next_in_category(level_index, 1))
			return

	# Leaving a race is Escape ONLY — ui_cancel also carries gamepad B,
	# which is boost in-race. B still backs out of menus via ui_cancel.
	if state >= State.COUNTDOWN and Input.is_action_just_pressed("quit_to_menu"):
		_enter_menu()
		return

	if Input.is_action_just_pressed("pause"):
		if state == State.RUNNING or state == State.COUNTDOWN:
			paused_from = state
			state = State.PAUSED
			for v in views:
				v.hud.set_message("PAUSED")
			Audio.stop_engine()
		elif state == State.PAUSED:
			state = paused_from
			for v in views:
				v.hud.set_message("")
			_last_count = -1
		return

	match state:
		State.MENU:
			menu_flow.frame(dt)
		State.LEADERBOARD:
			_leaderboard_frame(dt)
		State.SETTINGS:
			_settings_frame(dt)
		State.RACER_SELECT:
			racer_select.frame(dt)
		State.INITIALS:
			initials_entry.frame(dt)
		State.STANDINGS:
			standings_layer.frame(dt)
		State.COUNTDOWN:
			_countdown_frame(dt)
		State.RUNNING:
			_run_frame(dt)
		State.STAGE_CLEAR:
			race_time += dt
			for i in range(players.size()):
				_coast_player(i, dt, GameConfig.player.max_speed * 0.35)
			_update_traffic(dt)
			rivals.update(dt, self)
			_scroll_backgrounds(dt)
			if not (solo() and mode == Mode.TIME_TRIAL):
				var live := _merged_board()
				for i in range(views.size()):
					views[i].hud.show_leaderboard(live, _view_titles[i])
			if Input.is_action_just_pressed("ui_accept") or _any_accel():
				if series != null:
					_tournament_round_done([])
				else:
					_start_race(_next_in_category(level_index, 1))
		State.GAME_OVER:
			for i in range(players.size()):
				_coast_player(i, dt, 0.0)
			_update_traffic(dt)
			rivals.update(dt, self)
			# No retry in a cup: the DNF stands and scores 0, which is the
			# only thing separating a timeout from finishing last.
			if series != null and Input.is_action_just_pressed("ui_accept"):
				_tournament_round_done([0])
		State.PAUSED:
			pass

	for i in range(views.size()):
		views[i].hud.set_speed(players[views[i].renderer.player_index].speed_kmh())
		if solo():
			views[i].hud.set_time(time_left)


func _any_accel() -> bool:
	for i in range(player_count):
		if Input.is_action_just_pressed("p%d_accelerate" % i):
			return true
	return false


## Terminal actions the MenuFlow calls once selections are made. The flow
## owns navigation and rendering; main owns state transitions and the race.

func open_board() -> void:
	state = State.LEADERBOARD
	select_sel = 0
	_refresh_board()


func open_settings() -> void:
	state = State.SETTINGS
	menu_sel = 0
	_show_settings()


func quit_game() -> void:
	get_tree().quit()


## Last-used racer for a player slot. Phase 1 defaults to the slot livery;
## the Racer Select grid (Phase 2) will write real picks into Settings.
func sticky_racer(slot: int) -> int:
	if slot < Settings.sticky_racers.size():
		return int(Settings.sticky_racers[slot])
	return slot


## Launch a fully-configured race. race_kind is the in-sim Mode
## ("TOUR" / "CIRCUIT" / "TIME_TRIAL"); p_mode is the menu branch kept for
## later phases (tournament series, difficulty-filtered records, etc.).
func start_configured(p_mode: String, race_kind: String, count: int,
		diff: int, racers: Array, laps: int, idx: int, cup_idx: int) -> void:
	play_mode = p_mode
	match race_kind:
		"CIRCUIT":
			mode = Mode.CIRCUIT
		"TIME_TRIAL":
			mode = Mode.TIME_TRIAL
		_:
			mode = Mode.TOUR
	difficulty = diff
	selected_racers = racers.duplicate()
	lap_override = laps
	current_cup = cup_idx
	# Persist sticky prefs (Time Trial has no difficulty, so leave it be).
	if p_mode != "TIME_TRIAL":
		Settings.difficulty = diff
	Settings.sticky_racers = racers.duplicate()
	Settings.save()
	if count != player_count:
		_build_views(count)

	series = null
	if p_mode == "TOURNAMENT":
		var cups: Array = GameConfig.race.cups
		if cup_idx >= 0 and cup_idx < cups.size():
			_begin_series(cups[cup_idx], count, racers)
			idx = _level_index_by_file(series.current_track())
			lap_override = series.cup.lap_override
	_start_race(idx)


# === TOURNAMENT ===

## Fix the field for the whole cup. Difficulty is already applied by now, so
## the rival cast, the exclusions and therefore the field size are all decided
## once here and reused every round — which is what makes standings mean
## anything and lets the points table be chosen up front.
func _begin_series(cup: CupDefinition, count: int, racers: Array) -> void:
	GameConfig.apply_difficulty(difficulty)
	var excluded: Array = []
	for r in racers:
		var ri := int(r)
		if not excluded.has(ri):
			excluded.append(ri)
	var rival_idx := RivalManager.field_for(GameConfig.race.roster.size(), excluded)
	series = SeriesState.new()
	series.setup(cup, count, racers, rival_idx, GameConfig.race.roster)


func _level_index_by_file(fname: String) -> int:
	for i in range(level_paths.size()):
		if String(level_paths[i]).get_file() == fname:
			return i
	return 0


## Finishing order for the round as entrant keys, best first, plus the set
## that failed to finish and the finishers' times. Finishers rank by time;
## anyone still on the road ranks by progress at the moment the race ended.
func _series_round_result(dnf_slots: Array) -> Dictionary:
	var done: Array = []
	var racing: Array = []
	var times: Dictionary = {}
	var dnf: Array = []

	for i in range(players.size()):
		var key := SeriesState.player_key(i)
		if dnf_slots.has(i) or not finished[i] or is_inf(finish_time[i]):
			dnf.append(key)
			racing.append({"key": key, "z": _effective_progress(i)})
		else:
			done.append({"key": key, "t": finish_time[i]})
			times[key] = finish_time[i]
	for r in rivals.rivals:
		var rk := String(r.get("stem", ""))
		if float(r.finish_time) >= 0.0:
			done.append({"key": rk, "t": float(r.finish_time)})
			times[rk] = float(r.finish_time)
		else:
			racing.append({"key": rk, "z": float(r.z)})

	done.sort_custom(func(a, b): return float(a.t) < float(b.t))
	racing.sort_custom(func(a, b): return float(a.z) > float(b.z))
	var order: Array = []
	for e in done:
		order.append(String(e.key))
	for e in racing:
		order.append(String(e.key))
	return {"order": order, "dnf": dnf, "times": times}


## Round over (finished or timed out) — score it and show the table.
func _tournament_round_done(dnf_slots: Array) -> void:
	var res := _series_round_result(dnf_slots)
	series.score_round(res.order, res.dnf, res.times)
	var rows := series.standings()
	var final := series.is_final_round()
	state = State.STANDINGS
	menu.hide_menu()
	for v in views:
		v.hud.hide_leaderboard()
		v.hud.set_message("")
	standings_layer.open(series.cup.display_name, series.round_index,
			series.total_rounds(), rows, final)
	series.commit_positions(rows)


## Standings dismissed: next round, or back to the menu when the cup is done.
func _standings_done() -> void:
	standings_layer.close()
	if series == null or series.is_final_round():
		series = null
		_enter_menu()
		return
	lap_override = series.cup.lap_override
	_start_race(_level_index_by_file(series.current_track()))


# === RACER SELECT ===

## Open the Racer Select screen for `count` players (called by the menu flow).
## The flow resumes via _racer_select_done / _racer_select_cancel below.
func open_racer_select(count: int, sticky: Array) -> void:
	state = State.RACER_SELECT
	menu.hide_menu()
	racer_select.open(GameConfig.race.roster, count, sticky)


func _racer_select_done(picks: Array) -> void:
	racer_select.close()
	state = State.MENU
	menu_flow.racer_done(picks)


func _racer_select_cancel() -> void:
	racer_select.close()
	state = State.MENU
	menu_flow.racer_cancelled()


## The roster profile a player slot chose, or null to fall back to the fixed
## slot livery. selected_racers holds roster indices set at race start.
## Display name for a player slot: their chosen racer, falling back to the
## seat label when nothing was picked (Time Trial straight from the menu, or
## a level loaded before Racer Select ran).
func _player_display_name(slot: int) -> String:
	var prof := _player_profile(slot)
	if prof != null and not String(prof.display_name).is_empty():
		return String(prof.display_name)
	return PLAYER_LABELS[slot] if slot < PLAYER_LABELS.size() else "PLAYER"


func _player_profile(slot: int) -> RivalProfile:
	if slot < selected_racers.size():
		var idx: int = int(selected_racers[slot])
		var roster: Array = GameConfig.race.roster
		if idx >= 0 and idx < roster.size():
			return roster[idx]
	return null


## Unique roster indices the players picked — excluded from the AI field so
## nobody races their own clone.
func _excluded_racers() -> Array:
	var out: Array = []
	for r in selected_racers:
		var idx: int = int(r)
		if not out.has(idx):
			out.append(idx)
	return out


# === CHECKPOINT REWARDS ===

## Top up the section timer, bounded. Banking is capped at a multiple of one
## section's allowance so a quick driver keeps a cushion without the buffer
## compounding until the clock stops mattering. Never reduces what you hold:
## crossing a checkpoint can only ever help.
func _award_checkpoint_time() -> void:
	var cap := section_time * GameConfig.difficulty.checkpoint_time_cap
	time_left = maxf(time_left, minf(time_left + section_time, cap))
	_last_beep_second = -1


## Boost for crossing a checkpoint, for one player slot. Applies in every
## mode and to every racer (rivals get the same in RivalManager.update), and
## is capped at tank size — so a leader running full gains nothing while a
## straggler running empty gains all of it.
func _award_checkpoint_boost(i: int) -> void:
	var p := players[i]
	p.boost = minf(p.boost + GameConfig.race.checkpoint_boost_amount,
			GameConfig.player.boost_capacity)


## Settings screen: up/down select, left/right adjust (applied live),
## Esc saves and returns.
func _settings_frame(dt: float) -> void:
	_update_traffic(dt)
	var moved := 0
	if Input.is_action_just_pressed("ui_down"):
		moved = 1
	elif Input.is_action_just_pressed("ui_up"):
		moved = -1
	if moved != 0:
		menu_sel = wrapi(menu_sel + moved, 0, SETTINGS_ROWS.size())
		Audio.play("menu_move")
		_show_settings()
	var adj := 0
	if (Input.is_action_just_pressed("ui_right")
			or Input.is_action_just_pressed("p0_steer_right")):
		adj = 1
	elif (Input.is_action_just_pressed("ui_left")
			or Input.is_action_just_pressed("p0_steer_left")):
		adj = -1
	if adj != 0 or Input.is_action_just_pressed("ui_accept"):
		if adj == 0:
			adj = 1   # accept toggles/steps forward
		_adjust_setting(SETTINGS_ROWS[menu_sel], adj)
		Audio.play("menu_move")
		Settings.apply()
		_show_settings()
	if Input.is_action_just_pressed("ui_cancel"):
		Audio.play("menu_select")
		Settings.save()
		_enter_menu()


func _adjust_setting(row: Dictionary, dir: int) -> void:
	var prop: String = row.prop
	match String(row.type):
		"bool":
			Settings.set(prop, not bool(Settings.get(prop)))
		"pct", "float":
			var v: float = float(Settings.get(prop)) + float(row.step) * float(dir)
			var lo: float = float(row.get("min", 0.0))
			var hi: float = float(row.get("max", 1.0))
			Settings.set(prop, clampf(v, lo, hi))
		"list":
			var labels: Array = row.labels
			Settings.set(prop, wrapi(int(Settings.get(prop)) + dir, 0, labels.size()))
		"monitor":
			# -1 (AUTO) sits below screen 0, so the cycle spans n + 1 values.
			var n := maxi(DisplayServer.get_screen_count(), 1)
			Settings.set(prop, wrapi(int(Settings.get(prop)) + 1 + dir, 0, n + 1) - 1)
		"reslist":
			if Settings.window_mode != DisplayConfig.MODE_WINDOWED:
				return
			var n := Settings.preset_count()
			if n > 0:
				Settings.set(prop, clampi(int(Settings.get(prop)) + dir, 0, n - 1))


func _show_settings() -> void:
	var rows: Array[String] = []
	for row in SETTINGS_ROWS:
		var val: String
		match String(row.type):
			"bool":
				val = "ON" if bool(Settings.get(row.prop)) else "OFF"
			"pct":
				val = "%d%%" % int(round(float(Settings.get(row.prop)) * 100.0))
			"list":
				var labels: Array = row.labels
				var i: int = clampi(int(Settings.get(row.prop)), 0, labels.size() - 1)
				val = String(labels[i])
			"monitor":
				var m := int(Settings.get(row.prop))
				var n := maxi(DisplayServer.get_screen_count(), 1)
				val = "AUTO" if m < 0 else "%d / %d" % [m + 1, n]
			"reslist":
				if Settings.window_mode != DisplayConfig.MODE_WINDOWED:
					val = "\u2014"
				else:
					var wsize := Settings.current_preset()
					val = "%d x %d" % [wsize.x, wsize.y]
			_:
				val = "%.2f" % float(Settings.get(row.prop))
		rows.append("%s   %s" % [row.label, val])
	menu.show_list("SETTINGS", rows, menu_sel)
	_note_frame()


## Footnote on the settings screen: what the chosen options actually resolve
## to. The logical frame is the number that matters — it is what the road
## renderer and every layout scale against — and it is not obvious from the
## rows above on a non-16:9 display.
func _note_frame() -> void:
	var vp := get_viewport_rect().size
	menu.set_footnote("frame %d x %d  \u2022  window %d x %d"
			% [int(vp.x), int(vp.y), get_window().size.x, get_window().size.y])


## Levels belonging to the current in-race mode: circuits for CIRCUIT, tours
## otherwise. Used by post-race "next level" advancement (R / N in-race).
func _category_indices() -> Array[int]:
	var out: Array[int] = []
	for i in range(level_paths.size()):
		var is_circuit: bool = int(level_laps[i]) > 0
		if (mode == Mode.CIRCUIT) == is_circuit:
			out.append(i)
	return out


## The next level within the current mode's category (wraps).
func _next_in_category(global_idx: int, step: int) -> int:
	var cat := _category_indices()
	if cat.is_empty():
		return global_idx
	var pos := maxi(cat.find(global_idx), 0)
	return cat[wrapi(pos + step, 0, cat.size())]


func _leaderboard_frame(dt: float) -> void:
	_update_traffic(dt)
	var moved := 0
	if (Input.is_action_just_pressed("ui_right")
			or Input.is_action_just_pressed("p0_steer_right")):
		moved = 1
	elif (Input.is_action_just_pressed("ui_left")
			or Input.is_action_just_pressed("p0_steer_left")):
		moved = -1
	if moved != 0:
		select_sel = wrapi(select_sel + moved, 0, level_names.size())
		Audio.play("menu_move")
		_refresh_board()
	var filt := 0
	if Input.is_action_just_pressed("ui_down"):
		filt = 1
	elif Input.is_action_just_pressed("ui_up"):
		filt = -1
	if filt != 0:
		board_filter = wrapi(board_filter + filt, 0, Records.BUCKETS.size())
		Audio.play("menu_move")
		_refresh_board()
	if (Input.is_action_just_pressed("ui_cancel")
			or Input.is_action_just_pressed("ui_accept")):
		Audio.play("menu_move")
		_enter_menu()


func _refresh_board() -> void:
	var fname := String(level_paths[select_sel]).get_file()
	# Circuits are ranked on best lap, tours on total — a property of the
	# track, so the same board reads correctly whatever mode set the time.
	var metric := "BEST LAP" if int(level_laps[select_sel]) > 0 else "TOTAL"
	var bucket: String = Records.BUCKETS[board_filter]
	menu.show_board(String(level_names[select_sel]),
			Records.BUCKET_NAMES[board_filter], metric,
			Records.get_entries(fname, bucket), _racer_names())


## Map of profile stem -> display name, for rendering the racer column.
func _racer_names() -> Dictionary:
	var out: Dictionary = {}
	for prof in GameConfig.race.roster:
		out[_racer_stem(prof)] = String(prof.display_name)
	return out


## Pre-race: racers held on the grid, traffic ambling, big 3-2-1 center
## stage. RUNNING (and the race clock) begins on GO.
func _countdown_frame(dt: float) -> void:
	countdown_t -= dt
	_update_traffic(dt)
	_scroll_backgrounds(dt)
	Audio.update_engine(0.0, false)
	var whole := int(ceilf(countdown_t))
	if countdown_t <= 0.0:
		state = State.RUNNING
		for v in views:
			v.hud.set_message("")
			v.hud.set_flash("GO!")
		Audio.play("countdown_go")
	elif whole != _last_count:
		_last_count = whole
		for v in views:
			v.hud.set_message(str(whole))
		Audio.play("countdown_beep")


# === THE RACE FRAME ===

func _run_frame(dt: float) -> void:
	race_time += dt
	for v in views:
		v.hud.set_race_time(race_time)

	for i in range(players.size()):
		if finished[i]:
			_coast_player(i, dt, GameConfig.player.max_speed * 0.35)
			continue
		var p := players[i]
		var prev_z := p.position_z
		var crossed := p.update(dt, self)
		_sync_mirror(i)
		_check_player_checkpoint(i, prev_z)
		_per_player_effects(i, dt, prev_z)
		_check_collisions(i, prev_z, dt)
		_player_shunts(i, dt)
		if crossed:
			# Close the lap first: the crossing that ends the race is this
			# same branch, so the final lap is lost if captured any later.
			var lap_t := race_time - lap_start_time[i]
			lap_start_time[i] = race_time
			if lap_t > 0.0 and (best_lap[i] <= 0.0 or lap_t < best_lap[i]):
				best_lap[i] = lap_t
			laps[i] += 1
			if laps[i] >= total_laps():
				_on_player_finish(i)
			else:
				# Lap line: refill the section timer and mark the lap.
				if solo():
					_award_checkpoint_time()
				_award_checkpoint_boost(i)
				Audio.play("checkpoint")
				views[i].hud.set_flash("LAP %d / %d" % [laps[i] + 1, total_laps()])

	_update_traffic(dt)
	rivals.update(dt, self)
	if solo() and mode != Mode.TIME_TRIAL:
		for e in rivals.events:
			views[0].hud.set_flash(e)
	_update_ranks_and_bars()
	_update_pickup_respawns(dt)
	_scroll_backgrounds(dt)
	Audio.update_engine(players[0].speed / GameConfig.player.max_speed,
			absf(players[0].x) > 1.0, players[0].steer_dir)

	# Countdown timer, time-up, and the last-10 beeps are solo-only:
	# multiplayer is a pure race to the line.
	if solo():
		time_left -= dt
		var whole_seconds := int(ceilf(time_left))
		if whole_seconds <= 10 and whole_seconds >= 1 \
				and whole_seconds != _last_beep_second:
			_last_beep_second = whole_seconds
			Audio.play("time_warning")
		if not finished[0] and time_left <= 0.0:
			time_left = 0.0
			state = State.GAME_OVER
			views[0].hud.set_message("TIME UP — press ENTER for standings"
					if series != null else "TIME UP — press R to retry")
			Audio.play("game_over")
			return

	# Multiplayer stragglers: grace period after the first finish.
	if _finish_deadline > 0.0 and race_time >= _finish_deadline:
		for i in range(players.size()):
			if not finished[i]:
				_mark_finished(i, INF)
	if _finishers == players.size():
		_end_race()


func _per_player_effects(i: int, dt: float, prev_z: float) -> void:
	var p := players[i]
	var v: Dictionary = views[i]
	if p.slip > 0.9:
		Audio.play("slipstream", -4.0, 1.0, 1.5)
	if p.boosting and not _prev_boosting[i]:
		v.renderer.shake()
		Audio.play("boost", -3.0, 1.0, 0.3)
	_prev_boosting[i] = p.boosting
	v.hud.set_boost(p.boost / GameConfig.player.boost_capacity)
	if _prev_air[i] > 200.0 and p.air <= 0.5:
		Audio.play("land", -6.0)
	_prev_air[i] = p.air
	# Boost canisters: swept against the whole interval travelled this frame.
	# A canister is a point in z, and at boost speed the car covers 1.24
	# segments per frame — sampling only the segment you happen to be in at
	# the end of the frame is how they get driven straight through, and it
	# failed most often while boosting, which is exactly when you are farming
	# them.
	if p.air < 120.0:
		var track_len2 := track.track_length()
		var to_z2 := p.position_z + player_z()
		var travel2 := fposmod(p.position_z - prev_z, track_len2)
		if travel2 > track_len2 * 0.5:
			travel2 = 0.0
		var plen: float = Contact.length_of("player")
		for pseg in _segment_span(to_z2 - travel2, to_z2, Contact.PICKUP_LENGTH):
			for pu in pseg.pickups:
				if bool(pu.taken):
					continue
				if absf(float(pu.offset) - p.x) >= Contact.PICKUP_LATERAL:
					continue
				if not Contact.hit_span(to_z2 - travel2, to_z2, plen,
						float(pu.z), float(pu.z),
						Contact.PICKUP_LENGTH, track_len2):
					continue
				pu.taken = true
				pu.respawn_t = GameConfig.race.pickup_respawn
				p.boost = minf(p.boost + GameConfig.race.pickup_boost_amount,
						GameConfig.player.boost_capacity)
				Audio.play("pickup", -2.0)


func _update_pickup_respawns(dt: float) -> void:
	for pu in pickups:
		if bool(pu.taken):
			pu.respawn_t = float(pu.respawn_t) - dt
			if float(pu.respawn_t) <= 0.0:
				pu.taken = false


func _update_ranks_and_bars() -> void:
	var track_len := track.track_length()
	var circuit := level.laps > 0
	var rival_dots: Array = []
	for r in rivals.rivals:
		var def: Dictionary = SpriteCatalog.get_def(r.sprite)
		var rp: float = fposmod(float(r.z), track_len) / track_len if circuit \
				else minf(float(r.z) / track_len, 1.0)
		if bool(r.finished):
			rp = 1.0
		rival_dots.append({"p": rp, "color": def.get("map_color", Color.WHITE)})
	for i in range(views.size()):
		var pi: int = views[i].renderer.player_index
		var dots: Array = rival_dots.duplicate()
		for j in range(players.size()):
			if j == pi:
				continue
			var pdef: Dictionary = SpriteCatalog.get_def("player_%d" % j)
			var pp: float = minf(_effective_progress(j) / race_length(), 1.0)
			if circuit and not finished[j]:
				pp = players[j].position_z / track_len
			dots.append({"p": pp, "color": pdef.get("map_color", Color.WHITE)})
		views[i].hud.update_progress(players[pi].position_z / track_len, dots)
		if mode != Mode.TIME_TRIAL or not solo():
			views[i].hud.set_position_rank(_rank_of(pi), _total_racers())
		if level.laps > 0:
			views[i].hud.set_lap(mini(laps[pi] + 1, total_laps()), total_laps())


func _total_racers() -> int:
	return rivals.rivals.size() + players.size()


func _rank_of(i: int) -> int:
	var prog := _effective_progress(i)
	var rank := 1
	for r in rivals.rivals:
		if float(r.z) > prog:
			rank += 1
	for j in range(players.size()):
		if j != i and _effective_progress(j) > prog:
			rank += 1
	return rank


# === FINISHING ===

func _on_player_finish(i: int) -> void:
	_mark_finished(i, race_time)
	Audio.play("stage_clear")
	views[i].hud.set_flash("FINISHED %s!" % HudLayer.ordinal(_rank_of(i)))
	if _finish_deadline < 0.0 and players.size() > 1:
		_finish_deadline = race_time + MP_FINISH_GRACE
	if _finishers == players.size():
		_end_race()


func _mark_finished(i: int, t: float) -> void:
	if finished[i]:
		return
	finished[i] = true
	finish_time[i] = t
	finish_order[i] = _finishers
	_finishers += 1


## Race over. Collect any qualifying times first: if there are some, the
## initials screen runs BEFORE the results board, so the board stays the last
## thing on screen and its accept-to-continue behaviour is unchanged.
func _end_race() -> void:
	_record_rank = -1
	_pending_records = _collect_records()
	if not _pending_records.is_empty():
		state = State.INITIALS
		var prompts: Array = []
		for rec in _pending_records:
			prompts.append({"slot": rec.slot, "rank": rec.rank,
					"time": rec.t, "metric": rec.metric,
					"initials": _sticky_initials(int(rec.slot))})
		initials_entry.open(prompts)
		return
	_finish_stage_clear()


## Every human who FINISHED and set a top-10 time. A run that was abandoned,
## timed out, or missed the splitscreen grace deadline (finish_time == INF)
## sets nothing — being eliminated is no way to set a record.
func _collect_records() -> Array:
	var fname := String(level_paths[level_index]).get_file()
	var bucket := Records.bucket_for(mode == Mode.TIME_TRIAL, difficulty)
	var is_circuit: bool = level.laps > 0
	var out: Array = []
	for i in range(players.size()):
		if not finished[i] or is_inf(finish_time[i]):
			continue
		# Circuits are ranked on best lap, tours on total time — decided by
		# the track, not the mode, so a circuit Time Trial still logs a lap.
		var t: float = best_lap[i] if is_circuit else finish_time[i]
		if not Records.qualifies(fname, bucket, t):
			continue
		out.append({"slot": i, "t": t, "level": fname, "bucket": bucket,
				"metric": "BEST LAP" if is_circuit else "TOTAL",
				"racer": _racer_stem(_player_profile(i)), "rank": 0})
	# Rank each qualifying time against the stored board PLUS the better times
	# in this same batch, so a split-screen race that qualifies two players
	# shows #1 and #2 rather than two #1s.
	for rec in out:
		var ahead := 0
		for other in out:
			if other != rec and String(other.level) == String(rec.level) \
					and String(other.bucket) == String(rec.bucket) \
					and float(other.t) < float(rec.t):
				ahead += 1
		rec.rank = Records.projected_rank(String(rec.level), String(rec.bucket),
				float(rec.t), ahead)
	return out


## Initials confirmed for every qualifying time — commit them and continue to
## the results board. add_entry may still return -1 if an earlier write in
## this same batch pushed a later one off the board; that's correct.
func _initials_done(entered: Array) -> void:
	initials_entry.close()
	for k in range(_pending_records.size()):
		var rec: Dictionary = _pending_records[k]
		var text: String = String(entered[k]) if k < entered.size() else "AAA"
		var rank: int = Records.add_entry(String(rec.level), String(rec.bucket),
				{"t": float(rec.t), "racer": String(rec.racer), "initials": text})
		_set_sticky_initials(int(rec.slot), text)
		if int(rec.slot) == 0:
			_record_rank = rank
	Settings.save()
	_pending_records.clear()
	_finish_stage_clear()


func _sticky_initials(slot: int) -> String:
	var arr: Array = Settings.sticky_initials
	if slot < arr.size():
		return String(arr[slot])
	return "AAA"


func _set_sticky_initials(slot: int, text: String) -> void:
	var arr: Array = Settings.sticky_initials
	while arr.size() <= slot:
		arr.append("AAA")
	arr[slot] = text
	Settings.sticky_initials = arr


## Stable identifier for a racer profile: the .tres stem, so records survive
## roster reordering. Empty when no racer was chosen.
func _racer_stem(profile: RivalProfile) -> String:
	if profile == null:
		return ""
	var path := String(profile.resource_path)
	if path.is_empty():
		return String(profile.display_name).to_lower()
	return path.get_file().get_basename()


func _finish_stage_clear() -> void:
	state = State.STAGE_CLEAR
	var fname := String(level_paths[level_index]).get_file()
	var best_rank := _record_rank

	if solo() and mode == Mode.TIME_TRIAL:
		var bucket := Records.bucket_for(true, difficulty)
		var recs: Array = Records.get_entries(fname, bucket)
		var entries: Array = []
		for k in range(recs.size()):
			var e: Dictionary = recs[k]
			var is_you := (best_rank > 0 and k == best_rank - 1)
			entries.append({"name": String(e.get("initials", "---")),
					"time": float(e.get("t", 0.0)), "is_player": is_you})
		_board_title = "TIME TRIAL — %s" % HudLayer.format_time(finish_time[0])
		if best_rank > 0:
			_board_title += "  (BEST #%d)" % best_rank
		views[0].hud.show_leaderboard(entries, _board_title)
		return

	var entries := _merged_board()
	_view_titles.clear()
	for i in range(views.size()):
		var pi: int = views[i].renderer.player_index
		var rank := 1
		for k in range(entries.size()):
			if int(entries[k].get("pidx", -1)) == pi:
				rank = k + 1
				break
		var title := "FINISHED %s of %d" % [HudLayer.ordinal(rank), _total_racers()]
		if solo() and best_rank > 0:
			title += "  —  BEST #%d" % best_rank
		if i == 0:
			_board_title = title
		_view_titles.append(title)
		views[i].hud.show_leaderboard(entries, title)


## Merged results: players (by finish time; DNF ranked by progress at the
## deadline) + rivals (finished by time, still-racing in running order).
func _merged_board() -> Array:
	var done: Array = []
	var racing: Array = []
	for i in range(players.size()):
		# The racer you picked, not "YOU" — the whole point of Racer Select is
		# that you are driving as someone. Split-screen keeps the seat prefix
		# because the colour banding is keyed to it and two players may well
		# have picked the same racer.
		var label: String = _player_display_name(i)
		if not solo():
			label = "%s \u00b7 %s" % [PLAYER_LABELS[i], label]
		if finished[i] and finish_time[i] != INF:
			done.append({"name": label, "time": finish_time[i],
					"is_player": true, "pidx": i})
		else:
			racing.append({"name": label, "time": -1.0, "is_player": true,
					"pidx": i, "z": _effective_progress(i)})
	for r in rivals.rivals:
		if float(r.finish_time) >= 0.0:
			done.append({"name": r.name, "time": float(r.finish_time),
					"is_player": false})
		else:
			racing.append({"name": r.name, "time": -1.0, "is_player": false,
					"z": float(r.z)})
	done.sort_custom(func(a, b): return float(a.time) < float(b.time))
	racing.sort_custom(func(a, b): return float(a.z) > float(b.z))
	return done + racing


# === CHECKPOINTS ===

func _check_player_checkpoint(i: int, prev_z: float) -> void:
	if next_cp[i] >= total_cps():
		return
	# Only this lap's checkpoints are eligible (indices run through laps).
	if next_cp[i] / cp_zs.size() != laps[i]:
		return
	var cp_z := cp_zs[next_cp[i] % cp_zs.size()]
	var p := players[i]
	if prev_z < cp_z and p.position_z >= cp_z:
		var hud: HudLayer = views[i].hud
		if solo():
			_award_checkpoint_time()
		_award_checkpoint_boost(i)
		Audio.play("checkpoint")
		if mode == Mode.TIME_TRIAL and solo():
			hud.set_flash("CHECKPOINT")
			next_cp[i] += 1
			return
		var leader_t := -1.0
		if next_cp[i] < rivals.leader_cp_times.size():
			leader_t = rivals.leader_cp_times[next_cp[i]]
		var green := Color(0.35, 0.95, 0.4)
		var red := Color(0.95, 0.3, 0.25)
		if leader_t < 0.0 and mode != Mode.TIME_TRIAL:
			var eta: float = rivals.next_rival_eta(cp_progress_z(next_cp[i]))
			hud.set_flash("CHECKPOINT  -%s  (LEADER)"
					% HudLayer.format_time(eta), green)
		elif leader_t >= 0.0:
			var delta := race_time - leader_t
			var sign_str := "+" if delta >= 0.0 else "-"
			hud.set_flash("CHECKPOINT  %s%s"
					% [sign_str, HudLayer.format_time(absf(delta))],
					red if delta >= 0.0 else green)
		else:
			hud.set_flash("CHECKPOINT")
		next_cp[i] += 1


# === COASTING / BACKGROUND ===

func _coast_player(i: int, dt: float, target_speed: float) -> void:
	var p := players[i]
	p.speed = move_toward(p.speed, target_speed, GameConfig.player.max_speed * 0.5 * dt)
	var g_prev := p._sprite_ground(self)
	p.position_z = fposmod(p.position_z + p.speed * dt, track.track_length())
	p.step_vertical(dt, self, g_prev)
	p.steer_dir = 0.0
	p.bounce = 0.0
	p.x = move_toward(p.x, 0.0 if solo() else p.x, dt * 1.5)
	_sync_mirror(i)


func _scroll_backgrounds(dt: float) -> void:
	for v in views:
		var p: PlayerCar = players[v.renderer.player_index]
		var seg := find_segment(p.position_z)
		v.renderer.hill_offset += seg.curve \
				* (p.speed / GameConfig.player.max_speed) * dt * 120.0


# === TRAFFIC / AI STEERING / COLLISIONS ===

func _update_traffic(dt: float) -> void:
	var track_len := track.track_length()
	for car in cars:
		var old_seg := find_segment(car.z)
		car.offset = clampf(
				float(car.offset)
						+ _car_steer(car, old_seg) * GameConfig.race.traffic_dodge_rate * dt,
				-1.2, 1.2)
		var g_prev := ground_y(float(car.z))
		car.z = fposmod(car.z + car.speed * dt, track_len)
		_step_air(car, g_prev, dt)
		var new_seg := find_segment(car.z)
		if old_seg.index != new_seg.index:
			old_seg.cars.erase(car)
			new_seg.cars.append(car)


## Per-frame lateral steering for one NPC car. Scans ahead and dodges any
## slower car in the segment lists — traffic, rivals, and every player's
## mirror entity alike. AI is skipped for cars far from every player.
func _car_steer(car: Dictionary, car_seg: Dictionary,
		lookahead: int = AI_LOOKAHEAD) -> float:
	var seg_count := track.segments.size()
	var near_any := false
	for p in players:
		var pseg := find_segment(p.position_z)
		var rel: int = (int(car_seg.index) - int(pseg.index) + seg_count) % seg_count
		if rel <= GameConfig.camera.draw_distance:
			near_any = true
			break
	if not near_any:
		return 0.0

	var cfg: RaceSettings = GameConfig.race
	var car_w: float = Contact.width_of(car.sprite)
	var car_x: float = float(car.offset)
	for i in range(1, lookahead):
		var seg: Dictionary = track.segments[(int(car_seg.index) + i) % seg_count]
		for other in seg.cars:
			if other == car:
				continue
			# Gate on TIME TO CONTACT, not on "am I faster than that car".
			# The old test fired on any speed advantage anywhere in the 40
			# segment scan, and with form variance every rival is a hair
			# faster than somebody at all times — so on the grid, where the
			# pack is 2.5 segments apart and closing speeds are noise, every
			# car held a permanent dodge signal.
			var closing: float = float(car.speed) - float(other.speed)
			if closing <= 1.0:
				continue
			var ttc: float = float(i) * TrackBuilder.SEGMENT_LENGTH / closing
			if ttc > cfg.dodge_ttc:
				continue
			var other_x: float = float(other.offset)
			if not Contact.lateral(car_x, car_w, other_x,
					Contact.width_of(other.sprite), Contact.M_STEER):
				continue
			# Urgency in 0..1: 1 = contact imminent. Both callers scale their
			# lateral rate by this, so a distant threat gets a nudge and a
			# close one gets a full swerve.
			return _dodge_dir(car, car_x, other_x) \
					* clampf(1.0 - ttc / cfg.dodge_ttc, 0.0, 1.0)

	if float(car.offset) < -0.9:
		return 0.1
	if float(car.offset) > 0.9:
		return -0.1
	return 0.0


## Which way to go around `other`. Near a road edge the choice is forced;
## otherwise pass on the side you are already leaning.
static func _dodge_dir(car: Dictionary, car_x: float, other_x: float) -> float:
	if other_x > 0.5:
		return -1.0
	if other_x < -0.5:
		return 1.0
	if absf(car_x - other_x) > 0.02:
		return 1.0 if car_x > other_x else -1.0
	# Dead level. The old tiebreak compared positions, so two cars at the
	# SAME offset — which is precisely what the starting grid produces, whole
	# columns sharing an offset — both resolved to the same side, never
	# separated, and held the signal until the commitment flipped them the
	# other way. Break it on a stable per-car trait so pairs split instead.
	return 1.0 if int(car.get("tiebreak", 0)) % 2 == 0 else -1.0


## Contact FROM others — the missing half of collisions. Rear shunts: a
## faster car slamming into your tail throws you forward (and costs them).
## Side-swipes: near-pace lateral contact shoves both cars apart with a
## little speed scrub. Works against traffic, rivals, and other players
## (pushes on a mirror entity route to the real player).
func _player_shunts(i: int, dt: float) -> void:
	_bump_cd[i] = maxf(0.0, _bump_cd[i] - dt)
	var p := players[i]
	if p.air > 250.0:
		return
	var track_len := track.track_length()
	var pw: float = SpriteCatalog.get_def("player").world_w / RoadRenderer.ROAD_WIDTH
	var pz := fposmod(p.position_z + player_z(), track_len)
	# The dz windows below are the tuned feel and are left alone. What changes
	# is the SCAN: a fixed -1/0/+1 segment sweep is only wide enough at low
	# speed, so the reach is derived from the windows themselves.
	for seg in _segment_span(pz - 600.0, pz + 260.0, Contact.CAR_LENGTH):
		for car in seg.cars:
			if int(car.get("pidx", -1)) == i:
				continue
			var dz := fposmod(float(car.z) - pz + track_len * 0.5, track_len) \
					- track_len * 0.5
			var cw: float = SpriteCatalog.get_def(car.sprite).world_w \
					/ RoadRenderer.ROAD_WIDTH
			if not Contact.lateral(p.x, pw, float(car.offset), cw, Contact.M_SIDE):
				continue
			if dz < -60.0 and dz > -600.0 and float(car.speed) > p.speed * 1.02:
				# Rear shunt: they hit you.
				p.speed += (float(car.speed) - p.speed) * 0.6
				car.speed = float(car.speed) * 0.8
				p.bounce = 6.0
				if _bump_cd[i] <= 0.0:
					Audio.play("bump", -2.0)
					_bump_cd[i] = 0.4
			elif absf(dz) <= 260.0 and absf(float(car.speed) - p.speed) \
					< GameConfig.player.max_speed * 0.15:
				# Side-swipe: push apart, both scrub.
				var dir := signf(p.x - float(car.offset))
				if dir == 0.0:
					dir = 1.0
				p.x += dir * 1.2 * dt
				p.speed *= 1.0 - 0.25 * dt
				var pj := int(car.get("pidx", -1))
				if pj >= 0:
					players[pj].x -= dir * 1.2 * dt
					players[pj].speed *= 1.0 - 0.25 * dt
				else:
					car.offset = clampf(float(car.offset) - dir * 1.2 * dt, -1.2, 1.2)
					car.speed = float(car.speed) * (1.0 - 0.25 * dt)
				if _bump_cd[i] <= 0.0:
					Audio.play("bump", -6.0, 1.0, 0.25)
					_bump_cd[i] = 0.35


## Every segment the span [z0, z1] touches, padded either side. Collision and
## pickup scans use this instead of a single find_segment(): at racing speed a
## car crosses a whole segment per frame, so "the segment I am in right now"
## silently skips whatever was in the one before it.
func _segment_span(z0: float, z1: float, pad: float) -> Array:
	var seg_count := track.segments.size()
	var track_len := track.track_length()
	var lo := minf(z0, z1) - pad
	var reach := absf(z1 - z0) + pad * 2.0
	var span := mini(int(ceil(reach / TrackBuilder.SEGMENT_LENGTH)) + 1, 12)
	var first := int(floor(fposmod(lo, track_len) / TrackBuilder.SEGMENT_LENGTH))
	var out: Array = []
	for k in range(span):
		out.append(track.segments[(first + k) % seg_count])
	return out


## Hard contact for one player over the frame it just travelled. `prev_z` is
## the position before the update, so the whole swept interval is tested
## rather than the end point alone.
func _check_collisions(i: int, prev_z: float, dt: float) -> void:
	var p := players[i]
	if p.air > 250.0:
		return
	var track_len := track.track_length()
	var to_z := p.position_z + player_z()
	var travel := fposmod(p.position_z - prev_z, track_len)
	if travel > track_len * 0.5:
		travel = 0.0   # wrapped backwards (a shunt pushback), not real travel
	var from_z := to_z - travel
	var player_w: float = Contact.width_of("player")
	var player_l: float = Contact.length_of("player")
	var pad: float = Contact.CAR_LENGTH

	if absf(p.x) > 0.8:
		for seg in _segment_span(from_z, to_z, pad):
			var crashed := false
			for spr in seg.sprites:
				var def: Dictionary = SpriteCatalog.get_def(spr.name)
				if not def.collidable:
					continue
				if not Contact.lateral(p.x, player_w, spr.offset,
						float(spr.get("hit_w", def.world_w)) / RoadRenderer.ROAD_WIDTH,
						Contact.M_SCENERY):
					continue
				# Scenery is static, so its travel is zero.
				if not Contact.hit_span(from_z, to_z, player_l,
						float(spr.z), float(spr.z),
						Contact.length_of(spr.name), track_len):
					continue
				p.speed = GameConfig.player.max_speed \
						* GameConfig.difficulty.crash_speed_keep
				Audio.play("crash", 0.0, 1.0, 0.5)
				crashed = true
				break
			if crashed:
				break

	# Rear-ending anything slower — traffic, rivals, or another player's
	# mirror — slams your speed and pushes you back behind it.
	# NOTE: cars have not moved yet this frame (players update first), so
	# car.z is their start-of-frame position and car.speed * dt is their
	# travel over the same interval the player just covered.
	var hit_car = null
	var best_dz := INF
	for seg in _segment_span(from_z, to_z, pad):
		for car in seg.cars:
			if int(car.get("pidx", -1)) == i:
				continue   # your own mirror
			if p.speed <= car.speed:
				continue
			if not Contact.lateral(p.x, player_w, car.offset,
					Contact.width_of(car.sprite), Contact.M_REAR):
				continue
			if not Contact.hit_span(from_z, to_z, player_l, float(car.z),
					float(car.z) + float(car.speed) * dt,
					Contact.length_of(car.sprite), track_len):
				continue
			# A span can hold several candidates; take the one actually hit
			# first, which is the nearest ahead.
			var dz: float = Contact.signed_dz(float(car.z), to_z, track_len)
			if dz < best_dz:
				best_dz = dz
				hit_car = car
	if hit_car != null:
		p.speed = hit_car.speed * (hit_car.speed / maxf(p.speed, 1.0))
		p.position_z = fposmod(hit_car.z - player_z(), track_len)
		Audio.play("bump", 0.0, 1.0, 0.3)


## Kept as a thin alias: the lateral test now lives in Contact alongside the
## longitudinal one, so the two halves of "are these touching" stay together.
static func _overlap(x1: float, w1: float, x2: float, w2: float, percent: float = 1.0) -> bool:
	return Contact.lateral(x1, w1, x2, w2, percent)
