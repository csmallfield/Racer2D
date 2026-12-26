extends TrackLevel
## STAGE 2 — Desert Pass.
## Harder: sharper curves, bigger elevation swings, more traffic, dusk palette.


func _init() -> void:
	level_name = "STAGE 2 — DESERT PASS"
	time_limit = 325.0
	traffic_count = 96
	music = "music_desert"
	look = load("res://resources/looks/desert.tres")
	# The rest of the palette comes from the look.
	theme.merge({
		"start": Color(0.95, 0.92, 0.85),
		"finish": Color(0.1, 0.08, 0.06),
	}, true)


func build(b: TrackBuilder) -> void:
	var R := TrackBuilder.ROAD
	# Mean and abrupt: hard flicks off straights, big dune crests.

	b.add_straight(R.LENGTH.SHORT)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.HIGH)
	b.add_s_curves()
	b.add_hill(R.LENGTH.SHORT, R.HILL.MEDIUM)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM, -R.HILL.MEDIUM)
	b.add_low_rolling_hills()
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_hill(R.LENGTH.LONG, R.HILL.HIGH)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.HIGH)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_straight(R.LENGTH.SHORT)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD, R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.HARD, -R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, R.HILL.MEDIUM)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.HIGH)
	b.add_s_curves()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM, -R.HILL.MEDIUM)
	b.add_low_rolling_hills()
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_hill(R.LENGTH.LONG, R.HILL.HIGH)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.HIGH)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD, R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.HARD, -R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_straight(R.LENGTH.SHORT)
	b.add_hill(R.LENGTH.LONG, R.HILL.HIGH)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.HIGH)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM, -R.HILL.MEDIUM)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_straight(R.LENGTH.SHORT)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD, R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.HARD, -R.HILL.LOW)
	b.add_s_curves()
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.HIGH)
	b.add_hill(R.LENGTH.SHORT, R.HILL.MEDIUM)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD, R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.HARD, -R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, R.HILL.MEDIUM)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM, -R.HILL.MEDIUM)
	b.add_low_rolling_hills()
	b.add_s_curves()
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.HIGH)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_straight(R.LENGTH.SHORT)
	b.add_hill(R.LENGTH.LONG, R.HILL.HIGH)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.HIGH)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_s_curves()
	b.add_hill(R.LENGTH.LONG, R.HILL.HIGH)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.HIGH)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.HIGH)
	b.add_hill(R.LENGTH.SHORT, R.HILL.MEDIUM)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD, R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.HARD, -R.HILL.LOW)
	b.add_downhill_to_end()

	SceneryScatter.plant(b, look, "stage_02")
