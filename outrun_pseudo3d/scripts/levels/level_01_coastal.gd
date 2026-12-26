extends TrackLevel
## STAGE 1 — Coastal Run.
## A gentle opener: rolling hills, S-curves, one big climb, palm-lined road.
## This file doubles as the reference example for the level authoring API.


func _init() -> void:
	level_name = "STAGE 1 — COASTAL RUN"
	time_limit = 255.0
	traffic_count = 72
	music = "music_coastal"
	look = load("res://resources/looks/coastal.tres")
	# The rest of the palette comes from the look.
	theme.merge({
		"start": Color(0.95, 0.95, 0.95),
		"finish": Color(0.08, 0.08, 0.08),
	}, true)


func build(b: TrackBuilder) -> void:
	var R := TrackBuilder.ROAD
	# Breezy, rolling, v25 rhythm x4: short punchy events, never a grind.

	b.add_straight(R.LENGTH.SHORT)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY, -R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_curve(R.LENGTH.LONG, R.CURVE.EASY)
	b.add_straight(R.LENGTH.SHORT)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_s_curves()
	b.add_hill(R.LENGTH.SHORT, R.HILL.HIGH)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.HIGH)
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.HIGH)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_s_curves()
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.HIGH)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, R.HILL.HIGH)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.HIGH)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY, -R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_curve(R.LENGTH.LONG, R.CURVE.EASY)
	b.add_straight(R.LENGTH.SHORT)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_curve(R.LENGTH.LONG, R.CURVE.EASY)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY, -R.HILL.LOW)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.HIGH)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_hill(R.LENGTH.SHORT, R.HILL.HIGH)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.HIGH)
	b.add_s_curves()
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.HIGH)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_downhill_to_end()

	SceneryScatter.plant(b, look, "stage_01")
