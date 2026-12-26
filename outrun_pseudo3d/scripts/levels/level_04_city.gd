extends TrackLevel
## STAGE 4 — Neon City.
## Flat, fast, and tight: hard 90-ish corners between straights, heavy
## traffic, skyline both sides, synthwave dusk palette.


func _init() -> void:
	level_name = "STAGE 4 — NEON CITY"
	time_limit = 100.0
	traffic_count = 120
	checkpoint_count = 3   # short track: fewer, longer sections (avoids constant countdown)
	music = "music_city"
	look = load("res://resources/looks/neon_city.tres")
	# The rest of the palette comes from the look.
	theme.merge({
		"start": Color(0.9, 0.9, 0.95),
		"finish": Color(0.06, 0.06, 0.1),
	}, true)


func build(b: TrackBuilder) -> void:
	var R := TrackBuilder.ROAD
	# Street grid: straights are braking zones, corners are walls.

	b.add_straight(R.LENGTH.SHORT)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_straight(R.LENGTH.LONG)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_straight(R.LENGTH.LONG)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.MEDIUM)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM)
	b.add_straight(R.LENGTH.LONG)
	b.add_curve(R.LENGTH.SHORT, -R.CURVE.HARD)
	b.add_straight(R.LENGTH.LONG)

	SceneryScatter.plant(b, look, "stage_04")
