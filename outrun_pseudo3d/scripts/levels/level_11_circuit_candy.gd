extends TrackLevel
## CIRCUIT 3 — Sugar Ring. Candy theme, left-biased with bouncy hills: a
## rolling frosted speedway ringed by lollipops.


func _init() -> void:
	level_name = "CIRCUIT 3 — SUGAR RING"
	time_limit = 80.0          # per lap
	laps = 3
	checkpoint_count = 2
	traffic_count = 18
	music = "music_candy"
	look = load("res://resources/looks/sugar_ring.tres")


func build(b: TrackBuilder) -> void:
	var R := TrackBuilder.ROAD
	# Left-biased, bouncy frosted speedway.

	b.add_straight(R.LENGTH.SHORT)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY, R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.EASY, R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY, R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_downhill_to_end(25)

	SceneryScatter.plant(b, look, "circuit_03")
