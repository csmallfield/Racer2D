extends TrackLevel
## STAGE 6 — Rocky Mountains.
## Twice the altitude of anything else: monster climbs into sharp crests
## that launch a fast car clean off the road, plunging descents, sweeping
## high passes. Light traffic — the mountain is the opponent.


func _init() -> void:
	level_name = "STAGE 6 — ROCKY MOUNTAINS"
	time_limit = 210.0
	traffic_count = 48
	music = "music_mountain"
	look = load("res://resources/looks/mountains.tres")


func build(b: TrackBuilder) -> void:
	var R := TrackBuilder.ROAD
	# Hill values are 2x the presets (LOW/MEDIUM/HIGH = 20/40/60):
	# 40/80/120 keeps crests genuinely ballistic. Short punchy climbs and
	# crest jumps, a long monster now and then, straights before the drops.

	b.add_straight(R.LENGTH.SHORT)
	# --- Demo tunnel: a climbing bore drilled through the first ridge. ---
	# mark_tunnel is a pure attribute pass, so it roofs whatever road shape is
	# underneath — here a LONG uphill, proving the ceiling tracks elevation.
	var tun_start := b.segments.size()
	b.add_hill(R.LENGTH.LONG, 120)
	#b.mark_tunnel(tun_start, b.segments.size(), 2500.0)   # tight bore, soft mouths
	b.add_hill(R.LENGTH.SHORT, -60)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD, -40)
	b.add_straight(R.LENGTH.SHORT)
	b.add_low_rolling_hills()
	b.add_hill(R.LENGTH.SHORT, 80)
	b.add_hill(R.LENGTH.SHORT, -80)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_hill(R.LENGTH.MEDIUM, 80)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, 40)
	b.add_hill(R.LENGTH.SHORT, 60)
	b.add_hill(R.LENGTH.MEDIUM, -120)
	b.add_hill(R.LENGTH.MEDIUM, 100)
	b.add_hill(R.LENGTH.SHORT, -100)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, 40)
	b.add_hill(R.LENGTH.SHORT, 60)
	b.add_hill(R.LENGTH.MEDIUM, -120)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, 40)
	b.add_straight(R.LENGTH.SHORT)
	b.add_hill(R.LENGTH.SHORT, 60)
	b.add_hill(R.LENGTH.MEDIUM, -120)
	b.add_hill(R.LENGTH.LONG, 120)
	b.add_hill(R.LENGTH.SHORT, -60)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD, -40)
	b.add_hill(R.LENGTH.MEDIUM, 100)
	b.add_hill(R.LENGTH.SHORT, -100)
	b.add_straight(R.LENGTH.SHORT)
	b.add_low_rolling_hills()
	b.add_hill(R.LENGTH.MEDIUM, 80)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, 40)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, 40)
	b.add_hill(R.LENGTH.SHORT, 60)
	b.add_hill(R.LENGTH.MEDIUM, -120)
	b.add_hill(R.LENGTH.SHORT, 80)
	b.add_hill(R.LENGTH.SHORT, -80)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, 40)
	b.add_straight(R.LENGTH.SHORT)
	b.add_hill(R.LENGTH.MEDIUM, 100)
	b.add_hill(R.LENGTH.SHORT, -100)
	b.add_hill(R.LENGTH.LONG, 120)
	b.add_hill(R.LENGTH.SHORT, -60)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.HARD, -40)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, 40)
	b.add_hill(R.LENGTH.SHORT, 60)
	b.add_hill(R.LENGTH.MEDIUM, -120)
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, 40)
	b.add_straight(R.LENGTH.SHORT)
	b.add_hill(R.LENGTH.SHORT, 60)
	b.add_hill(R.LENGTH.MEDIUM, -120)
	b.add_straight(R.LENGTH.SHORT)
	b.add_low_rolling_hills()
	b.add_hill(R.LENGTH.SHORT, 80)
	b.add_hill(R.LENGTH.SHORT, -80)
	b.add_straight(R.LENGTH.SHORT)
	b.add_curve(R.LENGTH.SHORT, R.CURVE.HARD)
	b.add_hill(R.LENGTH.MEDIUM, 80)
	b.add_curve(R.LENGTH.MEDIUM, R.CURVE.EASY, 40)
	b.add_hill(R.LENGTH.SHORT, 60)
	b.add_hill(R.LENGTH.MEDIUM, -120)
	b.add_straight(R.LENGTH.SHORT)
	b.add_low_rolling_hills()
	b.add_curve(R.LENGTH.MEDIUM, -R.CURVE.MEDIUM, 40)
	b.add_straight(R.LENGTH.SHORT)
	b.add_downhill_to_end()

	# Boost canisters rewarding the brave lines: one at the base of the
	# monster climb, one floating over the sharp-crest jump.
	b.add_boost_pickup(int(b.segments.size() * 0.52), 0.0)
	b.add_boost_pickup(int(b.segments.size() * 0.28), -0.5)
	b.add_boost_pickup(int(b.segments.size() * 0.8), 0.5)

	SceneryScatter.plant(b, look, "stage_06")
