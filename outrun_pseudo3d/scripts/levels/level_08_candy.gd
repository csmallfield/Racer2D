extends TrackLevel
## STAGE 8 — Sugar Rush.
## Over the top: cotton-candy sky, mint frosting fields, a lavender taffy
## road with candy-stripe edges, giant lollipops lining every curve, and
## bouncy rolling hills the whole way. Sincerely ridiculous.


func _init() -> void:
	level_name = "STAGE 8 — SUGAR RUSH"
	time_limit = 260.0
	traffic_count = 72
	music = "music_candy"
	look = load("res://resources/looks/candy.tres")


func build(b: TrackBuilder) -> void:
	var R := TrackBuilder.ROAD
	# Bouncy everywhere, sweeping and relentlessly cheerful.

	b.add_straight(R.LENGTH.SHORT)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, R.HILL.MEDIUM)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.LONG, R.CURVE.EASY, R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_hill(R.LENGTH.SHORT, R.HILL.HIGH)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.HIGH)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_low_rolling_hills()
	b.add_s_curves()
	b.add_curve(R.LENGTH.LONG, R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY, R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_low_rolling_hills()
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.EASY, R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_s_curves()
	b.add_curve(R.LENGTH.LONG, R.CURVE.MEDIUM, -R.HILL.LOW)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_low_rolling_hills()
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, R.HILL.MEDIUM)
	b.add_low_rolling_hills()
	b.add_hill(R.LENGTH.SHORT, R.HILL.HIGH)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.HIGH)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.LONG, R.CURVE.EASY, R.HILL.LOW)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, R.HILL.MEDIUM)
	b.add_hill(R.LENGTH.SHORT, -R.HILL.MEDIUM)
	b.add_low_rolling_hills()
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.LONG, R.CURVE.EASY, R.HILL.LOW)
	b.add_downhill_to_end()

	SceneryScatter.plant(b, look, "stage_08")
