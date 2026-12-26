class_name LookTimeline
extends RefCounted
## Which StageLook applies at a track position, for stages that change along
## the way (day to sunset, dry to lush).
##
## A level sets `look` and, optionally, `look_keyframes`:
##   "to"    : StageLook - what to become
##   "start" : int       - segment index where the blend begins
##   "over"  : int       - blend length in segments
##   "ease"  : String    - "in_out" (default), "in", "out", "linear"
## Blends run in order and must not overlap.
##
## Keyed by segment index. A tour runs through once; a circuit wraps, so its
## keyframes would fire every lap.

var _base: StageLook
var _keys: Array = []


static func build(base: StageLook, keyframes: Array) -> LookTimeline:
	var t := LookTimeline.new()
	t._base = base
	t._keys = keyframes.duplicate()
	t._keys.sort_custom(func(a, b): return int(a.start) < int(b.start))
	return t


## The blend at a segment: {"from", "to", "t"}. Outside a transition `to` is
## null and `from` applies as it is.
func at(seg: int) -> Dictionary:
	var from := _base
	for k in _keys:
		if seg <= int(k.start):
			break
		var over := maxi(1, int(k.over))
		if seg < int(k.start) + over:
			return {"from": from, "to": k.to,
					"t": _ease(String(k.get("ease", "in_out")), float(seg - int(k.start)) / over)}
		from = k.to
	return {"from": from, "to": null, "t": 0.0}


static func _ease(mode: String, t: float) -> float:
	match mode:
		"linear":
			return t
		"in":
			return TrackBuilder.ease_in_curve(0.0, 1.0, t)
		"out":
			return TrackBuilder.ease_out_curve(0.0, 1.0, t)
	return TrackBuilder.ease_in_out_curve(0.0, 1.0, t)
