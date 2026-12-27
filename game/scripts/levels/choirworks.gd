extends Level
## The Choirworks. Where grief is rendered down, and tuned.
var vats := 0; var gears := []; var lungs := []; var line := []; var rams := []; var ngate: Door; var rd: Door; var xd: Door; var boss; var breath := 0.0; var bt := 0.0; var hall_l: OmniLight3D
const AIR := {fog = Color(.12, .075, .06), dens = .026, amb = Color(.20, .18, .22), ambe = 1.75, wet = .55, corrupt = .36, far = .008, expo = 1.6, sat = .88, contrast = 1.05, gain = Vector3(1.03, .98, .96)}
func build() -> void:
	air(AIR)
	tail = "hall"
	director.amb = ["far_clang", "far_steam", "far_scream", "far_chain", "far_moan"]
	starts[""] = [Vector3(0, .05, 24.0), 0.0]
	_throat()
	_hall()
	_still()
	_gallery()
	_belly()
	_loft()
	route = [Vector3(0, 0, 10), Vector3(0, 0, -4), Vector3(0, 0, -18), [Vector3(0, 1.4, -31.0), "use"], func(): return has("v_a") and fights.is_empty(), Vector3(8, 0, -26), Vector3(18, 0, -32), [Vector3(29, 1.4, -32), "use"], func(): return has("v_b") and fights.is_empty(), Vector3(12, 0, -32), Vector3(6, 0, -42), Vector3(-6, 0, -42), Vector3(-12, 0, -32), Vector3(-24, 0, -32), [Vector3(-33, 1.4, -32), "use"], func(): return has("v_c") and fights.is_empty(), Vector3(-12, 0, -32), Vector3(-6, 0, -44), Vector3(0, 0, -51), Vector3(0, 0, -58), Vector3(2, -2, -68), Vector3(0, -3, -80), Vector3(0, -3, -90), Vector3(0, -3, -100), func(): return has("org_dead"), Vector3(0, -3, -110), Vector3(4, -3, -134), Vector3(0, -3, -139), Vector3(0, -3, -145)]

# ------------------------------------------------------------------ going down like something swallowed
func _throat() -> void:
	K.tunnel([[Vector3(0, 1.6, 31), 1.7, 2.7], [Vector3(0, 0, 25), 1.8, 2.9], [Vector3(1.6, -.3, 16), 2.2, 3.2], [Vector3(-1.0, -.2, 7), 2.0, 3.0], [Vector3(0, 0, -.2), 2.0, 3.1]], "biomech", "flesh", .28)
	K.chunk = "ribs"
	K.solid = false
	for i in 15:
		var z := 27.0 - i * 1.8
		var x: float = lerpf(0, 1.6, smoothstep(25, 16, z)) if z > 16 else (lerpf(1.6, -1.0, smoothstep(16, 7, z)) if z > 7 else lerpf(-1.0, 0, smoothstep(7, 0, z)))
		var c := PackedVector3Array()
		for j in 13:
			var a := PI * (-.06 + 1.12 * j / 12)
			c.append(Vector3(x + cos(a) * 1.95, sin(a) * 2.85 + .1, z + sin(a) * .25))
		K.sweep(c, [Vector2(-.07, -.05), Vector2(.07, -.05), Vector2(.05, .12), Vector2(-.05, .12)], Vector3.BACK, "bonewall" if i % 2 else "biomech", true)
	for s in [-1.0, 1.0]:
		K.sweep(PackedVector3Array([Vector3(s * 1.2, 2.5, 28), Vector3(1.4 + s * 1.3, 2.4, 16), Vector3(-1 + s * 1.2, 2.3, 7), Vector3(s * 1.2, 2.4, 0)]), [Vector2(-.09, -.05), Vector2(0, -.10), Vector2(.09, -.05), Vector2(.09, .05), Vector2(0, .10), Vector2(-.09, .05)], Vector3.UP, "rust", true)
	K.solid = true
	for q in [Vector3(.2, 2.2, 24), Vector3(1.4, 2.4, 15), Vector3(-.8, 2.2, 6)]:
		light(q, Color(1, .28, .10), 3.4, 8, {flick = .15, fog = 3})
	steam(Vector3(2.6, .6, 13), Vector3(-1, .6, 0), .9)
	shrine("top", Vector3(-1.2, .0, 23.2), 60)
	note("wo_still", Vector3(.5, -.1, 8.0), 20)
	pick("shotgun", Vector3(2.2, -.1, 18.4), 10)
	pick("carbine", Vector3(-2.0, -.05, 5.0), 50)
	say(Vector3(1, 1.5, 15), Vector3(6, 5, 3), ["wo1"])

# ------------------------------------------------------------------ the pressing floor
func _gear(p: Vector3, r: float, n: int, sp: float, ry := 0.0) -> void:
	var g := piece(func(k):
		k.push(Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO))
		k.lathe(Vector3(0, -.22, 0), [Vector2(0, 0), Vector2(r * .18, 0), Vector2(r * .18, .5), Vector2(0, .5)], 14, "iron")
		k.lathe(Vector3(0, -.14, 0), [Vector2(r * .80, 0), Vector2(r, 0), Vector2(r, .28), Vector2(r * .80, .28), Vector2(r * .80, 0)], 40, "rust2")
		for i in n:
			k.push(Transform3D(Basis(Vector3.UP, TAU * i / n), Vector3.ZERO))
			k.box(Vector3(r + r * .045, 0, 0), Vector3(r * .15, .27, r * 3.0 / n), "rust2", .02)
			k.pop()
		for i in 6:
			k.push(Transform3D(Basis(Vector3.UP, TAU * i / 6), Vector3.ZERO))
			k.box(Vector3(r * .48, 0, 0), Vector3(r * .68, .16, r * .11), "rust", .02)
			k.pop()
		k.pop()
	, p, false)
	g.rotation.y = deg_to_rad(ry)
	gears.append([g, sp])
func _hall() -> void:
	room({x = 0, z = -32, w = 34, d = 44, h = 17, spring = 9.0, wall = "plate", floor = "plate2", cm = "biomech", trim = "rust", bays = [3, 4], cols = "bone", colr = .95, s = [[0, 3.4, 4.2]], n = [[0, 3.0, 4.2]], e = [[0, 3.0, 4.0]], ww = [[0, 3.0, 4.0]], shafts = false, chunk = "hall"})
	K.tunnel([[Vector3(0, 0, .4), 2.0, 3.1], [Vector3(0, 0, -5), 2.0, 3.1], [Vector3(0, 0, -10.6), 2.0, 3.1]], "biomech", "plate2", .12)
	K.chunk = "hall2"
	# lungs, in cages, either side of the press
	for s in [-1.0, 1.0]:
		var c := Vector3(s * 11.2, 0, -19.6)
		K.lathe(c, [Vector2(2.9, 0), Vector2(2.9, .5), Vector2(2.5, .6), Vector2(2.5, .8), Vector2(0, .8)], 24, "rust")
		block(c + Vector3(0, 2.6, 0), Vector3(4.4, 5.2, 4.4))
		K.solid = false
		for i in 12:
			var a := TAU * i / 12
			var u := Vector3(cos(a), 0, sin(a))
			K.sweep(PackedVector3Array([c + u * 2.5 + Vector3.UP * .7, c + u * 2.9 + Vector3.UP * 2.4, c + u * 2.7 + Vector3.UP * 4.4, c + u * 1.4 + Vector3.UP * 6.2, c + u * .3 + Vector3.UP * 6.8]), [Vector2(-.06, -.05), Vector2(.06, -.05), Vector2(.06, .07), Vector2(-.06, .07)], u.cross(Vector3.UP), "iron", true)
		K.lathe(c + Vector3.UP * 6.6, [Vector2(.7, 0), Vector2(.55, .4), Vector2(.42, 3.0), Vector2(.5, 9.6)], 16, "rust")
		K.solid = true
		for h in [-1.0, 1.0]:
			var lg := piece(func(k): k.blob(Vector3.ZERO, Vector3(1.05, 2.35, 1.35), "flesh", .22, 22), c + Vector3(h * 1.05, 3.2, 0), false)
			lungs.append(lg)
		light(c + Vector3(0, 3.0, 0), Color(1, .20, .10), 9, 9, {fog = 1.6})
		light(c + Vector3(-s * 3.4, 4.6, 3.6), Color(.65, .75, 1), 9, 9, {fog = .5, spec = .2})
		_gear(Vector3(s * 16.4, 6.6, -45), 3.0, 22, s * .35, 90)
		_gear(Vector3(s * 16.35, 9.9, -40.4), 1.9, 14, -s * .553, 90)
		for z in [-14.0, -26.0, -38.0, -50.0]:
			K.solid = false
			K.lathe(Vector3(s * 16.1, 0, z), [Vector2(.34, 0), Vector2(.34, 8.8), Vector2(.46, 8.8), Vector2(.46, 9.1), Vector2(.34, 9.1), Vector2(.34, 14)], 14, "rust")
			for y in [1.0, 4.0]:
				K.lathe(Vector3(s * 16.1, y, z), [Vector2(.46, 0), Vector2(.46, .22)], 14, "iron")
			K.solid = true
		# people in the pipes
		for q in [[-14.0, 2.2], [-38.0, 2.6]]:
			var m := npc("suppliant", Vector3(s * 15.6, q[1], q[0]), -90 * s, "sit-ground-crying", .95)
			m.root.rotation.z = randf_range(-.2, .2)
	# the press
	for i in 3:
		var x := (i - 1) * 3.4
		K.box(Vector3(x, .45, -45.6), Vector3(2.6, .9, 2.6), "iron", .06)
		K.lathe(Vector3(x, .9, -45.6), [Vector2(1.1, 0), Vector2(1.1, .1), Vector2(.98, .16), Vector2(0, .12)], 22, "rust")
		var r := piece(func(k):
			k.lathe(Vector3.ZERO, [Vector2(0, 0), Vector2(1.05, 0), Vector2(1.05, .5), Vector2(.5, .7), Vector2(.42, 7.5), Vector2(0, 7.5)], 22, "iron")
		, Vector3(x, 3.4, -45.6), false)
		rams.append([r, i * 2.1])
	for s in [-1.0, 1.0]:
		K.box(Vector3(s * 5.6, 4.6, -45.6), Vector3(.8, 9.2, 1.4), "rust", .06)
	K.box(Vector3(0, 9.0, -45.6), Vector3(12.4, 1.2, 1.8), "rust", .08)
	# the line: what comes in
	K.solid = false
	K.sweep(PackedVector3Array([Vector3(-15, 8.4, -28), Vector3(15, 8.4, -28)]), [Vector2(-.05, -.1), Vector2(.05, -.1), Vector2(.05, .1), Vector2(-.05, .1)], Vector3.UP, "rust", true)
	K.sweep(PackedVector3Array([Vector3(15, 8.4, -36), Vector3(-15, 8.4, -36)]), [Vector2(-.05, -.1), Vector2(.05, -.1), Vector2(.05, .1), Vector2(-.05, .1)], Vector3.UP, "rust", true)
	K.solid = true
	for i in 12:
		var b := piece(func(k):
			k.box(Vector3(0, -.6, 0), Vector3(.03, 1.2, .03), "iron", .004)
			k.blob(Vector3(0, -2.2, 0), Vector3(.40, 1.05, .34), "hessian", .22, 14)
			for y in 4:
				k.lathe(Vector3(0, -2.9 + y * .42, 0), [Vector2(.40 - absf(y - 1.2) * .04, 0), Vector2(.42 - absf(y - 1.2) * .04, .03), Vector2(.40 - absf(y - 1.2) * .04, .06)], 12, "hessian")
		, Vector3.ZERO, false)
		line.append([b, i / 12.0])
	for q in [Vector3(-5.6, 8.0, -21), Vector3(5.6, 8.0, -21), Vector3(-5.6, 8.0, -43), Vector3(5.6, 8, -43), Vector3(0, 9.0, -32)]:
		chain(q + Vector3.UP * 5, 5.0)
		prop("caged_hanging_light", q, 0, 1.6, {col = false})
		light(q + Vector3.DOWN * .4, Color(1, .66, .38), 24, 20, {flick = .1, shadow = q.x == 0, fog = 1.0, spec = .2, far = 60.0})
	for q in [[Vector3(-15.6, .4, -30), Vector3(1, .5, 0)], [Vector3(15.6, .4, -22), Vector3(-1, .5, 0)], [Vector3(-3.4, 1.0, -44.2), Vector3(0, .5, 1)], [Vector3(3.6, 1.0, -44.2), Vector3(0, .5, 1)], [Vector3(0, .1, -20), Vector3.UP]]:
		steam(q[0], q[1], 1.3)
	for q in [Vector3(-9, 0, -30), Vector3(9, 0, -34), Vector3(-8.6, 0, -39), Vector3(8.8, 0, -40.6), Vector3(4.6, 0, -16), Vector3(-4.6, 0, -16.4)]:
		prop(["metal_tool_chest", "wooden_crate_01", "old_military_compressor", "wine_barrel_01"][int(absf(q.x + q.z)) % 4], q, randf() * 360, 1.15)
		covers.append(q)
	S.loop3("machine_loop", self, -4, 40, Vector3(0, 4, -45))
	S.loop3("pump", self, -6, 24, Vector3(-11, 3, -19))
	dust(Vector3(0, 6, -32), Vector3(32, 13, 42), 260, Color(1, .7, .5, .45), true)
	probe(Vector3(0, 5, -32), Vector3(34.6, 17.6, 44.6), .8)
	_vat(Vector3(0, 0, -31.6), "v_a", "shriven", "Let him go", _va)
	note("wo_spec", Vector3(-4.0, .02, -31.0), 30)
	note("wo_foreman", Vector3(8.7, .95, -33.4), 10)
	pick("revolver", Vector3(-15.0, .05, -52.0), 10)
	pick("tincture", Vector3(15, .05, -52.6))
	pick("iron", Vector3(14.8, .05, -12.0), 16)
	pick("tallow", Vector3(-14.8, .05, -12.0))
	toy(17, Vector3(-15.0, .05, -34.0), 20)
	say(Vector3(0, 1.5, -13), Vector3(12, 5, 3), ["wo2", "wo3"], {gap = 1.4})
	text("NOTHING IS WASTED", Vector3(0, 6.6, -53.58), 0, .7, Color(1, .6, .3), true)
	ngate = door(Vector3(0, 0, -54), 0, "slab", {w = 2.9, h = 4.0, locked = not has("open"), why = "Three stills hold the pressure", manual = true})
	trig(Vector3(0, 1.5, -17), Vector3(20, 5, 4), func(): fight("hall", {track = "choirworks", waves = [[["shriven", Vector3(-12, 0, -42), {fx = "mist"}], ["shriven", Vector3(12, 0, -42), {fx = "mist"}], ["flagellant", Vector3(0, 0, -40), {fx = "fire"}]]], done = func(): S.music("choirworks", 0); UI.objective("Three stills. Someone in each  %d of 3" % vats)}), {id = "thall"})
func _vat(p: Vector3, k: String, who: String, label: String, cb: Callable) -> void:
	K.lathe(p, [Vector2(1.35, 0), Vector2(1.35, .35), Vector2(1.12, .5), Vector2(1.12, .62), Vector2(0, .62)], 26, "rust")
	K.solid = false
	K.lathe(p + Vector3.UP * 3.5, [Vector2(1.12, 0), Vector2(1.30, .1), Vector2(1.30, .45), Vector2(.7, .9), Vector2(.32, 1.2), Vector2(.32, 8)], 26, "rust")
	for i in 6:
		var a := TAU * i / 6
		K.box(p + Vector3(cos(a) * 1.18, 2.05, sin(a) * 1.18), Vector3(.09, 3.0, .09), "iron", .01)
	K.solid = true
	block(p + Vector3.UP * 1.0, Vector3(1.9, 2.0, 1.9))
	covers.append(p)
	var full := not has(k)
	var gl := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 1.06
	cy.bottom_radius = 1.06
	cy.height = 2.9
	cy.cap_top = false
	cy.cap_bottom = false
	gl.mesh = cy
	var mt := StandardMaterial3D.new()
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.albedo_color = Color(.30, .55, .62, .20)
	mt.emission_enabled = true
	mt.emission = Color(.12, .34, .42)
	mt.emission_energy_multiplier = .5 if full else .02
	mt.roughness = .05
	mt.rim_enabled = true
	mt.rim = 1.0
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	gl.material_override = mt
	gl.position = p + Vector3.UP * 2.06
	add_child(gl)
	var li := light(p + Vector3.UP * 2.2, Color(.45, .85, 1), 7.0 if full else .5, 9, {fog = 1.6})
	var n := {}
	if full and who != "":
		n = npc(who, p + Vector3.UP * .75, 0, "levitate-idle", .92)
	if not full:
		vats += 1
		return
	use(p + Vector3(0, 1.4, 0), label, func():
		mark(k)
		vats += 1
		S.at("valve", p, 0, 30)
		await G.wait(.7)
		S.at("draught", p + Vector3.UP * 2, 4, 40)
		steam(p + Vector3.UP * .6, Vector3(0, .2, 1), 1.6)
		create_tween().tween_property(mt, "emission_energy_multiplier", .02, 2.4)
		create_tween().tween_property(mt, "albedo_color:a", .10, 2.4)
		create_tween().tween_property(li, "light_energy", .5, 2.4)
		if n:
			S.at("shade_vanish", p + Vector3.UP * 2, 2, 30)
			var tw := create_tween()
			tw.tween_property(n.root, "position:y", n.root.position.y + 3.4, 3.6).set_trans(Tween.TRANS_SINE)
			tw.tween_callback(n.root.queue_free)
			Fx.burst("soul", p + Vector3.UP * 2, Vector3.UP, 1, 2)
		cb.call()
	, {r = 3.0})
func _open() -> void:
	UI.objective("Three stills. Someone in each  %d of 3" % vats)
	if vats < 3 or has("open"):
		return
	mark("open")
	await G.wait(1.5)
	S.at("quake", Vector3(0, 0, -50), 4, 120)
	G.player.shake(.5)
	ngate.unlock()
	ngate.open()
	UI.objective("Past the press")
func _go(k: String, w: Array) -> void:
	await G.wait(1.6)
	fight(k, {track = "choirworks", wait = .3, waves = w, done = func(): S.music("choirworks", 0); _open()})
func _va() -> void:
	_go("fa", [[["doorbearer", Vector3(0, 0, -48), {fx = "fire"}], ["suppliant", Vector3(-9, 0, -24), {fx = "mist"}], ["suppliant", Vector3(9, 0, -24), {fx = "mist"}]], [["shriven", Vector3(-13, 0, -48), {fx = "mist"}], ["shriven", Vector3(13, 0, -48), {fx = "mist"}], ["thurible", Vector3(0, 4, -38), {fx = "fire"}]]])

# ------------------------------------------------------------------ east: the condensers
func _still() -> void:
	room({x = 27, z = -32, w = 20, d = 20, h = 9.5, spring = 5.2, wall = "rust2", floor = "plate2", cm = "plate", trim = "iron", skip = "w", bays = [3, 3], cols = "round", colr = .34, colm = "rust", shafts = false, chunk = "still"})
	K.chunk = "still2"
	K.solid = false
	for i in 5:
		var z := -40.0 + i * 4.0
		K.sweep(PackedVector3Array([Vector3(36.4, 1.0, z), Vector3(35, 2.4 + i * .3, z), Vector3(34.6, 5.4, z + .6), Vector3(31, 6.6, z + 1.0), Vector3(24, 6.8, z + .4)]), [Vector2(-.22, 0), Vector2(-.16, .16), Vector2(0, .22), Vector2(.16, .16), Vector2(.22, 0), Vector2(.16, -.16), Vector2(0, -.22), Vector2(-.16, -.16)], Vector3.UP, "rust" if i % 2 else "plate", true)
	K.solid = true
	for i in 4:
		var q: Vector3 = [Vector3(20.6, 0, -39.4), Vector3(20.6, 0, -24.8), Vector3(34.4, 0, -39.4), Vector3(34.4, 0, -24.8)][i]
		K.lathe(q, [Vector2(1.2, 0), Vector2(1.2, 2.6), Vector2(.9, 3.2), Vector2(.35, 3.6), Vector2(.3, 6)], 20, "rust")
		covers.append(q)
	for q in [Vector3(23.6, 6.2, -27), Vector3(30.4, 6.2, -37)]:
		chain(q + Vector3.UP * 3, 2.6)
		prop("caged_hanging_light", q, 0, 1.2, {col = false})
		light(q + Vector3.DOWN * .3, Color(1, .56, .24), 9, 14, {flick = .12, shadow = q.x < 25, fog = 1.2, spec = .2})
	steam(Vector3(35.4, .5, -30), Vector3(-1, .6, 0), 1.3)
	steam(Vector3(22, .2, -36), Vector3.UP, 1.2)
	S.loop3("pipe_hum", self, -4, 24, Vector3(30, 3, -32))
	probe(Vector3(27, 4, -32), Vector3(20.6, 10, 20.6), .8)
	_vat(Vector3(29, 0, -32), "v_b", "suppliant", "Let her go", func(): _go("fb", [[["gorger", Vector3(19.6, 0, -32), {fx = "fire"}], ["suppliant", Vector3(34, 0, -36), {fx = "mist"}], ["suppliant", Vector3(33, 0, -26.6), {fx = "mist"}]], [["shriven", Vector3(20, 0, -28), {fx = "mist"}], ["shriven", Vector3(20, 0, -36), {fx = "mist"}], ["flagellant", Vector3(26, 0, -24.4), {fx = "fire"}]]]))
	note("wo_apology", Vector3(27, 1.5, -22.36), 180, true)
	note("wo_inv", Vector3(24.0, .05, -40.4), 30)
	tape(6, Vector3(31.0, .05, -23.4), 80)
	pick("vigil", Vector3(35.6, .05, -27), 60)
	pick("shotgun", Vector3(19, .05, -23.4), 12)
	pick("ichor", Vector3(35.6, .05, -34.4), 16)
	keenwall(Vector3(24.6, 0, -42.0), 0, 1.7, 2.7, "rust2")
	room({x = 24.6, z = -44.2, w = 4.6, d = 3.8, h = 3.2, wall = "flesh", floor = "flesh", skip = "s", ceil = "flat", cm = "flesh", bays = [1, 1], chunk = "sec1"})
	pick("relic", Vector3(23.6, .02, -45.2))
	pick("insight", Vector3(25.6, .02, -45.2), 3)
	toy(18, Vector3(24.6, .02, -45.4), 0)
	light(Vector3(24.6, 2.2, -44.2), Color(1, .3, .2), 2, 5)

# ------------------------------------------------------------------ west: voicing
func _gallery() -> void:
	room({x = -27, z = -32, w = 20, d = 20, h = 11, spring = 5.6, wall = "biomech", floor = "plate2", cm = "biomech", trim = "bonewall", skip = "e", bays = [2, 3], cols = "bone", colr = .6, shafts = false, chunk = "gal"})
	K.chunk = "gal2"
	K.solid = false
	for s in [-1.0, 1.0]:
		for i in 13:
			var x := -35.4 + i * 1.35
			var h := 3.4 + 3.2 * absf(sin(i * .5 + s))
			K.lathe(Vector3(x, .5, -32 + s * 9.3), [Vector2(.06, 0), Vector2(.30, .8), Vector2(.31, h), Vector2(.36, h + .05), Vector2(.25, h + .04), Vector2(0, h - .3)], 14, "gold" if i % 3 == 0 else "rust")
			if i % 3 == 1:
				K.blob(Vector3(x, 2.1, -32 + s * 9.02), Vector3(.19, .27, .16), "flesh", .3, 12)
	K.solid = true
	for s in [-1.0, 1.0]:
		K.box(Vector3(-27, .25, -32 + s * 9.3), Vector3(18.6, .5, 1.1), "iron", .04)
		block(Vector3(-27, 2, -32 + s * 9.4), Vector3(18.6, 4, .9))
	for q in [Vector3(-30.5, 5.6, -36.6), Vector3(-23.5, 5.6, -27.4)]:
		light(q, Color(.55, .62, 1), 22, 17, {fog = 1.0, shadow = q.x < -27, spec = .2})
	light(Vector3(-20, 4.6, -32), Color(1, .55, .26), 12, 13, {flick = .1, spec = .2})
	for z in [-40.0, -24.0]:
		for x in [-33.0, -27.0, -21.0]:
			light(Vector3(x, .9, z), Color(1, .50, .20), 4, 5.5, {fog = 1.0, spec = .3})
	altar(Vector3(-27, 0, -39.6), 0, "iron", false)
	light(Vector3(-27, 2.8, -39.2), Color(1, .3, .12), 5, 7, {fog = 2, flick = .15})
	pick("gun:choir", Vector3(-27, 1.55, -39.6), 1, {cb = func(): G.give_ammo("choir", 90); S.say("cb7"); teach("It sings. Low notes push. Hold the last one.", func(): return false, 6)})
	pick("choir", Vector3(-35.4, .05, -38.6), 60)
	pick("choir", Vector3(-18.6, .05, -25.0), 60)
	pick("tincture", Vector3(-35.6, .05, -25.2))
	S.loop3("musicbox_far", self, -10, 12, Vector3(-33, 1.5, -32))
	probe(Vector3(-27, 4, -32), Vector3(20.6, 11.6, 20.6), .8)
	_vat(Vector3(-33, 0, -32), "v_c", "", "Empty. There is a tag", _vc)
	note("wo_belly", Vector3(-31.8, .68, -31.4), 80)
	say(Vector3(-20, 1.5, -32), Vector3(4, 5, 8), ["wo4"])
func _vc() -> void:
	S.sting("death_sting", -8)
	lamp_gutter = 2.0
	_go("fc", [[["shade", Vector3(-22, 0, -28), {fx = ""}], ["shade", Vector3(-22, 0, -36), {fx = ""}]], [["congregation", Vector3(-19, 0, -32), {fx = "fire"}]], [["seraph", Vector3(-27, 5, -32), {fx = "fire"}], ["suppliant", Vector3(-20, 0, -25), {fx = "mist"}]]])

# ------------------------------------------------------------------ the gut, and a kindness
func _belly() -> void:
	K.tunnel([[Vector3(0, 0, -54.2), 1.7, 3.0], [Vector3(.4, -.4, -60), 2.3, 3.2], [Vector3(2.4, -1.9, -68), 2.6, 3.4], [Vector3(1.0, -2.8, -76), 2.3, 3.2], [Vector3(0, -3, -84.3), 1.8, 3.0]], "flesh", "flesh", .4)
	for q in [Vector3(1, 1.8, -61), Vector3(1.6, -.4, -72), Vector3(0, -.9, -81)]:
		light(q, Color(1, .16, .08), 4, 9, {fog = 2.4, flick = .2})
	S.loop3("heartbeat", self, 2, 26, Vector3(2, -1, -69))
	shrine("belly", Vector3(-1.0, -.2, -57.4), 50)
	note("wo_hale", Vector3(3.0, -1.8, -66.4), 20)
	pick("bone", Vector3(1.4, -2.6, -74), 16)
	trig(Vector3(1.0, 0, -62.5), Vector3(6, 6, 3), func(): apparition(Vector3(1.6, -2.4, -73.5), Vector3(2.0, -2.1, -70.0), 5.0), {id = "appar"})

# ------------------------------------------------------------------ the organ loft
func _loft() -> void:
	room({x = 0, z = -110, w = 46, d = 50, h = 27, y = -3, spring = 14, wall = "biomech", floor = "plate2", cm = "biomech", trim = "bonewall", bays = [1, 3], s = [[0, 3.0, 4.2]], n = [[4, 2.8, 4.0]], shafts = false, chunk = "loft"})
	K.chunk = "loft2"
	K.solid = false
	# the instrument
	for i in 31:
		var x := (i - 15) * 1.28
		if absf(x - 4) < 1.9:
			continue
		var h := 8.0 + 11.0 * exp(-pow((i - 15) / 7.0, 2)) + 2.0 * absf(sin(i * 1.3))
		var z := -133.2 + 1.4 * exp(-pow((i - 15) / 5.0, 2))
		K.lathe(Vector3(x, -1.0 + absf(i - 15) * .04, z), [Vector2(.08, 0), Vector2(.5, 1.6), Vector2(.52, h), Vector2(.60, h + .08), Vector2(.42, h + .06), Vector2(0, h - .4)], 16, "gold" if i % 2 == 0 else "plate")
		if i % 4 == 2:
			K.blob(Vector3(x, 3.2 + (i % 3) * 1.6, z + .5), Vector3(.30, .44, .26), "flesh", .3, 14)
	K.solid = true
	for s in [-1.0, 1.0]:
		K.box(Vector3(s * 12.4 + (2 if s > 0 else -1), -2.2, -133), Vector3(15.4 if s > 0 else 19.4, 1.6, 2.4), "iron", .08)
		block(Vector3(s * 12.4 + (2 if s > 0 else -1), 0, -133), Vector3(15.4 if s > 0 else 19.4, 6, 2.4))
		for z in [-93.0, -101.6, -118.4, -127.0]:
			var q := Vector3(s * 14.0, -3, z)
			K.lathe(q, [Vector2(1.5, 0), Vector2(1.5, .5), Vector2(1.15, .7), Vector2(1.05, 3.6), Vector2(1.4, 3.9), Vector2(1.4, 4.2), Vector2(0, 4.2)], 14, "bonewall")
			covers.append(q)
			flame(q + Vector3.UP * 4.2, "hell", 1.4, {e = 14.0, r = 19.0, shadow = z == -118.4})
		_gear(Vector3(s * 22.3, 7, -102), 5.0, 30, s * .22, 90)
		_gear(Vector3(s * 22.25, 12.4, -108.6), 3.0, 18, -s * .366, 90)
	light(Vector3(0, 10, -106), Color(.62, .66, 1), 60, 42, {far = 90.0, fog = .12, spec = .05})
	for x in [-13.0, 0.0, 13.0]:
		spot(Vector3(x, -2.0, -124.5), Vector3(x * .8, 10, -134), Color(1, .70, .40) if x == 0 else Color(.62, .74, 1), 150, 30, 38, {fog = .5, shadow = x == 0, far = 90.0, spec = .3})
	light(Vector3(0, 13, -127), Color(1, .55, .3), 40, 26, {far = 80.0, fog = .3, spec = .1, flick = .05})
	for q in [Vector3(-8, 16, -100), Vector3(7, 16, -112), Vector3(-6, 16, -124), Vector3(12, 16, -98)]:
		cocoon(q, 5.0, 1.3)
	for q in [Vector3(-21, -2.4, -96), Vector3(21, -2.4, -122), Vector3(-20, -2.4, -126)]:
		steam(q, Vector3(-signf(q.x), .6, 0), 1.7)
	dust(Vector3(0, 6, -110), Vector3(42, 16, 48), 300, Color(1, .7, .5, .45), true)
	probe(Vector3(0, 6, -110), Vector3(46.6, 27.6, 50.6), .9)
	rd = door(Vector3(0, -3, -85.0), 0, "slab", {w = 2.9, h = 4.1, manual = false, open = true, keep = false})
	xd = door(Vector3(4, -3, -135), 0, "slab", {w = 2.7, h = 3.9, locked = true, manual = true, why = "It hums. It is only one note"})
	for q in [["shotgun", -20, -88, 14], ["carbine", 20, -88, 60], ["revolver", -20, -110, 12], ["choir", 20, -110, 90], ["vigil", -20, -131, 60], ["tincture", -6, -87, 1], ["tincture", 20, -100, 1], ["harpoon", 20, -130, 6], ["bomb", 6, -87, 3]]:
		pick(q[0], Vector3(q[1], -2.95, q[2]), q[3])
	trig(Vector3(0, -1.5, -92), Vector3(18, 5, 3), _org_go, {id = "orggo"})
	K.tunnel([[Vector3(4, -3, -135.0), 1.6, 3.0], [Vector3(1.6, -3, -139), 1.8, 3.0], [Vector3(0, -3, -146.6), 1.6, 3.0]], "biomech", "plate2", .15)
	light(Vector3(0, -.8, -145), Color(.6, .8, 1), 5, 9, {fog = 5})
	exit(Vector3(0, -1.5, -144.6), Vector3(4, 4, 2.0))
func _org_go() -> void:
	director.quiet = true
	rd.is_open = false
	rd.seal(true)
	boss = Bosses.Organist.new()
	boss.setup("organist", {arena = Vector3(0, -3, -110), arad = 16.0, spots = [Vector3(0, -3, -126), Vector3(-12, -3, -110), Vector3(12, -3, -110), Vector3(0, -3, -98)], pipes = [Vector3(-18.6, -3, -97), Vector3(18.6, -3, -97), Vector3(-18.6, -3, -123), Vector3(18.6, -3, -123)]})
	boss.position = Vector3(0, -3, -126)
	add_child(boss)
	S.music("b_organist", 1)
	S.at("organ_chord", Vector3(0, 6, -132), 8, 160)
	if not G.bot:
		cine(true)
		S.say("wo5", {at = boss, vol = 5.0})
		await shot(Vector3(6, -1.0, -108), Vector3(0, 2.0, -128), Vector3(3, -2.0, -114), Vector3(0, 1.0, -127), 5.0, 60)
		cine(false)
	S.sting("sting_boss", 0)
	S.music("b_organist", 2)
	UI.card("THE ORGANIST", "Twenty-seven years of weeping")
	boss.intro = false
	boss.fell.connect(_org_fell)
	S.say(["wo6", "wo7"], {gap = 2.0})
	teach("The pipes feed it. Break the pipes.", func(): return boss == null or not is_instance_valid(boss) or not boss.shield, 14)
func _org_fell() -> void:
	mark("org_dead")
	S.say("wo8", {vol = 3.0})
	S.music("choirworks", 0, 6.0)
	director.quiet = false
	await G.wait(5.0)
	S.say(["wo9"], {gap = 1.4})
	G.give("relic", 3)
	xd.unlock()
	xd.open()
	UI.objective("Down")
func live(d: float) -> void:
	if boss and is_instance_valid(boss) and not boss.dead and not boss.intro:
		boss_bar(boss)
	var b := .5 + .5 * sin(G.t * 1.15)
	for i in lungs.size():
		var k := .90 + .14 * (.5 + .5 * sin(G.t * 1.15 - i * .12))
		lungs[i].scale = Vector3(k, .97 + (k - .9) * .3, k)
	for q in gears:
		q[0].rotation.z += q[1] * d
	for q in rams:
		var u := fmod(G.t * .45 + q[1], 1.0)
		var y := 3.4 - 2.3 * (smoothstep(.0, .10, u) - smoothstep(.35, .95, u))
		if q.size() > 2 and q[2] < .10 and u >= .10 and G.player.global_position.distance_to(q[0].position) < 26:
			S.at("slam", q[0].position + Vector3.DOWN * 3, -4, 40)
		q[0].position.y = y
		if q.size() > 2:
			q[2] = u
		else:
			q.append(u)
	for q in line:
		var u: float = fmod(q[1] + G.t * .010, 1.0)
		var s := u * 2.0
		q[0].position = Vector3(lerpf(-14.6, 14.6, s), 8.4, -28) if s < 1 else Vector3(lerpf(14.6, -14.6, s - 1), 8.4, -36)
		q[0].rotation.z = sin(G.t * 1.1 + q[1] * 40) * .05
	env.volumetric_fog_density = env.volumetric_fog_density if done else AIR.dens * (.85 + .35 * b)
func begin(cp: String) -> void:
	S.space(.8, .36)
	S.loop("amb", "amb_works", -7)
	S.music("choirworks", 0)
	if has("open"):
		UI.objective("Past the press")
	else:
		UI.objective("Three stills. Someone in each  %d of 3" % vats if cp != "" else "Down")
		if vats >= 3:
			_open()
	if cp == "" and not G.args.has("shot"):
		UI.card("THE CHOIRWORKS", "Fifth stair")
