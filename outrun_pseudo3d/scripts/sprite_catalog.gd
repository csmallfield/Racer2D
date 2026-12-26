class_name SpriteCatalog
extends RefCounted
## Central registry of every sprite the renderer can draw.
##
## Art is SVG in assets/sprites/, listed in ART below and loaded the first time
## something asks for it. Regenerate it with tools/art/build.py.
##
## A "def" dictionary contains:
##   texture    : Texture2D  - what to draw
##   world_w    : float      - width of the object in world units
##   world_h    : float      - height of the object in world units
##   world_l    : float      - OPTIONAL longitudinal extent (depth along the
##                            track) used for collision only. Sprites are flat
##                            billboards with no drawn depth, but contact needs
##                            a z size or it degenerates to "same segment".
##                            Absent = Contact.SCENERY_LENGTH.
##   collidable : bool       - whether the player can crash into it
##   hit_w      : float      - OPTIONAL collision width. A tree is much wider
##                            than its trunk. Absent = world_w.
##   flip       : String     - OPTIONAL. "any" = may be mirrored for variety,
##                            "road" = mirrored to face the road.
##
## For scale reference: the road is ROAD_WIDTH * 2 = 4000 world units wide
## (three lanes of ~1333 units each).

static var _cache: Dictionary = {}


static func get_def(sprite_name: String) -> Dictionary:
	if not _cache.has("player"):
		_build_all()
	if _cache.has(sprite_name):
		return _cache[sprite_name]
	if ART.has(sprite_name):
		_load_art(sprite_name)
		return _cache[sprite_name]
	push_warning("No sprite called '%s'" % sprite_name)
	return get_def("sign_chevron")


## Sprite name -> [world width, solid?, hit width (0 = full), flip]. Height
## follows the artwork's own proportions.
const ART := {
	"palm_a": [1750.0, false, 0.0, "any"], "palm_b": [1700.0, false, 0.0, "any"],
	"tree_b": [1950.0, true, 1000.0, ""],
	"bush_a": [820.0, false, 0.0, ""], "bush_flower": [700.0, false, 0.0, ""],
	"grass_tuft": [420.0, false, 0.0, "any"], "grass_dry": [420.0, false, 0.0, "any"],
	"rock_a_grey": [1050.0, true, 0.0, ""], "rock_b_grey": [980.0, true, 0.0, ""],
	"rock_a_red": [1150.0, true, 1000.0, ""], "rock_b_red": [1000.0, true, 0.0, ""],
	"beach_bar": [1900.0, true, 1700.0, ""], "sailboat": [2600.0, false, 0.0, "any"],
	"parasol_pink": [900.0, false, 0.0, "any"], "parasol_teal": [900.0, false, 0.0, "any"],
	"sign_palm": [1500.0, true, 1200.0, ""], "sign_chevron": [1300.0, true, 1100.0, ""],
	"saguaro_a": [980.0, true, 650.0, ""], "saguaro_b": [880.0, true, 600.0, ""],
	"saguaro_c": [470.0, true, 400.0, ""], "scrub": [680.0, false, 0.0, "any"],
	"prickly_pear": [560.0, false, 0.0, ""], "agave": [560.0, false, 0.0, "any"],
	"mesa_a": [15000.0, false, 0.0, ""], "mesa_b": [9000.0, false, 0.0, ""],
	"grove_coast": [5600.0, false, 0.0, "any"], "palm_row": [6000.0, false, 0.0, "any"],
	"grove_desert": [4200.0, false, 0.0, "any"],
	"lamp_violet": [1500.0, false, 0.0, "road"], "lamp_cyan": [1500.0, false, 0.0, "road"],
	"tree_a": [1900.0, true, 950.0, ""],
	"pole": [900.0, false, 0.0, ""], "marker": [150.0, false, 0.0, ""],
	"column_a": [640.0, false, 0.0, "any"], "column_b": [700.0, true, 0.0, "any"],
	"arch_ruin": [3000.0, true, 0.0, ""], "ruin_grove": [6200.0, false, 0.0, "any"],
	"monstera_teal": [820.0, false, 0.0, "any"], "monstera_pink": [820.0, false, 0.0, "any"],
	"pine_a": [1250.0, true, 650.0, ""], "pine_snow": [1250.0, true, 650.0, ""],
	"crystal_ice": [900.0, true, 700.0, "any"], "crystal_pink": [900.0, true, 700.0, "any"],
	"snow_drift": [900.0, false, 0.0, "any"], "snow_bush": [720.0, false, 0.0, "any"],
	"grove_pine": [4600.0, false, 0.0, "any"],
	"dead_a": [1700.0, true, 650.0, "any"], "dead_b": [1700.0, true, 650.0, "any"],
	"pumpkin_neon": [520.0, false, 0.0, ""], "grave": [480.0, true, 0.0, ""],
	"dead_grove": [4600.0, false, 0.0, "any"],
	"lolly_pink": [900.0, true, 500.0, ""], "lolly_mint": [900.0, true, 500.0, ""],
	"lolly_lemon": [900.0, true, 500.0, ""], "cane": [620.0, false, 0.0, "any"],
	"gum_mint": [620.0, false, 0.0, "any"], "gum_grape": [620.0, false, 0.0, "any"],
	"gum_peach": [620.0, false, 0.0, "any"], "donut_arch": [3000.0, true, 0.0, ""],
	"candy_grove": [4800.0, false, 0.0, "any"],
	"deco_pink": [3600.0, true, 0.0, ""], "deco_mint": [3600.0, true, 0.0, ""],
	"deco_lemon": [3600.0, true, 0.0, ""],
	"wire_palm": [1700.0, false, 0.0, "any"], "wire_pyramid": [4200.0, true, 0.0, ""],
	"wire_tower": [1500.0, true, 0.0, ""],
	"cypress": [560.0, false, 0.0, ""], "sunflowers": [760.0, false, 0.0, "any"],
	"hay": [700.0, true, 0.0, ""], "villa": [3200.0, true, 0.0, ""],
	"cypress_row": [5200.0, false, 0.0, "any"],
	# City. Anything with lettering must not be mirrored.
	"b_drum_0": [2400.0, true, 0.0, "any"], "b_drum_1": [2400.0, true, 0.0, "any"],
	"b_twist_0": [2600.0, true, 0.0, "any"], "b_twist_1": [2600.0, true, 0.0, "any"],
	"b_spire_0": [2900.0, true, 0.0, "any"], "b_spire_1": [2900.0, true, 0.0, "any"],
	"b_twin_0": [3500.0, true, 0.0, "any"], "b_twin_1": [3500.0, true, 0.0, "any"],
	"b_saucer_0": [2700.0, true, 1800.0, "any"], "b_saucer_1": [2700.0, true, 1800.0, "any"],
	"b_diagrid_0": [2700.0, true, 0.0, "any"], "b_diagrid_1": [2700.0, true, 0.0, "any"],
	"b_gate_0": [3700.0, true, 0.0, "any"], "b_gate_1": [3700.0, true, 0.0, "any"],
	"b_clock_0": [2300.0, true, 0.0, ""], "b_clock_1": [2300.0, true, 0.0, ""],
	"b_stack_0": [3300.0, true, 0.0, "any"], "b_stack_1": [3300.0, true, 0.0, "any"],
	"b_screen_0": [3200.0, true, 0.0, ""], "b_screen_1": [3200.0, true, 0.0, ""],
	"b_hotel_0": [2700.0, true, 0.0, ""], "b_hotel_1": [2700.0, true, 0.0, ""],
	"b_flats_0": [2700.0, true, 0.0, "any"], "b_flats_1": [2700.0, true, 0.0, "any"],
	"b_arcade_0": [2900.0, true, 0.0, ""], "b_arcade_1": [2900.0, true, 0.0, ""],
	"b_shop_0": [2100.0, true, 0.0, ""], "b_shop_1": [2100.0, true, 0.0, ""],
	"b_garage_0": [3000.0, true, 0.0, ""], "b_garage_1": [3000.0, true, 0.0, ""],
	"b_dome_0": [3600.0, true, 0.0, "any"], "b_dome_1": [3600.0, true, 0.0, "any"],
	"city_a": [15500.0, false, 0.0, ""], "city_b": [15500.0, false, 0.0, ""],
	"city_c": [15500.0, false, 0.0, ""], "city_d": [15500.0, false, 0.0, ""],
}
const ART_DIR := "res://assets/sprites/%s.svg"

static var _textures: Dictionary = {}


## A sprite texture by file name, for things that are not billboards (skies,
## skylines, shadows). Held here on purpose: load() only shares a texture while
## something references it, so without this a per-frame caller would re-read
## the file from disk every frame.
static func art(file: String) -> Texture2D:
	if not _textures.has(file):
		_textures[file] = load(ART_DIR % file)
	return _textures[file]


static func _load_art(sprite_name: String) -> void:
	var a: Array = ART[sprite_name]
	var tex := art(sprite_name)
	_cache[sprite_name] = {
		"texture": tex,
		"world_w": a[0], "world_h": a[0] * tex.get_height() / tex.get_width(),
		"collidable": a[1], "hit_w": a[2] if a[2] > 0.0 else a[0], "flip": a[3],
	}


# === CARS ===

## Livery slots: these exact colours in a car SVG are swapped for the paint
## job, and the last two for the stage's sky, so bodywork mirrors where it is
## being driven. Keep them unique within the artwork.
const SLOT_BODY := "#d81f1f"
const SLOT_LIGHT := "#ff6a55"
const SLOT_DARK := "#9c1216"
const SLOT_DEEP := "#5f0a10"
const SLOT_STRIPE := "#fefefe"
const SLOT_SKY_TOP := "#a0b0c1"
const SLOT_SKY_LOW := "#c1b0a0"
const CAR_RASTER := 1.5      # texels per SVG unit; the player's car is the biggest sprite in frame

static var _reflect_top := Color.WHITE
static var _reflect_low := Color.WHITE
static var _car_textures: Dictionary = {}


## Set what car bodywork reflects, before a stage registers its cars.
static func set_reflections(top: Color, low: Color) -> void:
	if top == _reflect_top and low == _reflect_low and not _car_textures.is_empty():
		return
	_reflect_top = top
	_reflect_low = low
	_car_textures.clear()
	_register_traffic()


## Paint one car body. Works from the SVG source, which the DPITexture import
## keeps in exported builds (a plain .svg on disk would not be there).
static func _paint_car(body: String, paint: Color, stripe: Color) -> Texture2D:
	var key := "%s|%s|%s" % [body, paint.to_html(false), stripe.to_html(false)]
	if _car_textures.has(key):
		return _car_textures[key]
	var src: String = (art(body) as DPITexture).get_source()
	var slots := {
		SLOT_BODY: paint, SLOT_LIGHT: paint.lightened(0.38), SLOT_DARK: paint.darkened(0.34),
		SLOT_DEEP: paint.darkened(0.62), SLOT_STRIPE: stripe,
		SLOT_SKY_TOP: _reflect_top, SLOT_SKY_LOW: _reflect_low,
	}
	for slot: String in slots:
		src = src.replace(slot, "#" + (slots[slot] as Color).to_html(false))
	var img := Image.new()
	img.load_svg_from_string(src, CAR_RASTER)
	img.fix_alpha_edges()
	img.generate_mipmaps()
	_car_textures[key] = ImageTexture.create_from_image(img)
	return _car_textures[key]


## Racers wear a stripe and traffic does not: that is how you tell them apart.
static func _racer_texture(body: String, paint: Color) -> Texture2D:
	return _paint_car(body, paint,
			Color(0.99, 0.99, 0.99) if paint.get_luminance() < 0.75 else Color(0.13, 0.14, 0.18))


static func _register_traffic() -> void:
	for t in [["car_blue", "car_van", Color(0.94, 0.93, 0.88), 500.0],
			["car_yellow", "car_van", Color(0.16, 0.72, 0.78), 500.0],
			["car_green", "car_sedan", Color(0.78, 0.77, 0.85), 500.0]]:
		var tex := _paint_car(t[1], t[2], t[2])
		_cache[t[0]] = {
			"texture": tex, "world_w": t[3],
			"world_h": t[3] * tex.get_height() / tex.get_width(),
			"world_l": 200.0, "collidable": true,
		}


# === FIXED ENTRIES ===

static func _build_all() -> void:
	_cache["player"] = {
		"texture": _racer_texture("car_arrow", PLAYER_COLORS[0]),
		"world_w": 520.0, "world_h": 300.0, "world_l": 200.0, "collidable": false,
	}
	_register_traffic()
	_cache["boost_pickup"] = {
		"texture": art("boost"),
		"world_w": 280.0, "world_h": 350.0, "collidable": false,
	}


# === RIVALS ===

## Register (or re-register) a rival's sprite from its profile: car_texture if
## the profile assigns one, otherwise its body painted in the livery color.
## map_color always follows the profile (progress-bar dot).
static func register_rival(index: int, profile: RivalProfile) -> void:
	get_def("player")   # ensure the base catalog is built first
	var tex: Texture2D = profile.car_texture
	if tex == null:
		tex = _racer_texture(profile.car_body, profile.color)
	_cache["rival_%d" % index] = {
		"texture": tex,
		"world_w": 510.0, "world_h": 295.0, "world_l": 200.0, "collidable": true,
		"map_color": profile.color,
	}


## Per-player liveries for split screen: player_0..player_3 share the
## player car's world size; colors are fixed (P1 red, P2 blue, P3 green,
## P4 yellow) and drive both the sprite and progress-bar markers.
const PLAYER_COLORS: Array[Color] = [
	Color(0.85, 0.12, 0.12), Color(0.15, 0.35, 0.95),
	Color(0.1, 0.8, 0.3), Color(0.95, 0.85, 0.1),
]


static func register_player(index: int) -> void:
	get_def("player")
	var color := PLAYER_COLORS[index % PLAYER_COLORS.size()]
	_cache["player_%d" % index] = {
		"texture": _racer_texture("car_arrow", color),
		"world_w": 520.0, "world_h": 300.0, "world_l": 200.0, "collidable": true,
		"map_color": color,
	}


## Register a player slot's car from a chosen racer profile: real art if the
## profile assigns car_texture, otherwise its body in the livery color.
## Lets a player drive their selected racer instead of the fixed slot livery.
static func register_player_from_profile(index: int, profile: RivalProfile) -> void:
	get_def("player")
	var tex: Texture2D = profile.car_texture
	if tex == null:
		tex = _racer_texture(profile.car_body, profile.color)
	_cache["player_%d" % index] = {
		"texture": tex,
		"world_w": 520.0, "world_h": 300.0, "world_l": 200.0, "collidable": true,
		"map_color": profile.color,
	}


## Tower block with a lit-window grid — city skyline placeholder.
