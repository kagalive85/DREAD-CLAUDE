extends Level
## 14 Tarn Road. Built by someone who has only ever had it described.
var L := 1; var D0: Door; var D1: Door; var D2: Door; var D3: Door; var Dn: Door; var Db: Door; var stair_gate: Node3D; var bulbs := []; var per := {1: [], 2: [], 3: [], 4: []}; var busy := false; var ring_t := -1.0; var ph: Node3D; var fa: Node3D; var tv: OmniLight3D; var wat := {}; var cong; var clock_t := 0.0; var swing: Node3D
const KW := "plaster"
const YELLOW := Color(1, .80, .52)
func build() -> void:
	L = {"l2": 2, "l3": 3, "street": 4}.get(G.run.cp, 1)
	tail = "small"
	nav_r = .2
	director.amb = ["far_door", "far_creak", "far_kid", "far_crawl", "far_cry"]
	starts[""] = [Vector3(0, .05, 1.5), 0.0]
	starts["l2"] = [Vector3(0, .05, 1.5), 0.0]
	starts["l3"] = [Vector3(0, .05, 1.5), 0.0]
	starts["street"] = [Vector3(0, .05, -23.0), 0.0]
	_porch(0.0)
	_porch(-20.4)
	_ground()
	_upstairs()
	_street()
	_mood(0.0)
	if L == 1:
		route = [Vector3(0, 0, -5), Vector3(-4, 0, -5), Vector3(0, 0, -10), Vector3(0, 0, -15), func(): return ring_t >= 0, [Vector3(-.95, 1.55, -9.4), "use"], Vector3(0, 0, -15), Vector3(0, 0, -19.4), func(): return L == 2 and not busy]
	if L <= 2:
		route.append_array([Vector3(0, 0, -5), Vector3(0, 0, -15), [Vector3(-1.4, .82, -15.2), "use"], func(): return has("f_shade"), Vector3(0, 0, -15), Vector3(0, 0, -19.4), func(): return L == 3 and not busy])
	if L <= 3:
		route.append_array([Vector3(.4, 0, -1.0), Vector3(1.75, 0, -1.4), Vector3(1.75, 2.9, -7.4), Vector3(0, 2.9, -5), Vector3(-3.5, 2.9, -5), [Vector3(-5.8, 3.7, -7.1), "use"], func(): return is_instance_valid(fa), Vector3(0, 2.9, -7.6), Vector3(1.75, 2.9, -7.4), Vector3(1.75, 0, -1.4), Vector3(0, 0, -5), Vector3(0, 0, -15), Vector3(0, 0, -19.2)])
	route.append_array([Vector3(0, 0, -24), Vector3(9.4, 0, -33.6), Vector3(0, 0, -44), func(): return has("f_cong"), Vector3(0, 0, -70), Vector3(0, 0, -80.5)])

# ------------------------------------------------------------------ parts
func _porch(z: float) -> void:
	room({x = 0, z = z + 1.2, w = 2.2, d = 2.4, h = 2.5, th = .2, wall = "panel", floor = "tiles", cm = "plaster", trim = "panel", ceil = "flat", shafts = false, skip = "ns", bays = [1, 1], chunk = "po%d" % int(z)})
	K.box(Vector3(-.85, 1.6, z + 1.2), Vector3(.05, .08, 1.5), "oak", .01)
	light(Vector3(0, 2.2, z + 1.2), YELLOW, .8, 3.2, {flick = .08})
func _w(a: Vector3, b: Vector3, ops := [], m := "wallpaper", h := 2.7) -> void:
	for o in ops:
		o.arch = false
	K.wall(a, b, h, .2, ops, m, "panel")
func _skirt(x0: float, z0: float, x1: float, z1: float, y := 0.0) -> void:
	K.solid = false
	var w := absf(x1 - x0)
	var d := absf(z1 - z0)
	K.box(Vector3((x0 + x1) * .5, y + .09, (z0 + z1) * .5), Vector3(maxf(w, .03), .18, maxf(d, .03)), "panel", .006)
	K.box(Vector3((x0 + x1) * .5, y + .95, (z0 + z1) * .5), Vector3(maxf(w, .035), .06, maxf(d, .035)), "panel", .008)
	K.solid = true
func _bulb(p: Vector3, e := 2.6, r := 7.0, up := false) -> void:
	K.solid = false
	K.lathe(p, [Vector2(.16, 0), Vector2(.15, .02), Vector2(.09, .20), Vector2(.02, .22), Vector2(.008, .3), Vector2(.008, .5)], 14, "plaster")
	K.solid = true
	bulbs.append([light(p + Vector3.DOWN * .02, YELLOW, e, r, {flick = .05, shadow = not up, fog = .8}), e])
func _pic(p: Vector3, ry: float, sc := 1.0) -> void:
	prop(["fancy_picture_frame_01", "ornate_mirror_01"][int(absf(p.z * 7)) % 2], p, ry, sc, {col = false})
func _at(l, n: Node3D) -> Node3D:
	for q in (l if l is Array else [l]):
		per[q].append(n)
	return n

# ------------------------------------------------------------------ ground floor
func _ground() -> void:
	K.chunk = "gf"
	K.floor(-1.1, -12, 2.3, 0, 0, "carpet")
	K.floor(-7.1, -8, -1.1, -2, 0, "carpet")
	K.floor(-4, -18, 3.4, -12, 0, "lino")
	K.ceil(-7.1, -8, -1.1, -2, 2.7, "plaster")
	K.ceil(-4, -18, 3.4, -12, 2.7, "plaster")
	K.ceil(-1.1, -12, 1.15, 0, 2.7, "plaster")
	K.ceil(1.15, -12, 2.3, -6.9, 2.7, "plaster")
	K.ceil(1.15, -1.9, 2.3, 0, 2.7, "plaster")
	_w(Vector3(-1.1, 0, 0), Vector3(2.3, 0, 0), [{x = 1.1, w = .96, h = 2.08}])
	_w(Vector3(-1.1, 0, -12), Vector3(-1.1, 0, 0), [{x = 7.0, w = 1.5, h = 2.15}])
	_w(Vector3(2.3, 0, 0), Vector3(2.3, 0, -12))
	_w(Vector3(-4, 0, -12), Vector3(3.4, 0, -12), [{x = 4.0, w = .96, h = 2.08}])
	_w(Vector3(-7.1, 0, -8), Vector3(-1.1, 0, -8))
	_w(Vector3(-7.1, 0, -2), Vector3(-1.1, 0, -2))
	_w(Vector3(-7.1, 0, -8), Vector3(-7.1, 0, -2), [{x = 3.0, w = 1.9, h = 1.3, y = .8}])
	_w(Vector3(-4, 0, -18), Vector3(3.4, 0, -18), [{x = 4.0, w = .96, h = 2.08}], KW)
	_w(Vector3(-4, 0, -18), Vector3(-4, 0, -12), [], KW)
	_w(Vector3(3.4, 0, -18), Vector3(3.4, 0, -12), [{x = 2.6, w = 1.7, h = 1.1, y = 1.05}], KW)
	for q in [[-.98, -12, -.98, -5.8], [-.98, -4.2, -.98, 0], [2.18, -12, 2.18, -6.8], [-6.98, -8, -6.98, -2], [-7, -7.88, -1.2, -7.88], [-7, -2.12, -1.2, -2.12]]:
		_skirt(q[0], q[1], q[2], q[3])
	D0 = door(Vector3(0, 0, 0), 0, "house", {w = .92, h = 2.04, keep = false, mat = "panel"})
	D1 = door(Vector3(0, 0, -12), 0, "house", {w = .92, h = 2.04, keep = false, mat = "panel"})
	D2 = door(Vector3(0, 0, -18), 0, "house", {w = .92, h = 2.04, keep = false, locked = true, why = "It opens on the other side", mat = "panel"})
	D3 = door(Vector3(0, 0, -20.4), 0, "house", {w = .92, h = 2.04, keep = false, locked = L < 4, why = "Front door", mat = "panel"})
	# hall
	_bulb(Vector3(0, 2.2, -3), 2.6)
	_bulb(Vector3(0, 2.2, -9), 2.6)
	prop("vintage_grandfather_clock_01", Vector3(-.72, 0, -1.4), 90)
	use(Vector3(-.75, 1.7, -1.4), "Look at the clock", func(): S.play("tick", -2); S.say("ho4"), {r = 2.0})
	prop("GothicCommode_01", Vector3(1.88, 0, -9.8), -90, .8)
	_pic(Vector3(-.98, 1.5, -2.9), 90)
	_pic(Vector3(-.98, 1.45, -6.6), 90, 1.1)
	_pic(Vector3(-.98, 1.52, -7.9), 90)
	ph = prop("vintage_telephone_wall_clock", Vector3(-.93, 1.35, -9.4), 90, 1.0, {col = false})
	use(Vector3(-.95, 1.55, -9.4), func(): return "Answer it" if ring_t >= 0 else "The line is dead", _phone, {once = false, r = 2.2})
	text("fourteen stairs\nhe said fourteen", Vector3(2.17, 1.7, -9.0), -90, .16)
	for i in 5:
		text(str(i + 4), Vector3(-1.0 + .02, .92 + i * .09, -11.2), 90, .07)
	note("ho_growth", Vector3(-.99, 1.6, -11.2), 90, true)
	# stairs, on the wrong side
	K.stairs(Vector3(1.72, 0, -1.9), Vector3(1.72, 2.9, -6.9), 1.12, "boards", .207)
	_w(Vector3(1.15, 2.7, -6.9), Vector3(1.15, 2.7, -1.9), [], "plaster", .2)
	K.solid = false
	for i in 14:
		var t := (i + .5) / 14.0
		K.box(Vector3(1.17, 2.9 * t + .52, -1.9 - 5.0 * t), Vector3(.035, .86, .035), "oak", .006)
	K.sweep(PackedVector3Array([Vector3(1.17, .95, -1.75), Vector3(1.17, 3.85, -6.9)]), [Vector2(-.035, -.03), Vector2(.035, -.03), Vector2(.03, .035), Vector2(-.03, .035)], Vector3.UP, "oak", true)
	K.solid = true
	block(Vector3(1.17, 2.0, -4.9), Vector3(.06, 4.0, 4.0))
	K.box(Vector3(1.17, .55, -1.8), Vector3(.12, 1.1, .12), "oak", .01)
	stair_gate = piece(func(k):
		for i in 9:
			k.box(Vector3(-.5 + i * .125, .5, 0), Vector3(.03, .9, .03), "oak", .004)
		k.box(Vector3(0, .95, 0), Vector3(1.1, .06, .05), "oak", .004)
		k.box(Vector3(0, .08, 0), Vector3(1.1, .06, .05), "oak", .004)
		k.solid = true
	, Vector3(1.72, 0, -1.7))
	block(Vector3(1.72, 1.4, -1.7), Vector3(1.1, 2.8, .1)).reparent(stair_gate)
	# living room
	_bulb(Vector3(-4.1, 2.2, -5), 2.4, 7.5)
	prop("Sofa_01", Vector3(-4.0, 0, -2.8), 180, 1.15)
	prop("Rockingchair_01", Vector3(-6.2, 0, -3.2), 130)
	prop("Television_01", Vector3(-4.2, .62, -7.4), 0, 1.2, {col = false})
	prop("GothicCommode_01", Vector3(-4.2, 0, -7.5), 0, .8, {col = true})
	prop("gothic_coffee_table", Vector3(-4.1, 0, -5.0), 20, .75)
	prop("wooden_bookshelf_worn", Vector3(-6.7, 0, -7.0), 90)
	prop("mantel_clock_01", Vector3(-3.3, .97, -7.5), 0, 1.0, {col = false})
	prop("standing_picture_frame_01", Vector3(-5.0, .97, -7.4), 15, 1.0, {col = false})
	prop("vintage_radio_transceiver", Vector3(-6.7, 1.25, -7.0), 90, .7, {col = false})
	tv = light(Vector3(-4.2, .95, -6.9), Color(.55, .7, 1), 1.6, 5, {flick = .6})
	S.loop3("tv_static", self, -16, 9, Vector3(-4.2, .9, -7.2))
	note("ho_report", Vector3(-4.0, .45, -4.8), 30)
	note("ho_box", Vector3(-6.0, .47, -3.5), 80)
	text("is this right?", Vector3(-6.98, 1.7, -3.0), 90, .22)
	# drawn curtains with the wrong light behind them
	for q in [[Vector3(-6.95, 1.45, -5), 90, Color(.8, .55, .3)], [Vector3(3.25, 1.55, -15.4), -90, Color(.25, .4, .55)]]:
		var c := piece(func(k):
			for i in 26:
				if i in [12, 13]:
					continue
				var x := -1.10 + i * .088
				k.sweep(PackedVector3Array([Vector3(x, -.9, .02), Vector3(x + sin(i * 2.3) * .012, -.2, 0), Vector3(x, .9, 0)]), [Vector2(-.05, -.02), Vector2(0, -.05 - .02 * sin(i)), Vector2(.05, -.02), Vector2(.0, .02)], Vector3.BACK, "hessian", true)
			k.sweep(PackedVector3Array([Vector3(-1.3, .93, .03), Vector3(1.3, .93, .03)]), [Vector2(-.02, -.02), Vector2(.02, -.02), Vector2(.02, .02), Vector2(-.02, .02)], Vector3.UP, "oak", true)
		, q[0], false)
		c.rotation.y = deg_to_rad(q[1])
		light(q[0] + Basis(Vector3.UP, deg_to_rad(q[1])) * Vector3(0, 0, -.35), q[2], 1.2, 2.4, {fog = 3})
	# kitchen
	_bulb(Vector3(-.4, 2.2, -15), 2.8, 8)
	prop("dining_table", Vector3(-1.4, 0, -15.2), 90, .85)
	for q in [[-2.5, -15.0, 90], [-.35, -14.8, -90], [-1.4, -13.5, 180]]:
		prop("painted_wooden_chair_01", Vector3(q[0], 0, q[1]), q[2] + 180)
	prop("electric_stove", Vector3(2.95, 0, -13.2), -90)
	for i in 3:
		K.box(Vector3(3.0, .45, -14.3 - i * 1.0), Vector3(.62, .9, .96), "panel", .01)
	K.box(Vector3(3.0, .92, -15.3), Vector3(.68, .05, 3.0), "slate", .01)
	K.box(Vector3(-3.6, .95, -13.0), Vector3(.7, 1.9, .7), "plaster", .05)
	K.box(Vector3(-3.24, 1.2, -13.24), Vector3(.03, .5, .03), "iron", .01)
	prop("brass_goblets", Vector3(3.0, .95, -15.7), 40, .8, {col = false})
	prop("wooden_bucket_01", Vector3(-3.5, 0, -17.4), 0)
	_pic(Vector3(-3.88, 1.6, -15.4), 90)
	note("ho_note", Vector3(-3.235, 1.45, -13.0), 90, true)
	text("NOT THIS YELLOW", Vector3(-3.88, 1.9, -16.4), 90, .26)
	note("ho_phone", Vector3(2.95, .955, -14.5), -70)
	pick("carbine", Vector3(2.9, .96, -16.4), 34)
	pick("tincture", Vector3(-3.6, 1.92, -13.0))
	pick("shotgun", Vector3(-6.5, .03, -2.6), 8)
	toy(7, Vector3(-5.3, .02, -2.6), 0)
	wat = water(-7.1, -18, 3.4, 0, -.2, "dread", {safe = true})
	# what each turn of the house changes
	_at(2, prop("wooden_crate_01", Vector3(-3.4, 0, -16.6), 40))
	for i in 6:
		_at([2, 3], prop("standing_picture_frame_01", Vector3(-.3 + i * .22, .01, -4.2 - i * 1.05), i * 50, 1.0, {rx = -84, col = false}))
	for i in 4:
		var h := piece(func(k): k.blob(Vector3.ZERO, Vector3(.5, .22, .5), "flesh", .4, 12), Vector3([-.8, 2.0, -3.4, 2.6][i], 2.62, [-6.0, -10.4, -16.8, -12.8][i]), false)
		_at([3, 4], h)
	for q in [[-1.4, -15.2, 90, "dining_table", .85], [-2.5, -15.0, 90, "painted_wooden_chair_01", 1.0], [-.35, -14.8, 270, "painted_wooden_chair_01", 1.0]]:
		_at(4, prop(q[3], Vector3(q[0], 2.68, q[1]), q[2], q[4], {rz = 180, col = false}))
	for i in 3:
		_at(4, npc("shade", Vector3(-1.4 + (i - 1) * 1.05, 2.68, -15.2 + (.9 if i == 1 else 0)), 0, "sitting-idle").root)
	for n in per[4]:
		if n.name.begins_with("shade") or n.find_children("*", "Skeleton3D", true, false).size():
			n.rotation.z = PI
			n.position.y = 2.68

# ------------------------------------------------------------------ upstairs
func _upstairs() -> void:
	K.chunk = "ff"
	var y := 2.9
	K.floor(-1.1, -12, 2.3, 0, y, "carpet", 0, .55, func(x, z): return x > 1.1 and z > -6.85 and z < -1.9)
	K.floor(-7.1, -8, -1.1, -2, y, "boards")
	K.floor(-4, -18, 3.4, -12, y, "boards")
	K.ceil(-1.1, -12, 2.3, 0, y + 2.5, "plaster")
	K.ceil(-7.1, -8, -1.1, -2, y + 2.5, "plaster")
	K.ceil(-4, -18, 3.4, -12, y + 2.5, "plaster")
	K.push(Transform3D(Basis.IDENTITY, Vector3(0, y, 0)))
	_w(Vector3(-1.1, 0, 0), Vector3(2.3, 0, 0), [], "wallpaper", 2.5)
	_w(Vector3(-1.1, 0, -12), Vector3(-1.1, 0, 0), [{x = 7.0, w = .96, h = 2.08}], "wallpaper", 2.5)
	_w(Vector3(2.3, 0, 0), Vector3(2.3, 0, -12), [], "wallpaper", 2.5)
	_w(Vector3(-4, 0, -12), Vector3(3.4, 0, -12), [{x = 4.0, w = .96, h = 2.08}], "wallpaper", 2.5)
	_w(Vector3(-7.1, 0, -8), Vector3(-1.1, 0, -8), [], "wallpaper", 2.5)
	_w(Vector3(-7.1, 0, -2), Vector3(-1.1, 0, -2), [], "wallpaper", 2.5)
	_w(Vector3(-7.1, 0, -8), Vector3(-7.1, 0, -2), [], "wallpaper", 2.5)
	_w(Vector3(-4, 0, -18), Vector3(3.4, 0, -18), [], "longtile", 2.5)
	_w(Vector3(-4, 0, -18), Vector3(-4, 0, -12), [], "longtile", 2.5)
	_w(Vector3(3.4, 0, -18), Vector3(3.4, 0, -12), [], "longtile", 2.5)
	K.box(Vector3(1.12, .95, -4.4), Vector3(.06, .06, 5.0), "oak", .01)
	K.solid = false
	for i in 20:
		K.box(Vector3(1.12, .48, -2.0 - i * .25), Vector3(.03, .92, .03), "oak", .005)
	K.solid = true
	K.box(Vector3(1.7, .95, -1.95), Vector3(1.14, .06, .06), "oak", .01)
	K.pop()
	block(Vector3(1.12, y + .5, -4.4), Vector3(.06, 1.0, 5.0))
	block(Vector3(1.7, y + .5, -1.95), Vector3(1.2, 1.0, .06))
	Dn = door(Vector3(-1.1, y, -5), 90, "house", {w = .92, h = 2.04, keep = false, mat = "panel"})
	Db = door(Vector3(0, y, -12), 0, "house", {w = .92, h = 2.04, keep = false, locked = true, why = "Someone is running a bath", mat = "panel"})
	_bulb(Vector3(0, y + 2.0, -8.6), 1.8, 7, true)
	# Nell's room: the only thing in the place it got exactly right
	light(Vector3(-5.9, y + 1.2, -6.7), Color(1, .72, .5), 2.0, 5, {shadow = true})
	light(Vector3(-3.6, y + 1.9, -4.4), Color(.7, .7, .95), .9, 6)
	prop("old_bed_frame", Vector3(-6.2, y, -3.6), 0, .82)
	K.chunk = "ff"
	K.box(Vector3(-6.2, y + .42, -3.6), Vector3(.78, .18, 1.6), "hessian", .06)
	K.box(Vector3(-6.2, y + .55, -4.2), Vector3(.5, .12, .3), "plaster", .05)
	prop("GothicCommode_01", Vector3(-5.8, y, -7.5), 0, .7)
	prop("vintage_oil_lamp", Vector3(-5.4, y + .84, -7.5), 0, .5, {col = false})
	prop("Rockingchair_01", Vector3(-2.3, y, -7.2), -40, .7)
	prop("treasure_chest", Vector3(-2.2, y, -2.6), 200, .8)
	prop("ornate_mirror_01", Vector3(-3.6, y + 1.2, -7.87), 0, 1.2, {col = false})
	for i in 14:
		var a := i * 1.1
		text(["*", "+", "o"][i % 3], Vector3(-6.98, y + 1.0 + fmod(i * .73, 1.3), -7.6 + i * .38), 90, .16, Color(1, .8, .4))
	_nell(y)
	text("COME AND SEE", Vector3(-4.2, y + 1.7, -2.12), 180, .3, Color(.7, .5, 1))
	var mb := prop("vintage_radio_transceiver", Vector3(-5.9, y + .84, -7.45), 0, .5, {col = false})
	S.loop3("radio_static", mb, -18, 6)
	use(Vector3(-5.8, y + .95, -7.4), "The musical box", _musicbox, {r = 2.4})
	note("ho_diary", Vector3(-6.0, y + .53, -3.2), 20)
	note("ho_wall", Vector3(2.18, y + 1.4, -9.6), -90, true)
	toy(8, Vector3(-6.7, y + .02, -5.6), 0)
	toy(9, Vector3(-2.2, y + .5, -2.6), 0)
	pick("relic", Vector3(-6.6, y + .03, -7.6))
	pick("insight", Vector3(1.9, y + .03, -11.4), 2)
	pick("tallow", Vector3(-1.6, y + .03, -7.6))
	# the bathroom, where it has been waiting
	K.box(Vector3(2.6, y + .3, -16.6), Vector3(1.2, .6, 2.2), "plaster", .08)
	light(Vector3(0, y + 1.8, -15), Color(.5, .9, 1), 1.4, 6, {fog = 2, shadow = true})
	S.loop3("water_loop", self, -10, 9, Vector3(2.0, y + 1, -16))

func _nell(y: float) -> void:
	K.solid = false
	# a rug, a den made of a blanket, paper stars, and a string of lights somebody put up for her
	K.lathe(Vector3(-4.1, y + .004, -5.0), [Vector2(1.45, 0), Vector2(1.42, .018), Vector2(1.1, .02), Vector2(1.08, .014), Vector2(.74, .014), Vector2(.72, .02), Vector2(0, .02)], 40, "velvet")
	K.box(Vector3(-6.2, y + .54, -3.25), Vector3(.86, .07, 1.05), "velvet", .03)
	K.box(Vector3(-6.65, y + .28, -3.25), Vector3(.05, .5, 1.05), "velvet", .02)
	for q in [[-2.3, .10, -4.6, 12], [-2.28, .17, -4.62, 34], [-2.33, .23, -4.58, -8], [-4.7, .05, -4.4, 40]]:
		K.push(Transform3D(Basis(Vector3.UP, deg_to_rad(q[3])), Vector3(q[0], y + q[1], q[2])))
		K.box(Vector3.ZERO, Vector3(.24, .055, .32), "leather", .008)
		K.pop()
	for i in 5:
		K.push(Transform3D(Basis(Vector3.UP, i * .9), Vector3(-3.7 + (i % 3) * .19, y + .09 + int(i / 3) * .17, -4.3 + (i % 2) * .05)))
		K.box(Vector3.ZERO, Vector3(.16, .16, .16), ["oak", "planks", "boards"][i % 3], .012)
		K.pop()
	# the den in the corner
	var c := Vector3(-1.9, y, -6.2)
	for s in [-1.0, 1.0]:
		K.quad(c + Vector3(-.8, 0, s * .75), c + Vector3(.6, 0, s * .75), c + Vector3(.6, 1.25, 0), c + Vector3(-.8, 1.25, 0), "hessian")
		K.quad(c + Vector3(.6, 0, s * .76), c + Vector3(-.8, 0, s * .76), c + Vector3(-.8, 1.26, 0), c + Vector3(.6, 1.26, 0), "hessian")
	K.box(c + Vector3(-.1, .05, 0), Vector3(1.3, .1, .9), "velvet", .04)
	light(c + Vector3(-.1, .5, 0), Color(1, .66, .34), 1.5, 2.6, {flick = .05})
	K.solid = true
	var pts := PackedVector3Array()
	for i in 41:
		var u := i / 40.0
		pts.append(Vector3(-6.92, y + 2.05 - absf(sin(u * PI * 4)) * .28, lerpf(-7.7, -2.3, u)))
	for i in 31:
		var u := i / 30.0
		pts.append(Vector3(lerpf(-6.9, -2.6, u), y + 2.05 - absf(sin(u * PI * 3)) * .28, -7.86))
	for i in pts.size():
		if i % 2 == 0:
			var m := MeshInstance3D.new()
			var sp := SphereMesh.new()
			sp.radius = .018
			sp.height = .036
			sp.radial_segments = 8
			sp.rings = 4
			m.mesh = sp
			m.material_override = M.glow([Color(1, .62, .25), Color(1, .38, .30), Color(.45, .75, 1), Color(.6, 1, .5)][int(i / 2) % 4], 5.0)
			m.position = pts[i]
			m.cast_shadow = 0
			add_child(m)
	light(Vector3(-6.3, y + 1.8, -4.4), Color(1, .66, .42), 1.3, 3.4)
	light(Vector3(-4.6, y + 1.8, -7.3), Color(1, .66, .42), 1.1, 3.4)

# ------------------------------------------------------------------ the turns of the house
func _mood(time: float) -> void:
	match L:
		1:
			air({fog = Color(.12, .10, .07), dens = .012, amb = Color(.24, .20, .15), ambe = 1.2, wet = 0.0, corrupt = 0.0, far = .004, expo = 1.35, sat = .82, gain = Vector3(1.04, 1.0, .90)}, time)
		2:
			air({fog = Color(.09, .08, .07), dens = .022, amb = Color(.17, .16, .15), ambe = .9, wet = .25, corrupt = .22, expo = 1.4, sat = .72, gain = Vector3(1.0, 1.0, .94)}, time)
		3:
			air({fog = Color(.07, .08, .09), dens = .030, amb = Color(.12, .15, .18), ambe = .9, wet = .7, corrupt = .55, expo = 1.45, sat = .75, gain = Vector3(.95, 1.0, 1.04)}, time)
		4:
			air({fog = Color(.10, .05, .045), dens = .030, amb = Color(.20, .10, .09), ambe = .9, wet = .8, corrupt = 1.05, expo = 1.45, sat = .9, gain = Vector3(1.06, .95, .92)}, time)
	for q in bulbs:
		for f in fl:
			if f[0] == q[0]:
				f[1] = q[1] * [1.0, 1.0, .55, .16, .5][L]
				f[2] = [.05, .05, .35, .7, .5][L]
		q[0].light_color = YELLOW if L < 4 else Color(1, .25, .15)
	for k in per:
		for n in per[k]:
			var on := false
			for j in per:
				if n in per[j] and j == L:
					on = true
			n.visible = on
	stair_gate.visible = L < 3
	stair_gate.process_mode = Node.PROCESS_MODE_INHERIT
	for b in stair_gate.find_children("*", "StaticBody3D", true, false):
		b.collision_layer = 1 if L < 3 else 0
	if L >= 3:
		set_water(wat, .07, 0.0)
func _street_air(time := 0.0) -> void:
	air({fog = Color(.11, .125, .16), dens = .016, amb = Color(.20, .25, .34), ambe = 1.5, wet = 1.0, corrupt = .42, far = .006, expo = 1.75, sat = .92, bg = Color(.030, .020, .030), gain = Vector3(1.0, .98, 1.02)}, time)
func _next_loop() -> void:
	if busy:
		return
	busy = true
	D2.shut()
	S.at("door_slam", Vector3(0, 1.5, -18), 0, 30)
	await G.wait(.7)
	S.play("tick", -4)
	UI.do_fade(1, .15)
	await G.wait(.25)
	L += 1
	if D1.is_open:
		D1.shut(true)
	if D0.is_open:
		D0.shut(true)
	D2.locked = true
	D2.shut(true)
	var p := G.player.global_position
	G.player.place(Vector3(clampf(p.x, -.8, .8), .05, p.z + 20.4), rad_to_deg(G.player.yaw))
	_mood(0.0)
	ckpt("l%d" % L, Vector3(0, .05, 1.5), 0.0)
	UI.do_fade(0, .3)
	busy = false
	_begin_loop()
func _begin_loop() -> void:
	match L:
		1:
			UI.objective("")
			await G.wait(1.5)
			S.say("ho1")
			UI.objective("Look for her")
		2:
			S.music("house", 0)
			S.say(["ho5"], {gap = .6})
			UI.objective("Look again")
		3:
			S.music("house", 1)
			UI.objective("Upstairs")
			Dn.unlock()
			spawn("suppliant", Vector3(-.2, 2.1, -9.5), {ceiling = true, trip = 4.0})
			spawn("suppliant", Vector3(-5.2, 2.1, -5.5), {ceiling = true, trip = 4.0})
func _phone() -> void:
	if ring_t < 0:
		S.play("ui_deny", -10)
		return
	ring_t = -1
	S.play("tape_click", -4)
	S.say(["ho3"], {gap = 1.2})
	await G.wait(5.0)
	lamp_gutter = 1.0
	S.at("valve", Vector3(0, 1, -18), -4, 30)
	D2.unlock()
	UI.objective("The kitchen door")
func _paper() -> void:
	if has("paper"):
		return
	mark("paper")
	S.say("ho9", {gap = .5})
	await G.wait(2.5)
	for q in bulbs:
		for f in fl:
			if f[0] == q[0]:
				f[1] = q[1] * .10
	S.at("shade_whisper", Vector3(0, 1.5, -8), 4, 40)
	fight("shade", {track = "house", wait = .3, waves = [[["shade", Vector3(0, 0, -8), {fx = ""}]], [["shade", Vector3(-3.6, 0, -5), {fx = ""}], ["shade", Vector3(0, 0, -2), {fx = ""}]]], done = func(): S.music("house", 0); D2.unlock(); UI.objective("The kitchen door"); _mood(2.0)})
	await teach("Bullets pass through it. Hold " + UI.keycap("lantern") + " and keep the light on it.", func(): return has("f_shade"), 20)
func _musicbox() -> void:
	S.loop3("musicbox_far", self, 0, 14, Vector3(-5.8, 3.8, -7.4))
	S.say("ho12", {gap = .5})
	director.quiet = true
	await G.wait(9.0)
	await knock3(Vector3(-2.2, 3.4, -2.4), 6)
	S.say("ho6", {gap = .8})
	await G.wait(3.5)
	S.say(["ho8", "ho7"], {gap = 1.4})
	Db.unlock()
	S.at("fathom_alert", Vector3(0, 4.4, -13), 6, 60)
	await G.wait(1.5)
	Db.open()
	fa = Foes.Fathom.new()
	fa.setup("fathom", {speed = 1.15, scale = .82})
	add_child(fa)
	fa.global_position = Vector3(0, 2.95, -14.4)
	fa.wait = 2.0
	D2.unlock()
	S.music("house", 1)
	UI.objective("Get out of the house")

# ------------------------------------------------------------------ Tarn Road, all of it number fourteen
func _street() -> void:
	K.chunk = "st"
	room({x = 0, z = -20.4 + 1.2 - 1.2, w = .01, d = .01, h = .01, ceil = "none", floor = "", skip = "nsew", shafts = false, chunk = "st"})
	K.floor(-24, -82, 24, -20.5, -.02, "slate", .02, 2.0)
	K.floor(-4.2, -80, 4.2, -21, .0, "burnt", .03, 1.6)
	_house_front(Vector3(0, 0, -20.45), 180, 2.0, true)
	var i := 0
	for z in [-29.0, -41.0, -53.0, -65.0]:
		for s in [-1.0, 1.0]:
			_house_front(Vector3(s * 13.0, 0, z), -90 * s, 1.0, false)
			K.box(Vector3(s * 7.4, .45, z + 4.4), Vector3(7.0, .9, .25), "brick", .03)
			K.box(Vector3(s * 7.4, .45, z - 4.4), Vector3(7.0, .9, .25), "brick", .03)
			for w in [-1.0, 1.0]:
				K.box(Vector3(s * 5.0, .45, z + w * 2.9), Vector3(.25, .9, 3.2), "brick", .03)
			i += 1
	for z in [-34.0, -47.0, -60.0]:
		for s in [-1.0, 1.0]:
			if z == -47.0 and s < 0:
				continue
			K.lathe(Vector3(s * 4.6, 0, z), [Vector2(.14, 0), Vector2(.10, .5), Vector2(.05, .7), Vector2(.045, 4.4), Vector2(0, 4.5)], 10, "iron")
			K.sweep(PackedVector3Array([Vector3(s * 4.6, 4.3, z), Vector3(s * 3.9, 4.75, z), Vector3(s * 3.2, 4.7, z)]), [Vector2(-.04, -.04), Vector2(.04, -.04), Vector2(.04, .04), Vector2(-.04, .04)], Vector3.UP, "iron", true)
			K.box(Vector3(s * 3.1, 4.64, z), Vector3(.55, .12, .24), "iron", .02)
			spot(Vector3(s * 3.1, 4.55, z), Vector3(s * 3.0, 0, z), Color(1, .60, .24), 38, 11, 58, {fog = 4, shadow = z == -47.0, flick = .06})
			light(Vector3(s * 3.1, 4.2, z), Color(1, .60, .24), 5.0, 13, {fog = 1.6})
	# the end of the road
	_house_front(Vector3(0, 0, -79), 0, 2.4, true)
	K.wall(Vector3(-24, -1, -82), Vector3(-24, -1, -20), 14, 1, [], "darkrock")
	K.wall(Vector3(24, -1, -20), Vector3(24, -1, -82), 14, 1, [], "darkrock")
	block(Vector3(-13, 4, -20.4), Vector3(8, 10, .6))
	rain(Vector3(0, 6, -50), Vector3(36, 13, 62), 1500, Color(.75, .8, .95, .20))
	fogbox(Vector3(0, .5, -50), Vector3(46, 2.4, 60), .10, Color(.45, .5, .6))
	light(Vector3(0, 9, -76), Color(.9, .16, .08), 9.0, 26, {fog = 1.4, far = 90.0})
	spot(Vector3(10, 26, -30), Vector3(-4, 0, -56), Color(.45, .58, .85), 55, 70, 40, {fog = .25, shadow = true, far = 120.0})
	# the shed: his
	K.chunk = "shed"
	for q in [[Vector3(7.6, 0, -31.4), Vector3(11.4, 0, -31.4), []], [Vector3(11.4, 0, -31.4), Vector3(11.4, 0, -34.6), []], [Vector3(11.4, 0, -34.6), Vector3(7.6, 0, -34.6), []], [Vector3(7.6, 0, -34.6), Vector3(7.6, 0, -31.4), [{x = 1.6, w = 1.3, h = 2.1, arch = false}]]]:
		K.wall(q[0], q[1], 2.6, .14, q[2], "planks", "oak")
	K.ceil(7.6, -34.6, 11.4, -31.4, 2.6, "planks")
	K.box(Vector3(9.5, 2.75, -33), Vector3(4.3, .14, 3.7), "shutter", .02)
	prop("bench_vice_01", Vector3(10.6, 0, -33.4), -90, .7)
	prop("lifebuoy", Vector3(9.6, 1.2, -34.5), 0, .8, {rx = 0, col = false})
	light(Vector3(9.4, 2.2, -32.9), Color(1, .75, .45), 2.6, 5, {flick = .08})
	pick("gun:harpoon", Vector3(9.4, 1.0, -32.4), 1, {cb = func(): G.give_ammo("harpoon", 6); S.say("cb7")})
	pick("harpoon", Vector3(10.7, .7, -32.6), 4)
	toy(10, Vector3(10.9, .02, -31.8), 30)
	# her swing
	K.chunk = "sw"
	for s in [-1.0, 1.0]:
		K.box(Vector3(-8.6 + s * 1.1, 1.3, -34), Vector3(.09, 2.6, .09), "iron", .01)
	K.box(Vector3(-8.6, 2.6, -34), Vector3(2.4, .09, .09), "iron", .01)
	swing = piece(func(k):
		for s in [-.24, .24]:
			k.box(Vector3(s, -1.0, 0), Vector3(.02, 2.0, .02), "iron", .002)
		k.box(Vector3(0, -2.0, 0), Vector3(.6, .05, .24), "oak", .01)
	, Vector3(-8.6, 2.56, -34), false)
	tape(3, Vector3(-9.4, .0, -56.6), 40)
	pick("carbine", Vector3(-8.6, .03, -44.4), 50)
	pick("shotgun", Vector3(8.2, .03, -44.6), 12)
	pick("tincture", Vector3(-8.4, .03, -31.0))
	pick("ichor", Vector3(8.8, .03, -56.6), 14)
	pick("bomb", Vector3(-9.0, .03, -68.2), 2)
	trig(Vector3(0, 1.5, -24), Vector3(8, 4, 3), _outside, {id = "outside"})
	trig(Vector3(0, 1.5, -44), Vector3(12, 5, 4), _cong, {id = "congt"})
	exit(Vector3(0, 1.5, -80.6), Vector3(3.0, 3, 1.4))
func _house_front(p: Vector3, ry: float, big: float, real: bool) -> void:
	K.push(Transform3D(Basis(Vector3.UP, deg_to_rad(ry)), p))
	var w := 9.0 * (big if big < 2.2 else 2.0)
	var h := 5.6 * maxf(big * .62, 1.0)
	var dw := 1.0 if big < 2.2 else 1.7
	var dh := 2.1 if big < 2.2 else 3.4
	var ops := [{x = w * .5, w = dw, h = dh, arch = false}]
	K.wall(Vector3(-w * .5, 0, 0), Vector3(w * .5, 0, 0), h, .3, ops, "brick", "ashlar")
	K.solid = false
	K.box(Vector3(0, h + .1, .1), Vector3(w + .4, .25, .7), "ashlar", .04)
	K.quad(Vector3(-w * .5 - .2, h + .2, .4), Vector3(w * .5 + .2, h + .2, .4), Vector3(w * .5 + .2, h + 2.6, -3.0), Vector3(-w * .5 - .2, h + 2.6, -3.0), "slate")
	for s in [-1.0, 1.0]:
		for y in ([.95, 3.4] if h < 7 else [1.1, 4.4]):
			var c := Vector3(s * w * .29, y + .7, .17)
			K.box(c, Vector3(1.75, 1.5, .10), "ashlar", .02)
			K.box(c + Vector3(0, -.8, .06), Vector3(1.9, .1, .22), "ashlar", .02)
	K.box(Vector3(0, dh + .25, .3), Vector3(dw + .9, .14, .8), "ashlar", .03)
	if not (real):
		K.solid = true
		K.box(Vector3(0, dh * .5, -.05), Vector3(dw, dh, .12), "panel", .02)
	K.solid = true
	K.pop()
	var b := Basis(Vector3.UP, deg_to_rad(ry))
	for s in [-1.0, 1.0]:
		for y in ([.95, 3.4] if h < 7 else [1.1, 4.4]):
			var lit := fmod(absf(p.x * 3.1 + p.z * 1.7 + s * 5.0 + y * 9.0), 3.0) < 1.7
			var m := MeshInstance3D.new()
			var q := QuadMesh.new()
			q.size = Vector2(1.45, 1.25)
			m.mesh = q
			m.material_override = M.glow(Color(1, .62, .25) if lit else Color(.08, .10, .14), 1.7 if lit else .15)
			m.transform = Transform3D(b, p + b * Vector3(s * w * .29, y + .7, .225))
			m.cast_shadow = 0
			add_child(m)
			var bar := piece(func(k): k.box(Vector3.ZERO, Vector3(.05, 1.25, .04), "oak", .005); k.box(Vector3.ZERO, Vector3(1.45, .05, .04), "oak", .005), p + b * Vector3(s * w * .29, y + .7, .24), false)
			bar.basis = b
	text("14", p + b * Vector3(dw * .5 + .35, 1.7, .17), ry, .3, Color(.9, .8, .6), true)
func _outside() -> void:
	if is_instance_valid(fa):
		fa.queue_free()
	D3.shut()
	D3.locked = true
	ckpt("street", Vector3(0, .05, -23.5), 0.0)
	tail = "open"
	_street_air(1.0)
	S.space(.4, .15)
	S.loop("amb", "amb_hell", -9)
	director.quiet = false
	UI.objective("The end of the road")
	S.say("ho11")
	S.at("far_kid", Vector3(-8.6, 1, -34), 0, 40)
	if not has("f_cong"):
		spawn("drowned", Vector3(-7, 0, -37), {patrol = [Vector3(0, 0, -36), Vector3(2, 0, -42)]})
		spawn("suppliant", Vector3(7, 0, -40), {alert = false})
func _cong() -> void:
	S.at("door_slam", Vector3(-12, 1.5, -53), 4, 60)
	S.say("cb4")
	fight("cong", {track = "house", waves = [[["suppliant", Vector3(8, 0, -53)], ["suppliant", Vector3(-8, 0, -41)], ["shade", Vector3(0, 0, -62)]], [["congregation", Vector3(-8.4, 0, -53), {fx = "fire"}]], [["congregation", Vector3(0, 0, -68), {fx = "fire"}], ["shade", Vector3(6, 0, -40)], ["suppliant", Vector3(-8, 0, -65)]]], done = _street_done})
func _street_done() -> void:
	S.music("house", 0)
	S.say(["ho13"], {gap = 1.0})
	await G.wait(2.0)
	G.give("relic", 2)
	power("caul")
	S.at("door_creak", Vector3(0, 2, -79), 6, 80)
	light(Vector3(0, 1.6, -81), Color(1, .75, .45), 6, 10, {fog = 6})
	UI.objective("Home")
func live(d: float) -> void:
	if ring_t >= 0:
		ring_t -= d
		if ring_t < 0:
			ring_t = 3.4
			S.at("phone", Vector3(-.95, 1.5, -9.4), 4, 30, .0)
	clock_t -= d
	if clock_t < 0 and L < 4:
		clock_t = 1.0
		S.at("tick", Vector3(-.75, 1.7, -1.4), -12, 9, .01)
	if swing:
		swing.rotation.x = sin(G.t * 1.9) * .38
	if L < 4 and not busy and G.player.global_position.z < -18.7 and G.player.global_position.z > -21 and G.player.global_position.y < 2:
		if L < 3 or is_instance_valid(fa):
			if L == 3:
				_last_turn()
			else:
				_next_loop()
func _last_turn() -> void:
	busy = true
	L = 4
	D2.shut()
	if is_instance_valid(fa):
		fa.queue_free()
	S.at("fathom_reach", Vector3(0, 1.4, -17), 6, 30)
	await knock3(Vector3(0, 1.4, -18), 6)
	_mood(.5)
	D3.unlock()
	D3.locked = false
	D3.o.why = "Open"
	S.at("valve", Vector3(0, 1, -20.4), 0, 20)
	busy = false
func begin(cp: String) -> void:
	S.space(.25, .12)
	S.loop("amb", "amb_house", -8)
	S.music("house", 0)
	if cp == "" and not G.args.has("shot"):
		UI.card("14 TARN ROAD", "Home")
	if cp == "street":
		_mood(0.0)
		_street_air()
		tail = "open"
		S.space(.4, .15)
		S.loop("amb", "amb_hell", -9)
		UI.objective("The end of the road")
		return
	trig(Vector3(0, 1, -15), Vector3(6, 3, 4), func():
		if L == 1 and ring_t < 0 and not has("rang"):
			mark("rang")
			await G.wait(1.2)
			ring_t = 0.0
			UI.objective("The telephone")
	, {once = false, id = "kit"})
	say(Vector3(1.0, 1, -2.4), Vector3(3, 3, 3), ["ho2"], {gap = 1.0})
	trig(Vector3(1.7, 2.0, -5.0), Vector3(1.2, 3, 2), func(): if L == 3: S.say("ho10"), {id = "stair14"})
	var pn := prop("vintage_suitcase", Vector3(-9, -9, -9), 0, .1, {col = false})
	pn.visible = false
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(.34, .44)
	m.mesh = q
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = M.tex("res://assets/tex/paper.jpg")
	mt.albedo_color = Color(.8, .76, .68)
	m.material_override = mt
	add_child(m)
	m.position = Vector3(-1.4, .80, -15.2)
	m.rotation = Vector3(-PI / 2, .4, 0)
	_glint(m, Color(1, .8, .5), .6)
	_at([1, 2, 3], m)
	use(Vector3(-1.4, .82, -15.2), func(): return "The newspaper is blank" if L < 2 else "Read the newspaper", func(): if L >= 2: G.add_lore("ho_paper"); _paper(), {once = false, r = 2.4})
	_mood(0.0)
	_begin_loop()
