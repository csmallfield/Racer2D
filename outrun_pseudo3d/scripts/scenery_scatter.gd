class_name SceneryScatter
extends RefCounted
## Seeded roadside planting. Call from a level's build() once the road is laid:
##
##     SceneryScatter.plant(b, look, "stage_01")
##
## Props are dealt into lateral bands: near (reachable), mid, and far, where
## density falls off as 1/distance so the ground stays dressed out to the
## frame edge. At 100 segments ahead the frame is about 12 half-road-widths
## wide each way; the old scatter stopped at 3.6.
##
## Only solid props within reach go in segment.sprites, which is what the
## collision scan walks. Everything else goes in segment.decor, so wide,
## dense scenery costs the physics nothing.

const REACH := 3.0           # cars are clamped to |x| <= 2.5
const KERB := 1.12           # nothing overhangs the rumble strip
const MID_FROM := 3.6
const MID_TO := 11.0
const FAR_FROM := 9.0
const FAR_TO := 34.0
const FIRST_SEGMENT := 14    # keep the grid clear
const TALL := 900.0          # props lower than this never hide the road

var _segments: Array
var _rng := RandomNumberGenerator.new()
var _noise := FastNoiseLite.new()
var _sea := 0.0
var _bags := {}
var _last_dealt := {}
# Running sums of curvature, so "where is the road m segments past c" is a
# subtraction instead of a walk. See _hides_road().
var _bend := PackedFloat64Array()
var _drift := PackedFloat64Array()


static func plant(b: TrackBuilder, look: StageLook, seed_text: String) -> void:
	var s := SceneryScatter.new()
	s._segments = b.segments
	s._sea = look.sea_from
	# Seeded per stage: the same trees every run, so a time-trial record is
	# always set on the same track.
	s._rng.seed = hash(seed_text)
	s._noise.seed = int(hash(seed_text) & 0x7fffffff)
	s._noise.frequency = 0.012
	s._measure_road()
	s._run(SceneryBiomes.ALL[look.biome])


func _run(bio: Dictionary) -> void:
	var n := _segments.size()
	var open: float = bio.clearings
	var verge: Array = bio.get("near_offset", [1.75, 2.7])
	for row in bio.get("rows", []):
		var i := FIRST_SEGMENT + _rng.randi_range(0, 4)
		var last := {}
		while i < n:
			# Gaps now and then, so an avenue does not run the whole stage. A
			# wired row has none: a gap would leave cable ending in mid-air.
			if row.has("wired"):
				var pole := _put(row.sprite, i, float(row.side) * float(row.offset), 1.0)
				if not pole.is_empty():
					pole["wired"] = false        # true once there is a next pole to reach
					if not last.is_empty():
						last["wired"] = true
				last = pole
			elif _noise.get_noise_2d(i * 0.6, float(row.side) * 40.0) > -0.22:
				_put(row.sprite, i, float(row.side) * float(row.offset), 1.0)
			i += int(row.every)

	if _sea > 0.0:
		var i := FIRST_SEGMENT
		while i < n:
			_put(_any(bio.seaside), i, _rng.randf_range(1.5, _sea - 0.45))
			if _rng.randf() < 0.22:
				_put("sailboat", i, _rng.randf_range(_sea + 3.0, 26.0))
			i += _rng.randi_range(5, 14)

	for side: float in [-1.0, 1.0]:
		var i := FIRST_SEGMENT
		while i < n:
			if _noise.get_noise_2d(i, side * 500.0) > open - 0.1:
				_community(_weighted(bio.near), i, side, _rng.randf_range(verge[0], verge[1]), 0.6)
			i += _rng.randi_range(bio.near_gap[0], bio.near_gap[1])

		i = FIRST_SEGMENT
		while i < n:
			var off := _rng.randf_range(MID_FROM, MID_TO)
			if _noise.get_noise_2d(i, side * (900.0 + off * 6.0)) > open:
				_community(_weighted(bio.mid), i, side, off, 1.5)
			i += _rng.randi_range(4, 9)

		i = FIRST_SEGMENT
		while i < n:
			_put(_weighted(bio.far).anchor, i,
					side * FAR_FROM * pow(FAR_TO / FAR_FROM, _rng.randf()))
			i += _rng.randi_range(2, 5)

		i = FIRST_SEGMENT
		while i < n and not bio.verge.is_empty():
			if _noise.get_noise_2d(i * 3.0, side * 77.0) > -0.15:
				_put(_any(bio.verge), i, side * _rng.randf_range(1.35, 3.4))
			i += _rng.randi_range(2, 5)

		i = FIRST_SEGMENT + 40
		while i < n and bio.has("landmarks"):
			_put(_any(bio.landmarks), i, side * _rng.randf_range(20.0, 44.0))
			i += _rng.randi_range(35, 90)


## An anchor (or a few) with its companions scattered around it.
func _community(c: Dictionary, seg: int, side: float, off: float, spread: float) -> void:
	_put(c.anchor, seg, side * off)
	for k in range(_rng.randi_range(1, int(c.count)) - 1):
		_put(c.anchor, seg + _rng.randi_range(-5, 5),
				side * maxf(off + _rng.randfn(0.0, spread), 1.6))
	var friends: Dictionary = c.get("with", {})
	for sprite: String in friends:
		for k in range(_rng.randi_range(0, int(friends[sprite]))):
			_put(sprite, seg + _rng.randi_range(-3, 3),
					side * maxf(off + _rng.randfn(0.0, spread), 1.35))


## Returns the planted entry, or {} if nothing may stand there.
func _put(sprite: String, seg: int, offset: float, size := 0.0) -> Dictionary:
	if seg < 1 or seg >= _segments.size() or _segments[seg].tunnel:
		return {}
	if sprite.begins_with("@"):
		sprite = _deal(sprite)
	if _sea > 0.0 and offset > _sea - 0.35 and sprite != "sailboat":
		return {}
	var def := SpriteCatalog.get_def(sprite)
	if size <= 0.0:
		size = _rng.randf_range(0.82, 1.2)
	var half: float = def.world_w * size * 0.5 / RoadRenderer.ROAD_WIDTH
	if absf(offset) - half < KERB:
		offset = signf(offset) * (KERB + half)
	if def.world_h * size > TALL and absf(offset) > 1.8 and _hides_road(seg, offset, half):
		return {}
	var facing: String = def.get("flip", "")
	var entry := {
		"name": sprite, "def": def, "offset": offset, "size": size,
		"flip": offset > 0.0 if facing == "road" else (facing == "any" and _rng.randf() < 0.5),
		"z": (float(seg) + _rng.randf()) * TrackBuilder.SEGMENT_LENGTH,
		"hit_w": float(def.get("hit_w", def.world_w)) * size,
	}
	if def.collidable and absf(offset) - half < REACH:
		_segments[seg].sprites.append(entry)
	else:
		_segments[seg].decor.append(entry)
	return entry


# === SIGHTLINES ===

func _measure_road() -> void:
	_bend.resize(_segments.size() + 1)
	_drift.resize(_segments.size() + 1)
	for i in range(_segments.size()):
		_bend[i + 1] = _bend[i] + float(_segments[i].curve)
		_drift[i + 1] = _drift[i] + _bend[i]


## Lateral position of the road at segment m as seen from a camera at c,
## matching the x += dx; dx += curve walk in RoadRenderer.
func _road_x(c: int, m: int) -> float:
	return (_drift[m] - _drift[c] - float(m - c) * _bend[c]) / RoadRenderer.ROAD_WIDTH


## Would something tall here cover the road beyond it, for a car on approach?
## In practice this only bites on the inside of bends, which is exactly where
## the player is trying to read the exit.
func _hides_road(seg: int, offset: float, half: float) -> bool:
	for back: int in [25, 55, 90]:
		var c := seg - back
		if c < 0:
			continue
		var x := _road_x(c, seg) + offset
		for m in range(seg + 8, mini(c + 130, _segments.size()), 8):
			var q := float(back) / float(m - c)      # size of the road at m, seen at seg
			if absf(x - _road_x(c, m) * q) < half + q * 1.1:
				return true
	return false


# === DEALING ===

func _any(list: Array) -> String:
	return list[_rng.randi() % list.size()]


func _weighted(list: Array) -> Dictionary:
	var total := 0.0
	for e in list:
		total += float(e.weight)
	var r := _rng.randf() * total
	for e in list:
		r -= float(e.weight)
		if r <= 0.0:
			return e
	return list[-1]


func _deal(bag: String) -> String:
	if not _bags.has(bag) or _bags[bag].is_empty():
		var deck: Array = SceneryBiomes.BAGS[bag].duplicate()
		for i in range(deck.size() - 1, 0, -1):    # Array.shuffle() ignores our seed
			var j := _rng.randi_range(0, i)
			var tmp: String = deck[i]
			deck[i] = deck[j]
			deck[j] = tmp
		if deck[-1] == _last_dealt.get(bag, ""):
			deck.reverse()
		_bags[bag] = deck
	_last_dealt[bag] = _bags[bag].pop_back()
	return _last_dealt[bag]
