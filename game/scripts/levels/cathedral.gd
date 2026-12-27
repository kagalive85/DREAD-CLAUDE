extends Level
## The Cathedral of Ash. Built out of every prayer that was ever answered.
var lit := 0; var rood: Door; var rd: Door; var xd: Door; var boss; var cand := {}; var skym: ShaderMaterial; var amen := 20.0; var bg: Node3D
const OUT := {fog = Color(.15, .085, .075), dens = .010, amb = Color(.24, .20, .25), ambe = 1.5, wet = .05, corrupt = .10, far = .0045, expo = 1.4, sat = .90, contrast = 1.05, bg = Color(.03, .008, .006), fogl = .6}
const IN := {fog = Color(.10, .095, .11), dens = .016, amb = Color(.17, .18, .24), ambe = 1.5, wet = .08, corrupt = .22, far = .005, expo = 1.6, sat = .90, contrast = 1.04, bg = Color.BLACK, fogl = .5}
func build() -> void:
	air(OUT if G.run.cp in ["", "bridge"] else IN)
	tail = "cathedral"
	director.amb = ["far_choir", "far_bell", "far_moan", "far_stone", "far_choir"]
	starts[""] = [Vector3(0, .05, 59.0), 0.0]
	_bridge()
	_front()
	_nave()
	_scriptorium()
	_font()
	_crossing()
	route = [Vector3(0, 0, 44), Vector3(0, 0, 30), func(): return has("f_bridge"), Vector3(0, 0, 14), Vector3(0, 0, 4), Vector3(0, 0, -10), Vector3(8, 0, -14), Vector3(20, 0, -14), [Vector3(22, 1.6, -18.6), "use"], func(): return has("c_mother") and fights.is_empty(), Vector3(8, 0, -14), Vector3(0, 0, -30), Vector3(-10, 0, -36), Vector3(-22, 0, -36), [Vector3(-28.4, 1.6, -36), "use"], func(): return has("c_rain") and fights.is_empty(), Vector3(-10, 0, -36), Vector3(0, 0, -44), [Vector3(0, 1.6, -54.8), "use"], func(): return has("rood"), Vector3(3.4, 0, -56), Vector3(0, 0, -59), Vector3(0, 0, -66), func(): return has("cantor_dead"), Vector3(0, 0, -100), Vector3(0, -3, -110), Vector3(0, -5, -116.6)]

# ------------------------------------------------------------------ out of doors, such as they are
func _spire(p: Vector3, r: float, h: float, m := "basalt", fin := true) -> void:
	K.lathe(p, [Vector2(r, 0), Vector2(r, h * .34), Vector2(r * 1.14, h * .35), Vector2(r * 1.14, h * .37), Vector2(r * .86, h * .38), Vector2(r * .08, h * .97), Vector2(0, h)], 4 if fin else 8, m, false)
func _bridge() -> void:
	skym = sky(Vector3(0, .69, -1))
	K.chunk = "br"
	K.floor(-6.6, 12.6, 6.6, 62, 0, "volcanic", .02, 1.6)
	K.box(Vector3(0, -2.3, 37.3), Vector3(13.6, 4.4, 49.4), "basalt", .1)
	for i in 5:
		K.chunk = "br%d" % i
		var z := 57.0 - i * 9.6
		K.box(Vector3(0, -9, z), Vector3(9.0, 14, 2.6), "basalt", .15)
		for s in [-1.0, 1.0]:
			K.box(Vector3(s * 6.9, 1.6, z), Vector3(1.5, 3.2, 1.5), "basalt", .08)
			K.box(Vector3(s * 6.9, 3.35, z), Vector3(1.9, .3, 1.9), "marble", .05)
			prop("gothic_statue", Vector3(s * 6.9, 3.5, z), -90 * s + 180, 1.25, {col = false})
			K.box(Vector3(s * 7.0, .55, z - 4.8), Vector3(.7, 1.1, 8.2), "basalt", .05)
			K.box(Vector3(s * 7.0, 1.16, z - 4.8), Vector3(.95, .16, 8.2), "marble", .04)
			covers.append(Vector3(s * 6.0, 0, z))
			if i in [1, 3]:
				brazier(Vector3(s * 5.4, 0, z), "hell", {e = 8.0, r = 15.0, shadow = i == 1 and s > 0})
	for s in [-1.0, 1.0]:
		light(Vector3(s * 14, -7, 44), Color(1, .30, .08), 15, 30, {far = 140.0, fog = .4, spec = .1})
		light(Vector3(s * 14, -7, 18), Color(1, .30, .08), 15, 30, {far = 140.0, fog = .4, spec = .1})
	water(-190, -40, 190, 190, -13, "lava", {bot = -30.0})
	block(Vector3(0, -15, 60), Vector3(380, 2, 260))
	K.chunk = "far"
	K.solid = false
	var rs := RandomNumberGenerator.new()
	rs.seed = 9
	for i in 46:
		var a := rs.randf_range(-1, 1)
		var x := signf(a) * (30 + absf(a) * 130)
		var z := rs.randf_range(-20, 110)
		_spire(Vector3(x, -16, z), rs.randf_range(1.8, 5.5), rs.randf_range(18, 62), "cinder")
	K.solid = true
	# the gate he comes out of
	K.wall(Vector3(8, -2, 62), Vector3(-8, -2, 62), 12, 1.6, [{x = 8.0, w = 2.6, h = 5.6}], "basalt", "marble")
	for s in [-1.0, 1.0]:
		_spire(Vector3(s * 7.4, -2, 62), 1.5, 20)
	K.box(Vector3(0, 1.8, 63.8), Vector3(3.4, 3.8, .3), "basalt")
	block(Vector3(0, 2, 63), Vector3(4, 5, .4))
	shrine("bridge", Vector3(-4.4, 0, 57.6), 90)
	dust(Vector3(0, 6, 36), Vector3(60, 22, 60), 900, Color(.75, .55, .45, .75), true)
	letters(Vector3(0, 6, 34), Vector3(30, 14, 50), 70)
	S.loop3("lava_loop", self, -4, 50, Vector3(0, -8, 36))
	pick("shotgun", Vector3(4.6, .03, 50.6), 12)
	pick("carbine", Vector3(-4.8, .03, 40.4), 50)
	pick("revolver", Vector3(4.8, .03, 22.0), 10)
	pick("tallow", Vector3(-4.8, .03, 20.6))
	pick("iron", Vector3(4.8, .03, 31.4), 14)
	note("ca_nail", Vector3(-4.6, .02, 30.8), 30)
	if not has("f_bridge"):
		spawn("flagellant", Vector3(-2, 0, 27), {patrol = [Vector3(-3, 0, 26), Vector3(3, 0, 20)]})
	trig(Vector3(0, 1.5, 33), Vector3(13, 5, 4), func(): fight("bridge", {track = "cathedral", waves = [[["flagellant", Vector3(4, 0, 18), {fx = "fire"}], ["thurible", Vector3(0, 3, 20), {fx = "fire"}]], [["shriven", Vector3(-5, 0, 17), {fx = "mist"}], ["shriven", Vector3(5, 0, 17), {fx = "mist"}], ["seraph", Vector3(0, 5, 24), {fx = "fire"}]]], done = func(): S.music("cathedral", 0)}), {id = "tbr"})
func _front() -> void:
	K.chunk = "front"
	K.solid = false
	# the gable, the towers, the long windows
	for i in 7:
		_spire(Vector3(-9 + i * 3.0, 24, 13.2), .55, 4.2)
	K.box(Vector3(0, 24.1, 13.3), Vector3(28, .6, 2.0), "marble", .08)
	K.box(Vector3(-9.2, 12, 13.1), Vector3(13.4, 24, 1.4), "basalt", .1)
	K.box(Vector3(9.2, 12, 13.1), Vector3(13.4, 24, 1.4), "basalt", .1)
	K.box(Vector3(0, 15.6, 13.1), Vector3(5.2, 17, 1.4), "basalt", .1)
	for s in [-1.0, 1.0]:
		for j in 3:
			K.box(Vector3(s * 20, 10 + j * 14 - 4, 14), Vector3(10.4 - j * 1.2, 18, 10.4 - j * 1.2), "basalt", .15)
			K.box(Vector3(s * 20, 15.2 + j * 14, 14), Vector3(11.2 - j * 1.2, .7, 11.2 - j * 1.2), "marble", .1)
		_spire(Vector3(s * 20, 43, 14), 5.4, 34)
		for q in [Vector2(-4.6, 4.6), Vector2(4.6, 4.6), Vector2(-4.6, -4.6), Vector2(4.6, -4.6)]:
			_spire(Vector3(s * 20 + q.x, 41, 14 + q.y), 1.0, 13)
		for x in [15.2, 24.8]:
			K.box(Vector3(s * x, 12, 19.8), Vector3(1.5, 30, 1.8), "basalt", .1)
			_spire(Vector3(s * x, 27, 19.8), .9, 9)
		window(Vector3(s * 20, 5, 19.35), 0, 3.4, 13, {e = 2.2, trim = "marble", cols = [Color(.9, .28, .05), Color(.7, .06, .02), Color(1, .72, .22)]})
		window(Vector3(s * 20, 22, 18.8), 0, 2.8, 10, {e = 2.0, trim = "marble", cols = [Color(.9, .28, .05), Color(.7, .06, .02), Color(1, .72, .22)]})
		window(Vector3(s * 9.6, 4.4, 13.95), 0, 2.4, 9.5, {e = 2.0, trim = "marble", cols = [Color(.9, .28, .05), Color(.7, .06, .02), Color(1, .72, .22)]})
		_spire(Vector3(s * 14.4, 24, 13.4), 1.0, 14)
		for x in [3.6, 5.2]:
			prop("gothic_statue", Vector3(s * x, 1.0, 14.6), 180, 1.7, {col = false})
			K.box(Vector3(s * x, .5, 14.6), Vector3(1.2, 1.0, 1.2), "marble", .06)
	window(Vector3(0, 13.4, 14.0), 0, 10.4, 10.4, {rose = true, e = 3.4, trim = "marble", light = 160.0, range = 60.0, ang = 32, fog = 2.0, far = 140.0, lc = Color(1, .45, .14), cols = [Color(1, .36, .05), Color(.8, .05, .02), Color(1, .82, .35)]})
	for i in 9:
		K.box(Vector3(-8 + i * 2, 11.6, 14.3), Vector3(.9, 1.5, .7), "marble", .1)
	K.box(Vector3(0, 10.7, 14.3), Vector3(20, .3, 1.2), "marble", .06)
	for k in 4:
		K.arch_trim(Vector3(0, 0, 13.9 + k * .34), Kit.arch2(4.4 + k * .7, 4.2 + k * .1, 7.0 + k * .55, 9), .12, .34, "marble" if k % 2 == 0 else "basalt")
	K.solid = true
	block(Vector3(-9.4, 4, 13.6), Vector3(14.4, 12, 1.6))
	block(Vector3(9.4, 4, 13.6), Vector3(14.4, 12, 1.6))
	text("ASK", Vector3(0, 9.4, 14.75), 0, 1.0, Color(1, .62, .25), true)
	light(Vector3(0, 3.4, 16.5), Color(1, .5, .2), 7, 13, {fog = 2, far = 90.0})
	door(Vector3(0, 0, 12.4), 0, "church", {w = 3.8, h = 4.9, keep = false})
	trig(Vector3(0, 1.5, 9.4), Vector3(8, 5, 2.4), func(): air(IN, 2.0); tail = "cathedral", {once = false, id = "airin"})
	trig(Vector3(0, 1.5, 17), Vector3(12, 5, 2.4), func(): air(OUT, 2.0), {once = false, id = "airout"})

# ------------------------------------------------------------------ the nave
func _candle(p: Vector3, k: String, label: String, cb: Callable) -> void:
	K.solid = false
	K.lathe(p, [Vector2(.62, 0), Vector2(.62, .12), Vector2(.40, .2), Vector2(.16, .34), Vector2(.12, 1.0), Vector2(.34, 1.12), Vector2(.36, 1.2), Vector2(.17, 1.22), Vector2(.16, 2.6), Vector2(.13, 2.68), Vector2(0, 2.66)], 18, "gold")
	K.lathe(p + Vector3.UP * 1.2, [Vector2(.18, 0), Vector2(.185, .9), Vector2(.17, 1.47), Vector2(.10, 1.50), Vector2(0, 1.49)], 16, "plaster")
	K.solid = true
	block(p + Vector3.UP * .55, Vector3(.8, 1.1, .8))
	if has(k):
		flame(p + Vector3.UP * 2.66, "torch", .9, {e = 9.0, r = 16.0, shadow = true})
		return
	light(p + Vector3(0, 1.9, .9), Color(.5, .6, .9), 1.4, 4)
	use(p + Vector3(0, 1.6, 0), label, func():
		mark(k)
		S.at("lantern_toggle", p + Vector3.UP * 2.6, 4, 40)
		flame(p + Vector3.UP * 2.66, "torch", .9, {e = 9.0, r = 16.0, shadow = true})
		S.sting("sting_clear", -8)
		cb.call()
		_count()
	, {r = 2.9})
func _count() -> void:
	lit = int(has("c_rain")) + int(has("c_mother")) + int(has("c_child"))
	if lit < 3:
		UI.objective("Three candles stand unlit  %d of 3" % lit)
		return
	if has("rood"):
		return
	await G.wait(2.0)
	S.say(["ca3", "ca4", "ca5"], {gap = 1.0})
	await G.wait(3.0 if G.bot else 6.5)
	mark("rood")
	rood.unlock()
	rood.open()
	S.at("far_choir", Vector3(0, 6, -70), 8, 120)
	UI.objective("Through the screen")
func _nave() -> void:
	var ops := {n = [[0, 3.4, 5.0]], s = [[0, 4.0, 5.2]], e = [[10, 3.0, 4.6]], ww = [[-12, 3.0, 4.6], [16, 1.6, 2.6]]}
	var d := {x = 0, z = -24, w = 28, d = 72.4, h = 25, spring = 14.5, wall = "volcanic", floor = "blackmarble", cm = "basalt", trim = "marble", bays = [3, 8], cols = "cluster", colr = .86, colm = "marble", bump = .015, shafts = false, chunk = "nv"}
	d.merge(ops)
	room(d)
	K.chunk = "nv2"
	for s in [-1.0, 1.0]:
		for i in 8:
			var z := 7.0 - i * 9.05
			var hot: bool = s < 0
			window(Vector3(s * 13.55, 6.6, z), -90 * s, 3.0, 9.4, {e = 1.5 if hot else 1.2, trim = "marble", light = [150.0, 120.0][int(hot)] if i % 2 == int(hot) else 0.0, range = 34.0, ang = 17, fog = 2.4, shadow = i in [3, 4], far = 70.0, lc = Color(1, .48, .20) if hot else Color(.42, .56, 1), cols = [Color(1, .36, .05), Color(.65, .05, .02), Color(1, .8, .35)] if hot else [Color(.08, .16, .62), Color(.30, .06, .42), Color(.62, .78, 1)]})
		pews(s * 4.6 + s * 4.7, 2, -9, 5, 0, 4.0, .4)
		pews(s * 9.3, -19, -29, 5, 0, 4.0, .5)
	for z in [2.5, -15.6, -33.7]:
		chain(Vector3(0, 23, z), 13.0)
		prop("Chandelier_03", Vector3(0, 7.4, z), 0, 3.0, {col = false})
		light(Vector3(0, 7.6, z), Color(1, .66, .36), 17, 24, {flick = .12, spec = .12, fog = .7, far = 70.0, shadow = z == -15.6})
	for q in [Vector3(-4.67, 0, 3), Vector3(4.67, 0, -24.6), Vector3(-4.67, 0, -42.6), Vector3(4.67, 0, -51.6)]:
		candles(q + Vector3(signf(q.x) * -1.2, 0, 1.2), 14, .5, {e = 3.4, r = 9})
	rubble(Vector3(-7.4, 0, -20), 2.2, 14, "marble")
	rubble(Vector3(8.4, 0, -45), 2.4, 16, "marble")
	for q in [Vector3(6, 14, -8), Vector3(-7, 13, -28), Vector3(5, 13, -40)]:
		cocoon(q, 5.0, 1.3)
	letters(Vector3(0, 8, -24), Vector3(24, 16, 68), 150)
	dust(Vector3(0, 6, -24), Vector3(26, 14, 70), 360, Color(.85, .65, .5, .6), true)
	probe(Vector3(0, 8, -24), Vector3(28.6, 26, 73), .9)
	shrine("nave", Vector3(-11.6, 0, 6.4), 90)
	text("ALL OF THEM WERE GRANTED", Vector3(0, 6.6, -59.7), 0, .62, Color(1, .7, .35), true)
	# saint with the wet dress
	K.box(Vector3(11.8, .7, -33.7), Vector3(1.8, 1.4, 1.8), "marble", .06)
	prop("gothic_statue", Vector3(11.8, 1.4, -33.7), -90, 1.7)
	note("ca_saint", Vector3(10.7, .02, -33.0), 70)
	note("ca_bell", Vector3(-11.4, .9, -50.4), 90)
	bg = piece(func(k): k.lathe(Vector3.ZERO, [Vector2(1.7, 0), Vector2(1.55, .2), Vector2(1.15, 1.2), Vector2(1.0, 2.1), Vector2(.5, 2.6), Vector2(.25, 2.8), Vector2(0, 2.8)], 26, "gold", false), Vector3(-11.4, .0, -52.0))
	bg.rotation.z = .30
	tape(5, Vector3(11.6, .03, 3.4), 40)
	toy(14, Vector3(-12.4, .03, -22), 30)
	pick("shotgun", Vector3(12.2, .03, -9.4), 12)
	pick("carbine", Vector3(-12.2, .03, -14.4), 50)
	pick("tincture", Vector3(12.4, .03, -52.8))
	pick("bomb", Vector3(-12.4, .03, -56.6), 2)
	pick("ichor", Vector3(12.4, .03, -20.4), 14)
	say(Vector3(0, 1.5, -2), Vector3(26, 5, 3), ["ca2"])
	_candle(Vector3(0, 0, -54.8), "c_child", "Light the candle for the Child", _kid)
	note("ca_child", Vector3(.55, .03, -53.7), 14)
	rood = door(Vector3(0, 0, -60.2), 0, "church", {w = 3.2, h = 4.7, locked = not has("rood"), manual = true, why = "Three candles, unlit"})
	trig(Vector3(0, 1.5, -12), Vector3(27, 5, 4), func(): fight("nave", {track = "cathedral", waves = [[["flagellant", Vector3(-7, 0, -30), {fx = "fire"}], ["flagellant", Vector3(7, 0, -30), {fx = "fire"}], ["suppliant", Vector3(-10, 0, -8), {fx = "mist"}]], [["thurible", Vector3(0, 3, -30), {fx = "fire"}], ["shriven", Vector3(-10, 0, -34), {fx = "mist"}], ["shriven", Vector3(10, 0, -36), {fx = "mist"}]]], done = func(): S.music("cathedral", 0); _count()}), {id = "tnave"})
	veil(Vector3(-14, 0, -8), 90, 1.6, 2.6, "volcanic")
	room({x = -16.3, z = -8, w = 4, d = 4, h = 3.2, wall = "marble", floor = "blackmarble", skip = "e", ceil = "flat", cm = "marble", bays = [1, 1], chunk = "sec1"})
	pick("relic", Vector3(-17.2, .02, -8.6))
	toy(15, Vector3(-17.0, .02, -7.2), 0)
	candles(Vector3(-17.6, 0, -9.4), 6, .25, {e = 1.6})
	note("ca_mother", Vector3(-17.6, 1.4, -7.9), 90, true)
func _kid() -> void:
	S.say("hd4", {vol = -4.0})
	S.at("far_kid", Vector3(0, 1.5, -50), 0, 40)

# ------------------------------------------------------------------ west: where the asking was filed
func _scriptorium() -> void:
	room({x = -23.4, z = -36, w = 18.8, d = 24, h = 9.4, spring = 5.0, wall = "volcanic", floor = "marble", cm = "basalt", trim = "marble", skip = "e", bays = [3, 4], cols = "round", colr = .42, colm = "marble", shafts = false, chunk = "scr"})
	K.chunk = "scr2"
	for z in [-26.0, -31.0, -41.0, -46.0]:
		for x in [-28.6, -20.4]:
			var c := Vector3(x, 0, z)
			K.box(c + Vector3(0, 1.8, 0), Vector3(5.0, 3.6, .16), "oak", .02)
			for j in 6:
				K.box(c + Vector3(0, .06 + j * .7, 0), Vector3(5.0, .06, .9), "oak", .01)
			for s in [-2.5, 0.0, 2.5]:
				K.box(c + Vector3(s, 1.8, 0), Vector3(.07, 3.6, .92), "oak", .01)
			K.solid = false
			for j in 5:
				for i in 13:
					if randf() < .82:
						K.box(c + Vector3(-2.3 + i * .38, .09 + j * .7 + .22, [-.24, .24][i % 2]), Vector3(.30, randf_range(.2, .52), .34), ["plaster", "hessian", "leather", "plaster"][randi() % 4], .012)
			K.solid = true
			covers.append(c + Vector3(2.8, 0, 0))
			covers.append(c - Vector3(2.8, 0, 0))
	for q in [Vector3(-24.4, 0, -36), Vector3(-17.4, 0, -36)]:
		prop("dining_table", q, 90, 1.1)
		candles(q + Vector3(0, .92, .3), 5, .2, {e = 2.6, r = 8})
	torch(Vector3(-32.45, 3, -30), 90)
	torch(Vector3(-32.45, 3, -42), 90)
	light(Vector3(-23, 7, -36), Color(1, .62, .34), 6, 17, {fog = .5})
	letters(Vector3(-23, 4, -36), Vector3(17, 7, 22), 90)
	probe(Vector3(-23.4, 4, -36), Vector3(19.4, 10, 24.6), .7)
	_candle(Vector3(-28.4, 0, -36), "c_rain", "Light the candle for Rain", func(): _wave("rain", [[["shriven", Vector3(-17, 0, -27), {fx = "mist"}], ["shriven", Vector3(-17, 0, -45), {fx = "mist"}], ["suppliant", Vector3(-30, 0, -28), {fx = "mist"}]], [["doorbearer", Vector3(-15, 0, -36), {fx = "fire"}], ["suppliant", Vector3(-30, 0, -46), {fx = "mist"}], ["shriven", Vector3(-24, 0, -28), {fx = "mist"}]]]))
	note("ca_rain", Vector3(-32.44, 1.7, -36), 90, true)
	note("ca_ledger", Vector3(-24.3, .93, -36.5), 40)
	say(Vector3(-17, 1.5, -36), Vector3(5, 4, 6), ["ca6"])
	pick("revolver", Vector3(-31.4, .03, -47), 10)
	pick("tallow", Vector3(-31.4, .03, -25))
	pick("bone", Vector3(-15.4, .03, -47), 14)
	pick("harpoon", Vector3(-15.4, .03, -25), 6)
	keenwall(Vector3(-23.4, 0, -48.0), 0, 1.8, 2.8, "volcanic")
	room({x = -23.4, z = -50.4, w = 5, d = 4.2, h = 3.4, wall = "marble", floor = "blackmarble", skip = "s", ceil = "flat", cm = "marble", bays = [1, 1], chunk = "sec2"})
	pick("relic", Vector3(-24.4, .02, -51.4))
	pick("insight", Vector3(-22.4, .02, -51.4), 3)
	toy(16, Vector3(-23.4, .02, -51.6), 0)
	light(Vector3(-23.4, 2.2, -50.4), Color(1, .7, .4), 2, 5)
func _wave(k: String, w: Array) -> void:
	await G.wait(1.4)
	fight(k, {track = "cathedral", wait = .3, waves = w, done = func(): S.music("cathedral", 0)})

# ------------------------------------------------------------------ east: the font, and the light that fights
func _font() -> void:
	room({x = 23, z = -14, w = 18, d = 18, h = 13, spring = 6.4, wall = "marble", floor = "blackmarble", cm = "basalt", trim = "gold", skip = "w", bays = [1, 1], shafts = false, chunk = "font"})
	K.chunk = "font2"
	K.lathe(Vector3(23, 0, -14), [Vector2(3.4, 0), Vector2(3.4, .3), Vector2(3.1, .34), Vector2(3.1, .6), Vector2(2.7, .64), Vector2(2.7, 1.0), Vector2(2.35, 1.0), Vector2(2.3, .72)], 8, "marble")
	water(21, -16, 25, -12, .84, "lava", {bot = .3})
	block(Vector3(23, .5, -14), Vector3(5.0, 1.0, 5.0))
	light(Vector3(23, 1.8, -14), Color(1, .34, .08), 13, 16, {flick = .1, fog = 1.4, shadow = true})
	S.loop3("lava_loop", self, -8, 16, Vector3(23, 1, -14))
	for q in [Vector3(16.0, 0, -21), Vector3(30, 0, -21), Vector3(30, 0, -7), Vector3(16, 0, -7)]:
		K.box(q + Vector3(0, .6, 0), Vector3(1.5, 1.2, 1.5), "marble", .06)
		prop("gothic_statue", q + Vector3(0, 1.2, 0), rad_to_deg(atan2(23 - q.x, -14 - q.z)), 1.6)
		covers.append(q)
	window(Vector3(31.55, 3.4, -14), -90, 4.4, 8, {e = 2.0, trim = "gold", light = 90.0, range = 24.0, ang = 22, fog = 3.0, lc = Color(1, .7, .4), cols = [Color(1, .6, .2), Color(.8, .1, .04), Color(1, .9, .6)]})
	probe(Vector3(23, 5, -14), Vector3(18.6, 13.6, 18.6), .9)
	_candle(Vector3(22, 0, -18.6), "c_mother", "Light the candle for the Mother", func(): _wave("mother", [[["gorger", Vector3(29.6, 0, -14), {fx = "fire"}], ["flagellant", Vector3(16, 0, -11), {fx = "fire"}]], [["seraph", Vector3(23, 5, -9), {fx = "fire"}], ["suppliant", Vector3(29, 0, -18), {fx = "mist"}], ["suppliant", Vector3(17, 0, -18), {fx = "mist"}]]]))
	altar(Vector3(29.6, 0, -14), -90, "marble")
	pick("gun:vigil", Vector3(29.4, 1.5, -14), 1, {cb = func(): G.give_ammo("vigil", 80); S.say("cb7"); teach("It is a candle, and it is very old. Keep it on them.", func(): return false, 6)})
	pick("vigil", Vector3(30.6, .03, -9), 60)
	pick("tincture", Vector3(16.0, .03, -14 + 3.0))

# ------------------------------------------------------------------ the crossing, the Cantor
func _crossing() -> void:
	room({x = 0, z = -82.4, w = 44, d = 44.4, h = 31, spring = 15, wall = "volcanic", floor = "", cm = "basalt", trim = "marble", bays = [1, 1], s = [[0, 3.4, 5.0]], n = [[0, 3.0, 4.4]], shafts = false, chunk = "crs"})
	K.chunk = "crs2"
	K.floor(-15.5, -104.6, 15.5, -60.2, 0, "blackmarble", .01, 1.4)
	for s in [-1.0, 1.0]:
		K.box(Vector3(s * 15.7, -.2, -82.4), Vector3(.5, .5, 44), "marble", .05)
		water(minf(s * 15.9, s * 22), -104.6, maxf(s * 15.9, s * 22), -60.2, -.62, "lava", {bot = -4.0})
		block(Vector3(s * 19, -1.6, -82.4), Vector3(6.4, 1, 44))
		for z in [-68.0, -82.4, -97.0]:
			light(Vector3(s * 18.6, 1.2, z), Color(1, .28, .06), 11, 15, {fog = .8, far = 70.0})
		for z in [-69.0, -82.4, -96.0]:
			var q := Vector3(s * 12.6, 0, z)
			K.lathe(q, [Vector2(1.3, 0), Vector2(1.3, .4), Vector2(1.0, .55), Vector2(.92, 4.6 if z == -82.4 else 9.0), Vector2(1.25, 5.0 if z == -82.4 else 9.4), Vector2(1.25, 5.4 if z == -82.4 else 9.9), Vector2(0, 5.4 if z == -82.4 else 9.9)], 20, "marble")
			covers.append(q)
			prop("gothic_statue", q + Vector3(0, 5.4 if z == -82.4 else 9.9, 0), -90 * s, 2.0, {col = false})
		window(Vector3(s * 21.6, 5, -82.4), -90 * s, 7.0, 17, {e = 1.8, trim = "marble", light = 160.0, range = 46.0, ang = 20, fog = 1.6, far = 80.0, shadow = s > 0, lc = Color(1, .5, .22) if s < 0 else Color(.42, .56, 1), cols = [Color(1, .36, .05), Color(.65, .05, .02), Color(1, .8, .35)] if s < 0 else [Color(.08, .16, .62), Color(.30, .06, .42), Color(.62, .78, 1)]})
		# ranks of pipes either side of the apse
		K.solid = false
		for i in 15:
			var h := 6.0 + 7.0 * absf(sin(i * .42 + .5))
			K.lathe(Vector3(s * (4.6 + i * .66), 3.6, -103.6 + absf(i - 7) * .05), [Vector2(.06, 0), Vector2(.25, .7), Vector2(.26, h), Vector2(.21, h + .02), Vector2(0, h - .1)], 14, "gold", false)
		K.box(Vector3(s * 9.2, 1.8, -103.4), Vector3(10.6, 3.6, 1.6), "oak", .06)
		K.solid = true
		block(Vector3(s * 9.2, 3, -103.4), Vector3(10.6, 6, 1.8))
	window(Vector3(0, 7.2, -104.1), 0, 9.6, 9.6, {rose = true, e = 3.0, trim = "marble", light = 170.0, range = 60.0, ang = 30, fog = 1.6, far = 100.0, lc = Color(1, .55, .25), cols = [Color(1, .42, .08), Color(.8, .05, .02), Color(1, .86, .45)]})
	light(Vector3(0, 17, -82.4), Color(.80, .66, .62), 34, 40, {far = 90.0, fog = .15, spec = .05})
	for q in [Vector3(-4, 0, -62.4), Vector3(4, 0, -62.4), Vector3(-10, 0, -101.6), Vector3(10, 0, -101.6)]:
		candles(q, 14, .6, {e = 3.6, r = 9})
	letters(Vector3(0, 9, -82), Vector3(38, 17, 40), 160)
	dust(Vector3(0, 8, -82), Vector3(40, 16, 40), 300, Color(.85, .65, .5, .6), true)
	probe(Vector3(0, 8, -82.4), Vector3(44.6, 31, 45), .9)
	rd = door(Vector3(0, 0, -61.0), 0, "gate", {w = 3.2, h = 4.6, manual = false, open = true, keep = false})
	xd = door(Vector3(0, 0, -104.6), 0, "church", {w = 2.9, h = 4.2, locked = true, manual = true, why = "It is singing"})
	shrine("rood", Vector3(4.6, 0, -56.4), -60)
	for q in [["shotgun", -14, -62.4, 12], ["carbine", 14, -62.4, 60], ["revolver", -14, -90, 12], ["vigil", 14, -90, 60], ["tincture", -14, -76, 1], ["tincture", 14, -76, 1], ["bomb", 0, -101, 3], ["harpoon", -14, -100, 6]]:
		pick(q[0], Vector3(q[1], .05, q[2]), q[3])
	trig(Vector3(0, 1.5, -66), Vector3(18, 5, 3), _cantor_go, {id = "cantorgo"})
	stairwell(Vector3(0, 0, -105.2), Vector3(0, -5, -115), 2.8, 4.0, "volcanic", "volcanic", "basalt")
	room({x = 0, z = -118, w = 5, d = 6, h = 4.4, y = -5, wall = "biomech", floor = "plate", skip = "s", bays = [1, 1], cm = "plate", chunk = "xr"})
	light(Vector3(0, -2.4, -117), Color(1, .22, .08), 4, 9, {fog = 5, flick = .2})
	exit(Vector3(0, -3.5, -117.0), Vector3(4.6, 4, 2.0))
func _cantor_go() -> void:
	director.quiet = true
	rd.is_open = false
	rd.seal(true)
	boss = Bosses.Cantor.new()
	boss.setup("cantor", {arena = Vector3(0, 0, -82.4), arad = 15.0})
	boss.position = Vector3(0, 7.0, -92)
	add_child(boss)
	S.music("b_cantor", 1)
	if not G.bot:
		cine(true)
		S.say("ca7", {at = boss, vol = 5.0})
		await shot(Vector3(4.0, 1.2, -76), Vector3(0, 6.0, -92), Vector3(1.5, 2.2, -80), Vector3(0, 8.4, -92), 5.0, 60)
		cine(false)
	else:
		S.say("ca7", {at = boss, vol = 5.0})
	S.sting("sting_boss", 0)
	S.music("b_cantor", 2)
	UI.card("THE CANTOR", "Every voice that was ever granted")
	boss.intro = false
	boss.fell.connect(_cantor_fell)
func _cantor_fell() -> void:
	mark("cantor_dead")
	S.say("ca10", {vol = 3.0})
	S.music("cathedral", 0, 6.0)
	director.quiet = false
	await G.wait(5.0)
	S.say(["ca11"], {gap = 1.4})
	G.give("relic", 3)
	xd.unlock()
	xd.open()
	UI.objective("Down, behind the altar")
func live(d: float) -> void:
	if boss and is_instance_valid(boss) and not boss.dead and not boss.intro:
		boss_bar(boss)
	if bg:
		bg.rotation.x = sin(G.t * .9) * .02
func begin(cp: String) -> void:
	S.space(.95, .5)
	S.loop("amb", "amb_ash", -7)
	S.music("cathedral", 0)
	lit = int(has("c_rain")) + int(has("c_mother")) + int(has("c_child"))
	if cp in ["", "bridge"]:
		UI.objective("The cathedral")
	elif has("cantor_dead"):
		pass
	elif has("rood"):
		UI.objective("Through the screen")
	elif lit == 3:
		_count()
	else:
		UI.objective("Three candles stand unlit  %d of 3" % lit)
	if cp == "" and not G.args.has("shot"):
		UI.card("THE CATHEDRAL OF ASH", "Fourth stair")
		await G.wait(4.0)
		S.say("ca1")
