#!/usr/bin/env python3
"""Regenerate the game's SVG sprites.   python3 tools/art/build.py

Writes only the sprites listed in USED, and only creates an .import file when
one does not exist yet, so import settings changed in the editor are kept.
Hand-edited SVGs WOULD be overwritten: list those in KEEP.
"""
import os, shutil, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__))
DEST = os.path.join(HERE, "..", "..", "outrun_pseudo3d", "assets", "sprites")
KEEP = set()

CARS = "car_arrow car_spyder car_gt car_delta car_proto car_rally car_bubble car_tuner car_pickup car_van car_sedan".split()
# name -> raster scale. Near props need more source pixels than far ones.
NEAR = """palm_a palm_b tree_b bush_a bush_flower grass_tuft grass_dry rock_a_grey rock_b_grey rock_a_red
rock_b_red beach_bar parasol_pink parasol_teal sailboat sign_palm sign_chevron saguaro_a saguaro_b
saguaro_c scrub prickly_pear agave lamp_violet lamp_cyan boost tree_a pine_a pine_snow crystal_ice crystal_pink
column_a column_b arch_ruin monstera_teal monstera_pink dead_a dead_b pumpkin_neon grave lolly_pink lolly_mint
lolly_lemon cane gum_mint gum_grape gum_peach donut_arch wire_palm wire_pyramid wire_tower cypress sunflowers
hay villa snow_drift snow_bush pole marker deco_pink deco_mint deco_lemon""".split()
STREET = ["b_%s_%d" % (n, i) for n in "shop hotel arcade flats garage dome".split() for i in (0, 1)]
TOWERS = ["b_%s_%d" % (n, i) for n in "drum twist spire twin saucer diagrid gate clock stack screen".split() for i in (0, 1)]
FAR = """shadow mesa_a mesa_b grove_coast palm_row grove_desert city_a city_b city_c city_d bg_cloud_day
bg_mesas bg_mesas_far bg_skyline_near bg_skyline_far sun_synth sky_halo wire grove_pine ruin_grove dead_grove
candy_grove cypress_row bg_city_far bg_night bg_trees_night bg_jungle_far bg_jungle bg_alps_far bg_alps bg_hallow
bg_cloud_candy bg_candy bg_candy_dark bg_cloud_pink bg_wire bg_cloud_noon bg_cloud_gold bg_valley_dry
bg_valley_near_dry bg_valley_lush bg_valley_near_lush bg_valley bg_valley_near sun_pink sun_noon sun_plain
sky_temple sky_crescent sky_bats sky_rainbow sky_planet sky_balloon_a sky_balloon_b haunted""".split()
USED = {**{n: 1.8 for n in NEAR}, **{n: 1.75 for n in STREET}, **{n: 1.25 for n in TOWERS}, **{n: 1.0 for n in FAR}}

TEX = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=0
mipmaps/generate=true
process/fix_alpha_border=true
svg/scale=%s
"""
# Cars stay as vector source at runtime so liveries can be recoloured (SpriteCatalog).
CAR = """[remap]

importer="svg"
type="DPITexture"

[params]

base_scale=0.25
"""

with tempfile.TemporaryDirectory() as tmp:
    os.environ["ART_OUT"] = tmp
    sys.path.insert(0, HERE)
    sys.dont_write_bytecode = True
    import city  # noqa: F401  (imports stages and kit; each writes its sprites)
    import cars  # noqa: F401
    os.makedirs(DEST, exist_ok=True)
    for n in list(USED) + CARS:
        out = os.path.join(DEST, n + ".svg")
        if n not in KEEP:
            shutil.copyfile(os.path.join(tmp, n + ".svg"), out)
        if not os.path.exists(out + ".import"):
            open(out + ".import", "w").write(CAR if n in CARS else TEX % USED[n])
    print("wrote %d sprites" % (len(USED) + len(CARS)))
