extends Level
## The Lamp Room. The last lit place. It gets a little less lit every time he comes back.
var s := 1; var an := {}; var md := {}; var way: Door; var q_an := []; var q_md := []; var idle_a := ["an15", "an16", "an17"]; var idle_m := ["md11", "md5", "md2"]; var hamt := 1.0; var lamp_l: OmniLight3D; var met := false; var big: Node3D
const DOWN := {1: ["THE FIRST STAIR", "The Ossuary"], 3: ["THE SECOND STAIR", "It smells of toast"], 5: ["THE THIRD STAIR", "It smells of the harbour"], 7: ["THE FOURTH STAIR", "It is warm"], 9: ["THE FIFTH STAIR", "It is breathing"], 11: ["THE LAST STAIR", ""]}
func build() -> void:
	s = clampi(G.run.step, 1, 11)
	is_hub = true
	tail = "hall"
	var late := s >= 11
	var f := s / 11.0
	air({fog = Color(.13, .095, .065) if not late else Color(.05, .06, .09), dens = .020, amb = Color(.17, .19, .23) if not late else Color(.09, .11, .16), ambe = 1.7 - f * .6, sat = .80, wet = .12 + f * .4, corrupt = maxf(f - .35, 0) * .75, far = .004, expo = 1.55, gain = Vector3(.98, 1.0, 1.02) if not late else Vector3(.92, .98, 1.1)})
	starts[""] = [Vector3(0, .05, 6.6), 0.0]
	director.amb = ["far_stone", "far_creak", "far_chain", "far_door"]
	room({x = 0, z = 0, w = 19, d = 19, h = 9.6, spring = 4.8, wall = "stone2", floor = "flag", bays = [3, 3], cols = "cluster", colr = .46, n = [[0, 2.4, 3.6]], s = [[0, 1.5, 2.2]], e = [[0, 4.4, 4.2]], ww = [[0, 4.0, 4.0]], chunk = "main"})
	K.chunk = "main2"
	# the lamp
	K.lathe(Vector3.ZERO, [Vector2(2.5, 0), Vector2(2.5, .22), Vector2(2.1, .28), Vector2(2.1, .46), Vector2(1.7, .52), Vector2(1.7, .60), Vector2(0, .60)], 24, "blackmarble")
	K.lathe(Vector3(0, .6, 0), [Vector2(.7, 0), Vector2(.5, .2), Vector2(.22, .5), Vector2(.2, 1.0), Vector2(.5, 1.25), Vector2(.95, 1.4), Vector2(1.05, 1.6), Vector2(.9, 1.55), Vector2(0, 1.45)], 20, "gold")
	K.solid = false
	for i in 8:
		var a := TAU * i / 8
		K.sweep(PackedVector3Array([Vector3(cos(a) * .95, 2.2, sin(a) * .95), Vector3(cos(a) * 1.15, 3.2, sin(a) * 1.15), Vector3(cos(a) * .9, 4.2, sin(a) * .9), Vector3(cos(a) * .2, 4.9, sin(a) * .2)]), [Vector2(-.04, -.04), Vector2(.04, -.04), Vector2(.04, .04), Vector2(-.04, .04)], Vector3.UP.cross(Vector3(cos(a), 0, sin(a))), "gold", true)
	K.lathe(Vector3(0, 4.85, 0), [Vector2(.28, 0), Vector2(.35, .12), Vector2(.12, .3), Vector2(.05, .7), Vector2(0, .7)], 14, "gold")
	K.solid = true
	chain(Vector3(0, 9.3, 0), 3.7)
	if not late:
		var k := lerpf(1.7, .8, f)
		lamp_l = flame(Vector3(0, 2.2, 0), "torch", k, {e = lerpf(8.0, 3.6, f), r = 17.0, shadow = true})
		light(Vector3(0, 3.8, 0), Color(1, .62, .28), lerpf(3.2, 1.2, f), 15, {flick = .06, fog = .4})
	else:
		light(Vector3(0, 2.6, 0), Color(.30, .42, .8), 1.0, 9, {fog = 2})
		dust(Vector3(0, 3, 0), Vector3(1, 3, 1), 20, Color(.5, .5, .55, .6))
	for i in 46:
		var a := TAU * i / 46.0 + randf() * .1
		if not late or i % 9 == 0:
			candle(Vector3(cos(a), .46 / 1.0, sin(a)) * Vector3(1.95, 1, 1.95), randf_range(.07, .3))
	# a hundred small lamps that other people carried down
	for i in 30:
		var a := i * 2.399
		var r := 2.6 + sqrt(i / 30.0) * 6.2
		var p := Vector3(cos(a) * r, 0, sin(a) * r)
		if absf(p.x) > 8.4 or absf(p.z) > 8.4:
			continue
		var y := 3.5 + fmod(i * 1.31, 2.2)
		chain(p + Vector3.UP * 7.0, 7.0 - y - .45)
		prop(["wooden_lantern_01", "Lantern_01"][i % 2], p + Vector3.UP * y, i * 40, [1.0, 1.5][i % 2], {col = false})
		if i % 5 == 0 and not late:
			light(p + Vector3.UP * (y - .1), Color(1, .6, .28), 1.1 * (1.0 - f * .5), 5.5, {flick = .05, fog = .7})
	for x in [-6.2, 6.2]:
		window(Vector3(x, 2.4, -9.1), 0, 1.7, 4.6, {e = .5, cols = [Color(.6, .3, .05), Color(.6, .07, .05), Color(1, .72, .25)]})
	prop("gothic_statue", Vector3(-8.2, 0, -7.9), 45, 1.2)
	prop("gothic_statue", Vector3(8.2, 0, -7.9), -45, 1.2)
	for q in [Vector3(-3.4, 0, 8.0), Vector3(3.3, 0, 8.1), Vector3(-7.8, 0, 7.6), Vector3(7.8, 0, 7.7)]:
		candles(q, 9 if not late else 2, .45, {e = 1.5 if not late else .5})
	for x in [-2.0, 2.0]:
		if not late or x > 0:
			torch(Vector3(x, 2.5, -9.14), 0)
	dust(Vector3(0, 4, 0), Vector3(17, 7, 17), 120, Color(1, .8, .5, .35))
	probe(Vector3(0, 4, 0), Vector3(19.6, 10, 19.6), .9)
	# where he came in
	K.wall(Vector3(-2, 0, 10.3), Vector3(2, 0, 10.3), 3, .5, [{x = 2.0, w = 1.25, h = 1.75}], "blackmarble", "ashlar")
	door(Vector3(0, 0, 10.05), 0, "church", {w = 1.2, h = 1.62, manual = false})
	text("THREE KNOCKS ARE GRIEF", Vector3(0, 2.9, 9.12), 180, .22, Color(.7, .55, .35), true)
	light(Vector3(-3.4, 2.2, 5.0), Color(1, .76, .5), 1.6, 4.5)
	light(Vector3(0, .2, 9.7), Color(.3, .5, .8), .9, 3, {flick = .3})
	# the way down
	way = door(Vector3(0, 0, -9.5), 0, "castle", {w = 2.3, h = 3.2, locked = s == 1, why = "Talk to them first", keep = false})
	stairwell(Vector3(0, 0, -9.8), Vector3(0, -3.6, -17.0), 2.4, 3.6, "stone2", "flag")
	K.floor(-1.3, -24, 1.3, -17, -3.6, "flag")
	light(Vector3(0, -1.4, -15.5), [Color(1, .5, .2), Color(.5, .6, 1), Color(1, .8, .5), Color(.2, .8, .8), Color(1, .3, .1), Color(1, .1, .05)][clampi((s - 1) / 2, 0, 5)], 2.6, 8, {fog = 4, flick = .12})
	exit(Vector3(0, -2.4, -16.0), Vector3(3, 3, 1.6))
	text(DOWN[s][0] if DOWN.has(s) else "", Vector3(0, 4.35, -9.1), 0, .30, Color(.8, .6, .35), true)
	_library(late)
	_forge(late)
	_people(late)
	_water(late)
	route = [[Vector3(-2.6, 1.3, 3.2), "use"], func(): return S.vq.is_empty() or G.args.has("fast"), Vector3(14.7, 0, -.4), [Vector3(16.3, 1.4, -.9), "use"], Vector3(6, 0, 0), Vector3(0, 0, -8), Vector3(0, -3.6, -16.4)]
	if s < 11:
		route.insert(1, [Vector3(-2.6, 1.3, 3.2), "use"])
func _water(late: bool) -> void:
	if s >= 7:
		water(-9.2, -9.2, 9.2, 9.2, .035 if s < 9 else .07, "dread", {safe = true})
	if late:
		fogbox(Vector3(0, .5, 0), Vector3(19, 1.4, 19), .7, Color(.35, .4, .5))
func _library(late: bool) -> void:
	room({x = -14.5, z = 0, w = 10, d = 9, h = 5.2, wall = "plaster2", floor = "boards", cm = "stone2", skip = "e", bays = [2, 2], chunk = "lib"})
	K.chunk = "lib"
	for q in [[-19.0, -3.2, 90], [-19.0, -1.6, 90], [-19.0, 1.7, 90], [-19.0, 3.3, 90], [-16.6, -4.0, 0], [-12.0, 4.0, 180]]:
		prop("wooden_bookshelf_worn", Vector3(q[0], 0, q[1]), q[2])
	prop("GothicBed_01", Vector3(-11.4, 0, -3.0), 0)
	prop("GothicCommode_01", Vector3(-13.4, 0, -4.0), 0)
	prop("dining_table", Vector3(-15.0, 0, .4), 90, .8)
	prop("painted_wooden_chair_01", Vector3(-13.9, 0, .5), -80)
	prop("book_encyclopedia_set_01", Vector3(-15.1, .74, -.3), 70, 1.0, {col = false})
	prop("vintage_microscope", Vector3(-15.2, .74, 1.0), 30, 1.0, {col = false})
	prop("chemistry_set", Vector3(-15.0, .74, .35), 90, .7, {col = false})
	prop("Rockingchair_01", Vector3(-17.2, 0, 3.4), 140)
	candles(Vector3(-14.8, .74, -.75), 5, .1, {e = 2.2 if not late else 1.0, r = 8, shadow = true})
	candles(Vector3(-13.4, 1.19, -4.0), 6, .3, {e = 1.2})
	note("hu_wick", Vector3(-14.7, .75, .1), 60)
	use(Vector3(-15.0, .95, .7), "Study at the desk", func(): UI.kit("RESEARCH"), {once = false})
	if s >= 3:
		note("hu_roll", Vector3(-13.2, 1.2, -3.8), 10)
	if s >= 5:
		note("hu_song", Vector3(-15.3, .75, -.1), 100)
	if s >= 9:
		note("hu_letter", Vector3(-11.4, .78, -2.4), 20)
	if s >= 7:
		note("hu_shell", Vector3(-10.6, .02, 3.4), 20)
	text("ALL OF THEM HAD REASONS", Vector3(-14.5, 3.0, 4.6), 180, .24)
	text("411 names", Vector3(-19.4, 2.7, 0.1), 90, .3)
	# Nell's shelf
	K.box(Vector3(-14.6, 1.1, 4.45), Vector3(3.4, .06, .34), "oak", .01)
	K.box(Vector3(-14.6, 1.6, 4.45), Vector3(3.4, .06, .34), "oak", .01)
	var n := 0
	for i in G.run.toys:
		var p := Vector3(-16.1 + (n % 11) * .30, 1.13 + (n / 11) * .5, 4.43)
		_toyshow(int(i), p)
		n += 1
	if n:
		light(Vector3(-14.6, 1.9, 3.9), Color(.75, .85, 1), .9 + n * .05, 3.4)
		use(Vector3(-14.6, 1.45, 4.4), "Nell's things   %d / 21" % n, func(): S.play("musicbox_ding", -4); S.at("musicbox_far", Vector3(-14.6, 1.4, 4.4), 2, 14), {once = false})
		if n >= 21 and not G.flag("all_toys"):
			G.set_flag("all_toys")
			UI.banner("EVERY ONE OF THEM", "She kept the ones she thought you would look for")
			G.give("relic", 2)
func _toyshow(i: int, p: Vector3) -> void:
	if i == 0:
		prop("rubber_duck_toy", p, 20, .5, {col = false})
	elif i == 1:
		prop("carved_wooden_elephant", p, 200, 1.3, {col = false})
	else:
		var n := piece(func(k): k.lathe(Vector3.ZERO, [[Vector2(.05, 0), Vector2(.07, .04), Vector2(.02, .11), Vector2(0, .12)], [Vector2(.045, 0), Vector2(.05, .05), Vector2(.03, .09), Vector2(.035, .13), Vector2(0, .15)], [Vector2(.02, 0), Vector2(.07, .03), Vector2(.07, .05), Vector2(.015, .09), Vector2(0, .14)]][i % 3], 12, "leather", false), p, false)
		for m in n.find_children("*", "MeshInstance3D", true, false):
			m.material_override = M.plain(Color.from_hsv(fmod(i * .137, 1.0), .55, .55), .45)
func _forge(late: bool) -> void:
	room({x = 14.5, z = 0, w = 10, d = 10, h = 5.4, wall = "brick", floor = "slate", cm = "brick", skip = "w", ceil = "barrel", ribs = 2.5, bays = [2, 2], chunk = "forge"})
	K.chunk = "forge"
	K.box(Vector3(18.6, .5, -3.0), Vector3(1.8, 1.0, 2.6), "brick", .04)
	K.box(Vector3(18.9, 2.9, -3.0), Vector3(1.3, 3.0, 2.8), "brick", .05)
	K.box(Vector3(18.4, 1.03, -3.0), Vector3(1.2, .12, 1.9), "cinder", .04)
	for z in [-3.5, -2.6]:
		flame(Vector3(18.4, 1.0, z), "torch", 1.0, {e = 4.2, r = 10.0, shadow = z < -3})
	K.lathe(Vector3(16.4, 0, -1.7), [Vector2(.32, 0), Vector2(.30, .5), Vector2(.28, .55), Vector2(0, .55)], 10, "oak")
	K.box(Vector3(16.4, .70, -1.7), Vector3(.24, .30, .34), "iron", .03)
	K.box(Vector3(16.4, .90, -1.7), Vector3(.26, .14, .74), "iron", .03)
	prop("bench_vice_01", Vector3(15.4, 0, 3.9), 180, .95)
	prop("metal_tool_chest", Vector3(17.6, 0, 4.3), 180)
	prop("drill_press_01", Vector3(18.9, 0, 3.2), -90)
	prop("old_military_compressor", Vector3(18.4, 0, .7), 0)
	prop("sledgehammer_01", Vector3(17.4, .05, -4.4), 20, 1.0, {rx = -12, col = false})
	prop("wine_barrel_01", Vector3(11.6, 0, 4.2), 0)
	prop("wooden_crate_01", Vector3(12.6, 0, 4.3), 12)
	for w in ["shotgun", "carbine", "revolver", "harpoon", "vigil"]:
		if w in G.run.weapons:
			var i := ["shotgun", "carbine", "revolver", "harpoon", "vigil"].find(w)
			var r := Node3D.new()
			add_child(r)
			r.position = Vector3(12.4 + i * 1.0, 2.0, -4.52)
			r.rotation = Vector3(0, 0, .5)
			_part(r, w, "", Vector3.ZERO, .9, ["hell"] if not G.forged(w) else [])
	K.solid = false
	K.box(Vector3(14.4, 1.75, -4.62), Vector3(5.4, .06, .08), "iron", .01)
	K.box(Vector3(14.4, 2.35, -4.62), Vector3(5.4, .06, .08), "iron", .01)
	K.solid = true
	light(Vector3(14.4, 2.7, -3.2), Color(1, .75, .5), 3.6, 6)
	light(Vector3(15.3, 2.3, -.1), Color(1, .74, .48), 2.4, 5)
	light(Vector3(15.0, 2.4, 2.6), Color(1, .65, .35), 1.8, 6, {flick = .05})
	use(Vector3(15.4, 1.1, 3.4), "The workbench", func(): UI.kit("CRAFT"), {once = false, r = 2.8})
	use(Vector3(16.4, 1.0, -1.7), "The anvil: hellforge a weapon", func(): UI.kit("ARSENAL"), {once = false})
	note("hu_maud", Vector3(14.9, .98, 3.7), 170)
	if s >= 5:
		for q in [[Vector3(11.4, 0, -3.8), "iron", 14], [Vector3(11.9, 0, -4.0), "bone", 12], [Vector3(12.6, .42, 4.3), "ichor", 12]]:
			pick(q[1], q[0], q[2])
	# anything he walked past, somebody else did not
	var nlost := 0
	for q in [[3, "carbine", 68], [5, "harpoon", 6], [7, "revolver", 18], [9, "vigil", 100], [11, "choir", 90]]:
		if s >= q[0] and not q[1] in G.run.weapons:
			var wn: String = q[1]
			var wa: int = q[2]
			pick("gun:" + wn, Vector3(12.6 + nlost * .9, 1.0, -3.7), 1, {cb = func(): G.give_ammo(wn, wa); S.say("md11")})
			nlost += 1
	if nlost > 0:
		K.box(Vector3(13.6, .42, -3.7), Vector3(4.6, .84, .6), "oak", .03)
		text("YOU DROPPED THESE", Vector3(13.6, 1.45, -4.55), 0, .2)
	var stock := Vector3(12.0, .03, 2.8)
	for i in G.run.weapons.size():
		pick(G.run.weapons[i], stock + Vector3((i % 4) * .5, 0, (i / 4) * .5 - .4), maxi(int(Data.W[G.run.weapons[i]].mag), 4))
	pick("tincture", Vector3(13.8, .95, 3.9), 1)
	pick("tallow", Vector3(-15.6, .75, 1.2), 1)

# ------------------------------------------------------------------ the two who stayed
func _people(late: bool) -> void:
	K.chunk = "main2"
	K.box(Vector3(-2.75, .25, 3.35), Vector3(1.5, .5, .6), "oak", .03)
	var ap := Vector3(-2.7, .04, 3.3)
	an = npc("anselm", ap, 160, "sitting-idle")
	block(ap + Vector3(0, .7, 0), Vector3(.7, 1.4, .7))
	md = npc("maud", Vector3(16.35, 0, -.95), 180, "hammering")
	block(Vector3(16.35, .8, -.9), Vector3(.6, 1.7, .6))
	_hold(md, "ornate_war_hammer", Vector3(0, .06, .02), Vector3(0, 0, PI / 2), .55)
	q_an = {1: ["an5", "an6"], 3: ["an7", "an14"], 5: ["an8"], 7: ["an9"], 9: ["an10", "an17"], 11: ["an11", "an12", "an13"]}.get(s, []).duplicate()
	q_md = {1: ["md1", "md2", "md3"], 3: ["md4", "md12"], 5: ["md6"], 7: ["md7", "md10"], 9: ["md8"], 11: ["md9"]}.get(s, []).duplicate()
	use(an.root, "Sit with Anselm" if late else "Speak to Anselm", _anselm, {once = false, r = 2.9, off = Vector3(0, 1.15, 0)})
	use(md.root, "Speak to Maud", _maud, {once = false, r = 2.9, off = Vector3(0, 1.4, 0)})
func _hold(r: Dictionary, p: String, off: Vector3, rot: Vector3, sc: float) -> void:
	var sk: Skeleton3D = r.root.find_children("*", "Skeleton3D", true, false)[0]
	var at := BoneAttachment3D.new()
	at.bone_name = "hand_r"
	sk.add_child(at)
	var c: Node3D = _tmpl(p).duplicate()
	at.add_child(c)
	c.position = off
	c.rotation = rot
	c.scale = Vector3.ONE * sc
func _anselm() -> void:
	if q_an.is_empty():
		if S.vq.size() or not S.vcur.is_empty():
			return
		S.say(idle_a.pick_random(), {at = an.root})
		return
	S.say(q_an, {at = an.root, gap = .7})
	q_an.clear()
	mark("an")
	_ready_to_go()
	if s == 11:
		await G.wait(1.0)
		look(an.root.global_position + Vector3.UP * 1.1, 2.0)
func _maud() -> void:
	if q_md.is_empty():
		if S.vq.is_empty() and S.vcur.is_empty():
			S.say(idle_m.pick_random(), {at = md.root})
		UI.kit("CRAFT")
		return
	S.say(q_md, {at = md.root, gap = .6})
	q_md.clear()
	mark("md")
	md.ap.play("idle-talking", .4)
	hamt = 9e9
	await G.wait(3.2)
	match s:
		1:
			G.give_weapon("shotgun")
			G.give_ammo("shotgun", 12)
			UI.objective("")
			await G.wait(4.0)
			teach("The bench makes powder and medicine. The desk makes sense of what you have seen. The anvil makes things worse.", func(): return false, 8)
		3:
			G.give("relic", 1)
			await G.wait(2.0)
			UI.banner("HELLFORGE", "Bring reliquaries to the anvil. Ordinary guns will learn to hate.")
		7:
			G.give_weapon("censer")
			G.give_ammo("censer", 8)
		11:
			G.give("relic", 2)
			G.give("bomb", 3)
			G.give("tincture", 3)
			for w in G.run.weapons:
				G.run.ammo[w] = G.ammo_max(w)
			G.run.tallow = 100.0
			UI.banner("EVERYTHING SHE HAD LEFT", "All ammunition filled. Two reliquaries. She has let the fire go out.")
	if s != 11:
		await G.wait(4)
		md.ap.play("hammering", .5)
		hamt = 1.0
	_ready_to_go()
func _ready_to_go() -> void:
	if has("an") and (has("md") or s > 1):
		way.unlock()
		UI.objective("Take the stair" if s < 11 else "The last stair")
func live(d: float) -> void:
	hamt -= d
	if hamt < 0:
		hamt = 1.28
		if G.player.global_position.distance_to(md.root.global_position) < 16:
			S.at("hit_metal", Vector3(16.4, 1.0, -1.7), -9, 26, .12)
			Fx.burst("sparks", Vector3(16.4, 1.0, -1.7), Vector3.UP, 1, .5)
	if exiting():
		return
func exiting() -> bool:
	return done
func begin(_cp: String) -> void:
	S.space(.7, .28)
	S.loop("amb", "amb_hub", -9)
	S.loop("amb2", "amb_drips", -20 + s)
	S.music("hub" if s < 11 else "door", 0)
	G.run.hp = G.max_hp()
	G.run.dread = 0.0
	G.player.lamp_on = false
	if G.args.has("shot"):
		return
	if s == 1 and not has("woke"):
		mark("woke")
		if not G.bot:
			cine(true)
			S.play("surface", -4)
			S.say(["an1"], {gap = 1.4})
			await shot(Vector3(.4, .25, 5.6), Vector3(.2, 6, 3.6), Vector3(-.2, .5, 5.7), Vector3(-1.9, 1.2, 3.4), 6.0, 62)
			S.say(["an2", "an3", "an4"], {gap = .6})
			await shot(Vector3(-1.2, 1.35, 5.0), Vector3(-2.7, 1.15, 3.3), Vector3(-1.6, 1.4, 4.8), Vector3(-2.7, 1.2, 3.3), 11.0, 42)
			cine(false)
			UI.card("THE LAMP ROOM", "The last lit place")
		UI.objective("Speak to Anselm, and to the woman at the forge")
		return
	UI.objective({3: "Rest. Then go down again", 5: "Rest. Then go down again", 7: "Speak to Maud", 9: "The lamp is guttering", 11: "The lamp is out"}.get(s, ""))
	if s == 11:
		await G.wait(1.5)
		S.at("lantern_out", Vector3(0, 2, 0), 4, 30)
