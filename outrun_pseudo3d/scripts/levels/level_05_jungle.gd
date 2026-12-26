extends TrackLevel
## STAGE 5 — Jungle Run.
## Winding and claustrophobic: relentless medium curves over rolling
## ground, dense canopy walls, thick green haze. Few straights — rhythm
## is everything.


func _init() -> void:
	level_name = "STAGE 5 — JUNGLE RUN"
	time_limit = 320.0
	traffic_count = 60
	music = "music_jungle"
	look = load("res://resources/looks/jungle.tres")


func build(b: TrackBuilder) -> void:
	var R := TrackBuilder.ROAD
	# Winding and hilly, almost no rest.

	b.add_straight(R.LENGTH.SHORT)
	b.add_s_curves()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.HIGH)
	b.add_s_curves()
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, R.HILL.HIGH)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD, -R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, R.HILL.MEDIUM)
	b.add_s_curves()
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD, R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD, -R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_hill(R.LENGTH.SHORT, R.HILL.HIGH)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_s_curves()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, R.HILL.MEDIUM)
	b.add_s_curves()
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD, R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.HIGH)
	b.add_s_curves()
	b.add_s_curves()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, R.HILL.MEDIUM)
	b.add_s_curves()
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD, R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, R.HILL.HIGH)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.HIGH)
	b.add_s_curves()
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD, -R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_downhill_to_end()

	SceneryScatter.plant(b, look, "stage_05")
