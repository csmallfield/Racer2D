extends SceneTree
## Checks for the visual upgrade: scenery rules, art lookups and liveries.
##   godot --headless --script res://test_visuals.gd
##
## The "Identifier not found" lines Godot prints at load are the same --script
## quirk described in test_features.gd. For the same reason nothing here names
## a game class directly: that would compile it before the autoloads exist, and
## every view would then fail to build. Use load() inside _initialize().

const RUNNING := 7
const DT := 1.0 / 60.0
## Solid props per 100 segments a car could reach before the upgrade, averaged
## over four seeds. The new scatter aims for roughly 60% of this, since it no
## longer needs obstacles to fill the view.
const OLD_DENSITY := {0: 37.2, 1: 45.6, 2: 20.6, 3: 11.2, 4: 64.9, 5: 29.3, 6: 34.5, 7: 17.4,
		8: 20.3, 9: 10.7, 10: 20.2, 11: 18.0}

var fails := 0
var main: Node2D
var cat: GDScript
var margin := 1.0          # Contact.M_SCENERY


func _ok(cond: bool, what: String) -> void:
	if not cond:
		fails += 1
	print("  PASS  " if cond else "  FAIL  ", what)


func _signature() -> String:
	var acc := PackedStringArray()
	for seg in main.track.segments:
		for list in [seg.sprites, seg.decor]:
			for s in list:
				acc.append("%s %.4f %.2f" % [s.name, s.offset, s.z])
	return "\n".join(acc).md5_text()


func _initialize() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	main.set_process(false)
	cat = load("res://scripts/sprite_catalog.gd")
	margin = load("res://scripts/contact.gd").M_SCENERY
	_ok(main.views.size() == 1, "the game booted")
	_art()
	for li: int in OLD_DENSITY:
		_scenery(li)
	_contact()
	_wires()
	_looks()
	_liveries()
	_racers()
	_type()
	_every_stage_runs()
	print("ALL CHECKS PASSED" if fails == 0 else "%d CHECK(S) FAILED" % fails)
	quit(1 if fails > 0 else 0)


func _art() -> void:
	print("=== art ===")
	var biomes: GDScript = load("res://scripts/scenery_biomes.gd")
	var names := {}
	for sprite: String in cat.ART:
		var def: Dictionary = cat.get_def(sprite)
		if def.texture == null or def.world_h <= 0.0:
			_ok(false, "%s has no artwork" % sprite)
	for key: String in biomes.ALL:
		var bio: Dictionary = biomes.ALL[key]
		for row in bio.get("rows", []):
			names[row.sprite] = true
			_ok(not cat.get_def(row.sprite).collidable, "%s: kerbside %s is not solid" % [key, row.sprite])
		for band in ["near", "mid", "far"]:
			for c in bio[band]:
				names[c.anchor] = true
				for f in c.get("with", {}):
					names[f] = true
		for n in bio.verge:
			_ok(not cat.get_def(n).collidable, "%s: ground cover %s is not solid" % [key, n])
		for list in ["verge", "seaside", "landmarks"]:
			for n in bio.get(list, []):
				names[n] = true
	for bag: String in biomes.BAGS:
		for n in biomes.BAGS[bag]:
			names[n] = true
	var missing := []
	for n: String in names:
		if not (cat.ART.has(n) or biomes.BAGS.has(n)):
			missing.append(n)
	_ok(missing.is_empty(), "every sprite a biome names exists %s" % [missing])
	_ok(cat.art("shadow") == cat.art("shadow"), "art() holds its textures instead of re-reading them")


func _scenery(li: int) -> void:
	main._start_race(li)
	print("=== %s ===" % main.level.level_name)
	var first := _signature()
	main._start_race(li)
	_ok(first == _signature(), "the same scenery every run")
	var look: Resource = main.level.look
	var solid := 0
	var overhang := 0
	var wet := 0
	var stray := 0
	var widest := 0.0
	for seg in main.track.segments:
		for list in [seg.sprites, seg.decor]:
			for s in list:
				var half: float = s.def.world_w * s.size / 4000.0
				widest = maxf(widest, absf(s.offset))
				if absf(s.offset) - half < 1.119:
					overhang += 1
				if look.sea_from > 0.0 and s.offset > look.sea_from and s.name != "sailboat":
					wet += 1
		for s in seg.sprites:
			if absf(s.offset) - s.hit_w * margin / 4000.0 < 2.63:
				solid += 1
		for s in seg.decor:
			if s.def.collidable and absf(s.offset) - s.hit_w / 4000.0 < 2.63:
				stray += 1
	var ratio: float = 100.0 * solid / main.track.segments.size() / OLD_DENSITY[li]
	_ok(ratio > 0.45 and ratio < 0.7, "off-road obstacles at %d%% of the old density" % roundi(ratio * 100.0))
	_ok(overhang == 0, "nothing overhangs the road")
	_ok(stray == 0, "every solid prop in reach is one the car can hit")
	_ok(wet == 0, "nothing but boats stands in the sea")
	_ok(widest > 25.0, "scenery reaches out to %.0f half-road-widths" % widest)


## Drive one frame straight through a prop and see whether it stopped us.
func _hit(sprite: String) -> bool:
	for seg in main.track.segments:
		for list in [seg.sprites, seg.decor]:
			for s in list:
				if s.name != sprite or absf(s.offset) > 2.4 or seg.index < 60:
					continue
				var alone := true
				for near in main._segment_span(s.z, s.z, 900.0):
					near.cars.clear()
					alone = alone and near.sprites.all(func(o): return o == s)
				if not alone:
					continue
				var p = main.players[0]
				p.x = s.offset
				p.air = 0.0
				p.speed = 9000.0
				p.position_z = s.z - main.player_z() + 60.0
				main._check_collisions(0, p.position_z - 9000.0 * DT, DT)
				return p.speed < 9000.0
	_ok(false, "no isolated %s to test against" % sprite)
	return false


func _contact() -> void:
	print("=== contact ===")
	main._start_race(1)
	main.state = RUNNING
	_ok(_hit("saguaro_a"), "a saguaro stops the car")
	_ok(not _hit("scrub"), "scrub does not")
	main._start_race(0)
	main.state = RUNNING
	_ok(_hit("rock_a_grey"), "a boulder stops the car")
	_ok(not _hit("palm_a"), "a kerbside palm does not")


func _wires() -> void:
	print("=== wires ===")
	main._start_race(2)
	var poles := []
	for seg in main.track.segments:
		for s in seg.decor:
			if s.name == "pole":
				poles.append(s)
	var loose := 0
	for i in range(poles.size() - 1):
		if poles[i].wired and poles[i + 1].z - poles[i].z > 18.0 * 200.0:
			loose += 1
	_ok(poles.size() > 100 and loose == 0, "%d telegraph poles, wired only to the next one along" % poles.size())
	_ok(not poles[-1].wired, "the last pole holds no cable")


func _looks() -> void:
	print("=== looks ===")
	var backdrop: Array = []
	for li in range(main.level_paths.size()):
		main._start_race(li)
		var looks: Array = [main.level.look]
		for k in main.level.look_keyframes:
			looks.append(k.to)
			# mix() pairs these up by index.
			_ok(k.to.layers.size() == looks[0].layers.size()
					and k.to.sky.get_point_count() == looks[0].sky.get_point_count(),
					"%s: the looks it blends line up" % main.level.level_name)
		for look in looks:
			for l in look.layers + look.features:
				backdrop.append(l.art)
			if look.sun != "":
				backdrop.append(look.sun)
	var lost := backdrop.filter(func(n): return not ResourceLoader.exists(cat.ART_DIR % n))
	_ok(lost.is_empty(), "every sky and skyline has its artwork %s" % [lost])

	# Sunset Valley: noon at the start, dusk at the end, and per driver.
	main._start_race(11)
	var n: int = main.track.segments.size()
	var tl = main.look_timeline
	_ok(tl.at(0).from == main.level.look and tl.at(0).to == null, "Sunset Valley starts at noon")
	_ok(tl.at(n - 1).from == main.level.look_keyframes[-1].to, "and ends at dusk")
	var last := 0.0
	var smooth := true
	var dusk: Dictionary = main.level.look_keyframes[-1]
	for i in range(dusk.start + 1, dusk.start + dusk.over):
		var t: float = tl.at(i).t
		smooth = smooth and t >= last and t - last < 0.01
		last = t
	_ok(smooth and last > 0.99, "with no jump in between")
	var view: Node2D = main.views[0].renderer
	main.players[0].position_z = 0.0
	view._sync_look()
	var noon: Color = view._theme.fog
	main.players[0].position_z = n * 200.0 * 0.67
	view._sync_look()
	var mid: Color = view._theme.fog
	main.players[0].position_z = n * 200.0 * 0.95
	view._sync_look()
	_ok(noon != mid and mid != view._theme.fog and noon == main.level.look.fog,
			"the view follows its own driver and leaves the look files alone")


func _liveries() -> void:
	print("=== liveries ===")
	main._start_race(1)
	var desert: Texture2D = cat.get_def("rival_0").texture
	main._start_race(3)
	var city: Texture2D = cat.get_def("rival_0").texture
	_ok(desert != city, "bodywork is repainted to reflect each stage")
	var seen := {}
	for i in range(main.rivals.rivals.size()):
		seen[cat.get_def("rival_%d" % i).texture] = true
	_ok(seen.size() == main.rivals.rivals.size(), "every rival's car is distinct")


func _racers() -> void:
	print("=== racers ===")
	var roster: Array = root.get_node("GameConfig").race.roster
	var bodies := {}
	var fair := true
	var striped := true
	var tallest := 0.0
	for i in range(roster.size()):
		var prof: Resource = roster[i]
		bodies[prof.car_body] = true
		striped = striped and cat.SLOT_STRIPE in cat.art(prof.car_body).get_source()
		cat.register_player_from_profile(0, prof)
		var def: Dictionary = cat.get_def("player_0")
		fair = fair and def.world_w == cat.PLAYER_W and def.world_l == 200.0
		tallest = maxf(tallest, def.world_h)
	_ok(bodies.size() == roster.size(), "%d racers, %d different cars" % [roster.size(), bodies.size()])
	_ok(fair, "and one collision size between them")
	_ok(striped, "every racer wears a stripe")
	_ok(tallest < 400.0, "none is tall enough to hide the road from its driver")


func _type() -> void:
	print("=== type ===")
	var font: Font = main.views[0].hud.time_label.get_theme_font("font")
	_ok(font.resource_path == "res://assets/fonts/racing.tres", "the HUD uses the racing face")
	var widths := {}
	for d in "0123456789":
		widths[font.get_string_size(d, HORIZONTAL_ALIGNMENT_LEFT, -1, 80).x] = true
	_ok(widths.size() == 1, "all digits are one width, so the clock holds still")


func _every_stage_runs() -> void:
	print("=== every stage runs ===")
	for li in range(main.level_paths.size()):
		main._start_race(li)
		main.state = RUNNING
		var z0: float = main.players[0].position_z
		for f in range(120):
			main.players[0].speed = 8000.0
			main._process(DT)
		_ok(main.players[0].position_z > z0, main.level.level_name)
