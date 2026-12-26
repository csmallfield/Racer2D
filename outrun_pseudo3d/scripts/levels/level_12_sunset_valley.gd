extends TrackLevel
## STAGE 12 — SUNSET VALLEY.
## Reference example for a stage that changes along the way: three looks
## blended by track position (see LookTimeline). Each driver sees the light for
## where THEY are, so in split screen the leader reaches the sunset first.


func _init() -> void:
	level_name = "STAGE 12 — SUNSET VALLEY"
	time_limit = 110.0
	traffic_count = 80
	checkpoint_count = 3   # short track: fewer, longer sections (avoids constant countdown)
	music = "music_jungle"
	look = load("res://resources/looks/valley_dry.tres")


func build(b: TrackBuilder) -> void:
	var R := TrackBuilder.ROAD

	# A flowing valley run — punchy v25 rhythm, nothing that grinds.
	b.add_straight(R.LENGTH.SHORT)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, R.HILL.HIGH)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_s_curves()
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM, R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_hill(R.LENGTH.MEDIUM, R.HILL.HIGH)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY)
	b.add_s_curves()
	b.add_curve(R.LENGTH.LONG, R.CURVE.EASY, R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM)
	b.add_downhill_to_end()

	# The day passes: dry noon, greening a quarter of the way in, then sunset
	# through the final third.
	var n := b.segments.size()
	look_keyframes = [
		{"to": load("res://resources/looks/valley_lush.tres"),
				"start": int(n * 0.22), "over": int(n * 0.14)},
		{"to": load("res://resources/looks/valley_dusk.tres"),
				"start": int(n * 0.55), "over": int(n * 0.24)},
	]

	SceneryScatter.plant(b, look, "stage_12")
