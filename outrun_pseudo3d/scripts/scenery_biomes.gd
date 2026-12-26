class_name SceneryBiomes
extends RefCounted
## What grows where. Pure data, read by SceneryScatter.
##
## A biome plants COMMUNITIES rather than single props: an anchor plus the
## things that live beside it, so rocks turn up under trees and scrub turns up
## round cacti instead of every sprite keeping its own fixed beat.
##
##   rows      planted avenues at the kerb: {sprite, every (segments), side, offset};
##             "wired" strings telegraph wire from each one to the next
##   near      communities within reach of the car. near_gap (segments) sets
##             how punishing run-off is; near_offset how far out they start
##   mid, far  the same idea further out, where nothing can be hit
##   verge     loose ground cover near the road
##   landmarks one-off giants on the horizon
##   clearings -1..1: higher leaves more open ground
##   seaside   what stands on the beach when the look has a sea
##
## Community: {weight, anchor, count, with: {sprite: max count}}. A name
## starting with "@" is dealt from a shuffled bag (see BAGS).
##
## Whether a prop is solid is a property of the SPRITE (SpriteCatalog.ART), so
## the same thing never stops you on one corner and lets you through on the
## next. Do not put a solid sprite in `rows` or `verge`: that walls off the
## run-off area.

const ALL := {
	"coast": {
		"rows": [
			{"sprite": "palm_a", "every": 11, "side": -1.0, "offset": 1.75},
			{"sprite": "palm_b", "every": 17, "side": 1.0, "offset": 1.6}],
		"near_gap": [3, 8],
		"near": [
			{"weight": 3.0, "anchor": "tree_b", "count": 1, "with": {"rock_b_grey": 1, "bush_flower": 2, "grass_tuft": 2}},
			{"weight": 2.0, "anchor": "rock_a_grey", "count": 1, "with": {"bush_a": 1, "grass_tuft": 3}},
			{"weight": 1.5, "anchor": "beach_bar", "count": 1, "with": {"parasol_pink": 2, "palm_b": 1}},
			{"weight": 1.0, "anchor": "sign_palm", "count": 1, "with": {"bush_flower": 2}}],
		"mid": [
			{"weight": 4.0, "anchor": "palm_a", "count": 3, "with": {"palm_b": 3, "bush_a": 3}},
			{"weight": 2.0, "anchor": "tree_b", "count": 2, "with": {"bush_flower": 2, "rock_b_grey": 1}}],
		"far": [
			{"weight": 5.0, "anchor": "palm_row"}, {"weight": 3.0, "anchor": "grove_coast"},
			{"weight": 1.0, "anchor": "beach_bar"}],
		"verge": ["grass_tuft", "bush_flower"],
		"seaside": ["parasol_pink", "parasol_teal", "parasol_pink", "bush_flower"],
		"clearings": -0.12,
	},
	"desert": {
		"near_gap": [3, 8],
		"near": [
			{"weight": 4.0, "anchor": "saguaro_a", "count": 1, "with": {"scrub": 2, "prickly_pear": 1, "grass_dry": 2}},
			{"weight": 3.0, "anchor": "saguaro_b", "count": 2, "with": {"agave": 2, "grass_dry": 2}},
			{"weight": 3.0, "anchor": "rock_a_red", "count": 1, "with": {"rock_b_red": 1, "agave": 1, "grass_dry": 2}},
			{"weight": 0.6, "anchor": "sign_palm", "count": 1, "with": {"agave": 1}}],
		"mid": [
			{"weight": 4.0, "anchor": "saguaro_a", "count": 3, "with": {"saguaro_c": 2, "scrub": 4, "prickly_pear": 2}},
			{"weight": 3.0, "anchor": "rock_a_red", "count": 3, "with": {"rock_b_red": 2, "scrub": 3, "saguaro_b": 1}}],
		"far": [
			{"weight": 4.0, "anchor": "grove_desert"}, {"weight": 2.0, "anchor": "rock_a_red"},
			{"weight": 2.0, "anchor": "saguaro_a"}],
		"verge": ["grass_dry", "scrub", "agave"],
		"landmarks": ["mesa_a", "mesa_b"],
		"clearings": 0.0,
	},
	"city": {
		"rows": [
			{"sprite": "lamp_cyan", "every": 22, "side": -1.0, "offset": 1.5},
			{"sprite": "lamp_violet", "every": 22, "side": 1.0, "offset": 1.5}],
		"near_gap": [8, 17], "near_offset": [2.3, 3.8],
		"near": [
			{"weight": 5.0, "anchor": "@street", "count": 1}, {"weight": 1.2, "anchor": "sign_chevron", "count": 1},
			{"weight": 0.8, "anchor": "sign_palm", "count": 1}, {"weight": 1.5, "anchor": "palm_b", "count": 2}],
		"mid": [
			{"weight": 5.0, "anchor": "@tower", "count": 1}, {"weight": 2.0, "anchor": "@street", "count": 1}],
		"far": [
			{"weight": 3.0, "anchor": "@block"}, {"weight": 2.0, "anchor": "@tower"}],
		"verge": [],
		"clearings": -0.45,
	},
	"night": {
		# Poles carry telegraph wires. 16 apart: the next pole is reaching the
		# frame edge as the last one leaves, so no wire is seen to vanish.
		"rows": [
			{"sprite": "pole", "every": 16, "side": -1.0, "offset": 2.0, "wired": true},
			{"sprite": "lamp_violet", "every": 14, "side": 1.0, "offset": 1.6},
			{"sprite": "marker", "every": 7, "side": -1.0, "offset": 1.32},
			{"sprite": "marker", "every": 7, "side": 1.0, "offset": 1.32}],
		"near_gap": [6, 13],
		"near": [
			{"weight": 3.0, "anchor": "tree_b", "count": 1, "with": {"bush_a": 2, "grass_dry": 3}},
			{"weight": 1.5, "anchor": "rock_a_grey", "count": 1, "with": {"rock_b_grey": 1, "grass_dry": 2}},
			{"weight": 1.0, "anchor": "sign_chevron", "count": 1, "with": {"bush_a": 1}}],
		"mid": [
			{"weight": 4.0, "anchor": "tree_a", "count": 3, "with": {"bush_a": 3}},
			{"weight": 2.0, "anchor": "tree_b", "count": 3, "with": {"rock_b_grey": 1}}],
		"far": [
			{"weight": 4.0, "anchor": "tree_a"}, {"weight": 3.0, "anchor": "tree_b"},
			{"weight": 2.0, "anchor": "bush_a"}],
		"verge": ["grass_dry", "grass_tuft"],
		"clearings": 0.05,
	},
	"vapor": {
		"rows": [
			{"sprite": "column_a", "every": 24, "side": -1.0, "offset": 1.75},
			{"sprite": "column_a", "every": 24, "side": 1.0, "offset": 1.75}],
		"near_gap": [2, 6],
		"near": [
			{"weight": 3.0, "anchor": "column_b", "count": 1, "with": {"monstera_pink": 2, "monstera_teal": 2}},
			{"weight": 3.0, "anchor": "tree_a", "count": 1, "with": {"monstera_teal": 2, "monstera_pink": 1}},
			{"weight": 1.5, "anchor": "palm_a", "count": 2, "with": {"monstera_teal": 2, "rock_b_grey": 1}}],
		"mid": [
			{"weight": 3.0, "anchor": "palm_a", "count": 4, "with": {"monstera_teal": 3, "monstera_pink": 3}},
			{"weight": 3.0, "anchor": "tree_a", "count": 3, "with": {"column_b": 1, "monstera_pink": 3}},
			{"weight": 1.2, "anchor": "arch_ruin", "count": 1, "with": {"monstera_teal": 3, "palm_b": 2}}],
		"far": [
			{"weight": 6.0, "anchor": "ruin_grove"}, {"weight": 1.0, "anchor": "arch_ruin"}],
		"verge": ["monstera_teal", "monstera_pink", "grass_tuft"],
		"clearings": -0.25,
	},
	"ice": {
		"near_gap": [6, 13],
		"near": [
			{"weight": 3.5, "anchor": "snow_bush", "count": 3, "with": {"snow_drift": 2}},
			{"weight": 3.0, "anchor": "pine_snow", "count": 2, "with": {"snow_bush": 2, "rock_b_grey": 1}},
			{"weight": 2.0, "anchor": "crystal_ice", "count": 1, "with": {"crystal_pink": 1, "snow_drift": 2}},
			{"weight": 2.0, "anchor": "rock_a_grey", "count": 1, "with": {"pine_snow": 1, "snow_drift": 2}}],
		"mid": [
			{"weight": 5.0, "anchor": "pine_snow", "count": 5, "with": {"pine_a": 3, "rock_a_grey": 1}},
			{"weight": 2.0, "anchor": "crystal_pink", "count": 2, "with": {"crystal_ice": 2}}],
		"far": [
			{"weight": 6.0, "anchor": "grove_pine"}, {"weight": 2.0, "anchor": "pine_snow"},
			{"weight": 1.0, "anchor": "crystal_ice"}],
		"verge": ["snow_drift", "snow_bush", "snow_drift"],
		"clearings": -0.1,
	},
	"hollow": {
		"near_gap": [5, 12],
		"near": [
			{"weight": 3.0, "anchor": "pumpkin_neon", "count": 4, "with": {"grass_dry": 2}},
			{"weight": 4.0, "anchor": "dead_a", "count": 1, "with": {"pumpkin_neon": 2, "grave": 1}},
			{"weight": 3.0, "anchor": "dead_b", "count": 1, "with": {"grave": 2}},
			{"weight": 2.0, "anchor": "grave", "count": 3, "with": {"pumpkin_neon": 1}}],
		"mid": [
			{"weight": 4.0, "anchor": "dead_b", "count": 4, "with": {"grave": 3, "pumpkin_neon": 2}},
			{"weight": 2.0, "anchor": "dead_a", "count": 3, "with": {"pumpkin_neon": 3}}],
		"far": [
			{"weight": 6.0, "anchor": "dead_grove"}, {"weight": 1.0, "anchor": "dead_b"}],
		"verge": ["pumpkin_neon", "grass_dry", "grass_dry"],
		"clearings": -0.1,
	},
	"candy": {
		"rows": [
			{"sprite": "cane", "every": 14, "side": -1.0, "offset": 1.6},
			{"sprite": "cane", "every": 14, "side": 1.0, "offset": 1.6}],
		"near_gap": [8, 17],
		"near": [
			{"weight": 4.0, "anchor": "gum_mint", "count": 2, "with": {"gum_grape": 2, "gum_peach": 2}},
			{"weight": 3.0, "anchor": "lolly_pink", "count": 2, "with": {"gum_mint": 2, "gum_peach": 1}},
			{"weight": 3.0, "anchor": "lolly_mint", "count": 1, "with": {"gum_grape": 2}},
			{"weight": 2.0, "anchor": "lolly_lemon", "count": 1, "with": {"gum_peach": 2}}],
		"mid": [
			{"weight": 3.0, "anchor": "lolly_pink", "count": 3, "with": {"lolly_mint": 2, "gum_grape": 3}},
			{"weight": 3.0, "anchor": "lolly_lemon", "count": 3, "with": {"gum_mint": 3}},
			{"weight": 1.2, "anchor": "donut_arch", "count": 1, "with": {"gum_peach": 3}}],
		"far": [
			{"weight": 6.0, "anchor": "candy_grove"}, {"weight": 1.0, "anchor": "donut_arch"}],
		"verge": ["gum_mint", "gum_grape", "gum_peach"],
		"clearings": -0.2,
	},
	"miami": {
		"rows": [
			{"sprite": "palm_a", "every": 9, "side": 1.0, "offset": 1.6},
			{"sprite": "palm_b", "every": 13, "side": -1.0, "offset": 1.6}],
		"near_gap": [6, 12],
		"near": [
			{"weight": 1.0, "anchor": "parasol_pink", "count": 2, "with": {"bush_flower": 2}},
			{"weight": 2.0, "anchor": "rock_a_grey", "count": 1, "with": {"bush_flower": 2, "palm_a": 1}},
			{"weight": 1.5, "anchor": "beach_bar", "count": 1, "with": {"parasol_teal": 2}},
			{"weight": 1.2, "anchor": "sign_palm", "count": 1, "with": {"bush_flower": 2}}],
		"mid": [
			{"weight": 6.0, "anchor": "@deco", "count": 1, "with": {"palm_b": 2, "bush_flower": 1}},
			{"weight": 1.0, "anchor": "palm_a", "count": 3, "with": {"bush_flower": 2}}],
		"far": [
			{"weight": 4.0, "anchor": "@deco"}, {"weight": 1.0, "anchor": "palm_row"}],
		"verge": ["bush_flower", "grass_tuft"],
		"seaside": ["parasol_pink", "parasol_teal"],
		"clearings": -0.3,
	},
	"wire": {
		"rows": [
			{"sprite": "wire_palm", "every": 14, "side": -1.0, "offset": 1.75},
			{"sprite": "wire_palm", "every": 14, "side": 1.0, "offset": 1.75}],
		"near_gap": [8, 17], "near_offset": [2.0, 3.0],
		"near": [
			{"weight": 2.0, "anchor": "sign_chevron", "count": 1}, {"weight": 1.5, "anchor": "wire_tower", "count": 1}],
		"mid": [
			{"weight": 4.0, "anchor": "wire_pyramid", "count": 1}, {"weight": 3.0, "anchor": "wire_tower", "count": 2},
			{"weight": 2.0, "anchor": "wire_palm", "count": 2}],
		"far": [
			{"weight": 3.0, "anchor": "wire_pyramid"}, {"weight": 3.0, "anchor": "wire_tower"}],
		"verge": [],
		"clearings": 0.1,
	},
	"valley": {
		"rows": [{"sprite": "cypress", "every": 9, "side": -1.0, "offset": 1.75}],
		"near_gap": [6, 13],
		"near": [
			{"weight": 2.5, "anchor": "hay", "count": 2, "with": {"grass_dry": 3, "sunflowers": 2}},
			{"weight": 2.0, "anchor": "tree_b", "count": 1, "with": {"sunflowers": 3, "grass_tuft": 2}},
			{"weight": 5.0, "anchor": "sunflowers", "count": 5, "with": {"sunflowers": 4}},
			{"weight": 0.6, "anchor": "sign_palm", "count": 1, "with": {"sunflowers": 2}}],
		"mid": [
			{"weight": 4.0, "anchor": "sunflowers", "count": 6, "with": {"sunflowers": 6}},
			{"weight": 2.0, "anchor": "villa", "count": 1, "with": {"cypress": 4}},
			{"weight": 2.0, "anchor": "hay", "count": 3, "with": {"grass_dry": 3}},
			{"weight": 2.0, "anchor": "tree_b", "count": 2}],
		"far": [
			{"weight": 4.0, "anchor": "cypress_row"}, {"weight": 2.0, "anchor": "tree_b"},
			{"weight": 2.0, "anchor": "sunflowers"}],
		"verge": ["grass_dry", "sunflowers"],
		"clearings": -0.2,
	},
}

## Shuffled decks. Everything in a bag appears before anything repeats, and a
## refill never opens with the card the last one closed on.
const BAGS := {
	"@tower": ["b_drum_0", "b_drum_1", "b_twist_0", "b_twist_1", "b_spire_0", "b_spire_1",
		"b_twin_0", "b_twin_1", "b_saucer_0", "b_saucer_1", "b_diagrid_0", "b_diagrid_1",
		"b_gate_0", "b_gate_1", "b_clock_0", "b_clock_1", "b_stack_0", "b_stack_1",
		"b_screen_0", "b_screen_1"],
	"@street": ["b_shop_0", "b_hotel_0", "b_arcade_0", "b_flats_0", "b_garage_0", "b_dome_0",
		"b_shop_1", "b_hotel_1", "b_arcade_1", "b_flats_1", "b_garage_1", "b_dome_1"],
	"@block": ["city_a", "city_b", "city_c", "city_d"],
	"@deco": ["deco_pink", "deco_mint", "deco_lemon"],
}
