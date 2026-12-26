extends TrackLevel
## CIRCUIT 2 — Neon Loop. City theme, right-biased: a tight counter-clockwise
## street circuit — hard rights between skyline walls, flat and fast.


func _init() -> void:
	level_name = "CIRCUIT 2 — NEON LOOP"
	time_limit = 85.0          # per lap
	laps = 3
	checkpoint_count = 2
	traffic_count = 27
	music = "music_city"
	look = load("res://resources/looks/neon_loop.tres")


func build(b: TrackBuilder) -> void:
	var R := TrackBuilder.ROAD
	# Right-biased street circuit: hard rights between the walls.

	b.add_straight(R.LENGTH.SHORT)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM)
	b.add_downhill_to_end(25)

	SceneryScatter.plant(b, look, "circuit_02")
