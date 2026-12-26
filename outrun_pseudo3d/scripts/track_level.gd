class_name TrackLevel
extends RefCounted
## Base class for authorable levels.
##
## To create a new level:
##   1. Create a new .gd file in res://scripts/levels/
##   2. `extends TrackLevel`
##   3. Set metadata (level_name, time_limit, traffic_count, look) in _init()
##   4. Override build(b) and describe the road with the TrackBuilder API
##
## Levels are auto-discovered from res://scripts/levels/ at startup and played
## in filename order, so prefix files with numbers (level_01_..., level_02_...).

var level_name := "UNNAMED STAGE"
var time_limit := 70.0       # total seconds, split evenly per checkpoint section
var traffic_count := 10      # number of NPC cars on the track
var rival_count := 9         # AI opponents racing you (max 9); rank shows N+1 total
var checkpoint_count := 11   # evenly spaced; time_limit is split across sections
## 0 = point-to-point tour stage. >0 = circuit: the track loops this many
## laps, the finish line refills the section timer each lap, and time_limit
## is the PER-LAP allotment. Circuits appear only in Circuit mode.
var laps := 0
var music := ""              # sound name in assets/audio/, e.g. "music_coastal"

## Art direction (resources/looks/*.tres): sky, colours, lighting, and which
## scenery grows here. New levels start out coastal.
var look: StageLook = load("res://resources/looks/coastal.tres")

## Optional blends to other looks along the track; see LookTimeline. Author
## them at the end of build(), when the segment count is known.
var look_keyframes: Array = []

## Road colours the look does not cover. Also takes "checkpoint" and the
## "tunnel_*" keys (see RoadRenderer).
var theme := {
	"start": Color(0.95, 0.95, 0.95),
	"finish": Color(0.1, 0.1, 0.1),
}


## Override this. Describe the road using the TrackBuilder API.
func build(b: TrackBuilder) -> void:
	b.add_straight()
