extends Level
## The Ossuary of the Unanswered. Everyone who ever knocked back, filed by size.
var gate: Door; var belld: Door; var sold: Door; var boss; var toll := 30.0; var keys := 0; var wheel: Node3D
const AIR := {fog = Color(.10, .095, .08), dens = .030, amb = Color(.15, .155, .15), ambe = 1.15, wet = .18, corrupt = .10, far = .010, expo = 1.55, sat = .86}
func build() -> void:
	air(AIR)
	tail = "hall"
	director.amb = ["far_moan", "far_stone", "far_choir", "far_crawl", "far_bell"]
	starts[""] = [Vector3(0, .05, 7.5), 0.0]
	_stairfoot()
	_stacks()
	_soldiers()
	_wheelroom()
	_abbot()
	route = [Vector3(0, 0, 0), Vector3(0, 0, -9), Vector3(0, 0, -18), Vector3(0, 0, -30), [Vector3(0, 1.0, -39.4), "use"], Vector3(9, 0, -30), Vector3(17, 0, -30), func(): return has("f_stacks") or not fights.has("stacks"), Vector3(26, 0, -30), Vector3(36, 0, -30), Vector3(47, 0, -24), func(): return has("f_sold"), [Vector3(52.6, 1.15, -11.5), "use"], Vector3(36, 0, -30), Vector3(17, 0, -30), Vector3(0, 0, -30), Vector3(-12, 0, -30), Vector3(-20, -1.6, -30), Vector3(-30, -4, -30), [Vector3(-33.6, -2.75, -37.6), "use"], func(): return has("f_wheel"), [Vector3(-33.6, -2.75, -37.6), "use"], Vector3(-20, -1.6, -30), Vector3(0, 0, -34), Vector3(0, 0, -42), Vector3(0, -3.0, -52), Vector3(0, -6, -66), func(): return has("abbot_dead"), Vector3(0, -6, -92.5)]

# ------------------------------------------------------------------ foot of the stair, and the bone street
func _stairfoot() -> void:
	room({x = 0, z = 3, w = 8, d = 11, h = 6, spring = 3.0, wall = "stone2", floor = "flag", n = [[0, 2.4, 3.6]], bays = [2, 3], chunk = "foot"})
	stairwell(Vector3(0, 0, 8.2), Vector3(0, 5, 17), 2.4, 3.6)
	light(Vector3(0, 3.4, 11), Color(1, .6, .3), 2.6, 7, {flick = .1, fog = 3})
	shrine("top", Vector3(-3.3, 0, 2), 90)
	for q in [Vector3(3.2, 0, 6.6), Vector3(3.0, 0, -1.4)]:
		candles(q, 11, .45, {e = 2.4})
	text("AS WE ARE, SO SHALL YOU BE", Vector3(0, 4.55, -2.1), 0, .30, Color(.66, .58, .42), true)
	# the long gallery: shelves of skulls either side, floor to springing
	room({x = 0, z = -20, w = 9, d = 35, h = 7.4, spring = 3.9, wall = "bonewall", floor = "dirt", bump = .10, cm = "stone2", skip = "s", bays = [1, 6], n = [[0, 2.4, 3.4]], e = [[-10, 2.6, 3.6]], ww = [[-10, 2.4, 3.4]], chunk = "gal"})
	K.chunk = "gal2"
	for side in [-1.0, 1.0]:
		for i in 6:
			var z := -5.4 - i * 5.83
			if absf(z + 30) < 2.6:
				continue
			K.box(Vector3(side * 3.9, .18, z), Vector3(.7, .36, 4.6), "ashlar", .04)
			ossuary(Vector3(side * 3.75, .36, z - 2.1), Vector3(side * 3.75, .36, z + 2.1), 11 if i % 2 == 0 else 8, -90 * side)
			if i % 2:
				K.box(Vector3(side * 3.85, 2.36, z), Vector3(.6, .08, 4.5), "oak", .02)
				candles(Vector3(side * 3.75, 2.40, z), 7, .5, {e = 2.0, r = 8, shadow = i == 3})
	for z in [-9.0, -21.0]:
		chain(Vector3(0, 7.0, z), 2.6)
		prop("Chandelier_03", Vector3(0, 3.6, z), 0, 1.3, {col = false})
		light(Vector3(0, 3.7, z), Color(1, .60, .28), 4.6, 13, {flick = .14, fog = 1.0})
	for z in [-14.0, -26.0]:
		cocoon(Vector3([1.6, -1.8][int(z < -20)], 6.6, z), .9)
	skulls(Vector3(2.6, 0, -11), 22, 1.0, .25)
	skulls(Vector3(-2.4, 0, -24), 26, 1.1, .3)
	dust(Vector3(0, 3, -20), Vector3(8, 6, 34), 130, Color(1, .92, .75, .35))
	fogbox(Vector3(0, .3, -20), Vector3(9, 1.0, 34), .3, Color(.6, .56, .45))
	probe(Vector3(0, 3, -20), Vector3(9.6, 8, 36), .5)
	note("os_ald1", Vector3(-3.4, .98, 1.1), 60)
	pick("shotgun", Vector3(3.0, .03, -16.4), 8)
	pick("pistol", Vector3(-3.0, .03, -8.0), 18)
	pick("bone", Vector3(2.8, .12, -11.6), 14)
	text("HE KNOCKED FROM THE INSIDE", Vector3(-4.1, 2.95, -30), 90, .22)
	toy(3, Vector3(3.2, .38, -34.6), 20)
	if not has("f_stacks"):
		spawn("drowned", Vector3(-1.2, 0, -13.5), {lying = true, trip = 4.2})
		spawn("drowned", Vector3(1.6, 0, -19.0), {patrol = [Vector3(0, 0, -12), Vector3(0, 0, -34)]})
		spawn("suppliant", Vector3(.6, 5.9, -25.5), {ceiling = true, trip = 5.4})
	say(Vector3(0, 2, -4.6), Vector3(7, 4, 2), ["os1", "os3"], {gap = 2.0})
	say(Vector3(0, 2, -22), Vector3(9, 4, 2), ["os2"])
	# the sealed way down
	gate = door(Vector3(0, 0, -37.5), 0, "gate", {w = 2.3, h = 3.2, locked = not has("wheel2"), manual = true, why = "Chained. The chain runs into the wall on both sides", on_locked = func(): if not has("gatesaid"): mark("gatesaid"); UI.objective("Two wheels: one east, among soldiers. One west, below")})
	brazier(Vector3(-2.6, 0, -35.6), "torch")

# ------------------------------------------------------------------ east: the bone stacks, a maze of shelves
func _stacks() -> void:
	room({x = 17, z = -30, w = 25, d = 22, h = 6.8, spring = 3.4, wall = "bonewall", floor = "dirt", bump = .14, cm = "stone2", skip = "w", bays = [4, 4], e = [[0, 2.4, 3.4]], chunk = "stk"})
	K.wall(Vector3(4.5, 0, -41), Vector3(4.5, 0, -19), 6.8, .6, [{x = 11.0, w = 2.6, h = 3.6}], "bonewall", "ashlar")
	K.chunk = "stk2"
	for q in [[10.0, -36.2, 7.0, 0], [17.0, -34.4, 8.0, 0], [24.0, -37.0, 6.0, 0], [9.5, -24.0, 7.0, 0], [18.5, -25.4, 7.0, 0], [25.6, -23.0, 5.0, 0], [13.2, -30, 4.4, 90], [22.0, -30.6, 3.8, 90]]:
		var c := Vector3(q[0], 0, q[1])
		var b := Basis(Vector3.UP, deg_to_rad(q[3]))
		K.push(Transform3D(b, c))
		K.box(Vector3(0, .15, 0), Vector3(q[2], .3, .95), "ashlar", .03)
		K.box(Vector3(0, 1.3, 0), Vector3(q[2] - .1, 2.0, .42), "dirt", .02)
		K.box(Vector3(0, 2.36, 0), Vector3(q[2], .12, .95), "oak", .02)
		for s in [-1.0, 1.0]:
			K.box(Vector3(s * q[2] * .5, 1.25, 0), Vector3(.16, 2.3, .95), "oak", .02)
		K.pop()
		for s in [-1.0, 1.0]:
			ossuary(c + b * Vector3(-q[2] * .47, .30, s * .33), c + b * Vector3(q[2] * .47, .30, s * .33), 8, q[3] + (0 if s > 0 else 180))
		covers.append(c + b * Vector3(q[2] * .5, 0, 0))
		covers.append(c - b * Vector3(q[2] * .5, 0, 0))
		if randf() < .6:
			skulls(c + Vector3(0, 2.4, 0), 8, .5, .1)
	for q in [Vector3(6.6, 0, -20.8), Vector3(28.0, 0, -39.6), Vector3(21.4, 0, -20.6), Vector3(12.4, 0, -39.8)]:
		candles(q, 14, .55, {e = 3.0, r = 10, shadow = q.x > 20})
	torch(Vector3(4.86, 2.5, -25.4), 90)
	torch(Vector3(29.14, 2.5, -26.4), -90)
	torch(Vector3(17, 2.5, -40.64), 0)
	light(Vector3(17, 5, -30), Color(.55, .62, .75), 1.8, 15, {fog = .6})
	dust(Vector3(17, 3, -30), Vector3(24, 5, 20), 120, Color(1, .92, .75, .35))
	probe(Vector3(17, 3, -30), Vector3(25.6, 7, 22.6), .5)
	note("os_tally", Vector3(24.0, 2.45, -37.0), 40)
	note("os_beads", Vector3(9.0, .02, -21.0), 40)
	pick("tincture", Vector3(27.8, .03, -20.6))
	pick("shotgun", Vector3(20.6, .03, -39.8), 8)
	pick("iron", Vector3(14.4, .03, -20.2), 12)
	pick("ichor", Vector3(6.2, .03, -39.8), 10)
	toy(4, Vector3(28.2, .02, -30.6 + 7.0), 60)
	trig(Vector3(17, 2, -30), Vector3(4, 4, 8), func(): fight("stacks", {track = "ossuary", waves = [[["drowned", Vector3(26, 0, -36)], ["drowned", Vector3(9, 0, -22)], ["suppliant", Vector3(26, 0, -21)]], [["drowned", Vector3(6.5, 0, -38)], ["gorger", Vector3(27, 0, -34)], ["suppliant", Vector3(8, 0, -28)]]], done = func(): S.music("ossuary", 0)}))
	# a walled-up brother
	veil(Vector3(12.6, 0, -41.0), 0, 1.6, 2.4, "bonewall")
	K.wall(Vector3(11.0, 0, -41.3), Vector3(14.2, 0, -41.3), 3.0, .3, [{x = 1.6, w = 1.5, h = 2.3, arch = false}], "stone2")
	room({x = 12.6, z = -43.2, w = 3.2, d = 3.6, h = 2.9, wall = "brick", floor = "dirt", skip = "s", ceil = "flat", cm = "stone2", bays = [1, 1], chunk = "cuth"})
	note("os_cuth", Vector3(12.0, .02, -44.2), 20)
	note("os_wall", Vector3(14.1, 1.3, -43.0), -90, true)
	pick("relic", Vector3(13.2, .02, -44.2))
	skulls(Vector3(12.8, 0, -44.0), 5, .4)
	candles(Vector3(11.6, 0, -44.4), 5, .2, {e = 1.4})

# ------------------------------------------------------------------ farther east: forty engineers
func _soldiers() -> void:
	room({x = 34, z = -30, w = 9, d = 5, h = 4.4, wall = "stone2", floor = "flag", skip = "w", bays = [2, 1], e = [[0, 2.4, 3.2]], chunk = "cor"})
	K.chunk = "cor"
	sold = door(Vector3(29.5, 0, -30), 90, "castle", {w = 2.3, h = 3.2})
	shrine("sold", Vector3(33.4, 0, -28.1), 180)
	tape(1, Vector3(35.6, .0, -31.9), 30)
	torch(Vector3(36.8, 2.4, -32.14), 0)
	prop("wooden_crate_01", Vector3(31.6, 0, -31.8), 8)
	text("16.4  16.4  16.4", Vector3(34, 2.2, -32.1), 0, .22)
	# mess hall of the lost company
	room({x = 47.5, z = -23, w = 18, d = 24, h = 7.4, spring = 3.9, wall = "stone", floor = "flag", cm = "stone2", skip = "", bays = [3, 4], cols = "round", colr = .46, ww = [[-7, 2.4, 3.2]], n = [[5.4, 1.6, 2.6]], chunk = "mess"})
	K.chunk = "mess2"
	for q in [[43.0, -20.0, 4], [47.4, -26.6, 88], [52.2, -21.0, -6], [43.6, -14.6, 90]]:
		prop("dining_table", Vector3(q[0], 0, q[1]), q[2])
	for q in [[43.6, -28.6, 12], [44.6, -28.8, -8], [50.8, -28.4, 80], [53.4, -27.2, 5], [41.2, -23.6, 90], [52.8, -16.8, 30], [46.8, -17.2, 0], [47.7, -17.3, 14]]:
		K.push(Transform3D(Basis(Vector3.UP, deg_to_rad(q[2])), Vector3(q[0], 0, q[1])))
		for j in 3:
			for i in 3 - (j % 2):
				K.blob(Vector3((i - 1 + (j % 2) * .5) * .62, .17 + j * .28, 0), Vector3(.36, .19, .26), "hessian", .10, 12)
		K.box(Vector3(0, .45, 0), Vector3(1.9, .9, .3), "hessian", .05)
		K.pop()
		covers.append(Vector3(q[0], 0, q[1]))
	prop("vintage_radio_transceiver", Vector3(43.2, .86, -20.2), 160, 1.2, {col = false})
	prop("ammo_box", Vector3(42.4, .86, -19.8), 30, 1.4)
	prop("old_gas_mask", Vector3(47.6, .2, -26.8), 90, 1.0, {rx = -80, col = false})
	prop("bolt_action_rifle_7_62", Vector3(47.2, .88, -26.0), 20, 1.0, {col = false})
	prop("wheelchair_01", Vector3(54.6, 0, -32.8), 150)
	prop("medical_box", Vector3(52.0, .86, -21.2), 12)
	prop("stick_grenade", Vector3(52.5, .88, -20.7), 60, 1.0, {rx = 90, col = false})
	for q in [Vector3(43.0, 3.2, -24.0), Vector3(52, 3.2, -24.4), Vector3(47.5, 3.2, -15.4)]:
		chain(q + Vector3.UP * 3.4, 2.7)
		prop("caged_hanging_light", q, 90, .8, {col = false})
		light(q + Vector3.DOWN * .1, Color(1, .82, .52), 5.2, 12, {flick = .12, shadow = q.x < 45, fog = 1.4})
	loop_radio(Vector3(43.2, 1.1, -20.2))
	note("os_hale", Vector3(43.8, .87, -20.0), 20)
	note("os_lowe", Vector3(47.8, .87, -27.2), 60)
	tape(2, Vector3(52.8, .86, -21.4), 200)
	pick("bomb", Vector3(55.4, .03, -12.2), 2)
	pick("tincture", Vector3(52.2, .97, -21.5))
	pick("pistol", Vector3(42.0, .9, -20.4), 24)
	pick("iron", Vector3(40.0, .03, -12.0), 14)
	if not has("f_sold"):
		var g := {fx = "", alert = false}
		trig(Vector3(41, 2, -30), Vector3(4, 4, 5), _ambush, {id = "ambush"})
		spawn("shriven", Vector3(46, 0, -21.4), g.merged({ry = 200, patrol = [Vector3(46, 0, -21), Vector3(50, 0, -16)]}))
		spawn("shriven", Vector3(51.6, 0, -18.4), g.merged({ry = 120}))
	pick("gun:carbine", Vector3(47.4, 1.05, -26.8), 1, {cb = func(): pick("carbine", Vector3(46.8, .9, -26.8), 34, {loose = true}); teach("A short burst. Then move. They will go round you.", func(): return false, 6)})
	# east wheel
	_wheel(Vector3(52.6, 1.15, -11.5), 0, "wheel1", "far_chain")
	cp_gate()
	# commander's cupboard, broken by a loud enough voice
	keenwall(Vector3(52.9, 0, -35.0), 0, 1.6, 2.5, "stone2")
	room({x = 52.9, z = -37.4, w = 4.4, d = 4.0, h = 3.0, wall = "brick", floor = "slate", skip = "s", ceil = "flat", cm = "stone2", bays = [1, 1], chunk = "cup"})
	pick("relic", Vector3(52.0, .02, -38.4))
	pick("insight", Vector3(53.8, .02, -38.6), 3)
	toy(5, Vector3(54.2, .02, -36.6), 30)
	light(Vector3(52.9, 2, -37.4), Color(.6, .7, 1), 1.2, 4)
	skulls(Vector3(47.5, 0, -33.6), 10, .7)
func loop_radio(p: Vector3) -> void:
	S.loop3("radio_static", self, -12, 14, p)
func cp_gate() -> void:
	pass
func _ambush() -> void:
	S.say("os10")
	await G.wait(1.2)
	if has("f_sold"):
		return
	fight("sold", {track = "ossuary", wait = .2, waves = [[["shriven", Vector3(43, 0, -13.6), {fx = "", patrol = []}], ["shriven", Vector3(54.4, 0, -29), {fx = ""}]], [["shriven", Vector3(48, 0, -13), {fx = "mist"}], ["shriven", Vector3(55, 0, -16), {fx = "mist"}], ["flagellant", Vector3(41, 0, -12.6), {fx = "mist"}]]], done = func(): S.music("ossuary", 0); UI.objective("Turn the wheel")})
func _wheel(p: Vector3, ry: float, k: String, snd: String) -> void:
	var w := piece(func(q):
		q.push(Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0, -.2)))
		q.lathe(Vector3.ZERO, [Vector2(.07, 0), Vector2(.09, .05), Vector2(.06, .30), Vector2(0, .30)], 10, "iron")
		q.pop()
		var c := PackedVector3Array()
		for i in 25:
			c.append(Vector3(cos(TAU * i / 24) * .42, sin(TAU * i / 24) * .42, .02))
		q.sweep(c, [Vector2(-.03, -.03), Vector2(.03, -.03), Vector2(.03, .03), Vector2(-.03, .03)], Vector3.BACK, "iron", true)
		for i in 5:
			var a := TAU * i / 5
			q.sweep(PackedVector3Array([Vector3.ZERO, Vector3(cos(a) * .42, sin(a) * .42, .02)]), [Vector2(-.02, -.02), Vector2(.02, -.02), Vector2(.02, .02), Vector2(-.02, .02)], Vector3.BACK, "iron", true)
	, p, false)
	w.rotation.y = deg_to_rad(ry)
	light(p + Basis(Vector3.UP, deg_to_rad(ry)) * Vector3(0, .6, .5), Color(1, .5, .25), 1.6, 4, {flick = .1})
	if has(k):
		return
	use(p, "Turn the wheel", func():
		if has(k):
			return
		if k == "wheel2" and not has("f_wheel"):
			_wheelfight()
			return
		mark(k)
		S.at("valve", p, 2, 30)
		create_tween().tween_property(w, "rotation:z", TAU * 2, 3.2).set_trans(Tween.TRANS_SINE)
		G.player.shake(.3)
		await G.wait(2.4)
		S.at("far_chain", Vector3(0, 2, -37), 6, 140)
		S.at(snd, p, 0, 90)
		_gatecheck()
	, {once = k != "wheel2", r = 2.6})
func _gatecheck() -> void:
	if has("wheel1") and has("wheel2"):
		gate.unlock()
		gate.o.why = ""
		UI.objective("The chain is off the great gate")
	else:
		UI.objective("One wheel more: west, and below")

# ------------------------------------------------------------------ west: down into the wet charnel
func _wheelroom() -> void:
	room({x = -8.5, z = -30, w = 8, d = 4.6, h = 4.4, wall = "bonewall", floor = "dirt", cm = "stone2", skip = "e", bays = [2, 1], ww = [[0, 2.4, 3.2]], chunk = "wc"})
	stairwell(Vector3(-12.8, 0, -30), Vector3(-22, -4, -30), 2.6, 3.6, "stone2", "flag")
	torch(Vector3(-8.5, 2.3, -32.14), 0, "soul")
	shrine("west", Vector3(-8.6, 0, -28.3), 180)
	room({x = -30, z = -30, w = 16, d = 16, h = 6.4, y = -4, spring = 3.2, wall = "bonewall", floor = "seafloor", bump = .1, cm = "stone2", bays = [3, 3], cols = "bone", colr = .44, e = [[0, 2.6, 3.4]], n = [[-3.6, 1.5, 2.4]], chunk = "char"})
	K.chunk = "char2"
	water(-38, -38, -22, -22, -3.72, "dread")
	for q in [Vector3(-36.6, -4, -23.4), Vector3(-23.6, -4, -36.4), Vector3(-36.4, -4, -36.4)]:
		brazier(q, "soul", {e = 4.0, r = 12.0, shadow = q.x > -30})
	for q in [Vector3(-32, 1.8, -27), Vector3(-27.6, 1.9, -33), Vector3(-34.6, 1.8, -31.4)]:
		cocoon(q, .7)
	skulls(Vector3(-24, -4, -24), 30, 1.4, .3)
	skulls(Vector3(-36.6, -4, -30), 24, 1.2, .3)
	light(Vector3(-30, -.6, -30), Color(.45, .65, .9), 2.6, 14, {fog = 1.6})
	fogbox(Vector3(-30, -3.5, -30), Vector3(16, 1.4, 16), .5, Color(.4, .55, .6))
	probe(Vector3(-30, -1, -30), Vector3(16.6, 7, 16.6), .7)
	note("os_ald2", Vector3(-37.2, -3.4, -26.4), 30)
	K.box(Vector3(-37.2, -3.7, -26.4), Vector3(.7, .6, .7), "ashlar", .04)
	pick("bone", Vector3(-23.4, -3.95, -34.0), 14)
	pick("ichor", Vector3(-35.4, -3.95, -23.6), 12)
	pick("carbine", Vector3(-24.0, -3.95, -26.0), 34)
	pick("shotgun", Vector3(-36.8, -3.95, -33.6), 8)
	_wheel(Vector3(-33.6, -2.75, -37.62), 0, "wheel2", "far_gong")
	say(Vector3(-24, -2, -30), Vector3(3, 4, 4), ["os11"])
	var sv := Vector3(-33.6, -4, -40.2)
	veil(Vector3(-30 + 4.4, -4, -38), 0, 1.6, 2.4, "bonewall")
	toy(6, Vector3(-25.6, -3.98, -39.2), 0)
	pick("insight", Vector3(-25.2, -3.98, -39.0), 2)
	K.box(Vector3(-25.6, -2.4, -39.9), Vector3(2.4, 3.4, .3), "bonewall", .02)
	K.box(Vector3(-26.7, -2.4, -39.0), Vector3(.3, 3.4, 1.8), "bonewall", .02)
	K.box(Vector3(-24.5, -2.4, -39.0), Vector3(.3, 3.4, 1.8), "bonewall", .02)
	K.box(Vector3(-25.6, -1.2, -39.0), Vector3(2.4, .3, 2.0), "bonewall", .02)
	K.floor(-26.7, -40, -24.5, -38, -4.0, "dirt")
func _wheelfight() -> void:
	if fights.has("wheel"):
		return
	S.at("rise_sting", Vector3(-30, -2, -30), 2, 60)
	lamp_gutter = 1.2
	fight("wheel", {track = "ossuary", wait = .2, waves = [[["drowned", Vector3(-26, -4, -26), {fx = "water"}], ["drowned", Vector3(-34, -4, -28), {fx = "water"}], ["drowned", Vector3(-28, -4, -35), {fx = "water"}]], [["gorger", Vector3(-24, -4, -30), {fx = "water"}], ["suppliant", Vector3(-36, -4, -24), {fx = "water"}], ["suppliant", Vector3(-24, -4, -36), {fx = "water"}], ["drowned", Vector3(-30, -4, -24), {fx = "water"}]]], done = func(): S.music("ossuary", 0); UI.objective("Turn the wheel")})

# ------------------------------------------------------------------ the Abbot, who opened it
func _abbot() -> void:
	room({x = 0, z = -40.5, w = 6, d = 5, h = 5.0, wall = "stone2", floor = "flag", skip = "s", bays = [1, 1], n = [[0, 2.8, 3.6]], chunk = "pre"})
	shrine("abbot", Vector3(2.4, 0, -40.6), -90)
	stairwell(Vector3(0, 0, -43.2), Vector3(0, -6, -57), 3.0, 4.0, "bonewall", "flag", "stone2")
	light(Vector3(0, -1.0, -50), Color(.6, .7, 1), 1.6, 8, {fog = 3})
	room({x = 0, z = -74, w = 32, d = 34, h = 13, y = -6, spring = 6.4, wall = "bonewall", floor = "mosaic", bump = .05, cm = "stone2", bays = [3, 3], cols = "cluster", colr = .8, colm = "stone2", s = [[0, 3.2, 3.8]], n = [[0, 2.6, 3.4]], chunk = "arena"})
	K.chunk = "arena2"
	belld = door(Vector3(0, -6, -57), 0, "castle", {w = 3.0, h = 3.4, manual = false, open = true, keep = false})
	for s in [-1.0, 1.0]:
		for j in 3:
			ossuary(Vector3(s * 15.3, -5.6 + j * 2.6, -84), Vector3(s * 15.3, -5.6 + j * 2.6, -64), 7, -90 * s)
		for z in [-62.0, -74.0, -86.0]:
			brazier(Vector3(s * 13.4, -6, z), "torch", {e = 6.0, r = 14.0, shadow = z == -74.0})
			covers.append(Vector3(s * 13.4, -6, z))
	for q in [Vector3(-5.5, 6.2, -80), Vector3(6, 6.2, -68), Vector3(0, 6.6, -86)]:
		chain(q, 3.0)
		var bl := piece(func(k): k.lathe(Vector3.ZERO, [Vector2(1.1, 0), Vector2(1.0, .15), Vector2(.72, .8), Vector2(.62, 1.4), Vector2(.3, 1.7), Vector2(.18, 1.9), Vector2(0, 1.9)], 20, "gold", false), q + Vector3.DOWN * 4.8, false)
		bl.name = "bell"
	window(Vector3(0, .8, -90.6), 0, 5.4, 5.4, {rose = true, e = 1.6, light = 60.0, range = 44.0, ang = 30, fog = 5.0, lc = Color(.6, .7, 1), cols = [Color(.10, .22, .5), Color(.35, .05, .06), Color(.9, .8, .5)]})
	light(Vector3(0, 3, -74), Color(1, .66, .38), 3.4, 24, {fog = .4})
	dust(Vector3(0, 0, -74), Vector3(30, 12, 32), 200, Color(1, .9, .7, .4))
	probe(Vector3(0, 0, -74), Vector3(32.6, 13.6, 34.6), .7)
	for q in [Vector3(-9, -6, -84), Vector3(9, -6, -84)]:
		altar(q, 0, "ashlar", false)
		candles(q + Vector3(0, 1.12, 0), 12, .5, {e = 2.0})
	for q in [["shotgun", Vector3(-14, -5.95, -58.4), 10], ["carbine", Vector3(14, -5.95, -58.4), 50], ["tincture", Vector3(-14, -5.95, -89), 1], ["shotgun", Vector3(14, -5.95, -89), 10], ["pistol", Vector3(0, -5.95, -89), 24], ["bomb", Vector3(-14.4, -5.95, -70), 2]]:
		pick(q[0], q[1], q[2])
	trig(Vector3(0, -4, -64), Vector3(14, 5, 3), _abbot_go, {id = "abbotgo"})
	door(Vector3(0, -6, -91), 0, "castle", {w = 2.5, h = 3.2, locked = true, why = "He is still ringing", manual = true})
	K.floor(-2, -99, 2, -91, -6.0, "flag")
	K.wall(Vector3(-2, -6, -99), Vector3(-2, -6, -91), 4, .5, [], "stone2")
	K.wall(Vector3(2, -6, -91), Vector3(2, -6, -99), 4, .5, [], "stone2")
	K.ceil(-2, -99, 2, -91, -2.2, "stone2")
	light(Vector3(0, -4, -95), Color(1, .7, .4), 3, 8, {fog = 5})
	exit(Vector3(0, -4, -94.6), Vector3(3.4, 4, 1.4))
func _abbot_go() -> void:
	belld.is_open = false
	belld.seal(true)
	director.quiet = true
	if not G.bot:
		cine(true)
	boss = Bosses.Abbot.new()
	boss.setup("abbot", {arena = Vector3(0, -6, -74), arad = 14.0})
	add_child(boss)
	boss.global_position = Vector3(0, -6, -82)
	boss.rotation.y = PI
	S.music("b_abbot", 1)
	S.at("bell_toll", boss.global_position + Vector3.UP * 2, 8, 140)
	if not G.bot:
		S.say("os4", {at = boss, vol = 4.0})
		await shot(Vector3(3.5, -4.8, -72), Vector3(0, -4.2, -82), Vector3(1.6, -4.6, -77.4), Vector3(0, -3.6, -82), 4.6, 48)
		S.at("bell_toll", boss.global_position + Vector3.UP * 2, 8, 140)
		await shot(Vector3(-1.4, -5.4, -79.4), Vector3(0, -3.2, -82), Vector3(-.8, -5.2, -79.8), Vector3(0, -3.0, -82), 2.6, 40)
		cine(false)
	S.say("os5", {at = boss, vol = 4.0})
	S.sting("sting_boss", 0)
	S.music("b_abbot", 2)
	UI.card("ABBOT ALDOUS", "He only wanted to hear him once")
	boss.intro = false
	boss.fell.connect(_abbot_fell)
func _abbot_fell() -> void:
	mark("abbot_dead")
	S.music("ossuary", 0, 5.0)
	director.quiet = false
	await G.wait(2.4)
	S.say(["os8", "os9"], {gap = 1.4})
	G.give("relic", 2)
	power("tether")
	for d in doors:
		if d.locked and d.position.z < -90:
			d.unlock()
			d.open()
	UI.objective("Leave by the north door")
func live(d: float) -> void:
	if boss and is_instance_valid(boss) and not boss.dead and not boss.intro:
		boss_bar(boss)
	elif not has("abbot_dead"):
		toll -= d
		if toll < 0:
			toll = randf_range(32, 60)
			S.at("bell_toll", Vector3(0, -6, -74), -2, 160)
func begin(cp: String) -> void:
	S.space(.75, .36)
	S.loop("amb", "amb_crypt", -7)
	S.music("ossuary", 0)
	UI.objective("Find what is ringing" if cp in ["", "top"] else "Two wheels hold the gate" if cp != "abbot" else "Below")
	if has("wheel1") or has("wheel2"):
		_gatecheck()
	if cp == "abbot":
		gate.unlock()
	if cp == "" and not G.args.has("shot"):
		UI.card("THE OSSUARY OF THE UNANSWERED", "First stair")
