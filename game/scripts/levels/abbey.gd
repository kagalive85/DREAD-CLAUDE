extends Level
## The Drowned Abbey. He learns to walk, to look, to shoot, and that something is walking after him.
var wsea := {}; var garth := {}; var crypt := {}; var fa: Node3D; var barred: Door; var last: Door; var nave_l := []; var lamp_n: Node3D; var bag_i := {}; var riser: Enemy; var dry := false; var low: Door
const SEA := {fog = Color(.05, .19, .20), dens = .022, amb = Color(.12, .36, .38), ambe = 3.8, wet = .5, corrupt = 0.0, far = .017, expo = 2.5, bg = Color(.030, .125, .130), gain = Vector3(.86, 1.04, 1.08), fogl = .7}
const NAVE := {bg = Color.BLACK, fog = Color(.075, .085, .095), dens = .026, amb = Color(.12, .15, .19), ambe = .95, wet = .36, corrupt = 0.0, far = .008, expo = 1.6, gain = Vector3.ONE, fogl = .5}
func build() -> void:
	air(SEA if G.run.cp == "" else NAVE)
	starts[""] = [Vector3(1.5, 5.5, 52), 0.0]
	director.amb = ["far_bell", "far_moan", "far_whale", "far_stone", "far_creak"]
	director.quiet = G.run.cp == ""
	tail = "cathedral"
	_sea()
	_nave()
	_cloister()
	_chapter()
	_crypt()
	route = [Vector3(-5.2, 3.0, 28), Vector3(-5.2, 2.9, 25.4), Vector3(-5.2, 2.6, 22.2), Vector3(-5.2, 1, 19), [Vector3(-7.9, 1.5, 17), "use"], Vector3(0, .1, 8), Vector3(0, .1, -10), [Vector3(-.1, 1.7, -18.9), "use"], func(): return fights.is_empty() and has("f_nave"),
		Vector3(8, 0, -11), Vector3(12, 0, -11), Vector3(17, 0, -11), Vector3(17, 0, 1), Vector3(29, 0, 1), Vector3(29, 0, 7), Vector3(29, 0, 1), Vector3(41, 0, 1), Vector3(41, 0, -23), Vector3(29, 0, -23), Vector3(29, 0, -29), [Vector3(29, 1.3, -36.4), "use"], func(): return has("f_chap"),
		Vector3(29, 0, -23), Vector3(41, 0, -23), Vector3(41, 0, -11), Vector3(44, 0, -11), Vector3(56, -5, -11), Vector3(63, -5, -4), Vector3(63, -5, -22), Vector3(62, -7, -34), Vector3(60, -9, -46), [Vector3(60, -8, -53.6), "use"]]

# ------------------------------------------------------------------ outside, under
func _sea() -> void:
	K.chunk = "sea"
	K.floor(-30, 24.3, 30, 72, -.3, "coast", .7, 1.6)
	K.box(Vector3(0, -1.9, 23.8), Vector3(52, 3.7, 1.6), "moss", .05)
	block(Vector3(0, 10, 72), Vector3(60, 40, 1))
	block(Vector3(-24, 10, 48), Vector3(1, 40, 50))
	block(Vector3(24, 10, 48), Vector3(1, 40, 50))
	block(Vector3(0, 13.2, 48), Vector3(60, 1, 50))
	wsea = water(-34, 24.35, 34, 90, 12.6, "sea", {safe = true, bot = -4.0})
	for s in [-1.0, 1.0]:
		var rows := []
		for j in 9:
			var row := PackedVector3Array()
			for i in 34:
				row.append(Vector3(s * (22.0 - j * .35 + sin(i * 1.7 + j) * .8 + sin(i * .6 + j * 1.9) * 1.3), -1.5 + j * 2.0, 22.0 + i * 1.6))
			rows.append(row)
		K.grid(rows, "coast", s < 0)
	# the west front
	K.wall(Vector3(24, -1, 23.6), Vector3(9.5, -1, 23.6), 15, 1.4, [], "moss", "ashlar")
	K.wall(Vector3(-9.5, -1, 23.6), Vector3(-24, -1, 23.6), 15, 1.4, [], "moss", "ashlar")
	for s in [-1.0, 1.0]:
		K.box(Vector3(s * 12.5, 9, 26.2), Vector3(6.4, 22, 5.6), "moss", .06)
		for i in 5:
			K.box(Vector3(s * 12.5, 1.5 + i * 4, 26.2), Vector3(6.9, .35, 6.1), "ashlar", .08)
		for x in [-3.4, 3.4]:
			K.box(Vector3(s * 12.5 + x, 5, 29.2), Vector3(1.1, 14, 1.2), "moss", .05)
		window(Vector3(s * 12.5, 7, 29.06), 0, 1.8, 5, {e = .12})
	for x in [-8.4, -2.9, 2.9, 8.4]:
		K.box(Vector3(x, 5, 24.9), Vector3(1.0, 13, 1.7), "moss", .05)
	window(Vector3(0, 6.6, 24.5), 0, 5.4, 5.4, {rose = true, e = .35, cols = [Color(.5, .16, .05), Color(.6, .07, .03), Color(1, .55, .15)]})
	K.arch_trim(Vector3(0, 0, 24.4), Kit.arch2(3.0, 2.6, 4.6, 7), .1, .5, "ashlar")
	door(Vector3(0, 0, 24.5), 0, "church", {w = 2.9, h = 3.6, manual = false})
	text("THREE KNOCKS ARE GRIEF", Vector3(0, 5.35, 24.7), 0, .46, Color(.75, .70, .55), true)
	prop("ship_pinnace", Vector3(17, -2.5, 60), 64, .62, {rz = 24, col = false})
	for q in [[Vector3(-12, -.5, 44), 20, 1.2], [Vector3(9, -.4, 38), 120, 1.0], [Vector3(-6, -.6, 58), 210, 1.4], [Vector3(15, -.5, 47), 60, 1.6]]:
		prop("rock_moss_set_01", q[0], q[1], q[2], {col = false})
	for q in [Vector3(6, -.4, 33), Vector3(-10, -.4, 34), Vector3(3, -.4, 46), Vector3(-3.5, -.4, 40)]:
		K.push(Transform3D(Basis.from_euler(Vector3(randf_range(-.3, .3), randf() * 6, randf_range(-.4, .4))), q))
		K.box(Vector3(0, .8, 0), Vector3(.7, 1.9, .16), "ashlar", .04)
		K.box(Vector3(0, 1.35, .01), Vector3(1.15, .3, .15), "ashlar", .04)
		K.pop()
	prop("lifebuoy", Vector3(3.3, .1, 31), 40, 1, {rx = 78, col = false})
	spot(Vector3(6, 17, 60), Vector3(0, 4, 26), Color(.30, .72, .74), 70, 70, 44, {fog = 4.0, shadow = false, far = 90.0, proj = "res://assets/fx/caustic.png"})
	spot(Vector3(-9, 15, 42), Vector3(-7, 0, 27), Color(.35, .8, .8), 40, 40, 24, {fog = 6, shadow = false, far = 80.0})
	light(Vector3(-5.2, 2.6, 25.6), Color(1, .58, .22), 2.2, 9, {flick = .15, fog = 4, far = 70.0})
	dust(Vector3(0, 6, 40), Vector3(34, 13, 32), 260, Color(.6, .9, .9, .5))
	trig(Vector3(-5.2, 2, 21.8), Vector3(5, 6, 3.4), _dry, {once = false, id = "dry"})
	trig(Vector3(-5.2, 2, 26.0), Vector3(5, 6, 2.6), func(): if dry: _wet(), {once = false, id = "wet"})
func _wet() -> void:
	dry = false
	air(SEA, .6)
func _dry() -> void:
	if dry:
		return
	dry = true
	air(NAVE, .8)
	S.play("surface", 0)
	UI.wetg = 1.0
	S.loop("amb", "amb_abbey", -7)
	S.loop("amb2", "amb_drips", -9)
	S.space(.9, .42)
	if has("dried"):
		return
	mark("dried")
	director.quiet = false
	S.music("abbey", 0)
	UI.objective("Follow her voice")
	await G.wait(1.6)
	S.say(["ab1"])
	if not G.run.lantern:
		teach("[i]Something has been left burning by the wall.[/i]", func(): return G.run.lantern, 40)

# ------------------------------------------------------------------ nave
func _nave() -> void:
	room({x = 0, z = 0, w = 18, d = 46, h = 13.5, spring = 7.2, bays = [3, 8], cols = "cluster", colr = .56, wall = "stone", floor = "flag", bump = .05, s = [[-5.2, 2.2, 3.6, {y = .85}]], e = [[-11, 2.3, 3.5]], ww = [[-11, 2.0, 3.2]], chunk = "nave"})
	# the sea standing up in the breach like a pane of glass
	var pane := MeshInstance3D.new()
	var pq := QuadMesh.new()
	pq.size = Vector2(2.5, 3.9)
	pane.mesh = pq
	var pm := StandardMaterial3D.new()
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.albedo_color = Color(.02, .10, .11, .45)
	pm.roughness = .04
	pm.metallic_specular = .9
	pm.normal_enabled = true
	pm.normal_texture = load("res://assets/tex/seaworn_stone_tiles_nor.jpg")
	pm.normal_scale = .25
	pm.refraction_enabled = true
	pm.refraction_scale = .06
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	pane.material_override = pm
	pane.position = Vector3(-5.2, 2.7, 23.1)
	add_child(pane)
	light(Vector3(-5.2, 2.6, 22.2), Color(.25, .75, .78), 1.5, 6, {fog = 2})
	K.chunk = "navef"
	K.arch_trim(Vector3(0, 0, 22.62), Kit.arch2(2.9, 2.6, 4.4, 7), .1, .4, "ashlar")
	door(Vector3(0, 0, 22.55), 0, "church", {w = 2.8, h = 3.5, manual = false})
	text("THREE KNOCKS ARE GRIEF.\nDO NOT ANSWER.", Vector3(0, 5.6, 22.5), 180, .34, Color(.6, .54, .42), true)
	text("hello", Vector3(1.75, .82, 22.5), 180, .16)
	note("ab_rule", Vector3(1.9, 1.4, 22.58), 180, true)
	# altar and the great rose
	K.box(Vector3(0, .10, -18.6), Vector3(8.6, .20, 7.2), "blackmarble", .03)
	K.box(Vector3(0, .30, -19.2), Vector3(6.4, .20, 5.4), "blackmarble", .03)
	altar(Vector3(0, .4, -19.4))
	window(Vector3(0, 6.0, -22.58), 0, 5.6, 5.6, {rose = true, e = 2.2, light = 70.0, range = 44.0, ang = 27, shadow = true, fog = 5.0, lc = Color(.50, .66, 1)})
	for x in [-6.0, 6.0]:
		window(Vector3(x, 3.4, -22.58), 0, 1.7, 6.2, {e = 1.6})
	for i in 8:
		var z := -20.1 + i * 5.75
		if absf(z + 11) > 2.0:
			window(Vector3(8.6, 3.0, z), -90, 1.5, 5.6, {e = 1.0, light = 26.0 if i in [3, 6] else 0.0, fog = 4.0})
			window(Vector3(-8.6, 3.0, z), 90, 1.5, 5.6, {e = 1.0, light = 26.0 if i in [1, 5] else 0.0, fog = 4.0})
	pews(-1.85, 14, -12, 9, 0, 2.2, .3)
	pews(1.85, 14, -12, 9, 0, 2.2, .3)
	for q in [Vector3(-6.4, 0, 4), Vector3(6.2, 0, 9), Vector3(5.8, 0, -4.5)]:
		tomb(q, 0 if q.x < 0 else 180)
	for q in [Vector3(-2.3, .4, -18.8), Vector3(2.3, .4, -18.9), Vector3(-6.4, 1.1, 4.9), Vector3(6.2, 1.1, 8.2), Vector3(-3.2, 0, 12.0), Vector3(3.3, 0, -1.4), Vector3(-7.8, 0, 17.6)]:
		nave_l.append(candles(q, 14, .45, {shadow = q.z > 11 and q.x < -7, e = 3.2, r = 11.0}))
	for i in 7:
		candle(Vector3(-1 + i * .33, 1.53, -19.7), randf_range(.12, .3))
	nave_l.append(light(Vector3(0, 2.1, -19.2), Color(1, .56, .22), 3.6, 11, {flick = .16}))
	for z in [6.0, -6.0]:
		chain(Vector3(0, 13.0, z), 6.2)
		prop("lantern_chandelier_01", Vector3(0, 5.95, z), 20, 1.5, {col = false})
		nave_l.append(light(Vector3(0, 5.6, z), Color(1, .56, .24), 5.0, 16, {flick = .12}))
	prop("gothic_statue", Vector3(-7.2, 0, -4.6), 90, 1.15)
	prop("gothic_statue", Vector3(7.2, 0, 15), -90, 1.15)
	prop("marble_bust_01", Vector3(-7.9, .0, 11.2), 80)
	prop("wooden_candlestick", Vector3(.6, 1.53, -19.1), 0, 1.4)
	prop("brass_goblets", Vector3(-.75, 1.53, -19.2), 20)
	rubble(Vector3(5.6, 0, 19.4), 2.0, 14)
	rubble(Vector3(-7.4, 0, -16), 1.4, 9)
	skulls(Vector3(6.6, 0, -19.8), 9, .7)
	dust(Vector3(0, 5, 0), Vector3(16, 10, 42), 200)
	fogbox(Vector3(0, .5, 2), Vector3(18, 1.6, 40), .16)
	probe(Vector3(0, 6, -11), Vector3(18.6, 14, 23))
	probe(Vector3(0, 6, 12), Vector3(18.6, 14, 23))
	# lantern, on a hook, already lit
	K.solid = false
	K.box(Vector3(-8.45, 2.0, 16.4), Vector3(.5, .05, .05), "iron", .01)
	K.solid = true
	if not G.run.lantern:
		lamp_n = prop("wooden_lantern_01", Vector3(-8.25, 1.47, 16.4), 0, 1.0, {col = false})
		var ll := light(Vector3(-8.1, 1.7, 16.4), Color(1, .6, .25), 1.6, 5, {flick = .1})
		use(Vector3(-8.2, 1.6, 16.4), "Take the lantern", func(): lamp_n.queue_free(); ll.queue_free(); _lantern(), {r = 2.8})
	text("he is behind the altar", Vector3(-8.6, 1.5, 12.0), 90, .22)
	text("LOW, LOW, THE WATER LOW", Vector3(8.6, 1.9, 2.4), -90, .24)
	note("ab_ferry", Vector3(6.2, .90, 9.3), 200)
	toy(0, Vector3(-7.9, .02, 21.4), 40)
	# his own bag, already here
	var dead := npc("drowned", Vector3(-2.2, .62, -17.1), 90, "", 1.0)
	dead.ap.play("death-a")
	dead.ap.seek(9.0, true)
	dead.ap.pause()
	prop("vintage_suitcase", Vector3(-.5, 1.53, -19.2), 12, .55, {col = false})
	if not "pistol" in G.run.weapons:
		pick("gun:pistol", Vector3(-.1, 1.75, -19.0), 1, {spin = false, cb = _armed})
	note("ab_log", Vector3(-.85, 1.54, -18.95), 8)
	pick("tincture", Vector3(.95, 1.53, -19.25))
	pick("bone", Vector3(6.6, .03, -19.2), 6)
	pick("iron", Vector3(5.2, .1, 18.8), 8)
	pick("ichor", Vector3(-7.2, .05, -14.8), 5)
	pick("pistol", Vector3(-5.9, .05, 6.4), 12)
	say(Vector3(0, 2, 13), Vector3(18, 5, 2), ["ab2", "ab3", "ab4"], {gap = .8})
	trig(Vector3(0, 2, -13.6), Vector3(18, 5, 2), func(): S.say("ab5"), {id = "wetdead"})
	# passage out: opens when the nave has finished with him
	last = door(Vector3(9, 0, -11), 90, "castle", {w = 2.2, h = 3.1, locked = not has("f_nave"), why = "Barred"})
	# sacristy
	room({x = -13, z = -11, w = 8, d = 8, h = 4.6, wall = "stone2", floor = "flag", skip = "e", bays = [2, 2], chunk = "sac"})
	K.chunk = "sac"
	door(Vector3(-9, 0, -11), -90, "church", {w = 1.9, h = 2.9, locked = not has("f_nave"), why = "The key turned from the inside"})
	prop("GothicCabinet_01", Vector3(-16.2, 0, -12.6), 90)
	prop("GothicCommode_01", Vector3(-13, 0, -14.3), 0)
	prop("wooden_bookshelf_worn", Vector3(-15.0, 0, -7.7), 180)
	prop("treasure_chest", Vector3(-16.0, 0, -9.6), 90)
	candles(Vector3(-13, 1.19, -14.3), 9, .3, {e = 1.1})
	note("ab_sac", Vector3(-12.5, 1.2, -14.2), 14)
	pick("pistol", Vector3(-16, .62, -9.6), 24)
	pick("bomb", Vector3(-15.0, .05, -8.6), 1)
	pick("insight", Vector3(-13.4, 1.2, -14.3), 1)
	text("THE SEA WAS ASKED", Vector3(-13, 2.7, -14.6), 0, .3)
	veil(Vector3(-16.75, 0, -11), 90, 1.5, 2.3, "stone2")
	room({x = -19, z = -11, w = 4, d = 4, h = 3.2, wall = "bonewall", floor = "dirt", skip = "e", bays = [1, 1], chunk = "sacs"})
	K.wall(Vector3(-17, 0, -13), Vector3(-17, 0, -9), 3.2, .5, [{x = 2.0, w = 1.4, h = 2.2, arch = false}], "stone2")
	candles(Vector3(-19.6, 0, -12.1), 8, .3)
	toy(1, Vector3(-19.7, .02, -10.4), 60)
	pick("relic", Vector3(-20.2, .02, -11.2), 1)
	note("ab_photo", Vector3(-19, .02, -11), 30)
func _lantern() -> void:
	G.run.lantern = true
	G.run.tallow = 100.0
	S.ui("weapon_get")
	S.play("lantern_toggle")
	UI.banner("THE LANTERN", "It was lit before you got here")
	G.player.lamp_on = true
	await G.wait(1.6)
	await teach("Hold " + UI.keycap("lantern") + " to burn the dark away. Tap to put it out.", func(): return G.player.focus > .8, 20)
	await G.wait(.4)
	S.say("ab7")
	await teach("Some things are written only for the light.", func(): return false, 5)
func _armed() -> void:
	G.player.locked = false
	await G.wait(1.4)
	director.quiet = true
	for l in nave_l:
		if is_instance_valid(l):
			for q in fl:
				if q[0] == l:
					q[1] = 0.0
			create_tween().tween_property(l, "light_energy", 0.0, .4)
	S.at("draught", Vector3(0, 3, -8), 4, 60)
	lamp_gutter = 1.4
	await G.wait(1.4)
	await knock3(Vector3(0, 1.6, 22.4), 8)
	await G.wait(1.0)
	fight("nave", {track = "abbey", wait = .1, waves = [[["drowned", Vector3(-4.2, 0, -13.6), {fx = "", lying = true, trip = 99, ry = 160}]], [["drowned", Vector3(4.6, 0, -8.8), {fx = "", lying = true, trip = 99}], ["drowned", Vector3(-5.6, 0, -4), {fx = "mist"}]]], done = _nave_done})
	S.say("ab6", {gap = .5})
	await teach(UI.keycap("aim") + " aim     " + UI.keycap("fire") + " fire     " + UI.keycap("reload") + " reload\n[font_size=22]Below the neck, they feel nothing.[/font_size]", func(): return has("f_nave"), 14)
	await teach(UI.keycap("melee") + " knife     " + UI.keycap("jump") + " jump     " + UI.keycap("sprint") + " run", func(): return has("f_nave"), 10)
func _nave_done() -> void:
	director.quiet = false
	last.unlock()
	S.at("door_heavy", Vector3(9, 1.5, -11), 4, 60)
	last.open()
	for q in fl:
		if q[0] in nave_l:
			q[1] = 2.4
	UI.objective("Find the way down")
	await G.wait(1.5)
	S.say("ab13")
	S.at("far_bell", Vector3(40, 12, -11), 6, 120)
	await teach(UI.keycap("kit") + " opens your bag. What the dead leave can be made into something.", func(): return UI.is_open(), 12)

# ------------------------------------------------------------------ the cloister, with the sea for a sky
func _cloister() -> void:
	room({x = 12, z = -11, w = 6, d = 4.4, h = 4.4, wall = "stone2", skip = "w", bays = [1, 1], e = [[0, 2.2, 3.2]], chunk = "slype"})
	shrine("a", Vector3(12, 0, -12.75), 0)
	K.chunk = "clo"
	K.floor(15, -25, 43, 3, 0, "flag", .04, .9, func(x, z): return x > 19.4 and x < 38.6 and z > -20.6 and z < -1.4)
	K.floor(19, -21, 39, -1, -1.35, "dirt", .5, 1.2)
	for q in [[Vector3(15, 0, -25), Vector3(43, 0, -25), [{x = 14.0, w = 2.2, h = 3.3}], "n"], [Vector3(15, 0, 3), Vector3(43, 0, 3), [{x = 14.0, w = 2.0, h = 3.0}], "s"], [Vector3(15, 0, -25), Vector3(15, 0, 3), [{x = 14.0, w = 2.2, h = 3.2}], "w"], [Vector3(43, 0, -25), Vector3(43, 0, 3), [{x = 14.0, w = 2.6, h = 3.3}], "e"]]:
		if q[3] != "w":
			K.wall(q[0], q[1], 9, .7, q[2], "moss", "ashlar")
		else:
			K.wall(q[0], q[1], 9, .7, q[2], "moss", "ashlar")
	var A := [Vector3(19, 0, -21), Vector3(39, 0, -21), Vector3(39, 0, -1), Vector3(19, 0, -1)]
	for i in 4:
		var ops := []
		for j in 5:
			ops.append({x = 2.0 + j * 4.0, w = 3.0, h = 2.9, y = .55})
		K.wall(A[i], A[(i + 1) % 4], 4.9, .5, ops, "stone2", "ashlar")
		K.box(A[i] + Vector3(0, 2.4, 0), Vector3(1.0, 4.8, 1.0), "ashlar", .05)
		K.box((A[i] + A[(i + 1) % 4]) * .5 + Vector3(0, 5.0, 0), Vector3(20.8 if i % 2 == 0 else .8, .3, .8 if i % 2 == 0 else 20.8), "ashlar", .06)
	K.box(Vector3(29, -.7, -21.2), Vector3(20, 1.4, .4), "moss", .02)
	K.box(Vector3(29, -.7, -.8), Vector3(20, 1.4, .4), "moss", .02)
	K.box(Vector3(18.8, -.7, -11), Vector3(.4, 1.4, 20), "moss", .02)
	K.box(Vector3(39.2, -.7, -11), Vector3(.4, 1.4, 20), "moss", .02)
	for i in 7:
		for z in [-25.0, -1.0]:
			K.vault(15 + i * 4, z, 19 + i * 4, z + 4, 2.7, 4.7, "stone2", "ashlar", .1, 6)
		if i > 0 and i < 6:
			for x in [15.0, 39.0]:
				K.vault(x, -25 + i * 4, x + 4, -21 + i * 4, 2.7, 4.7, "stone2", "ashlar", .1, 6)
	garth = water(19, -21, 39, -1, -.28, "dread")
	# overhead: the underside of the sea
	var sky := water(8, -32, 50, 10, 12.5, "sea", {bot = 40.0})
	waters.erase(sky)
	sky.mesh.rotation.x = PI
	sky.mat.set_shader_parameter("chop", 2.6)
	spot(Vector3(31, 11.8, -9), Vector3(28, -1, -12), Color(.42, .72, .82), 26, 22, 36, {fog = 9, shadow = true, proj = "res://assets/fx/caustic.png", far = 60.0})
	light(Vector3(29, 10, -11), Color(.20, .42, .50), 2.4, 22, {fog = .5})
	K.lathe(Vector3(29, -1.3, -11), [Vector2(2.4, 0), Vector2(2.4, 1.3), Vector2(2.1, 1.45), Vector2(.9, 1.5), Vector2(.8, 2.2), Vector2(1.05, 2.4), Vector2(1.05, 2.55), Vector2(0, 2.55)], 16, "ashlar")
	prop("gothic_statue", Vector3(29, 1.22, -11), 200, 1.35, {col = false})
	prop("dead_tree_trunk", Vector3(24, -1.0, -6), 30, 1.6, {col = false})
	prop("root_cluster_01", Vector3(35, -1.2, -16), 10, 1.6, {col = false})
	for q in [Vector3(16.0, 2.5, -4), Vector3(16.0, 2.5, -18)]:
		torch(q + Vector3(-.65, 0, 0), 90)
	for q in [Vector3(42.0, 0, 1.6), Vector3(16.2, 0, 2.0), Vector3(41.9, 0, -23.9), Vector3(22, 0, 2.2)]:
		candles(q, 10, .4)
	torch(Vector3(36, 2.5, -24.64), 0)
	torch(Vector3(42.64, 2.5, -7), -90)
	fogbox(Vector3(29, .3, -11), Vector3(20, 2, 20), .5, Color(.4, .6, .65))
	dust(Vector3(29, 4, -11), Vector3(24, 8, 24), 160, Color(.6, .9, 1, .4))
	probe(Vector3(29, 3, -11), Vector3(28.6, 9, 28.6), .7)
	for q in [Vector3(41.6, 0, -4), Vector3(16.4, 0, -22.6)]:
		tomb(q, 0)
	skulls(Vector3(16.4, 0, -14), 8, .6)
	text("we heard him every night\nand we did not open", Vector3(24, 1.9, -24.6), 0, .22)
	text("COUNT TO THREE", Vector3(42.6, 1.8, -18), -90, .3)
	note("ab_list", Vector3(41.6, .92, -4), 20)
	pick("pistol", Vector3(36.4, .05, 2.1), 14)
	pick("iron", Vector3(42.1, .05, -21), 8)
	pick("bone", Vector3(16.3, .05, -13.6), 6)
	pick("ichor", Vector3(24, .05, -24.1), 6)
	trig(Vector3(17, 2, -11), Vector3(3, 4, 5), func(): S.say("ab14", {gap = .5}); S.at("far_whale", Vector3(29, 10, -11), 4, 80); teach("Look long enough at a thing, or cut it open, and you will learn how it dies.", func(): return false, 7), {id = "clo"})
	if not has("f_chap"):
		spawn("drowned", Vector3(17.2, 0, -21.5), {patrol = [Vector3(17, 0, -22), Vector3(30, 0, -23), Vector3(17, 0, 0)]})
		spawn("drowned", Vector3(33, 0, 1.2), {lying = true, trip = 5.0})
		spawn("drowned", Vector3(41.2, 0, -9), {patrol = [Vector3(41, 0, -20), Vector3(41, 0, 0)]})
		spawn("drowned", Vector3(35.5, 0, -23), {lying = true, trip = 4.0})
	# warming room
	room({x = 29, z = 8, w = 12, d = 10, h = 4.8, wall = "stone2", floor = "flag", skip = "n", bays = [2, 2], cols = "round", colr = .34, chunk = "warm"})
	K.chunk = "warm"
	door(Vector3(29, 0, 3), 0, "church", {w = 1.9, h = 2.7})
	K.box(Vector3(29, 1.2, 12.7), Vector3(3.6, 2.4, .5), "ashlar", .04)
	K.box(Vector3(29, .5, 12.4), Vector3(2.4, 1.0, .4), "burnt", .03)
	flame(Vector3(29, .95, 12.1), "torch", 1.1, {shadow = true})
	prop("dining_table", Vector3(26, 0, 8.6), 84)
	for q in [[25, 7.4, 90], [27.2, 9.6, -90], [27.1, 7.6, -100]]:
		prop("WoodenChair_01", Vector3(q[0], 0, q[1]), q[2])
	prop("wine_barrel_01", Vector3(33.9, 0, 11.9), 20)
	prop("wine_barrel_01", Vector3(33.1, 0, 12.2), 80)
	prop("wooden_bucket_01", Vector3(31.4, 0, 12.0), 0)
	prop("wooden_barrels_01", Vector3(32.8, 0, 5.2), 90, .6)
	pick("pistol", Vector3(26, .95, 8.9), 18)
	pick("tallow", Vector3(26.1, .95, 7.9), 1)
	pick("iron", Vector3(31.5, .05, 5.0), 8)
	pick("ichor", Vector3(33.8, .92, 11.9), 6)
	toy(2, Vector3(25.9, .94, 8.3), 40)
	if not has("f_chap"):
		spawn("suppliant", Vector3(31, 4.0, 8), {ceiling = true, trip = 3.6})
	# the stair down is barred until he has learned to be quiet
	barred = door(Vector3(43, 0, -11), 90, "castle", {w = 2.5, h = 3.1, locked = not G.run.hush, why = "Something is leaning on the other side"})

# ------------------------------------------------------------------ chapter house: the Hush
func _chapter() -> void:
	room({x = 29, z = -32, w = 16, d = 14, h = 9, spring = 4.6, wall = "stone", floor = "mosaic", skip = "s", bays = [2, 2], cols = "cluster", colr = .5, chunk = "chap"})
	K.chunk = "chap"
	var dd := door(Vector3(29, 0, -25), 0, "castle", {w = 2.1, h = 3.1})
	for x in [-5.6, 0.0, 5.6]:
		window(Vector3(29 + x, 2.8, -38.58), 0, 1.9, 5.0, {e = 1.8, light = 30.0 if x != 0 else 0.0, cols = [Color(.05, .24, .34), Color(.10, .42, .46), Color(.8, .75, .5)], fog = 5.0})
	for s in [-1.0, 1.0]:
		K.box(Vector3(29 + s * 7.3, .25, -32), Vector3(.8, .5, 11), "ashlar", .04)
		for i in 4:
			var m := npc("anselm", Vector3(29 + s * 7.15, .02, -36.4 + i * 2.8), -90 * s, "", .98)
			m.ap.play("sitting-idle")
			m.ap.seek(randf() * 2, true)
			m.ap.pause()
			m.mat.set_shader_parameter("tint", Color(.33, .37, .34))
			m.mat.set_shader_parameter("wet", .6)
			block(Vector3(29 + s * 7.1, .8, -36.4 + i * 2.8), Vector3(.7, 1.6, .7))
	K.lathe(Vector3(29, 0, -36.6), [Vector2(.9, 0), Vector2(.9, .2), Vector2(.4, .3), Vector2(.34, .85), Vector2(.6, 1.0), Vector2(.6, 1.08), Vector2(0, 1.08)], 14, "blackmarble")
	var bell := piece(func(k): k.lathe(Vector3.ZERO, [Vector2(.16, 0), Vector2(.15, .03), Vector2(.10, .12), Vector2(.09, .19), Vector2(.03, .23), Vector2(.03, .27), Vector2(0, .27)], 16, "gold", false), Vector3(29, 1.08, -36.6), false)
	var hl := light(Vector3(29, 1.9, -36.2), Color(.5, .8, 1), 2.2, 6, {fog = 3})
	candles(Vector3(24, 0, -37.8), 12, .5)
	candles(Vector3(34, 0, -37.8), 12, .5)
	text("QUIET, BROTHERS.\nIT IS LISTENING.", Vector3(29, 6.4, -25.4), 180, .4)
	dust(Vector3(29, 4, -32), Vector3(14, 7, 12), 90)
	probe(Vector3(29, 4, -32), Vector3(16.6, 9.4, 14.6))
	if not G.run.hush:
		use(Vector3(29, 1.25, -36.6), "Lift the bell without a tongue", func(): bell.queue_free(); hl.queue_free(); _hush(dd), {r = 2.6})
	pick("tincture", Vector3(23.2, .05, -26.4))
	pick("pistol", Vector3(35, .05, -26.6), 18)
func _hush(dd: Door) -> void:
	G.run.hush = true
	S.play("hush_in", 2, 0, "UI")
	UI.unreal = 1.0
	G.player.shake(.4)
	UI.banner("THE HUSH", "The moment before you hit the water, held open")
	S.say("ab8", {gap = .4})
	await G.wait(2.4)
	fight("chap", {track = "abbey", doors = [dd], waves = [[["drowned", Vector3(25, 0, -27.5)], ["drowned", Vector3(33, 0, -27.5)], ["drowned", Vector3(29, 0, -27)]], [["drowned", Vector3(23.5, 0, -35)], ["suppliant", Vector3(34, 0, -29), {alert = true}], ["drowned", Vector3(34.5, 0, -35)]]], done = _chap_done})
	await teach(UI.keycap("hush") + " let the Hush fall. Time drowns. You do not.", func(): return G.hush > .5, 14)
func _chap_done() -> void:
	barred.unlock()
	mark("chapdone")
	UI.objective("The stair in the east walk")
	S.at("bell_toll", Vector3(29, 8, -11), 8, 120)
	G.player.shake(.4)

# ------------------------------------------------------------------ the crypt, and the tall one
func _crypt() -> void:
	trig(Vector3(29, 2, -22.6), Vector3(5, 4, 2.4), func(): if has("f_chap"): _rise(), {once = false, id = "rise"})
	stairwell(Vector3(43.3, 0, -11), Vector3(55, -5, -11), 2.8, 3.6, "stone2", "flag")
	torch(Vector3(49, -.2, -12.36), 0)
	room({x = 63, z = -11, w = 16, d = 28, h = 5.4, y = -5, spring = 2.6, wall = "stone2", floor = "flag", bump = .1, bays = [3, 5], cols = "round", colr = .46, ww = [[0, 2.6, 3.4]], n = [[0, 2.4, 3.2]], chunk = "crypt"})
	K.chunk = "crypt"
	crypt = water(55, -25, 71, 3, -4.76, "dread")
	shrine("b", Vector3(56.2, -5, -7.2), 90)
	for q in [Vector3(66, -5, -3), Vector3(60, -5, -19), Vector3(69, -5, -14)]:
		tomb(q, 0)
		candles(q + Vector3(.1, .92, .6), 6, .22)
	ossuary(Vector3(70.4, -4.6, 1), Vector3(70.4, -4.6, -9), 7, -90)
	ossuary(Vector3(70.4, -4.6, -13), Vector3(70.4, -4.6, -23), 7, -90)
	for z in [-20.0, -2.5]:
		torch(Vector3(55.36, -2.6, z), 90, "soul")
	torch(Vector3(63 + 3, -2.6, -24.64), 0, "soul")
	fogbox(Vector3(63, -4.4, -11), Vector3(16, 1.4, 28), .6, Color(.45, .55, .5))
	probe(Vector3(63, -2.6, -11), Vector3(16.6, 5.6, 28.6))
	text("IT IS NOT ONE OF HIS", Vector3(63, -2.1, 2.62), 180, .34)
	pick("pistol", Vector3(69.4, -4.95, 1.6), 18)
	pick("tincture", Vector3(66, -4.02, -3.4))
	pick("bone", Vector3(69.6, -4.95, -5), 8)
	pick("iron", Vector3(56.3, -4.95, -23.6), 8)
	keenwall(Vector3(71, -5, -11), -90, 1.8, 2.4, "stone2")
	for q in [Vector3(62, -5, -16), Vector3(67, -5, -19), Vector3(59, -5, -22)]:
		spawn("drowned", q, {lying = true, trip = 4.2})
	# down, by a way nobody cut
	K.chunk = "tun"
	K.tunnel([[Vector3(63, -5, -25), 1.4, 2.4], [Vector3(63.4, -6, -30), 1.7, 2.5], [Vector3(61.4, -7.6, -37), 1.9, 2.6], [Vector3(60, -9, -45.6), 1.6, 2.4]], "rock", "dirt", .35)
	light(Vector3(62.4, -4.6, -33), Color(.45, .6, 1), 1.2, 7, {fog = 2})
	candles(Vector3(61.0, -8.0, -39.5), 9, .4, {soul = true})
	skulls(Vector3(63.8, -7.0, -35.0), 12, .7)
	room({x = 60, z = -50, w = 8, d = 9, h = 4.4, y = -9, wall = "rock2", cm = "rock2", floor = "seafloor", s = [[0, 3.0, 3.0]], bays = [1, 1], shafts = false, chunk = "low"})
	K.chunk = "low"
	K.wall(Vector3(56, -9, -54.2), Vector3(64, -9, -54.2), 4.4, .8, [{x = 4.0, w = 1.25, h = 1.75}], "blackmarble", "ashlar")
	low = door(Vector3(60, -9, -53.7), 0, "church", {w = 1.2, h = 1.62, manual = false})
	for q in [Vector3(58, -9, -53.2), Vector3(62, -9, -53.2), Vector3(57, -9, -51), Vector3(63, -9, -50.4)]:
		candles(q, 14, .45)
	light(Vector3(60, -8.8, -53.1), Color(1, .40, .12), 1.6, 4, {flick = .3, fog = 5})
	text("THREE KNOCKS ARE GRIEF", Vector3(60, -6.75, -53.7), 0, .24, Color(.6, .5, .4), true)
	trig(Vector3(60, -8, -48), Vector3(8, 4, 4), _low_scene, {id = "lowscene"})
	use(Vector3(60, -8.1, -53.5), "Open the door", _open, {r = 2.8})
func _rise() -> void:
	if has("rise1"):
		return
	mark("rise1")
	director.quiet = true
	S.music("abbey", 1)
	S.at("rise_sting", Vector3(29, 2, -11), 6, 100)
	lamp_gutter = 1.5
	fa = Foes.Fathom.new()
	fa.setup("fathom", {speed = 1.35})
	add_child(fa)
	fa.global_position = Vector3(29, -1.2, -14.2)
	fa.wait = 7.0
	S.at("fathom_alert", fa.global_position + Vector3.UP * 2, 8, 90)
	set_water(garth, -.02, 6)
	look(fa.global_position + Vector3.UP * 2.6, 2.4)
	S.say("ab9")
	for i in 8:
		ripple(fa.global_position + G.rv(1.0) * Vector3(1, 0, 1), 3)
		await G.wait(.35)
	S.say("ab10", {gap = .3})
	UI.objective("Run")
	await G.wait(1.6)
	if is_instance_valid(fa):
		fa.global_position = Vector3(20.2, 0, -23)
		fa.wait = 1.0
func live(_d: float) -> void:
	# it follows him through the walls of the place at the pace of grief
	if has("rise1") and is_instance_valid(fa) and G.player.global_position.y < -3.5 and fa.global_position.y > -3 and not has("fcrypt"):
		mark("fcrypt")
		fa.global_position = Vector3(48.5, -2.2, -11)
		fa.wait = 3.0
		S.at("door_slam", Vector3(43, 1, -11), 6, 90)
func _low_scene() -> void:
	S.music("abbey", 0)
	director.quiet = true
	for e in get_tree().get_nodes_in_group("enemy"):
		if not e.dead:
			e.queue_free()
	if is_instance_valid(fa):
		fa.global_position = Vector3(62.6, -6.9, -33.5)
		fa.wait = 9.0
	await G.wait(.8)
	await knock3(Vector3(60, -8, -54), 8)
	S.say("ab11", {gap = .5})
	UI.objective("")
func _open() -> void:
	cine(true)
	G.player.locked = true
	look(Vector3(60, -8.3, -54))
	S.at("knock", Vector3(60, -8, -54), 6, 60)
	await G.wait(1.2)
	S.say("ab12", {vol = 4})
	await G.wait(2.2)
	low.open()
	light(Vector3(60, -8, -55.2), Color(1, .5, .2), 9, 10, {fog = 6})
	S.play("flood", 3)
	S.play("rise_sting", 0)
	G.player.shake(1)
	UI.unreal = 1
	for i in 12:
		Fx.burst("splash", Vector3(60, -8.2, -53.6) + G.rv(.4), Vector3(0, .2, 1), 1.4, 3)
		G.player.velocity = Vector3(0, 0, -1.5)
		await G.wait(.12)
	leave(1.2)
func begin(cp: String) -> void:
	S.space(.6, .3)
	if cp != "":
		dry = true
		S.loop("amb", "amb_abbey", -7)
		S.loop("amb2", "amb_drips", -9)
		S.space(.9, .42)
		S.music("abbey", 0)
		UI.objective({"a": "Find the way down", "b": "Run"}.get(cp, ""))
		if cp == "b":
			_rise2()
		return
	S.loop("amb", "amb_deep", -5)
	S.music("menu", 0)
	if G.bot or (G.args.has("shot") and not G.args.has("intro")):
		return
	cine(true)
	S.loop("rad", "radio_static", -20)
	S.say(["in1", "in2", "in3", "in4", "in5", "in6", "in7"], {gap = 1.0})
	await shot(Vector3(-16, 11.6, 66), Vector3(0, 9, 24), Vector3(-6, 9.5, 58), Vector3(0, 7, 24), 17.0, 58)
	if vq_left() > 2:
		await shot(Vector3(13, 1.3, 44), Vector3(-3, 6, 24), Vector3(6, 2.4, 41), Vector3(-1, 7, 24), 14.0, 50)
	if vq_left() > 0:
		await shot(Vector3(3.5, 7.5, 34), Vector3(0, 9, 24), Vector3(-3, 4.6, 33), Vector3(-5.2, 2.6, 24), 12.0, 46)
	if skip_shot() or vq_left() > 2:
		S.hush_voice()
	cine(false)
	S.loop("rad", "", 0, 2.0)
	UI.card("THE DROWNED ABBEY", "Skerrow, forty feet down")
	UI.objective("Find a way inside")
	await G.wait(2.5)
	teach(UI.keycap("fwd") + UI.keycap("left") + UI.keycap("back") + UI.keycap("right") + " swim     " + UI.keycap("jump") + " rise     " + UI.keycap("crouch") + " sink", func(): return dry, 25)
func vq_left() -> int:
	return S.vq.size()
func _rise2() -> void:
	if has("lowscene"):
		return
	fa = Foes.Fathom.new()
	fa.setup("fathom", {speed = 1.35})
	add_child(fa)
	fa.global_position = Vector3(48.5, -2.2, -11)
	fa.wait = 5.0
	mark("rise1")
	mark("fcrypt")
