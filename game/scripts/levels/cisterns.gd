extends Level
## The Cisterns. Every harbour empties here in the end.
var sea := {}; var beam: Node3D; var bedl := []; var bdoor: Door; var boss; var rd: Door; var xd: Door; var rosel := []; var bw := {}; var horn := 24.0
const Y := -6.0
const AIR := {fog = Color(.07, .115, .13), dens = .020, amb = Color(.12, .19, .23), ambe = 1.35, wet = .85, corrupt = .12, far = .008, expo = 1.65, sat = .90, gain = Vector3(.95, 1.02, 1.05)}
func build() -> void:
	air(AIR)
	tail = "cathedral"
	director.amb = ["far_whale", "far_chain", "far_bell", "far_moan", "far_stone"]
	starts[""] = [Vector3(0, .05, 7.6), 0.0]
	_quay()
	_hall()
	_bed()
	_office()
	_sump()
	_basin()
	route = [Vector3(0, 0, 1), Vector3(0, 0, -10), Vector3(0, 0, -15), Vector3(-12, 0, -15), Vector3(-18, 0, -30), Vector3(-18.6, 0, -50), [Vector3(-21.6, 1.25, -56), "use"], func(): return has("sl2") and fights.is_empty(), Vector3(-18, 0, -30), Vector3(-12, 0, -15), Vector3(0, 0, -15), Vector3(0, 0, -30), Vector3(12, 0, -32), Vector3(18, 0, -40), Vector3(26, 0, -49), Vector3(18.6, 0, -52), [Vector3(21.6, 1.25, -57), "use"], func(): return has("drained") and fights.is_empty(), Vector3(18, 0, -34), Vector3(10, 0, -32), Vector3(0, 0, -32), Vector3(0, -3, -40), Vector3(0, -6, -47), Vector3(0, -6, -54), func(): return has("f_bed"), Vector3(0, -6, -65), Vector3(0, -6, -69.5), Vector3(0, -7.8, -76), Vector3(3, -8.6, -86), Vector3(1.6, -8.6, -92), Vector3(0, -5.6, -99.6), Vector3(0, -6, -104), func(): return has("raft_dead"), Vector3(12, -6, -104), Vector3(17.5, -6, -121), Vector3(12, -6, -138), Vector3(0, -6, -138.6), Vector3(0, -6, -145.6)]

# ------------------------------------------------------------------ the quay at the bottom of the stair
func _quay() -> void:
	room({x = 0, z = 4, w = 9, d = 12, h = 5.4, spring = 2.6, wall = "moss", floor = "flag", cm = "stone2", trim = "ashlar", bays = [2, 2], n = [[0, 3.0, 3.8]], chunk = "quay"})
	K.tunnel([[Vector3(0, 0, 9.7), 1.5, 2.6], [Vector3(0, 1.4, 14), 1.5, 2.5], [Vector3(2, 3.6, 20), 1.5, 2.5]], "rock", "dirt")
	shrine("quay", Vector3(-3.5, 0, 3), 90)
	prop("lifebuoy", Vector3(4.42, 1.8, 6.4), -90, 1.1, {col = false})
	prop("wooden_barrels_01", Vector3(3.2, 0, 1.0), 40)
	prop("wine_barrel_01", Vector3(-3.4, 0, 6.6), 0)
	prop("wooden_crate_01", Vector3(3.3, 0, 8.2), 20)
	prop("wooden_lantern_01", Vector3(3.3, .72, 8.2), 0, 1.0, {col = false})
	light(Vector3(3.2, 1.2, 8.0), Color(1, .62, .3), 3.0, 8, {flick = .08, shadow = true, fog = 2})
	torch(Vector3(-4.14, 2.4, 1.0), 90)
	text("HARBOUR OF ALL HANDS", Vector3(0, 4.35, -1.62), 0, .34, Color(.6, .72, .72), true)
	note("ci_plague", Vector3(3.2, .98, 1.0), 40)
	pick("carbine", Vector3(-3.3, .03, 8.6), 34)
	pick("tincture", Vector3(3.6, .03, -.9))
	say(Vector3(0, 1.5, 4), Vector3(8, 4, 2), ["ci1"])

# ------------------------------------------------------------------ the great cistern
func _pier(x0: float, z0: float, x1: float, z1: float, steps := "") -> void:
	var c := Vector3((x0 + x1) * .5, 0, (z0 + z1) * .5)
	var w := x1 - x0
	var d := z1 - z0
	K.box(c + Vector3(0, Y * .5 - .15, 0), Vector3(w, absf(Y) - .3, d), "moss", .06)
	K.box(c + Vector3(0, -.15, 0), Vector3(w + .16, .3, d + .16), "ashlar", .05)
	for i in 4:
		var t := -.42 * (i + 1)
		for s in steps:
			var o: float = .2 + i * .4
			match s:
				"e": K.box(Vector3(x1 + o, (t + Y) * .5, c.z), Vector3(.4, t - Y, d), "moss", .03)
				"w": K.box(Vector3(x0 - o, (t + Y) * .5, c.z), Vector3(.4, t - Y, d), "moss", .03)
				"n": K.box(Vector3(c.x, (t + Y) * .5, z0 - o), Vector3(w, t - Y, .4), "moss", .03)
				"s": K.box(Vector3(c.x, (t + Y) * .5, z1 + o), Vector3(w, t - Y, .4), "moss", .03)
func _hall() -> void:
	room({x = 0, z = -32, w = 44, d = 60, h = 18.5, y = Y, spring = 12.0, wall = "moss", floor = "seafloor", bump = .32, cm = "stone2", trim = "ashlar", bays = [5, 7], cols = "round", colr = .72, colm = "stone", n = [[0, 2.6, 3.4]], s = [[0, 3.0, 3.8, {y = 6.0}]], e = [[-17, 2.4, 3.2, {y = 6.0}]], ww = [[-26.4, 1.5, 2.4, {y = 6.0}]], shafts = false, chunk = "hall"})
	K.chunk = "piers"
	_pier(-2, -34, 2, -1.9, "ew")
	_pier(-19.4, -16.6, -2, -13.4, "sn")
	_pier(-22, -60, -15.8, -16.6, "e")
	_pier(2, -33.6, 19.4, -30.4, "sn")
	_pier(15.8, -60, 22, -33.6, "w")
	K.stairs(Vector3(0, 0, -34), Vector3(0, Y, -47), 3.6, "ashlar", .24)
	for s in [-1.0, 1.0]:
		for i in 7:
			var t := i / 6.0
			K.box(Vector3(s * 2.0, lerpf(.0, Y, t) + .45, lerpf(-34.4, -46.6, t)), Vector3(.34, 1.3, .34), "ashlar", .04)
	sea = water(-22, -62, 22, -2, -5.74 if has("drained") else -.46, "dread")
	# bollards, lamps, rope
	for q in [Vector3(-1.6, 0, -6), Vector3(1.6, 0, -12), Vector3(-1.6, 0, -21), Vector3(1.6, 0, -27), Vector3(-8, 0, -13.9), Vector3(-19, 0, -22), Vector3(-16.3, 0, -34), Vector3(-19, 0, -46), Vector3(9, 0, -33.1), Vector3(16.3, 0, -44), Vector3(16.3, 0, -57)]:
		K.lathe(q, [Vector2(.24, 0), Vector2(.17, .08), Vector2(.15, .5), Vector2(.25, .56), Vector2(.25, .68), Vector2(.12, .75), Vector2(0, .76)], 14, "iron")
	for q in [Vector3(-1.7, 0, -3.4), Vector3(1.7, 0, -18.6), Vector3(-1.7, 0, -31.2), Vector3(-13.0, 0, -13.9), Vector3(-16.4, 0, -27), Vector3(-16.4, 0, -51.6), Vector3(16.4, 0, -35.2), Vector3(16.4, 0, -51.4)]:
		K.box(q + Vector3(0, 1.3, 0), Vector3(.13, 2.6, .13), "oak", .015)
		K.box(q + Vector3(0, 2.55, .24), Vector3(.09, .09, .7), "oak", .01)
		prop("wooden_lantern_01", q + Vector3(0, 1.98, .5), randf() * 90, 1.0, {col = false})
		light(q + Vector3(0, 2.1, .5), Color(1, .58, .26), 6.5, 12, {flick = .10, shadow = q.z == -18.6 or q.z == -51.6, fog = 1.6})
	# holes in the roof, and whatever passes for the moon
	for q in [Vector3(-8.8, 11.6, -24), Vector3(8.8, 11.6, -41), Vector3(-8.8, 11.6, -49)]:
		spot(q, q + Vector3(1.2, -18, 1.8), Color(.52, .78, .90), 110, 26, 17, {fog = 1.8, shadow = q.z < -45, far = 80.0})
	light(Vector3(0, 7, -20), Color(.38, .60, .72), 9.0, 34, {far = 90.0, fog = .2})
	light(Vector3(0, 7, -46), Color(.38, .60, .72), 9.0, 34, {far = 90.0, fog = .2})
	# harbour light: turns, and finds you
	beam = Node3D.new()
	add_child(beam)
	beam.position = Vector3(18.9, 5.6, -60.2)
	K.box(Vector3(18.9, 2.4, -61.2), Vector3(1.6, 4.8, 1.5), "ashlar", .08)
	K.lathe(Vector3(18.9, 4.8, -60.6), [Vector2(1.0, 0), Vector2(1.0, .15), Vector2(.75, .2), Vector2(.7, .3), Vector2(0, .3)], 18, "iron")
	K.lathe(Vector3(18.9, 6.3, -60.6), [Vector2(.8, 0), Vector2(.7, .2), Vector2(.2, .7), Vector2(0, .75)], 18, "iron")
	var gl := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = .5
	cy.bottom_radius = .5
	cy.height = 1.2
	gl.mesh = cy
	gl.material_override = M.glow(Color(1, .86, .6), 5.0)
	gl.cast_shadow = 0
	add_child(gl)
	gl.position = Vector3(18.9, 5.7, -60.6)
	var sp := spot(Vector3(18.9, 5.6, -60.2), Vector3(0, -2, -30), Color(1, .86, .62), 26, 78, 9, {fog = 1.5, shadow = true, far = 200.0, att = .6})
	sp.reparent(beam)
	# the Margaret Rose, half under
	prop("ship_pinnace", Vector3(8.6, -3.7, -20.6), 172, .44, {rz = 15, rx = -6, col = false})
	text("MARGARET ROSE  WY 68", Vector3(5.6, .35, -21.4), -82, .30, Color(.8, .8, .72))
	rosel.append(light(Vector3(8.4, 3.2, -22.0), Color(1, .22, .10), 3.4, 8, {flick = .3, fog = 3}))
	K.box(Vector3(4.4, .04, -22.6), Vector3(5.0, .09, .7), "planks", .02)
	note("ci_rose", Vector3(1.6, .02, -22.9), 100)
	for q in [Vector3(-8.8, 10.8, -14.6), Vector3(8.6, 10.4, -31), Vector3(-9, 10.6, -40), Vector3(-1, 10.8, -44)]:
		cocoon(q, 2.4, 1.1)
	for q in [Vector3(-10.6, Y, -22), Vector3(7.6, Y, -52), Vector3(-7.8, Y, -36)]:
		K.box(q + Vector3(0, .3, 0), Vector3(1.7, .8, 4.6), "planks", .3)
		K.box(q + Vector3(0, .9, 0), Vector3(1.4, .1, 4.0), "oak", .02)
	dust(Vector3(0, 2, -32), Vector3(42, 12, 58), 220, Color(.8, .95, 1, .30))
	fogbox(Vector3(0, .1, -32), Vector3(43, 1.6, 59), .16, Color(.4, .55, .6))
	probe(Vector3(0, 3, -32), Vector3(44.6, 19, 60.6), .8)
	valve(Vector3(-21.6, 1.25, -56), 90, "sl2", "Open the west sluice", _sluice)
	valve(Vector3(21.6, 1.25, -57), -90, "sl1", "Open the east sluice", _sluice)
	toy(11, Vector3(-21.2, .03, -17.4), 20)
	tape(4, Vector3(-18.8, .03, -40.4), 60)
	note("ci_tide", Vector3(-21.62, 1.5, -44.0), 90, true)
	pick("shotgun", Vector3(-21.0, .03, -34), 10)
	pick("iron", Vector3(-20.8, .03, -58.6), 14)
	pick("tallow", Vector3(17, .03, -59))
	pick("harpoon", Vector3(1.4, .03, -8.0), 5)
	pick("bone", Vector3(-21, .03, -26), 14)
	say(Vector3(0, 1.5, -5), Vector3(4, 4, 2), ["ci5", "ci2"], {gap = 3.0})
	say(Vector3(0, 1.5, -21), Vector3(5, 4, 3), ["ci3"])
	if not has("f_quay1"):
		spawn("lamprey", Vector3(-7, -.46, -24))
		spawn("lamprey", Vector3(7, -.46, -12))
	trig(Vector3(-8, 1.5, -15), Vector3(4, 4, 4), func(): fight("quay1", {track = "cisterns", quiet = true, waves = [[["drowned", Vector3(-17, 0, -20), {fx = "water"}], ["drowned", Vector3(-1, 0, -9), {fx = "water"}], ["drowned", Vector3(0, 0, -22), {fx = "water"}]], [["flagellant", Vector3(-18, 0, -27), {fx = "mist"}], ["suppliant", Vector3(-1, 0, -12), {fx = "mist"}]]], done = func(): S.music("cisterns", 0)}), {id = "tq1"})
	# behind the veil on the west pier
	veil(Vector3(-22, 0, -58.4), 90, 1.5, 2.4, "moss")
	room({x = -24.0, z = -58.4, w = 3.4, d = 3.4, h = 2.8, wall = "brick", floor = "flag", skip = "e", ceil = "flat", cm = "stone2", bays = [1, 1], chunk = "sec1"})
	pick("relic", Vector3(-24.6, .02, -58.9))
	toy(12, Vector3(-24.4, .02, -57.4), 0)
	candles(Vector3(-25.2, 0, -59.4), 6, .25, {e = 1.6})
	text("the water is only sorrow", Vector3(-25.32, 1.5, -58.4), 90, .16)
func _sluice() -> void:
	var a := has("sl1")
	var b := has("sl2")
	if a and b:
		await _drain()
		return
	S.at("far_gong", Vector3(0, 2, -60), 4, 120)
	UI.objective("One sluice more, across the water")
	if b:
		fight("west", {track = "cisterns", wait = .4, waves = [[["drowned", Vector3(-18, 0, -40), {fx = "water"}], ["drowned", Vector3(-17, 0, -47), {fx = "water"}]], [["doorbearer", Vector3(-19, 0, -36), {fx = "mist"}], ["flagellant", Vector3(-18, 0, -30), {fx = "mist"}]]], done = func(): S.music("cisterns", 0)})
	else:
		_eastfight()
func _eastfight() -> void:
	if fights.has("east") or has("f_east"):
		return
	fight("east", {track = "cisterns", wait = .4, waves = [[["flagellant", Vector3(18, 0, -38), {fx = "mist"}], ["drowned", Vector3(17, 0, -45), {fx = "water"}], ["suppliant", Vector3(20, 0, -36), {fx = "mist"}]]], done = func(): S.music("cisterns", 0)})
func _drain() -> void:
	mark("drained")
	director.quiet = true
	S.music("cisterns", 1)
	S.at("far_gong", Vector3(0, 0, -60), 8, 160)
	G.player.shake(.8)
	await G.wait(1.2)
	S.at("valve", Vector3(0, -2, -40), 8, 140, .0)
	for e in get_tree().get_nodes_in_group("enemy"):
		if e is Foes.Lamprey:
			e.queue_free()
	set_water(sea, -5.74, 13.0)
	for l in bedl:
		create_tween().tween_property(l[0], "light_energy", l[1], 9.0).set_delay(4.0)
	for i in 6:
		await G.wait(1.7)
		S.at("far_stone", Vector3(randf_range(-15, 15), -3, randf_range(-50, -10)), 4, 120)
		G.player.shake(.25)
	bdoor.unlock()
	bdoor.open()
	director.quiet = false
	UI.objective("Down into the bed of it")
	S.music("cisterns", 0)

# ------------------------------------------------------------------ what the water was covering
func _bed() -> void:
	K.chunk = "bed"
	for q in [[Vector3(-6.5, -4.6, -52), Color(.35, .75, .8), 4.0, 11.0], [Vector3(6.5, -4.4, -45), Color(.35, .75, .8), 4.0, 11.0], [Vector3(0, -3.6, -57), Color(1, .55, .25), 4.0, 9.0], [Vector3(-10, -4.4, -30), Color(.3, .65, .75), 3.0, 11.0], [Vector3(10, -4.4, -26), Color(.3, .65, .75), 3.0, 11.0]]:
		bedl.append([light(q[0], q[1], q[2] if has("drained") else 0.0, q[3], {fog = 1.6}), q[2]])
	for i in 7:
		var p: Vector3 = [Vector3(-5, Y, -50), Vector3(5.6, Y, -49), Vector3(-7.4, Y, -56), Vector3(7.0, Y, -57), Vector3(-11, Y, -45), Vector3(11, Y, -48), Vector3(-9, Y, -28)][i]
		K.push(Transform3D(Basis.from_euler(Vector3(randf_range(-.2, .2), randf() * 6, randf_range(-.2, .2))), p))
		K.box(Vector3(0, .6, 0), Vector3(.75, 1.7, .18), "ashlar", .05)
		K.pop()
	skulls(Vector3(-4.0, Y, -58.6), 26, 1.2, .3)
	skulls(Vector3(6.0, Y, -54), 18, 1.0, .25)
	prop("lifebuoy", Vector3(4.4, Y + .1, -50.6), 30, 1.1, {rx = 90, col = false})
	prop("treasure_chest", Vector3(11.2, Y, -56), -120)
	prop("root_cluster_01", Vector3(-13.6, Y, -52), 30, 1.6, {col = false})
	# his line
	K.solid = false
	K.sweep(PackedVector3Array([Vector3(-3.2, Y + .06, -48.4), Vector3(-4.6, Y + .1, -50.2), Vector3(-6.6, Y + .05, -51.0), Vector3(-7.8, Y + .3, -52.6), Vector3(-8.2, Y + 1.4, -53.0), Vector3(-8.8, 3.0, -53.2), Vector3(-8.8, 11.0, -53.2)]), [Vector2(-.022, -.022), Vector2(.022, -.022), Vector2(.022, .022), Vector2(-.022, .022)], Vector3.UP, "hessian", true)
	K.solid = true
	note("ci_line", Vector3(-3.1, Y + .06, -48.2), 20)
	note("ci_hand", Vector3(5.2, Y + .06, -57.6), -30)
	pick("shotgun", Vector3(-10.4, Y + .1, -57.4), 12)
	pick("pistol", Vector3(10.4, Y + .1, -52.8), 24)
	pick("bomb", Vector3(12.0, Y + .1, -36), 2)
	pick("insight", Vector3(-12.6, Y + .1, -14.4), 3)
	pick("relic", Vector3(9.4, Y + 1.0, -14.0))
	say(Vector3(-4.4, Y + 1.5, -49.6), Vector3(4, 4, 4), ["ci4"])
	bdoor = door(Vector3(0, Y, -62), 0, "castle", {w = 2.5, h = 3.2, locked = not has("drained"), why = "Under six fathoms", manual = true})
	trig(Vector3(0, Y + 1.5, -49), Vector3(14, 5, 5), func(): fight("bed", {track = "cisterns", doors = [bdoor], waves = [[["drowned", Vector3(-6, Y, -56), {fx = "water"}], ["drowned", Vector3(6, Y, -57), {fx = "water"}], ["drowned", Vector3(-9, Y, -44), {fx = "water"}], ["drowned", Vector3(9, Y, -44), {fx = "water"}]], [["gorger", Vector3(0, Y, -58), {fx = "water"}], ["drowned", Vector3(-10, Y, -52), {fx = "water"}], ["suppliant", Vector3(10, Y, -52), {fx = "water"}]]], done = func(): S.music("cisterns", 0); UI.objective("Through the drowned door")}), {id = "tbed"})

# ------------------------------------------------------------------ the harbourmaster's office
func _office() -> void:
	room({x = 26.2, z = -49, w = 8, d = 8.6, h = 4.2, wall = "panel", floor = "boards", cm = "plaster", trim = "oak", skip = "w", ceil = "flat", bays = [2, 2], shafts = false, chunk = "off"})
	K.chunk = "off2"
	shrine("office", Vector3(28.6, 0, -52.2), 0)
	prop("dining_table", Vector3(26.8, 0, -47.0), 0, .95)
	prop("WoodenChair_01", Vector3(26.8, 0, -45.9), 180)
	prop("wooden_bookshelf_worn", Vector3(29.7, 0, -48.6), -90)
	prop("GothicCabinet_01", Vector3(24.2, 0, -45.3), 180)
	prop("vintage_radio_transceiver", Vector3(27.6, .84, -47.1), 170, 1.0, {col = false})
	prop("vintage_oil_lamp", Vector3(26.0, .84, -46.8), 0, .8, {col = false})
	light(Vector3(26.0, 1.4, -46.9), Color(1, .66, .34), 3.6, 8, {flick = .08, shadow = true, fog = 1.4})
	S.loop3("radio_static", self, -15, 9, Vector3(27.6, 1, -47))
	note("ci_keeper", Vector3(26.7, .86, -47.2), 12)
	pick("gun:revolver", Vector3(27.1, 1.0, -46.6), 1, {cb = func(): G.give_ammo("revolver", 12); S.say("cb7"); _eastfight()})
	pick("revolver", Vector3(29.5, .03, -46.0), 8)
	pick("tincture", Vector3(23.4, .03, -52.4))
	for i in 22:
		K.lathe(Vector3(randf_range(23.2, 24.6), randf_range(.0, .02), randf_range(-51.8, -50.4)), [Vector2(.011, 0), Vector2(.013, .003), Vector2(.013, .007), Vector2(.011, .010)], 12, "gold", false)
	text("LET GO OF THE REST", Vector3(26.2, 2.7, -52.94), 0, .24, Color(.62, .55, .42), true)

# ------------------------------------------------------------------ the sump: under, and up
func _sump() -> void:
	room({x = 0, z = -66.4, w = 8, d = 8, h = 4.6, y = Y, wall = "moss", floor = "flag", cm = "stone2", skip = "s", bays = [1, 1], n = [[0, 2.2, 3.0]], e = [[0, 2.2, 3.0]], chunk = "sr"})
	shrine("sump", Vector3(-3.0, Y, -66.4), 90)
	torch(Vector3(-3.64, Y + 2.3, -69.0), 90, "soul")
	door(Vector3(4.0, Y, -66.4), 90, "gate", {w = 2.0, h = 2.9, locked = true, why = "Barred. There is a rope on the other side", manual = true})
	K.tunnel([[Vector3(4.1, Y, -66.4), 1.4, 2.8], [Vector3(9, Y - .2, -66.4), 1.5, 2.8], [Vector3(15, Y + 1, -68), 1.4, 2.6]], "rock", "dirt")
	light(Vector3(12.0, Y + 1.8, -66.8), Color(.55, .85, 1), 3.4, 8, {fog = 6})
	trig(Vector3(0, Y + 1.5, -66.4), Vector3(6, 4, 3), _reach, {id = "reach"})
	K.tunnel([[Vector3(0, Y, -70.3), 1.4, 2.7], [Vector3(0, -7.2, -73.8), 1.7, 2.4], [Vector3(.8, -10.2, -79), 2.1, 2.3], [Vector3(3, -10.6, -86), 2.9, 5.0], [Vector3(1.6, -9.8, -91.6), 2.1, 2.3], [Vector3(0, -7.2, -96.8), 1.7, 2.4], [Vector3(0, Y, -100.1), 1.4, 2.7]], "rock", "seafloor", .3)
	bw = water(-6, -99, 8, -71.0, -6.7, "sea", {bot = -14.0})
	light(Vector3(3, -5.2, -86), Color(1, .62, .3), 2.6, 7, {flick = .1, fog = 3})
	candles(Vector3(4.6, -6.0, -86.4), 5, .2, {e = 1.4})
	K.box(Vector3(5.0, -8.2, -86.3), Vector3(1.7, 4.3, 1.7), "rock", .3)
	note("ci_bottle", Vector3(4.6, -5.98, -85.9), 30)
	toy(13, Vector3(5.0, -6.0, -86.9), 0)
	for q in [Vector3(.6, -8.2, -78), Vector3(1.8, -8.2, -91)]:
		light(q, Color(.3, .75, .8), 2.0, 7, {fog = 2})
func _reach() -> void:
	var f := npc("fathom", Vector3(6.6, Y, -66.4), -90, "levitate-idle", .82)
	var l := light(Vector3(5.6, Y + 1.7, -66.4), Color(.55, .85, 1), 0.0, 9, {fog = 7, shadow = true})
	create_tween().tween_property(l, "light_energy", 6.0, 1.4)
	S.at("fathom_alert", Vector3(6, Y + 1.5, -66.4), 4, 40)
	S.at("rope_drag", Vector3(5, Y, -66.4), 2, 30)
	lamp_gutter = 1.4
	await G.wait(1.4)
	var tw := create_tween()
	tw.tween_property(f.root, "position:x", 5.0, 3.6).set_trans(Tween.TRANS_SINE)
	await G.wait(3.8)
	S.at("fathom_reach", Vector3(4, Y + 1.5, -66.4), 4, 40)
	await G.wait(4.5)
	create_tween().tween_property(f.root, "position:x", 14.0, 5.0)
	create_tween().tween_property(l, "light_energy", 0.0, 4.0)
	await G.wait(5.0)
	if is_instance_valid(f.root):
		f.root.queue_free()

# ------------------------------------------------------------------ the Raft
func _basin() -> void:
	var c := Vector3(0, -6, -121)
	room({x = 0, z = -121.2, w = 42, d = 42, h = 24, y = -13, spring = 13.5, wall = "moss", floor = "seafloor", bump = .3, cm = "stone2", bays = [1, 3], n = [[0, 2.6, 3.4, {y = 7.0}]], s = [[0, 2.6, 3.4, {y = 7.0}]], shafts = false, chunk = "bas"})
	K.chunk = "bas2"
	for q in [[-21, -107.2, 21, -100.2], [-21, -142.2, 21, -135.2], [-21, -135.2, -14.6, -107.2], [14.6, -135.2, 21, -107.2]]:
		var m := Vector3((q[0] + q[2]) * .5, 0, (q[1] + q[3]) * .5)
		K.box(m + Vector3(0, -9.65, 0), Vector3(q[2] - q[0], 6.7, q[3] - q[1]), "moss", .06)
		K.box(m + Vector3(0, -6.15, 0), Vector3(q[2] - q[0] + .12, .3, q[3] - q[1] + .12), "ashlar", .05)
	for i in 4:
		var t := -6.42 - .42 * i
		var o := .2 + i * .4
		K.box(Vector3(0, (t - 13) * .5, -107.2 - o), Vector3(29.2, t + 13, .4), "moss", .03)
		K.box(Vector3(0, (t - 13) * .5, -135.2 + o), Vector3(29.2, t + 13, .4), "moss", .03)
	for s in [-1.0, 1.0]:
		K.box(Vector3(s * 11.6, -6.12, -121.2), Vector3(6.2, .24, 2.4), "planks", .03)
		for x in [9.2, 12.8]:
			for z in [-1.0, 1.0]:
				K.box(Vector3(s * x, -9, -121.2 + z), Vector3(.24, 7.4, .24), "oak", .03)
		for z in [-104.0, -114.5, -128, -138.4]:
			var q := Vector3(s * 17.8, -6, z)
			K.lathe(q, [Vector2(.95, 0), Vector2(.95, .25), Vector2(.74, .35), Vector2(.70, 3.0), Vector2(.95, 3.2), Vector2(.95, 3.45), Vector2(0, 3.45)], 18, "stone")
			covers.append(q)
			brazier(q + Vector3(0, 3.45, 0), "torch", {e = 20.0, r = 20.0, shadow = z == -138.4})
	water(-14.6, -135.2, 14.6, -107.2, -6.5, "dread", {bot = -14.0})
	for q in [Vector3(-8, 10.0, -114), Vector3(8, 10.0, -129)]:
		spot(q, q + Vector3(0, -18, 2), Color(.5, .8, .9), 260, 30, 21, {fog = .7, shadow = q.x < 0, far = 80.0})
	light(Vector3(0, 4, -121), Color(.36, .64, .80), 34.0, 38, {far = 90.0, fog = .15})
	fogbox(Vector3(0, -5.6, -121), Vector3(40, 2.2, 40), .10, Color(.35, .6, .68))
	for q in [Vector3(-12, -4.4, -138.6), Vector3(12, -4.4, -103.6), Vector3(-12, -4.4, -103.6), Vector3(12, -4.4, -138.6)]:
		candles(q + Vector3.DOWN * 1.6, 12, .5, {e = 4.0, r = 9})
	for q in [Vector3(-10, 8, -108), Vector3(11, 8, -118), Vector3(-12, 8, -132), Vector3(4, 8, -136)]:
		cocoon(q, 2.8, 1.2)
	prop("ship_pinnace", Vector3(-9.6, -5.6, -112.0), 70, .30, {rz = 168, col = false})
	for q in [Vector3(7, -6.42, -112), Vector3(-6, -6.42, -130), Vector3(5, -6.42, -132)]:
		prop("lifebuoy", q, randf() * 90, 1.0, {rx = 90, col = false})
	dust(Vector3(0, 0, -121), Vector3(40, 14, 40), 180, Color(.8, .95, 1, .32))
	probe(Vector3(0, -2, -121), Vector3(42.6, 24, 42.6), .8)
	rd = door(Vector3(0, -6, -100.2), 0, "castle", {w = 2.5, h = 3.2, manual = false, open = true, keep = false})
	xd = door(Vector3(0, -6, -142.2), 0, "castle", {w = 2.5, h = 3.2, locked = true, why = "It is holding the door shut", manual = true})
	for q in [["shotgun", -19.6, -101.6, 12], ["revolver", 19.6, -101.6, 10], ["carbine", -19.6, -140.8, 60], ["tincture", 19.6, -140.8, 1], ["tincture", -19.6, -121, 1], ["harpoon", 19.6, -121, 6], ["bomb", 8, -140.8, 2], ["pistol", -8, -140.8, 24]]:
		pick(q[0], Vector3(q[1], -5.95, q[2]), q[3])
	trig(Vector3(0, -4.5, -104.4), Vector3(12, 5, 3), _raft_go, {id = "raftgo"})
	room({x = 0, z = -146.2, w = 5, d = 8, h = 4.2, y = Y, wall = "stone2", floor = "flag", skip = "s", bays = [1, 1], chunk = "xr"})
	light(Vector3(0, -3.4, -147), Color(1, .66, .36), 4, 9, {fog = 4})
	exit(Vector3(0, -4.5, -146.4), Vector3(4.6, 4, 2.0))
func _raft_go() -> void:
	director.quiet = true
	rd.is_open = false
	rd.seal(true)
	boss = Bosses.Raft.new()
	boss.setup("raft", {arena = Vector3(0, -6, -121), arad = 16.0, y = -6.5, spots = [Vector3(0, -6.5, -119), Vector3(-6.5, -6.5, -113), Vector3(6.5, -6.5, -113.5), Vector3(-6.5, -6.5, -129), Vector3(6.5, -6.5, -128.5)]})
	boss.position = Vector3(0, -6.5, -116)
	add_child(boss)
	boss.rotation.y = 0
	S.music("b_raft", 1)
	if not G.bot:
		cine(true)
		S.say("ci6", {at = boss, vol = 5.0})
		await shot(Vector3(3.0, -4.6, -106.0), Vector3(0, -4.6, -116), Vector3(2.0, -5.4, -108.6), Vector3(0, -1.4, -116), 4.8, 58)
		cine(false)
	S.say("ci7", {at = boss, vol = 5.0})
	S.sting("sting_boss", 0)
	S.music("b_raft", 2)
	UI.card("THE RAFT", "They held on to each other")
	boss.intro = false
	boss.fell.connect(_raft_fell)
func _raft_fell() -> void:
	mark("raft_dead")
	S.say("ci8", {vol = 2.0})
	S.music("cisterns", 0, 5.0)
	director.quiet = false
	await G.wait(5.0)
	S.say(["ci9", "ci10"], {gap = 1.4})
	G.give("relic", 2)
	power("keening")
	xd.unlock()
	xd.open()
	UI.objective("The north door")
func live(d: float) -> void:
	if beam:
		beam.rotation.y = fmod(G.t * .32, TAU)
	if boss and is_instance_valid(boss) and not boss.dead and not boss.intro:
		boss_bar(boss)
	horn -= d
	if horn < 0:
		horn = randf_range(34, 60)
		if not has("raft_dead") and fight_on == null:
			S.at("far_whale", Vector3(18, 5, -60), -2, 160)
func begin(cp: String) -> void:
	S.space(.85, .42)
	S.loop("amb", "amb_cistern", -7)
	S.music("cisterns", 0)
	if has("drained"):
		UI.objective("Through the drowned door")
	else:
		UI.objective("Two sluices hold the water up" if cp != "" else "Find the way down")
	if cp == "" and not G.args.has("shot"):
		UI.card("THE CISTERNS", "Third stair")
		await teach(UI.keycap("caul") + "  the Caul drinks what they throw, and gives it back", func(): return G.player.cds.caul > 0, 9)
	elif cp == "sump":
		UI.objective("Under, and up")
	trig(Vector3(0, 1.5, -29), Vector3(4, 4, 4), func(): UI.objective("Two sluices hold the water up"), {id = "sobj"})
	trig(Vector3(0, Y + 1.2, -71), Vector3(3, 4, 2), func(): teach("Fill your lungs. Follow the light. " + UI.keycap("jump") + " to rise", func(): return G.player.global_position.z < -80, 12), {id = "tsw"})
