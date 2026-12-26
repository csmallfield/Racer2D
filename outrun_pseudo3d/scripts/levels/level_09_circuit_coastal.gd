extends TrackLevel
## CIRCUIT 1 — Seaside Ring. Coastal theme, left-biased: a fast clockwise
## bowl of long left sweepers with one right kink and a rolling back stretch.


func _init() -> void:
	level_name = "CIRCUIT 1 — SEASIDE RING"
	time_limit = 80.0          # per lap
	laps = 3
	checkpoint_count = 2
	traffic_count = 21
	music = "music_coastal"
	look = load("res://resources/looks/seaside.tres")


func build(b: TrackBuilder) -> void:
	var R := TrackBuilder.ROAD
	# Left-biased ring: fast bowl of left sweepers, one right kink.

	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY, R.HILL.LOW)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_curve(R.LENGTH.LONG, -R.CURVE.EASY)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY, R.HILL.LOW)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.LONG, -R.CURVE.EASY)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY, R.HILL.LOW)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_downhill_to_end(25)

	SceneryScatter.plant(b, look, "circuit_01")
