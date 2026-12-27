extends Level
## The Low Door. His kitchen, his table, and the sea where the garden was.
var skym: ShaderMaterial; var kit_n := []; var low: Door; var boss; var seat := {}; var lowl: OmniLight3D; var lows: SpotLight3D; var gate_l: OmniLight3D; var moon: SpotLight3D; var moonl: OmniLight3D; var bulb: OmniLight3D; var ring_b := []; var crowd := []; var walkers := false
var hold_on := false; var ht := 0.0; var gap := 0.0; var full := 0.0; var evi := 0; var cr: Label; var bar: ColorRect; var hp: Label; var layer: CanvasLayer; var kn := 0.0; var creak := 0.0; var ended := false; var gl: OmniLight3D; var gs: SpotLight3D; var back: MeshInstance3D; var me := {}
const LD := Vector3(0, .32, -26.0)
const HT := 126.0
const AIR := {fog = Color(.05, .085, .095), dens = .010, amb = Color(.13, .19, .22), ambe = 1.5, wet = .3, corrupt = 0.0, far = .010, expo = 1.6, sat = .82, contrast = 1.05, bg = Color(.004, .008, .011), gain = Vector3(.95, 1.02, 1.06), fogl = .6}
func build() -> void:
	air(AIR)
	tail = "open"
	director.amb = ["far_whale", "far_bell", "far_door", "far_kid"]
	starts[""] = [Vector3(0, 3.25, 46.2), 0.0]
	starts["table"] = [Vector3(0, .1, 9.0), 0.0]
	starts["hold"] = [Vector3(0, .1, -20.0), 0.0]
	skym = sky(Vector3(-.12, .34, -1), 1.0, 1.25)
	_sea()
	_kitchen()
	_low()
	route = [Vector3(0, 0, 36), Vector3(0, 0, 12), Vector3(0, .05, 5.6), [Vector3(0, 1.0, 3.1), "use"], func(): return has("ans_dead") and not G.cinematic, Vector3(0, 0, -18), [LD + Vector3(0, 1.0, .3), "use"], func(): return ended]

# ------------------------------------------------------------------ what is left when the water has everything
func _frame(p: Vector3, ry: float, sink := 0.0, tilt := 0.0) -> void:
	var b := Basis.from_euler(Vector3(tilt, deg_to_rad(ry), tilt * .6))
	K.push(Transform3D(b, p - Vector3.UP * sink))
	K.solid = false
	for s in [-1.0, 1.0]:
		K.box(Vector3(s * .56, 1.1, 0), Vector3(.12, 2.2, .20), "oak", .015)
	K.box(Vector3(0, 2.24, 0), Vector3(1.28, .12, .22), "oak", .015)
	K.box(Vector3(0, 1.05, .01), Vector3(.98, 2.08, .06), "panel", .012)
	K.lathe(Vector3(.38, 1.02, .05), [Vector2(0, 0), Vector2(.035, .01), Vector2(.03, .05), Vector2(0, .05)], 8, "iron")
	K.solid = true
	K.pop()
	block(p + Vector3.UP * 1.0, Vector3(1.0, 2.2, .9))
	covers.append(p)
func _sea() -> void:
	K.chunk = "bed"
	K.floor(-34, -40, 34, 52, -.13, "slate", .02, 2.0)
	water(-200, -200, 200, 200, -.02, "sea", {safe = true, bot = -.5})
	for q in [[Vector3(-34, 3, 6), Vector3(1, 12, 96)], [Vector3(34, 3, 6), Vector3(1, 12, 96)], [Vector3(0, 3, 52), Vector3(70, 12, 1)], [Vector3(0, 3, -38), Vector3(70, 12, 1)]]:
		block(q[0], q[1])
	# fourteen stairs, from nowhere
	K.chunk = "st"
	K.box(Vector3(0, 3.05, 46.6), Vector3(1.7, .22, 2.6), "boards", .02)
	K.stairs(Vector3(0, 3.16, 45.3), Vector3(0, 0, 40.4), 1.15, "boards", .226)
	for s in [-1.0, 1.0]:
		block(Vector3(s * .95, 4.2, 46.6), Vector3(.1, 2.2, 2.8))
		K.solid = false
		for i in 14:
			var t := (i + .5) / 14.0
			K.box(Vector3(s * .60, 3.16 * (1 - t) + .5, 45.3 - 4.9 * t), Vector3(.035, .86, .035), "oak", .006)
		K.sweep(PackedVector3Array([Vector3(s * .6, 4.15, 45.5), Vector3(s * .6, .95, 40.3)]), [Vector2(-.035, -.03), Vector2(.035, -.03), Vector2(.03, .035), Vector2(-.03, .035)], Vector3.UP, "oak", true)
		K.solid = true
	block(Vector3(0, 4.2, 48.0), Vector3(1.9, 2.4, .1))
	_frame(Vector3(0, 3.16, 47.8), 0)
	light(Vector3(0, 5.1, 46.4), Color(1, .72, .42), 2.4, 6, {flick = .06})
	# a path of doors, laid flat
	for i in 8:
		K.push(Transform3D(Basis.from_euler(Vector3(0, sin(i * 2.1) * .3, sin(i * 1.3) * .02)), Vector3(sin(i * 1.7) * .5, .02, 36.6 - i * 3.0)))
		K.box(Vector3(0, .02, 0), Vector3(.98, .07, 2.08), "panel", .012)
		for y in [-.62, .42]:
			K.box(Vector3(0, .06, y), Vector3(.66, .02, .62), "oak", .01)
		K.pop()
	for q in [[-9, 30, 24, .1, .05], [8, 26, -40, .3, -.08], [-13, 18, 70, 0, 0], [12, 14, 200, .2, .06], [-15, 4, 95, 0, 0], [15.5, 1, -80, .1, .04], [-11, -9, 140, .15, -.05], [11.5, -11, 30, 0, 0], [-6.5, -17, -20, .1, .03], [7.5, -18.5, 160, .25, .1], [-19, -14, 60, .3, .1], [19.5, -8, 110, 0, 0], [-20, 13, 10, .4, .12], [20, 20, 80, .2, 0]]:
		_frame(Vector3(q[0], -.1, q[1]), q[2], q[3], q[4])
	for q in [Vector3(-9.6, .1, 29.2), Vector3(12.6, .1, 13.0), Vector3(-15.0, .1, 5.0), Vector3(11.9, .1, -10.0), Vector3(-6.8, .1, -16.0), Vector3(19, .1, -7.0)]:
		light(q + Vector3.UP * 1.1, Color(1, .62, .32), 2.6, 5.5, {flick = .1, fog = 1.5})
	prop("vintage_grandfather_clock_01", Vector3(-5.2, -.5, 21), 60, 1.0, {rz = 9})
	prop("ship_pinnace", Vector3(-60, -4.0, -46), 64, .8, {rz = 16, rx = -5, col = false})
	prop("ship_pinnace", Vector3(70, -5.0, -10), 200, .7, {rz = -19, col = false})
	K.chunk = "spire"
	K.solid = false
	# the abbey's tower, a long way off, up to its bell
	K.box(Vector3(34, 4, -118), Vector3(9, 22, 9), "moss", .2)
	K.lathe(Vector3(34, 15, -118), [Vector2(6.4, 0), Vector2(.2, 17), Vector2(0, 17)], 4, "slate", false)
	K.solid = true
	moon = spot(Vector3(-9, 34, -70), Vector3(0, 0, 6), Color(.58, .78, .84), 90, 130, 24, {fog = .3, shadow = true, far = 300.0, spec = .12})
	moonl = light(Vector3(0, 16, 4), Color(.40, .60, .68), 20, 52, {far = 200.0, fog = .1, spec = .1})
	dust(Vector3(0, 3, 6), Vector3(50, 6, 70), 160, Color(.8, .95, 1, .28))
	fogbox(Vector3(0, .1, 4), Vector3(90, 1.8, 110), .07, Color(.4, .55, .6))
	probe(Vector3(0, 6, 4), Vector3(68, 26, 96), .5)
	shrine("table", Vector3(-2.4, -.1, 14.2), 90)
	toy(19, Vector3(9.0, .02, 25.0), 30)
	for q in [["tincture", 3, 15, 1], ["shotgun", -12.4, 17.4, 16], ["carbine", 11, 13.2, 80], ["revolver", -14, 3.4, 14], ["vigil", 14.4, .2, 80], ["choir", -10, -9.6, 90], ["harpoon", 10.6, -11.6, 8], ["tincture", -18.4, -13.2, 1], ["tincture", 19, -8.8, 1], ["bomb", 6.8, -17.6, 3], ["pistol", -6, -18, 36]]:
		pick(q[0], Vector3(q[1], .03, q[2]), q[3])

# ------------------------------------------------------------------ the kitchen
func _kit(n: Node3D) -> Node3D:
	kit_n.append(n)
	return n
func _kitchen() -> void:
	K.chunk = "lino"
	K.floor(-4, -3.4, 4, 7, .05, "lino", 0, 1.3)
	K.box(Vector3(0, -.03, 7.04), Vector3(8.1, .16, .1), "boards", .01)
	K.box(Vector3(0, -.03, -3.44), Vector3(8.1, .16, .1), "boards", .01)
	for s in [-1.0, 1.0]:
		K.box(Vector3(s * 4.04, -.03, 1.8), Vector3(.1, .16, 10.5), "boards", .01)
	for n in [prop("dining_table", Vector3(0, .05, 1.4), 90, .85), prop("painted_wooden_chair_01", Vector3(0, .05, 2.75), 180), prop("painted_wooden_chair_01", Vector3(0, .05, .0), 0), prop("painted_wooden_chair_01", Vector3(1.5, .05, 1.4), -90, .74), prop("electric_stove", Vector3(3.5, .05, -1.4), -90), prop("brass_goblets", Vector3(.35, .82, 1.7), 40, .7, {col = false})]:
		_kit(n)
	_kit(piece(func(k):
		# two walls that remember being a room
		k.wall(Vector3(-4, 0, -3.3), Vector3(1.2, 0, -3.3), 2.7, .16, [{x = 1.7, w = 1.5, h = 1.1, y = 1.05, arch = false}], "wallpaper", "panel")
		k.wall(Vector3(4, 0, -3.3), Vector3(4, 0, .8), 1.7, .16, [], "wallpaper", "panel")
		k.box(Vector3(3.55, .45, .2), Vector3(.62, .9, 1.4), "panel", .01)
		k.box(Vector3(3.55, .92, .2), Vector3(.68, .05, 1.5), "slate", .01)
		k.box(Vector3(-3.5, .95, -2.8), Vector3(.7, 1.9, .7), "plaster", .05)
		k.solid = false
		for s in [-1.0, 1.0]:
			for i in 7:
				var x: float = -2.3 + s * (.45 + i * .075)
				k.sweep(PackedVector3Array([Vector3(x, .8, -3.16), Vector3(x + s * .02, 1.5, -3.18), Vector3(x, 2.4, -3.18)]), [Vector2(-.04, -.02), Vector2(0, -.05), Vector2(.04, -.02), Vector2(0, .02)], Vector3.BACK, "hessian", true)
		# three plates
		for q in [[Vector3(0, .80, 2.0), .13], [Vector3(0, .80, .8), .13], [Vector3(.55, .80, 1.4), .09]]:
			k.lathe(q[0], [Vector2(.4 * q[1], 0), Vector2(q[1], .018), Vector2(q[1], .024), Vector2(.6 * q[1], .010), Vector2(0, .008)], 22, "plaster")
		k.lathe(Vector3(0, 2.18, 1.4), [Vector2(.17, 0), Vector2(.16, .02), Vector2(.09, .20), Vector2(.02, .22), Vector2(.006, .3), Vector2(.006, 40)], 14, "plaster")
	, Vector3(0, .05, 0)))
	bulb = light(Vector3(0, 2.2, 1.4), Color(1, .76, .46), 2.6, 11, {flick = .05, shadow = true, fog = .6, att = .7})
	var pn := npc("answerer", Vector3(0, .05, .12), 0, "sitting-idle", 1.0)
	seat = pn
	note("do_table", Vector3(.55, .88, 1.75), 20)
	note("do_book", Vector3(3.5, 1.02, .3), -80)
	if has("ans_dead"):
		_clear_kitchen()
		return
	use(Vector3(0, 1.0, 3.0), "Sit down", _sit, {r = 2.6})
	say(Vector3(0, 1.2, 7.4), Vector3(9, 4, 2.4), ["do1"])
func _clear_kitchen() -> void:
	for n in kit_n:
		if is_instance_valid(n):
			n.queue_free()
	kit_n.clear()
	if seat and is_instance_valid(seat.root):
		seat.root.queue_free()
	seat = {}
	if bulb:
		for q in fl:
			if q[0] == bulb:
				q[1] = 0.0
		bulb.visible = false
	for p in picks.duplicate():
		if p.kind == "note" and is_instance_valid(p.n) and absf(p.n.position.x) < 4.2 and absf(p.n.position.z - 1.0) < 3:
			p.n.visible = false

func _line(id: String, a: Vector3, la: Vector3, b: Vector3, lb: Vector3, fov := 40.0, pad := .7) -> void:
	S.say(id)
	var time: float = S.voice_len(id) + pad
	await shot(a, la, b, lb, time, fov)
	if skip_shot():
		S.hush_voice()
func _sit() -> void:
	cine(true)
	S.play("door_creak", -8)
	await shot(Vector3(0, 1.62, 4.0), Vector3(0, 1.2, 0), Vector3(0, 1.24, 2.9), Vector3(0, 1.25, 0), 2.4, 62)
	var F := Vector3(0, 1.30, .15)
	await _line("do2", Vector3(0, 1.24, 2.7), F, Vector3(.05, 1.24, 2.4), F, 46)
	await _line("do3", Vector3(2.9, 1.5, 3.9), Vector3(0, .95, 1.1), Vector3(2.3, 1.42, 3.7), Vector3(0, 1.0, 1.0), 42)
	await _line("do4", Vector3(0, 1.24, 2.4), F, Vector3(0, 1.24, 2.2), F, 40, .4)
	await _line("do5", Vector3(-.5, 1.3, 3.2), Vector3(.05, 1.5, -8), Vector3(-.75, 1.35, 3.0), Vector3(.0, 1.3, -20), 34)
	await _line("do6", Vector3(0, 1.24, 1.9), F, Vector3(0, 1.24, 1.75), F, 36, .4)
	await _line("do7", Vector3(-.95, 1.36, 1.75), F, Vector3(-.75, 1.34, 1.45), F, 34)
	await _line("do8", Vector3(0, 1.24, 2.6), F, Vector3(0, 1.24, 2.55), F, 46, .5)
	S.music("", 0, 1.5)
	await _line("do9", Vector3(0, 1.22, 1.45), F, Vector3(0, 1.26, 1.02), F + Vector3.UP * .03, 30, .3)
	UI.do_fade(1, .04)
	S.at("devil_roar", Vector3(0, 2, 0), 8, 100)
	S.play("rise_sting", 2)
	await G.wait(.5)
	mark("sat")
	_clear_kitchen()
	G.player.place(Vector3(0, .1, 9.0), 0)
	cine(false)
	UI.do_fade(0, .8)
	_fight()

# ------------------------------------------------------------------ the Answerer
func _fight() -> void:
	director.quiet = true
	for i in 20:
		var a := TAU * i / 20
		ring_b.append(block(Vector3(cos(a) * 24, 3, -3 + sin(a) * 24), Vector3(7.8, 9, .6)))
		ring_b.back().rotation.y = -a + PI * .5
	boss = Bosses.Answerer.new()
	boss.setup("answerer", {arena = Vector3(0, 0, -3), arad = 17.0})
	boss.position = Vector3(0, .05, -6)
	add_child(boss)
	boss.on_phase = _phase
	create_tween().tween_method(func(v): skym.set_shader_parameter("rage", v), 0.0, .35, 4.0)
	S.sting("sting_boss", 2)
	S.music("b_answerer", 2)
	UI.card("THE ANSWERER", "He has never once lied to you")
	boss.intro = false
	boss.fell.connect(_fell)
	for i in int(G.args.get("phase", "0")):
		boss._shift()
func _phase(p: int) -> void:
	if p == 1:
		S.say("do10")
		create_tween().tween_method(func(v): skym.set_shader_parameter("rage", v), .35, .72, 3.0)
		create_tween().tween_property(moonl, "light_color", Color(.85, .22, .14), 3.0)
		create_tween().tween_property(moon, "light_color", Color(1, .35, .25), 3.0)
		air(AIR.merged({fog = Color(.13, .04, .03), amb = Color(.24, .10, .09), gain = Vector3(1.06, .95, .93)}, true), 3.0)
	else:
		S.at("lantern_out", G.player.global_position, 0)
		create_tween().tween_method(func(v): skym.set_shader_parameter("power", v), 1.25, .06, 2.4)
		create_tween().tween_property(moonl, "light_energy", 1.2, 2.4)
		create_tween().tween_property(moon, "light_energy", 0.0, 2.4)
		air(AIR.merged({fog = Color(.03, .03, .035), amb = Color(.05, .06, .075), dens = .03}, true), 2.4)
		G.run.tallow = 100.0
		teach("He is only a voice now. Hold " + UI.keycap("lantern") + " and find him with it.", func(): return boss == null or not is_instance_valid(boss) or boss.dead, 14)
func _fell() -> void:
	mark("ans_dead")
	director.quiet = true
	S.music("", 0, 4.0)
	for b in ring_b:
		b.queue_free()
	ring_b.clear()
	for e in get_tree().get_nodes_in_group("enemy"):
		if e != boss and not e.dead:
			e.die(Vector3.UP, 1, "caul", 1)
	create_tween().tween_method(func(v): skym.set_shader_parameter("power", v), .06, 1.1, 6.0)
	create_tween().tween_method(func(v): skym.set_shader_parameter("rage", v), 1.0, 0.0, 6.0)
	moonl.light_color = Color(.40, .60, .68)
	moon.light_color = Color(.58, .78, .84)
	create_tween().tween_property(moonl, "light_energy", 18.0, 6.0)
	create_tween().tween_property(moon, "light_energy", 80.0, 6.0)
	air(AIR, 5.0)
	await G.wait(6.0 if not G.bot else 1.0)
	await knock3(LD + Vector3.UP, 8)
	await G.wait(.8)
	S.say("do11")
	_ready_low()
func _ready_low() -> void:
	S.music("end", 0, 6.0)
	UI.objective("Open the door")
	create_tween().tween_property(lowl, "light_energy", 7.0, 3.0)
	use(LD + Vector3(0, 1.0, .25), "Open the door", _opened, {r = 2.6})

# ------------------------------------------------------------------ the door
func _low() -> void:
	K.chunk = "low"
	K.box(LD + Vector3(0, -.24, -1.2), Vector3(5.4, .5, 6.4), "stone", .06)
	K.box(LD + Vector3(0, -.36, 2.3), Vector3(5.0, .28, .8), "stone", .05)
	for s in [-1.0, 1.0]:
		K.box(LD + Vector3(s * 1.15, 1.2, -.1), Vector3(1.0, 2.4, 1.1), "stone", .08)
		K.box(LD + Vector3(s * 1.15, 2.6, -.1), Vector3(1.2, .3, 1.3), "stone", .06)
		candles(LD + Vector3(s * 1.95, .01, .9), 9, .35, {e = 1.1, r = 6})
	K.box(LD + Vector3(0, 2.75, -.1), Vector3(3.6, .8, 1.0), "stone", .1)
	K.box(LD + Vector3(0, 2.02, -.1), Vector3(1.4, .74, .9), "stone", .05)
	K.arch_trim(LD + Vector3(0, 0, .46), Kit.arch2(1.24, 1.2, 1.68, 7), .08, .2, "stone")
	low = door(LD, 0, "church", {w = 1.2, h = 1.62, manual = false, keep = false, time = 3.4})
	lowl = light(LD + Vector3(0, .9, .7), Color(1, .78, .5), 1.2, 6, {fog = 2, flick = .1})
	gate_l = light(LD + Vector3(0, .9, -1.4), Color(.86, .95, 1), 0.0, 14, {fog = 8, far = 90.0})
	lows = spot(LD + Vector3(0, 1.0, -4.4), LD + Vector3(0, .5, 6), Color(.86, .95, 1), 0.0, 40, 26, {fog = 14, shadow = true, far = 120.0})
func _opened() -> void:
	director.quiet = true
	cine(true)
	G.player.locked = true
	UI.objective("")
	var E := LD + Vector3(0, 1.05, 2.6)
	S.at("knock", LD + Vector3.UP, -4, 40)
	await shot(E + Vector3(0, .3, .9), LD + Vector3(0, .9, 0), E, LD + Vector3(0, .85, 0), 1.8, 54)
	low.open()
	for q in fl:
		if q[0] == lowl:
			q[1] = .8
	S.play("draught", 2)
	create_tween().tween_property(gate_l, "light_energy", .8, 2.6)
	create_tween().tween_property(lows, "light_energy", 16.0, 2.6)
	back = MeshInstance3D.new()
	var bq := QuadMesh.new()
	bq.size = Vector2(9, 9)
	back.mesh = bq
	back.position = LD + Vector3(0, 1.3, -4.3)
	add_child(back)
	var bm := _glare(Color(.62, .82, .90), 0.0)
	back.material_override = bm
	create_tween().tween_method(func(v): bm.set_shader_parameter("e", v), 0.0, 1.1, 2.6)
	S.say("do12")
	await shot(E, LD + Vector3(0, .85, 0), E + Vector3(0, -.05, -.3), LD + Vector3(0, .85, -.6), 3.6, 52)
	# somebody in a diver's hood, with a lamp, and all the daylight there is behind them
	var nl := npc("diver", LD + Vector3(0, -.02, -3.4), 0, "walk", .97)
	var sil := StandardMaterial3D.new()
	sil.albedo_color = Color(.006, .009, .012)
	sil.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	nl.mesh.material_override = sil
	nl.root.scale = Vector3(.86, .95, .9)
	var coat := piece(func(k):
		k.solid = false
		k.lathe(Vector3.ZERO, [Vector2(.36, .34), Vector2(.33, .5), Vector2(.27, .85), Vector2(.225, 1.08), Vector2(.25, 1.26), Vector2(.255, 1.40), Vector2(.21, 1.49), Vector2(.12, 1.54), Vector2(.125, 1.60), Vector2(.155, 1.70), Vector2(.145, 1.80), Vector2(.09, 1.87), Vector2(0, 1.89)], 28, "hessian", true)
	, Vector3.ZERO, false)
	remove_child(coat)
	nl.root.add_child(coat)
	coat.scale = Vector3(1, 1, .72)
	for c in coat.find_children("*", "MeshInstance3D", true, false):
		c.material_override = sil
	var hood := BoneAttachment3D.new()
	nl.sk.add_child(hood)
	hood.bone_name = "head"
	var hl := MeshInstance3D.new()
	var hq := QuadMesh.new()
	hq.size = Vector2(1.3, 1.3)
	hl.mesh = hq
	hl.material_override = _glare(Color(1, .97, .88), 3.2, true)
	add_child(hl)
	var follow := func(): hl.global_position = hood.global_position + Vector3(.02, .10, .26)
	get_tree().process_frame.connect(follow)
	nl.root.tree_exiting.connect(func(): get_tree().process_frame.disconnect(follow); hl.queue_free())
	var lamp := light(LD + Vector3(.1, 1.7, -2.6), Color(1, .97, .9), 1.2, 7, {fog = 2})
	create_tween().tween_property(nl.root, "position:z", LD.z - 1.15, 3.6)
	create_tween().tween_property(lamp, "position:z", LD.z - .6, 3.6)
	var F := LD + Vector3(0, 1.45, -1.1)
	await _line("en1", E + Vector3(0, -.05, -.3), LD + Vector3(0, .85, -.6), E + Vector3(0, -.05, -.7), F + Vector3(0, -.3, 0), 48, .5)
	nl.ap.play("help-one-arm", .4)
	K.solid = false
	var rope := piece(func(k): k.solid = false; k.sweep(PackedVector3Array([Vector3(.32, 1.0, -.7), Vector3(.36, .5, -.3), Vector3(.2, .04, .3), Vector3(-.2, .03, 1.0), Vector3(.1, .03, 1.7)]), [Vector2(-.018, -.018), Vector2(.018, -.018), Vector2(.018, .018), Vector2(-.018, .018)], Vector3.UP, "hessian", true), LD, false)
	S.at("rope_drag", LD, 0, 20)
	await _line("en2", E + Vector3(-.5, -.5, -.4), F + Vector3(0, -.5, 0), E + Vector3(-.4, -.4, -.9), F + Vector3(0, -.35, 0), 40, .8)
	nl.ap.play("idle-subtle", .5)
	await _line("en3", E + Vector3(0, .0, -.9), F, E + Vector3(0, .0, -1.2), F, 34, 1.0)
	await _line("en4", E + Vector3(.35, .1, -1.2), F, E + Vector3(.25, .1, -1.5), F, 30, .8)
	await _line("en5", E + Vector3(-.3, .1, -1.0), F, E + Vector3(-.3, .1, -1.3), F, 34, .6)
	await _line("en6", E + Vector3(0, -.1, -1.2), F + Vector3(0, -.1, 0), E + Vector3(0, -.1, -1.3), F + Vector3(0, -.12, 0), 34, 1.0)
	await _line("en7", E + Vector3(.1, .12, -1.4), F, E + Vector3(.05, .12, -1.7), F, 27, 1.6)
	# and the sea stands up behind him
	S.music("b_answerer", 1, 2.0)
	S.play("quake", 2)
	S.at("devil_roar", Vector3(0, 2, 0), 4, 100)
	create_tween().tween_method(func(v): skym.set_shader_parameter("rage", v), 0.0, 1.0, 3.0)
	create_tween().tween_property(moonl, "light_color", Color(.85, .16, .10), 3.0)
	air(AIR.merged({fog = Color(.12, .03, .025), amb = Color(.20, .08, .07)}, true), 3.0)
	for i in 16:
		var a := (i - 7.5) * .12
		var r := 15.0 + (i % 3) * 3.5
		crowd.append(npc("shade", Vector3(sin(a) * r * 1.6, -.1, LD.z + cos(a) * r), rad_to_deg(a) + 180, "walk" if i % 2 else "zombie-walk", 1.0 + (i % 4) * .08).root)
	light(Vector3(0, 2.6, -12), Color(1, .16, .06), 26, 26, {far = 90.0, fog = 2})
	walkers = true
	await _line("en8", LD + Vector3(-.4, 1.5, .9), Vector3(0, 1.2, -8), LD + Vector3(-.2, 1.5, .6), Vector3(0, 1.1, -10), 56, .6)
	await _line("en9", LD + Vector3(0, 1.3, 2.3), F, LD + Vector3(0, 1.3, 1.6), F, 40, .2)
	walkers = false
	low.shut()
	S.play("door_slam", 6)
	G.player.shake(1)
	UI.do_fade(1, .03)
	S.music("", 0, .3)
	S.hush_voice()
	for c in crowd:
		if is_instance_valid(c):
			c.queue_free()
	crowd.clear()
	nl.root.queue_free()
	lamp.queue_free()
	rope.queue_free()
	back.queue_free()
	mark("shut")
	await G.wait(1.0)
	S.say("en10", {vol = -5})
	await S.said()
	await G.wait(.6)
	S.say("en11")
	await S.said()
	ckpt("hold", Vector3(0, .1, -20), 0)
	_hold()
func _glare(c: Color, e: float, face := false) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	var h := Shader.new()
	h.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 c; uniform float e; uniform bool face; global uniform float g_time;
void vertex() { if (face) { MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); } }
void fragment() { vec2 p = UV * 2.0 - 1.0; float r = length(p); float a = atan(p.y, p.x);
	float g = pow(max(1.0 - r, 0.0), 3.0) * 0.5 + smoothstep(0.10, 0.04, r) * float(face) + pow(max(1.0 - r, 0.0), 2.0) * 0.10 * pow(abs(sin(a * 3.0 + g_time * 0.05)), 12.0);
	ALBEDO = c * e * g; ALPHA = 1.0; }"""
	m.shader = h
	m.set_shader_parameter("c", Vector3(c.r, c.g, c.b))
	m.set_shader_parameter("e", e)
	m.set_shader_parameter("face", face)
	return m

# ------------------------------------------------------------------ hold it
func _hold() -> void:
	G.cinematic = true
	UI.bars(true)
	UI.show_hud(false)
	G.player.arsenal.visible = false
	G.player.locked = true
	air(AIR.merged({fog = Color(.04, .03, .03), amb = Color(.10, .09, .09), dens = .02, expo = 1.5}, true), 0.0)
	skym.set_shader_parameter("rage", .8)
	moonl.light_energy = 3.0
	moon.light_energy = 0.0
	gate_l.light_energy = 0.0
	lows.light_energy = 0.0
	for q in fl:
		if q[0] == lowl:
			q[1] = 2.2
	gl = light(LD + Vector3(0, .1, -.5), Color(.86, .95, 1), 2.4, 3.4, {fog = 3})
	gs = spot(LD + Vector3(0, .9, -1.6), LD + Vector3(0, .8, 4), Color(.9, .96, 1), 0.0, 12, 34, {fog = 10, shadow = true})
	light(LD + Vector3(-.7, 1.5, 1.5), Color(1, .66, .36), 2.0, 4, {flick = .12})
	text("THREE KNOCKS ARE LOVE.\nDO NOT ANSWER.", LD + Vector3(0, 1.93, .37), 0, .125, Color(.95, .78, .5), true)
	if not "do_last" in G.run.lore:
		G.run.lore.append("do_last")
	me = npc("diver", LD + Vector3(.02, .01, .66), 176, "push")
	me.ap.speed_scale = .35
	layer = CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	var V := get_viewport().get_visible_rect().size
	cr = UI._lab(UI.credits_text(), 27, UI.fell)
	cr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cr.add_theme_constant_override("line_spacing", 6)
	root.add_child(cr)
	cr.position = Vector2(V.x * .62, V.y)
	cr.size.x = V.x * .34
	hp = UI._lab("HOLD   E", 34, UI.fellsc if "fellsc" in UI else UI.fell)
	hp.text = "HOLD   " + (OS.get_keycode_string(_usekey()) if _usekey() else "E")
	hp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(hp)
	hp.position = Vector2(V.x * .5 - 300, V.y * .905)
	hp.size.x = 600
	bar = ColorRect.new()
	bar.color = Color(1, .30, .12, .9)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar)
	if not ccam:
		await shot(LD + Vector3(-1.15, 1.42, 2.1), LD + Vector3(.1, 1.0, 0), LD + Vector3(-1.15, 1.42, 2.1), LD + Vector3(.1, 1.0, 0), .05, 50)
	ccam.current = true
	S.stop_loops(.5)
	S.loop("amb", "amb_deep", -14)
	UI.do_fade(0, 2.0)
	hold_on = true
	gap = .12
	kn = 5.0
func _usekey() -> int:
	for e in InputMap.action_get_events("use"):
		if e is InputEventKey:
			return e.physical_keycode if e.physical_keycode else e.keycode
	return 0
const EV := [[6.0, "hd1"], [16.0, "hd2"], [27.0, "hd3"], [40.0, "hd5"], [54.0, "hd4"], [66.0, "hd6"], [84.0, "hd7"]]
func _holding(d: float) -> void:
	var h: bool = Input.is_action_pressed("use") or Input.is_action_pressed("fire") or G.bot or G.args.has("auto")
	var sp := 12.0 if G.bot else 1.0
	if h:
		gap = move_toward(gap, 0, d * .55)
		ht += d * sp
	else:
		gap = move_toward(gap, 1, d * (.10 + .10 * gap))
		creak -= d
		if creak < 0:
			creak = 2.3
			S.at("door_creak", LD + Vector3.UP, 0, 30)
			UI.unreal = maxf(UI.unreal, .5)
	for q in low.leaves:
		q[0].rotation.y = -gap * 1.15 * (-1.0 if q[2] > 0 else 1.0) * (1.0 + sin(G.t * 23) * .02 * gap)
	gl.light_energy = 2.4 + gap * 10 + sin(G.t * 1.1) * .4
	gs.light_energy = gap * 60
	var red := clampf(gap * 1.5, 0, 1)
	moonl.light_energy = 3.0 + red * 26
	moonl.light_color = Color(.5, .5, .55).lerp(Color(1, .14, .05), red)
	skym.set_shader_parameter("rage", .3 + gap)
	var j := (.004 + .03 * gap) if not h else .0025
	var push := .10 if h else 0.0
	ccam.fov = lerpf(ccam.fov, 46 if h else 52, 1 - exp(-3 * d))
	var tp := LD + Vector3(-1.15, 1.42, 2.1 - push) + Vector3(sin(G.t * 1.3), sin(G.t * 1.7), 0) * .008 + G.rv(j)
	ccam.look_at_from_position(ccam.position.lerp(tp, 1 - exp(-4 * d)) if ccam.position.distance_to(tp) < 2 else tp, LD + Vector3(.80, 1.12, 0))
	me.root.position.z = LD.z + .66 + gap * .34
	me.root.position.y = LD.y + .01 + (sin(G.t * 9) * .006 if gap > .02 else 0.0)
	var V := get_viewport().get_visible_rect().size
	cr.position.y = lerpf(V.y * .98, -cr.size.y - 20, clampf(ht / (HT - 16.0), 0, 1))
	hp.modulate.a = (.0 if h and ht > 7 else (.55 + .45 * sin(G.t * 5))) if ht < HT - 10 else 0.0
	bar.size = Vector2(gap * 420, 3)
	bar.position = Vector2(V.x * .5 - gap * 210, V.y * .972)
	kn -= d * sp
	if kn < 0 and ht < HT - 22:
		kn = lerpf(13.0, 19.0, ht / HT)
		knock3(LD + Vector3(0, .9, 0), 4.0 - ht * .05)
	if evi < EV.size() and ht > EV[evi][0]:
		S.say(EV[evi][1], {vol = -4.0 if evi != 6 else 1.0})
		evi += 1
	full = full + d if gap > .97 else 0.0
	if full > 1.6:
		hold_on = false
		_failed()
	elif ht > HT:
		hold_on = false
		_done()
func _failed() -> void:
	S.play("devil_roar", 4)
	S.play("death_sting", 0)
	UI.do_fade(1, .25)
	await G.wait(1.6)
	UI.card("IT WENT PAST YOU", "She was standing in the way")
	await G.wait(4.6)
	layer.queue_free()
	full = 0.0
	ht = maxf(0, ht - 20.0)
	evi = 0
	while evi < EV.size() and EV[evi][0] < ht:
		evi += 1
	_hold()
func _done() -> void:
	S.hush_voice()
	hp.visible = false
	bar.visible = false
	S.loop("amb", "amb_deep", -30)
	await G.wait(6.0 if not G.bot else .3)
	# one knock. Hers
	S.at("knock", LD + Vector3(0, .5, 0), -8, 30, .01)
	await G.wait(3.2 if not G.bot else .2)
	S.music("end", 0, 5.0)
	var rope := piece(func(k): k.solid = false; k.sweep(PackedVector3Array([Vector3(.14, .02, -1.6), Vector3(.12, .02, -.5), Vector3(.18, .02, 0), Vector3(.02, .02, .35), Vector3(.24, .02, .62), Vector3(.08, .03, .84)]), [Vector2(-.026, -.026), Vector2(.026, -.026), Vector2(.026, .026), Vector2(-.026, .026)], Vector3.UP, "hessian", true), LD + Vector3(0, 0, -1.3), false)
	S.at("rope_drag", LD, 2, 20)
	create_tween().tween_property(rope, "position:z", LD.z, 3.4).set_trans(Tween.TRANS_SINE)
	me.ap.play("idle-hurt", .9)
	create_tween().tween_property(me.root, "position", LD + Vector3(-1.0, .01, 1.25), 1.6)
	await shot(ccam.position, LD + Vector3(.5, .8, .1), LD + Vector3(.75, .62, 1.75), LD + Vector3(.10, .10, .30), 5.0, 44)
	# and he ties it to the handle, on the inside
	UI.do_fade(1, 1.2)
	await G.wait(1.6 if not G.bot else .2)
	me.root.queue_free()
	me = npc("diver", LD + Vector3(-.42, .01, .50), 8, "sit-ground-crying")
	me.ap.speed_scale = .5
	rope.queue_free()
	piece(func(k):
		k.solid = false
		var sq := [Vector2(-.015, -.015), Vector2(.015, -.015), Vector2(.015, .015), Vector2(-.015, .015)]
		var c := PackedVector3Array([Vector3(.15, .02, -.3), Vector3(.15, .02, .08), Vector3(.12, .30, .13)])
		for i in 22:
			c.append(Vector3(cos(i * .95) * .062, .62 + i * .0075, .125 + sin(i * .95) * .05))
		k.sweep(c, sq, Vector3.RIGHT, "hessian", true)
		k.sweep(PackedVector3Array([Vector3(-.10, .72, .10), Vector3(-.03, .72, .15), Vector3(.10, .72, .10)]), sq, Vector3.UP, "iron", true)
	, LD, false)
	UI.do_fade(0, 1.6)
	S.say("hd8")
	await shot(LD + Vector3(.42, .84, 1.0), LD + Vector3(.02, .68, .1), LD + Vector3(.7, .95, 2.2), LD + Vector3(-.12, .66, 0), 9.0, 42)
	ended = true
	G.profile.finished = true
	if not G.args.has("nosave"):
		G.save_profile()
	await shot(LD + Vector3(.7, .95, 2.2), LD + Vector3(-.12, .66, 0), LD + Vector3(0, 2.2, 15), LD + Vector3(0, 1.9, 0), 11.0, 42)
	UI.do_fade(1, 3.0)
	await G.wait(3.4 if not G.bot else .3)
	var t1: Label = UI._lab("DREAD", 120, UI.fell)
	t1.set_anchors_preset(Control.PRESET_FULL_RECT)
	t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t1.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	layer.layer = 120
	cr.visible = false
	layer.add_child(t1)
	t1.modulate.a = 0
	create_tween().tween_property(t1, "modulate:a", 1.0, 2.5)
	await G.wait(7.0 if not G.bot else .3)
	create_tween().tween_property(t1, "modulate:a", 0.0, 2.5)
	await G.wait(3.0 if not G.bot else .3)
	print("  ENDING REACHED")
	done = true
	S.music("", 0, 2.0)
	G.main.to_menu()
func live(d: float) -> void:
	if boss and is_instance_valid(boss) and not boss.dead and not boss.intro:
		boss_bar(boss)
	if walkers:
		for c in crowd:
			c.position += (LD - c.position).normalized() * d * 1.1 * Vector3(1, 0, 1)
	if hold_on:
		_holding(d)
func begin(cp: String) -> void:
	S.space(.55, .22)
	S.loop("amb", "amb_void", -8)
	if has("shut") or cp == "hold":
		_clear_kitchen()
		_hold()
		return
	S.music("door", 0)
	match G.args.get("scene", ""):
		"sit": _sit(); return
		"fight": _clear_kitchen(); G.player.place(Vector3(0, .1, 6.0), 0); _fight(); return
		"open": _clear_kitchen(); lowl.light_energy = 7.0; _opened(); return
		"hold": _clear_kitchen(); _hold(); return
		"tie": _clear_kitchen(); _hold(); ht = HT - 1.0; evi = 7; return
	if has("ans_dead"):
		_ready_low()
		return
	UI.objective("There is a light on")
	if cp == "" and not G.args.has("shot"):
		UI.card("THE LOW DOOR", "There are fourteen stairs")
