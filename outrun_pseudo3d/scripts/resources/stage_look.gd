class_name StageLook
extends Resource
## Everything visual about one stage. Edit resources/looks/*.tres.
##
## A level picks one with `look = load("res://resources/looks/...")` in _init(),
## and can blend to others along the track (see LookTimeline). Track shape,
## timing and traffic never live here.

@export_group("Sky")
## Top of frame (0) to horizon (1).
@export var sky: Gradient
@export var stars := 0
## Sprite name, empty for no sun. x is across the frame; radius and rise
## (sun centre above the horizon) are fractions of frame height.
@export var sun := ""
@export var sun_x := 0.5
@export var sun_radius := 0.13
@export var sun_rise := 0.11
## Skyline strips, far to near: {"art": sprite name, "parallax": 0..1,
## "drop": how far the base sits below the horizon in 1080p px, "scale"}.
@export var layers: Array[Dictionary] = []

## One-off things in the sky or on the horizon: {"art", "x": across the frame,
## "rise": base above the horizon, "size": height (both fractions of frame
## height), "parallax"}.
@export var features: Array[Dictionary] = []
@export var aurora := false

@export_group("Road and Ground")
@export var ground_light := Color.WHITE
@export var ground_dark := Color.WHITE
@export var road_light := Color.GRAY
@export var road_dark := Color.GRAY
@export var rumble_light := Color.WHITE
@export var rumble_dark := Color.RED
@export var lane := Color.WHITE
## Distance haze. Match it to the horizon colour or the skyline will not sit.
@export var fog := Color.WHITE

## Rumble strip width. Below 1 gives a thin neon edge line.
@export_range(0.1, 1.0) var kerb_width := 1.0

@export_group("Checker Verge")
@export var checker := false
@export var checker_a := Color.WHITE
@export var checker_b := Color.PINK

@export_group("Sea")
## Shoreline on the right of the road, in half-road-widths from its centre.
## 0 = no sea. Keep it at or beyond 2.5, the furthest a car can run wide.
@export var sea_from := 0.0
@export var sea_light := Color.CYAN
@export var sea_dark := Color.CYAN
@export var foam := Color.WHITE

@export_group("Neon Grid")
@export var grid := false
@export var grid_color := Color.CYAN
@export var grid_spacing := 2.0      # between long lines, half-road-widths
@export var grid_lines := 9          # long lines per side
@export var grid_every := 6          # segments between cross lines

@export_group("Sprite Lighting")
## Tints sprites toward a two-colour ramp so one set of art fits any palette.
@export var grade_shadow := Color.BLACK
@export var grade_light := Color.WHITE
@export_range(0.0, 1.0) var grade_amount := 0.0
## Edge light from the upper right.
@export var rim_color := Color.WHITE
@export_range(0.0, 1.0) var rim_amount := 0.0
## Sky colours mirrored in car bodywork: upper surfaces, then the low flash.
@export var reflect_top := Color.WHITE
@export var reflect_low := Color.WHITE
@export_range(0.0, 2.0) var glow := 0.3

@export_group("Scenery")
@export var biome := ""              # key into SceneryBiomes.ALL


## The road pass reads colours from one flat dictionary: this, over
## TrackLevel.theme.
func theme() -> Dictionary:
	return {
		"grass_light": ground_light, "grass_dark": ground_dark,
		"road_light": road_light, "road_dark": road_dark,
		"rumble_light": rumble_light, "rumble_dark": rumble_dark,
		"lane": lane, "fog": fog,
	}


const _BLEND: Array[StringName] = [
	&"sun_x", &"sun_radius", &"sun_rise", &"ground_light", &"ground_dark", &"road_light",
	&"road_dark", &"rumble_light", &"rumble_dark", &"lane", &"fog", &"checker_a", &"checker_b",
	&"sea_light", &"sea_dark", &"foam", &"grid_color", &"grade_shadow", &"grade_light",
	&"grade_amount", &"rim_color", &"rim_amount", &"glow"]


## Write the mix of two looks into `out`. Colours and amounts blend; things
## that are either there or not (sea, grid, biome, artwork) come from `a`, and
## StageBackdrop cross-fades the artwork. The two skies need the same number
## of gradient points.
static func mix(a: StageLook, b: StageLook, t: float, out: StageLook) -> void:
	for p in _BLEND:
		out.set(p, lerp(a.get(p), b.get(p), t))
	for p: StringName in [&"stars", &"sun", &"aurora", &"kerb_width", &"checker", &"sea_from",
			&"grid", &"grid_spacing", &"grid_lines", &"grid_every", &"biome"]:
		out.set(p, a.get(p))
	var sky := Gradient.new()
	sky.offsets = a.sky.offsets
	sky.colors = a.sky.colors
	for i in range(mini(a.sky.get_point_count(), b.sky.get_point_count())):
		sky.set_color(i, a.sky.get_color(i).lerp(b.sky.get_color(i), t))
	out.sky = sky
