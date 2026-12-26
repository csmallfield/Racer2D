class_name StageLook
extends Resource
## Everything visual about one stage. Edit resources/looks/*.tres.
##
## A level opts in with `look = load("res://resources/looks/...")` in _init().
## Levels without one keep the original theme-dictionary background, so
## stages can move over one at a time. Track shape, timing and traffic never
## live here.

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


## Overlay for TrackLevel.theme, so the road pass and palette keyframes keep
## reading one dictionary whichever way a stage is authored.
func theme() -> Dictionary:
	return {
		"grass_light": ground_light, "grass_dark": ground_dark,
		"road_light": road_light, "road_dark": road_dark,
		"rumble_light": rumble_light, "rumble_dark": rumble_dark,
		"lane": lane, "fog": fog,
	}
