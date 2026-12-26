extends TrackLevel
## STAGE 7 — Hollow Ridge.
## Creepy: a blood moon over near-black hills, dense murky fog, dead trees
## clawing at the road, jack-o'-lanterns glowing on the verges. Twisty and
## mean — the fog hides the corners until they're on you.


func _init() -> void:
	level_name = "STAGE 7 — HOLLOW RIDGE"
	time_limit = 260.0
	traffic_count = 36
	music = "music_halloween"
	look = load("res://resources/looks/hollow.tres")


func build(b: TrackBuilder) -> void:
	var R := TrackBuilder.ROAD
	# Writhing, never straight for long; corners materialize from the murk.

	b.add_straight(R.LENGTH.SHORT)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_s_curves()
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY, R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_low_rolling_hills()
	b.add_s_curves()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM, -R.HILL.MEDIUM)
	b.add_s_curves()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD, R.HILL.LOW)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD, R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, R.HILL.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD, R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_s_curves()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD, R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_s_curves()
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_low_rolling_hills()
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY, R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_s_curves()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM, -R.HILL.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, R.HILL.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_low_rolling_hills()
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_s_curves()
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY, R.HILL.LOW)
	b.add_downhill_to_end()

	SceneryScatter.plant(b, look, "stage_07")
