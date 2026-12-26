extends TrackLevel
## STAGE 3 — Night Ridge.
## Dark palette, long sweepers, big climbs, and a hard corner near the end.
## Long sweepers, big climbs, and a hard corner near the end.


func _init() -> void:
	level_name = "STAGE 3 — NIGHT RIDGE"
	time_limit = 255.0
	traffic_count = 84
	music = "music_night"
	look = load("res://resources/looks/night.tres")


func build(b: TrackBuilder) -> void:
	var R := TrackBuilder.ROAD
	# Fast and flowing; the fog owns the next apex.

	b.add_straight(R.LENGTH.SHORT)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, R.HILL.LOW)
	b.add_s_curves()
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.LONG, -R.CURVE.EASY, -R.HILL.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD)
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.HIGH)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_curve(R.LENGTH.LONG, R.CURVE.EASY, R.HILL.MEDIUM)
	b.add_s_curves()
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, R.HILL.LOW)
	b.add_s_curves()
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD)
	b.add_curve(R.LENGTH.LONG, -R.CURVE.EASY, -R.HILL.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.HIGH)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_curve(R.LENGTH.LONG, R.CURVE.EASY, R.HILL.MEDIUM)
	b.add_s_curves()
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_low_rolling_hills()
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.HIGH)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, R.HILL.LOW)
	b.add_curve(R.LENGTH.LONG, R.CURVE.EASY, R.HILL.MEDIUM)
	b.add_s_curves()
	b.add_downhill_to_end()

	SceneryScatter.plant(b, look, "stage_03")
