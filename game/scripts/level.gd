class_name Level
extends Node3D
## Base for every place in the game. A level script overrides build(), begin() and optionally live().
var id := ""; var K: Kit; var nav_map: RID; var interacts := []; var anchors := []; var lamp_gutter := 0.0; var tail := "hall"; var is_hub := false
var env: Environment; var we: WorldEnvironment; var waters := []; var covers := []; var trigs := []; var picks := []; var fl := []; var texts := []; var veils := []; var multi := {}; var starts := {}; var corpses := []; var doors := []; var route := []; var zones := []; var actors := {}
var pc := 0; var tc := 0; var dc := 0; var vc := 0; var fights := {}; var fight_on = null; var tens := 0; var tens_t := 0.0; var director: Node; var ccam: Camera3D; var secrets := 0; var foundt := 0; var t := 0.0; var fade_l := []; var airs := {}; var done := false; var fathom: Enemy; var track := ""; var probes := []; var nav_r := .4
static var pcache := {}
static var man := {}

# ------------------------------------------------------------------ overridables
func build() -> void:
	pass
func begin(_cp: String) -> void:
	pass
func live(_d: float) -> void:
	pass
func setup(i: String) -> void:
	id = i
	K = Kit.new(self)
	director = load("res://scripts/director.gd").new()
	director.L = self
	add_child(director)
	we = WorldEnvironment.new()
	env = Environment.new()
	we.environment = env
	add_child(we)
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.25
	env.tonemap_agx_contrast = 1.35
	env.tonemap_agx_white = 12.0
	env.glow_enabled = true
	env.glow_intensity = .75
	env.glow_strength = 1.0
	env.glow_bloom = .04
	env.glow_hdr_threshold = 1.1
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT if false else Environment.GLOW_BLEND_MODE_SCREEN
	for i2 in 7:
		env.set_glow_level(i2, [0.0, .6, .8, .7, .5, .3, .15][i2])
	env.ssao_radius = 1.3
	env.ssao_intensity = 2.6
	env.ssao_power = 1.6
	env.ssao_light_affect = .15
	env.ssil_radius = 4
	env.ssil_intensity = .8
	env.ssr_max_steps = 40
	env.ssr_fade_in = .1
	env.ssr_fade_out = 1.6
	env.ssr_depth_tolerance = .35
	env.volumetric_fog_length = 48
	env.volumetric_fog_detail_spread = 1.6
	env.volumetric_fog_anisotropy = .45
	env.volumetric_fog_gi_inject = 0
	env.volumetric_fog_ambient_inject = .2
	env.volumetric_fog_temporal_reprojection_enabled = true
	quality()
func quality() -> void:
	var q := G.quality()
	env.ssao_enabled = q >= 1
	env.ssil_enabled = q >= 3
	env.ssr_enabled = q >= 2
	env.volumetric_fog_enabled = q >= 1
	env.sdfgi_enabled = G.settings.gi
	env.sdfgi_use_occlusion = true
	env.sdfgi_cascades = 4
	env.sdfgi_min_cell_size = .2
	env.sdfgi_energy = .8
	env.fog_enabled = true
## atmosphere: fog colour, density, ambient, grade, wet/corrupt globals
func air(o: Dictionary, time := 0.0) -> void:
	var A := {fog = Color(.06, .07, .08), dens = .03, amb = Color(.10, .12, .14), ambe = .35, wet = .25, corrupt = 0.0, far = .012, expo = 1.25, lift = Vector3.ZERO, gain = Vector3.ONE, sat = 1.0, contrast = 1.0, fogl = .5}
	A.merge(airs, true)
	A.merge(o, true)
	airs = A
	var ap := func(p: String, v):
		if time > 0:
			create_tween().tween_property(env, p, v, time)
		else:
			env.set(p, v)
	ap.call("background_color", A.get("bg", Color.BLACK))
	ap.call("volumetric_fog_albedo", A.fog)
	ap.call("volumetric_fog_density", A.dens)
	ap.call("volumetric_fog_emission", A.fog * .02)
	ap.call("ambient_light_color", A.amb)
	ap.call("ambient_light_energy", A.ambe)
	ap.call("tonemap_exposure", A.expo)
	ap.call("fog_light_color", A.fog)
	ap.call("fog_light_energy", A.fogl)
	ap.call("fog_density", A.far if G.quality() >= 1 else A.far + A.dens * .5)
	ap.call("fog_sky_affect", 0.0)
	RenderingServer.global_shader_parameter_set("g_wet", A.wet)
	RenderingServer.global_shader_parameter_set("g_corrupt", A.corrupt)
	UI.grade = {lift = A.lift, gain = A.gain, sat = A.sat, contrast = A.contrast}
func finish() -> void:
	_multis()
	K.commit(self)
	_nav()
func _nav() -> void:
	nav_map = get_world_3d().navigation_map
	NavigationServer3D.map_set_cell_size(nav_map, .2)
	NavigationServer3D.map_set_cell_height(nav_map, .2)
	var nm := NavigationMesh.new()
	nm.cell_size = .2
	nm.cell_height = .2
	nm.agent_radius = nav_r
	nm.agent_height = 1.6
	nm.agent_max_climb = .4
	nm.agent_max_slope = 50
	nm.region_min_size = 6
	nm.filter_low_hanging_obstacles = true
	var src := NavigationMeshSourceGeometryData3D.new()
	src.add_faces(K.navf, Transform3D.IDENTITY)
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	var r := NavigationRegion3D.new()
	r.navigation_mesh = nm
	add_child(r)
	NavigationServer3D.map_force_update(nav_map)
	K.navf.clear()

# ------------------------------------------------------------------ flags survive death if set before the last shrine
func fk(k: String) -> String:
	return "%s%d:%s" % [id, G.run.step, k]
func has(k: String) -> bool:
	return G.flag(fk(k))
func mark(k: String) -> void:
	G.set_flag(fk(k))

# ------------------------------------------------------------------ masonry
## o: x z w d h (centre, size) y; wall floor ceil cm; bays [nx,nz]; n s e w = openings [[off,w,h,{y,arch}]]; skip "nsew"; shafts, th, spring
func room(o: Dictionary) -> void:
	var y: float = o.get("y", 0.0)
	var x0: float = o.x - o.w * .5
	var x1: float = o.x + o.w * .5
	var z0: float = o.z - o.d * .5
	var z1: float = o.z + o.d * .5
	var h: float = o.h
	var th: float = o.get("th", .7)
	var wm: String = o.get("wall", "stone")
	var cm: String = o.get("cm", "stone2")
	var trim: String = o.get("trim", "ashlar")
	var sk: String = o.get("skip", "")
	var bays: Array = o.get("bays", [maxi(int(round(o.w / 5.5)), 1), maxi(int(round(o.d / 5.5)), 1)])
	var sp: float = o.get("spring", h * .52)
	K.chunk = o.get("chunk", "r%d_%d" % [int(o.x), int(o.z)])
	K.push(Transform3D(Basis.IDENTITY, Vector3(0, y, 0)))
	for q in [["n", Vector3(x0, 0, z0), Vector3(x1, 0, z0)], ["s", Vector3(x0, 0, z1), Vector3(x1, 0, z1)], ["w", Vector3(x0, 0, z0), Vector3(x0, 0, z1)], ["e", Vector3(x1, 0, z0), Vector3(x1, 0, z1)]]:
		if q[0] in sk:
			continue
		var L: float = q[1].distance_to(q[2])
		var ops := []
		for a in o.get("ww" if q[0] == "w" else q[0], []):
			var e: Dictionary = {x = (L * .5 + a[0]) if q[0] in "ns" else (L * .5 + a[0]), w = a[1], h = a[2]}
			if a.size() > 3:
				e.merge(a[3], true)
			ops.append(e)
		K.wall(q[1], q[2], h, th, ops, wm, trim)
	if o.get("floor", "flag") != "":
		K.floor(x0, z0, x1, z1, 0.0, o.get("floor", "flag"), o.get("bump", 0.0), .9, o.get("hole", Callable()))
	var nx: int = bays[0]
	var nz: int = bays[1]
	var bw: float = o.w / nx
	var bd: float = o.d / nz
	match o.get("ceil", "vault"):
		"vault":
			for i in nx:
				for j in nz:
					K.vault(x0 + i * bw, z0 + j * bd, x0 + (i + 1) * bw, z0 + (j + 1) * bd, sp, h - .1, cm, trim, o.get("rib", .15), 8)
			if o.get("shafts", true):
				_shafts(o, x0, x1, z0, z1, nx, nz, bw, bd, sp, trim, sk)
		"flat":
			K.ceil(x0, z0, x1, z1, h - .02, cm)
			if o.get("beams", "") != "":
				var n := maxi(int(o.d / 1.6), 1) if o.d >= o.w else maxi(int(o.w / 1.6), 1)
				K.solid = false
				for i in n + 1:
					if o.d >= o.w:
						K.box(Vector3(o.x, h - .16, z0 + o.d * i / n), Vector3(o.w, .26, .2), o.beams, .02)
					else:
						K.box(Vector3(x0 + o.w * i / n, h - .16, o.z), Vector3(.2, .26, o.d), o.beams, .02)
			K.solid = true
		"barrel":
			if o.d >= o.w:
				K.barrel(x0, x1, z0, z1, sp, h, cm, o.get("ribs", 3.0), trim)
			else:
				K.push(Transform3D(Basis(Vector3.UP, PI / 2), Vector3(o.x, 0, o.z)))
				K.barrel(-o.d * .5, o.d * .5, -o.w * .5, o.w * .5, sp, h, cm, o.get("ribs", 3.0), trim)
				K.pop()
	# free-standing piers at interior bay corners
	if o.has("cols"):
		for i in range(1, nx):
			for j in range(1, nz):
				var p := Vector3(x0 + i * bw, 0, z0 + j * bd)
				K.column(p, sp + .1, o.get("colr", .42), o.cols, o.get("colm", trim))
				covers.append(p + Vector3(0, y, 0))
	K.pop()
func _shafts(o: Dictionary, x0: float, x1: float, z0: float, z1: float, nx: int, nz: int, bw: float, bd: float, sp: float, m: String, sk: String) -> void:
	var clear := func(side: String, u: float) -> bool:
		if side in sk:
			return false
		for a in o.get("ww" if side == "w" else side, []):
			if absf(a[0] - u) < a[1] * .5 + .38 and not (a.size() > 3 and a[3].get("y", 0.0) > sp):
				return false
		return true
	var ss := K.solid
	K.solid = false
	var i2: float = o.get("th", .7) * .5
	for i in range(0, nx + 1):
		var u: float = -o.w * .5 + i * bw
		var ux: float = clampf(x0 + i * bw, x0 + i2 + .06, x1 - i2 - .06)
		for s in [["n", z0 + i2], ["s", z1 - i2]]:
			if clear.call(s[0], u):
				K.lathe(Vector3(ux, 0, s[1]), [Vector2(.30, 0), Vector2(.30, .22), Vector2(.22, .34), Vector2(.17, .40), Vector2(.165, sp - .42), Vector2(.21, sp - .38), Vector2(.19, sp - .30), Vector2(.32, sp - .06), Vector2(.32, sp + .06)], 10, m)
	for j in range(1, nz):
		var u: float = -o.d * .5 + j * bd
		for s in [["w", x0 + i2], ["e", x1 - i2]]:
			if clear.call(s[0], u):
				K.lathe(Vector3(s[1], 0, z0 + j * bd), [Vector2(.30, 0), Vector2(.30, .22), Vector2(.22, .34), Vector2(.17, .40), Vector2(.165, sp - .42), Vector2(.21, sp - .38), Vector2(.19, sp - .30), Vector2(.32, sp - .06), Vector2(.32, sp + .06)], 10, m)
	K.solid = ss
## enclosed stair flight from a (bottom or top) to b, w wide, h headroom
func stairwell(a: Vector3, b: Vector3, w: float, h := 3.4, wm := "stone", fm := "flag", cm := "") -> void:
	K.chunk = "st%d_%d_%d" % [int(a.x), int(a.z), int(a.y)]
	K.stairs(a, b, w, fm, .18, false)
	var f := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
	var s := f.cross(Vector3.UP) * w * .5
	var up := Vector3.UP * h
	var dn := Vector3.DOWN * .5
	K.quad(a - s + up, b - s + up, b - s + dn, a - s + dn, wm)
	K.quad(b + s + up, a + s + up, a + s + dn, b + s + dn, wm)
	K.quad(b - s + up, a - s + up, a + s + up, b + s + up, cm if cm else wm)
	var n := maxi(int(a.distance_to(b) / 3.2), 1)
	K.solid = false
	for i in n + 1:
		var c := a.lerp(b, float(i) / n)
		K.sweep(PackedVector3Array([c - s * .97, c - s * .97 + up * .72, c - s * .6 + up * .94, c + up, c + s * .6 + up * .94, c + s * .97 + up * .72, c + s * .97]), [Vector2(-.14, -.02), Vector2(-.14, .12), Vector2(.14, .12), Vector2(.14, -.02)], f, "ashlar", true)
	K.solid = true

# ------------------------------------------------------------------ light
func light(p: Vector3, c := Color(1, .62, .3), e := 2.0, r := 8.0, o := {}) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = c
	l.light_energy = e
	l.omni_range = r
	l.omni_attenuation = o.get("att", 1.35)
	l.light_specular = o.get("spec", .5)
	l.shadow_enabled = o.get("shadow", false) and G.quality() > 0
	l.shadow_bias = .04
	l.shadow_normal_bias = 1.2
	l.light_volumetric_fog_energy = o.get("fog", 1.0)
	l.distance_fade_enabled = true
	l.distance_fade_begin = o.get("far", 34.0)
	l.distance_fade_shadow = 20
	l.distance_fade_length = 8
	l.light_size = 0
	l.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID if G.quality() < 2 else OmniLight3D.SHADOW_CUBE
	(o.get("parent") if o.has("parent") else self).add_child(l)
	if o.get("flick", 0.0) > 0:
		fl.append([l, e, o.flick, randf() * 100.0])
	return l
func spot(p: Vector3, to: Vector3, c := Color(.7, .85, 1), e := 6.0, r := 18.0, ang := 28.0, o := {}) -> SpotLight3D:
	var l := SpotLight3D.new()
	add_child(l)
	l.position = p
	l.look_at_from_position(p, to, Vector3.UP if absf((to - p).normalized().y) < .98 else Vector3.RIGHT)
	l.light_color = c
	l.light_energy = e
	l.spot_range = r
	l.spot_angle = ang
	l.spot_attenuation = o.get("att", .8)
	l.spot_angle_attenuation = .7
	l.shadow_enabled = o.get("shadow", true) and G.quality() > 0
	l.shadow_bias = .04
	l.light_volumetric_fog_energy = o.get("fog", 3.0)
	l.distance_fade_enabled = true
	l.distance_fade_begin = o.get("far", 45.0)
	l.distance_fade_shadow = 32
	l.distance_fade_length = 8
	l.light_specular = o.get("spec", .5)
	if o.get("flick", 0.0) > 0:
		fl.append([l, e, o.flick, randf() * 100.0])
	if o.has("proj"):
		l.light_projector = load(o.proj)
	return l
func inst(k: String, x: Transform3D) -> void:
	var c := "%s|%d_%d_%d" % [k, int(floor(x.origin.x / 14)), int(floor(x.origin.z / 14)), int(floor(x.origin.y / 10))]
	if not multi.has(c):
		multi[c] = []
	multi[c].append(x)
func candle(p: Vector3, h := .14, soul := false) -> void:
	var s := randf_range(.85, 1.15)
	inst("wax", Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3(s, h / .14, s)), p))
	inst("soulflame" if soul else "flame", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * randf_range(.85, 1.2)), p + Vector3.UP * (h + .005)))
## a drift of candles with one honest light among them
func candles(p: Vector3, n := 7, r := .35, o := {}) -> OmniLight3D:
	var soul: bool = o.get("soul", false)
	for i in n:
		var a := randf() * TAU
		var q := p + Vector3(cos(a), 0, sin(a)) * r * sqrt(randf())
		candle(q, randf_range(.05, .26), soul)
	return light(p + Vector3.UP * .42, Color(.45, .65, 1) if soul else Color(1, .56, .22), o.get("e", .55 + minf(n, 14) * .07), o.get("r", 5.0 + minf(n, 14) * .22), {flick = .16, shadow = o.get("shadow", false), fog = .8, parent = o.get("parent", self)})
func flame(p: Vector3, kind := "torch", s := 1.0, o := {}) -> OmniLight3D:
	for i in 2:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(.55, .95) * s * (1.0 - i * .25)
		q.center_offset = Vector3(0, .42 * s, 0)
		m.mesh = q
		m.material_override = M.fire(kind)
		m.cast_shadow = 0
		m.position = p + G.rv(.05 * s) * Vector3(1, 0, 1)
		m.visibility_range_end = 60
		(o.get("parent") if o.has("parent") else self).add_child(m)
	var a := S.loop3("torch_loop", self, -14 + 4 * s, 12, p)
	if a:
		a.position = p
	return light(p + Vector3.UP * .55 * s, Color(.42, .62, 1) if kind == "soul" else (Color(1, .30, .08) if kind == "hell" else Color(1, .50, .18)), o.get("e", 2.6 * s), o.get("r", 8.5 * sqrt(s)), {flick = .22, shadow = o.get("shadow", false), fog = 1.3, parent = o.get("parent", self)})
# iron bracket on a wall; ry = direction the wall faces
func torch(p: Vector3, ry := 0.0, kind := "torch", o := {}) -> void:
	var b := Basis(Vector3.UP, deg_to_rad(ry))
	var c := K.chunk
	K.solid = false
	K.push(Transform3D(b, p))
	K.sweep(PackedVector3Array([Vector3(0, -.45, .02), Vector3(0, -.42, .16), Vector3(0, -.22, .24), Vector3(0, -.05, .24)]), [Vector2(-.02, -.02), Vector2(.02, -.02), Vector2(.02, .02), Vector2(-.02, .02)], Vector3.RIGHT, "iron", true)
	K.lathe(Vector3(0, -.08, .24), [Vector2(.02, -.06), Vector2(.06, 0), Vector2(.12, .10), Vector2(.13, .16), Vector2(.10, .15)], 8, "iron")
	K.pop()
	K.solid = true
	K.chunk = c
	flame(p + b * Vector3(0, .02, .24), kind, .72, o)
func brazier(p: Vector3, kind := "torch", o := {}) -> void:
	K.lathe(p, [Vector2(.30, 0), Vector2(.28, .06), Vector2(.06, .12), Vector2(.05, .78), Vector2(.14, .84), Vector2(.40, 1.02), Vector2(.44, 1.10), Vector2(.36, 1.06)], 12, "iron")
	flame(p + Vector3.UP * 1.0, kind, 1.25, o)
func _multis() -> void:
	for c in multi:
		var k: String = c.split("|")[0]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var src := _mm_mesh(k)
		if src.is_empty():
			continue
		mm.mesh = src[0]
		var a: Array = multi[c]
		mm.instance_count = a.size()
		for i in a.size():
			mm.set_instance_transform(i, a[i] * src[2])
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		if src[1]:
			n.material_override = src[1]
		if k in ["flame", "soulflame"]:
			n.cast_shadow = 0
		n.visibility_range_end = 46 if k in ["wax", "flame", "soulflame"] else 70
		n.visibility_range_end_margin = 4
		add_child(n)
	multi.clear()
static var mmc := {}
func _mm_mesh(k: String) -> Array:
	if mmc.has(k):
		return mmc[k]
	var r := []
	match k:
		"wax":
			var kt := Kit.new(Node3D.new())
			kt.lathe(Vector3.ZERO, [Vector2(.036, 0), Vector2(.030, .015), Vector2(.026, .125), Vector2(.022, .14), Vector2(.010, .134), Vector2(.0, .134)], 9, "x")
			var s: Array = kt.surf["a|x"]
			var ar := []
			ar.resize(Mesh.ARRAY_MAX)
			ar[0] = s[0]
			ar[1] = s[1]
			ar[12] = s[5]
			var me := ArrayMesh.new()
			me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
			kt.root.free()
			var m := StandardMaterial3D.new()
			m.albedo_color = Color(.86, .76, .58)
			m.roughness = .45
			m.emission_enabled = true
			m.emission = Color(.55, .24, .07)
			m.emission_energy_multiplier = .5
			r = [me, m, Transform3D.IDENTITY]
		"flame", "soulflame":
			var q := QuadMesh.new()
			q.size = Vector2(.07, .13)
			q.center_offset = Vector3(0, .055, 0)
			r = [q, M.fire("candle" if k == "flame" else "soulcandle"), Transform3D.IDENTITY]
		"link":
			var kl := Kit.new(Node3D.new())
			kl.sweep(PackedVector3Array([Vector3(-.03, -.05, 0), Vector3(-.03, .05, 0), Vector3(0, .078, 0), Vector3(.03, .05, 0), Vector3(.03, -.05, 0), Vector3(0, -.078, 0), Vector3(-.03, -.05, 0)]), [Vector2(-.010, -.010), Vector2(.010, -.010), Vector2(.010, .010), Vector2(-.010, .010)], Vector3.BACK, "x", false)
			var sl: Array = kl.surf["a|x"]
			var al := []
			al.resize(Mesh.ARRAY_MAX)
			al[0] = sl[0]
			al[1] = sl[1]
			al[12] = sl[5]
			var ml := ArrayMesh.new()
			ml.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, al)
			kl.root.free()
			var mk := M.plain(Color(.16, .14, .13), .5).duplicate()
			mk.metallic = .8
			r = [ml, mk, Transform3D.IDENTITY]
		"skull", "femur", "ribs":
			var s: Node = load("res://assets/weapons/bones.glb").instantiate()
			for c in s.find_children("*", "MeshInstance3D", true, false):
				if c.name.to_lower().begins_with(k):
					var bb: AABB = c.mesh.get_aabb()
					var v := M.view("bones")
					var m := StandardMaterial3D.new()
					m.albedo_texture = v.get_shader_parameter("t_col")
					m.normal_enabled = true
					m.normal_texture = v.get_shader_parameter("t_nor")
					m.roughness = .75
					r = [c.mesh, m, Transform3D(Basis.IDENTITY, -bb.get_center())]
			s.free()
		_:
			var t := _tmpl(k)
			var ms := t.find_children("*", "MeshInstance3D", true, false)
			if ms.size():
				r = [ms[0].mesh, ms[0].material_override, Transform3D.IDENTITY]
	mmc[k] = r
	return r
func skulls(p: Vector3, n: int, r: float, up := 0.0) -> void:
	for i in n:
		var a := randf() * TAU
		var q := p + Vector3(cos(a), 0, sin(a)) * r * sqrt(randf())
		q.y += .09 + randf() * up
		inst("skull" if randf() < .55 else "femur", Transform3D(Basis.from_euler(Vector3(randf_range(-.5, .5), randf() * TAU, randf_range(-.6, .6))), q))
## a shelf of skulls set into a wall. a->b along the shelf, facing ry
func ossuary(a: Vector3, b: Vector3, rows: int, ry: float, dy := .235) -> void:
	var L := a.distance_to(b)
	var n := int(L / .185)
	for j in rows:
		for i in n:
			inst("skull", Transform3D(Basis.from_euler(Vector3(randf_range(-.14, .14), deg_to_rad(ry) + PI + randf_range(-.28, .28), randf_range(-.12, .12))), a.lerp(b, (i + .5 + (.5 if j % 2 else 0.0)) / (n + .5)) + Vector3.UP * (dy * j + .1)))

# ------------------------------------------------------------------ props
func _tmpl(n: String) -> Node3D:
	if pcache.has(n):
		return pcache[n]
	if man.is_empty():
		man = JSON.parse_string(FileAccess.get_file_as_string("res://assets/props/manifest.json"))
	var s: Node3D = load("res://assets/props/%s.glb" % n).instantiate()
	var mats: Dictionary = man[n].get("mats", {})
	for m in s.find_children("*", "MeshInstance3D", true, false):
		var big: float = m.mesh.get_aabb().size.length()
		m.visibility_range_end = clampf(12 + big * 26, 18, 80)
		m.visibility_range_end_margin = 3
		m.gi_mode = 1 if big > 1 else 0
		if big < .25:
			m.cast_shadow = 0
		for i in m.mesh.get_surface_count():
			var mt: Material = m.mesh.surface_get_material(i)
			var nm: String = mt.resource_name if mt else ""
			if mats.has(nm):
				m.set_surface_override_material(i, M.prop(mats[nm].get("tex", nm) if mats[nm].get("tex") is String else nm, mats[nm]))
		if m.mesh.get_surface_count() == 1:
			m.material_override = m.get_surface_override_material(0)
	pcache[n] = s
	return s
func prop(n: String, p: Vector3, ry := 0.0, s := 1.0, o := {}) -> Node3D:
	var c: Node3D = _tmpl(n).duplicate()
	add_child(c)
	c.transform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(o.get("rx", 0.0)), deg_to_rad(ry), deg_to_rad(o.get("rz", 0.0)))).scaled(Vector3.ONE * s), p)
	var bb: Array = man[n].bb
	if o.has("only"):
		for m in c.find_children("*", "MeshInstance3D", true, false):
			m.visible = m.name.to_lower().contains(o.only)
	var lo := Vector3(bb[0], bb[2], -bb[4])
	var hi := Vector3(bb[3], bb[5], -bb[1])
	var sz := hi - lo
	if o.get("col", sz.y * s > .4 and sz.x * s > .3 and o.get("rx", 0.0) == 0.0):
		var b := StaticBody3D.new()
		b.collision_layer = 1
		b.collision_mask = 0
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = sz * Vector3(.92, 1, .92)
		cs.shape = bx
		cs.position = (lo + hi) * .5
		b.add_child(cs)
		c.add_child(b)
		navbox(c.transform, lo, hi)
		if sz.y * s > .75:
			covers.append(p)
	return c
func navbox(x: Transform3D, lo: Vector3, hi: Vector3) -> void:
	var v := []
	for i in 8:
		v.append(x * Vector3(hi.x if i & 1 else lo.x, hi.y if i & 2 else lo.y, hi.z if i & 4 else lo.z))
	for f in [[0, 2, 3, 1], [4, 5, 7, 6], [0, 1, 5, 4], [2, 6, 7, 3], [0, 4, 6, 2], [1, 3, 7, 5]]:
		K.navf.append_array([v[f[0]], v[f[1]], v[f[2]], v[f[0]], v[f[2]], v[f[3]]])
## invisible blocker
func block(p: Vector3, s: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = s
	cs.shape = bx
	b.add_child(cs)
	add_child(b)
	b.position = p
	return b
## geometry of its own, for things that move or vanish
func piece(f: Callable, p := Vector3.ZERO, solid := true) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position = p
	var k := Kit.new(n)
	k.solid = solid
	k.nav = false
	f.call(k)
	k.commit(n)
	return n
func fogbox(p: Vector3, s: Vector3, dens := .3, c := Color(.6, .65, .7)) -> void:
	if G.quality() < 1:
		return
	var f := FogVolume.new()
	f.size = s
	var m := FogMaterial.new()
	m.density = dens
	m.albedo = c
	m.height_falloff = 1.2
	m.edge_fade = .4
	f.material = m
	f.position = p
	add_child(f)
func dust(p: Vector3, s: Vector3, n := 60, c := Color(1, .9, .75, .35), ash := false) -> void:
	var g := GPUParticles3D.new()
	g.amount = n
	g.lifetime = 9
	g.preprocess = 9
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = s * .5
	m.gravity = Vector3(0, -.10 if ash else -.004, 0)
	m.initial_velocity_min = .02
	m.initial_velocity_max = .14
	m.direction = Vector3(1, .2, .4)
	m.spread = 180
	m.turbulence_enabled = true
	m.turbulence_noise_strength = .35
	m.turbulence_noise_scale = 3
	m.scale_min = .3
	m.scale_max = 1.2
	g.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2.ONE * (.022 if ash else .011)
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX if not ash else BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.albedo_texture = load("res://assets/fx/dot.png")
	mt.albedo_color = c
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	q.material = mt
	g.draw_pass_1 = q
	g.position = p
	g.visibility_aabb = AABB(-s * .5 - Vector3.ONE, s + Vector3.ONE * 2)
	add_child(g)
func probe(p: Vector3, s: Vector3, e := .8) -> void:
	if G.quality() < 1:
		return
	var r := ReflectionProbe.new()
	r.size = s
	r.position = p
	r.box_projection = true
	r.interior = true
	r.intensity = e
	r.max_distance = maxf(s.x, s.z) + 6
	r.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	r.update_mode = ReflectionProbe.UPDATE_ONCE
	r.cull_mask = 1
	add_child(r)
func npc(model: String, p: Vector3, ry := 0.0, an := "", s := 1.0) -> Dictionary:
	var r := Enemy.load_rig(model)
	add_child(r.root)
	r.root.position = p
	r.root.rotation.y = deg_to_rad(ry)
	r.root.scale = Vector3.ONE * s
	if an:
		r.ap.play(an, .3)
		r.ap.seek(randf() * 2)
	return r

# ------------------------------------------------------------------ dressing
## stained glass lancet or rose set in an opening. ry = the way it faces the room
func window(p: Vector3, ry: float, w: float, h: float, o := {}) -> void:
	var b := Basis(Vector3.UP, deg_to_rad(ry))
	var rose: bool = o.get("rose", false)
	var m := MeshInstance3D.new()
	var P := Kit.arch2(w, h - minf(w * .8, h * .5), h, 9)
	if rose:
		P = PackedVector2Array()
		for i in 49:
			P.append(Vector2(-cos(TAU * i / 48), sin(TAU * i / 48)) * w * .5 + Vector2(0, w * .5))
		h = w
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in P.size() - 1:
		for q in [Vector2(0, h * .5), P[i + 1], P[i]]:
			st.set_normal(Vector3.BACK)
			st.set_tangent(Plane(1, 0, 0, 1))
			st.set_uv(Vector2(q.x / w + .5, q.y / h))
			st.add_vertex(Vector3(q.x, q.y, 0))
	if not rose:
		for q in [Vector2(0, h * .5), P[0], P[P.size() - 1]]:
			st.set_normal(Vector3.BACK)
			st.set_tangent(Plane(1, 0, 0, 1))
			st.set_uv(Vector2(q.x / w + .5, q.y / h))
			st.add_vertex(Vector3(q.x, q.y, 0))
	m.mesh = st.commit()
	var col: Array = o.get("cols", [Color(.08, .20, .62), Color(.60, .07, .05), Color(.9, .55, .14)])
	var e: float = o.get("e", 1.0)
	var mt := ShaderMaterial.new()
	mt.shader = M.sh("glass")
	mt.set_shader_parameter("a", col[0])
	mt.set_shader_parameter("b", col[1])
	mt.set_shader_parameter("c", col[2])
	mt.set_shader_parameter("e", e)
	mt.set_shader_parameter("rose", 1.0 if rose else 0.0)
	mt.set_shader_parameter("size", Vector2(w, h))
	m.material_override = mt
	m.cast_shadow = 0
	add_child(m)
	m.transform = Transform3D(b, p)
	# stone tracery
	var ss := K.solid
	K.solid = false
	K.push(Transform3D(b, p + b * Vector3(0, 0, .06)))
	var pr := [Vector2(-.05, -.05), Vector2(.05, -.05), Vector2(.035, .07), Vector2(-.035, .07)]
	var tm: String = o.get("trim", "ashlar")
	if rose:
		for i in 12:
			var a := TAU * i / 12
			K.sweep(PackedVector3Array([Vector3(cos(a) * w * .11, h * .5 + sin(a) * w * .11, 0), Vector3(cos(a) * w * .48, h * .5 + sin(a) * w * .48, 0)]), pr, Vector3.BACK, tm, true)
		for r in [.11, .275, .49]:
			var c := PackedVector3Array()
			for i in 33:
				c.append(Vector3(cos(TAU * i / 32) * w * r, h * .5 + sin(TAU * i / 32) * w * r, 0))
			K.sweep(c, pr, Vector3.BACK, tm, true)
	else:
		var n := maxi(int(round(w / 1.1)), 1)
		for i in range(1, n):
			var x := -w * .5 + w * i / n
			K.sweep(PackedVector3Array([Vector3(x, 0, 0), Vector3(x, h * .80, 0)]), pr, Vector3.BACK, tm, true)
		for y in [h * .33, h * .62]:
			K.sweep(PackedVector3Array([Vector3(-w * .5, y, 0), Vector3(w * .5, y, 0)]), pr, Vector3.BACK, tm, true)
	K.pop()
	K.solid = ss
	if o.get("light", 0.0) > 0:
		var c: Vector3 = p + Vector3.UP * h * .55
		var lc: Color = o.get("lc", (col[0] as Color).lerp(col[2], .35).lightened(.25))
		spot(c + b * Vector3(0, h * .25, -1.2), c + b * Vector3(0, -h * .8, h * 1.0), lc, o.light, o.get("range", h * 2.6), o.get("ang", rad_to_deg(atan(w * .5 / 1.0)) * .5), {fog = o.get("fog", 5.0), shadow = o.get("shadow", false), far = o.get("far", 50.0), spec = minf(.1, 3.0 / o.light)})
func chain(p: Vector3, l: float) -> void:
	var n := int(l / .125)
	for i in n:
		inst("link", Transform3D(Basis(Vector3.UP, PI * .5 * (i % 2) + .2), p + Vector3.DOWN * (.07 + i * .125)))
## something wrapped, hung from a chain, that used to be somebody
func cocoon(p: Vector3, l := 1.4, s := 1.0) -> void:
	chain(p, l)
	var ss := K.solid
	K.solid = false
	K.blob(p + Vector3.DOWN * (l + .95 * s), Vector3(.30, 1.0, .27) * s, "flesh", .22, 14)
	K.blob(p + Vector3.DOWN * (l + 1.75 * s) + Vector3(.04, 0, .06), Vector3(.17, .22, .19) * s, "bonewall", .15, 10)
	K.solid = ss
func pews(x: float, z0: float, z1: float, n: int, ry := 0.0, w := 3.0, broken := .25) -> void:
	for i in n:
		var z := lerpf(z0, z1, (i + .5) / n)
		var bad := randf() < broken
		K.push(Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(ry) + (randf_range(-.3, .3) if bad else randf_range(-.02, .02)), 0)), Vector3(x, 0, z)))
		K.box(Vector3(0, .44, 0), Vector3(w, .06, .40), "oak", .012)
		K.box(Vector3(0, .80, .22), Vector3(w, .62, .05), "oak", .012)
		K.box(Vector3(0, 1.12, .22), Vector3(w + .04, .06, .11), "oak", .015)
		for s in [-1.0, 1.0]:
			K.box(Vector3(s * w * .5, .52, .04), Vector3(.08, 1.04, .52), "oak", .02)
			K.lathe(Vector3(s * w * .5, 1.04, .22), [Vector2(.05, 0), Vector2(.02, .04), Vector2(.05, .09), Vector2(.03, .15), Vector2(0, .18)], 8, "oak")
		K.pop()
		if i % 2 == 0:
			covers.append(Vector3(x, 0, z))
func rubble(p: Vector3, r := 1.4, n := 9, m := "stone2") -> void:
	for i in n:
		var a := randf() * TAU
		var d := r * sqrt(randf())
		var s := randf_range(.12, .46) * (1.25 - d / r * .6)
		K.push(Transform3D(Basis.from_euler(Vector3(randf() * .7, randf() * TAU, randf() * .7)), p + Vector3(cos(a) * d, s * .3, sin(a) * d)))
		K.box(Vector3.ZERO, Vector3(s * 1.4, s * .85, s), m, .04)
		K.pop()
func arcade(a: Vector3, b: Vector3, n: int, h: float, m := "ashlar", wm := "stone2") -> void:
	var ops := []
	var L := a.distance_to(b)
	for i in n:
		ops.append({x = L * (i + .5) / n, w = L / n - .62, h = h * .80})
	K.wall(a, b, h, .55, ops, wm, m)
func altar(p: Vector3, ry := 0.0, m := "ashlar", cloth := true) -> void:
	K.push(Transform3D(Basis(Vector3.UP, deg_to_rad(ry)), p))
	K.box(Vector3(0, .12, 0), Vector3(3.0, .24, 1.7), m, .03)
	K.box(Vector3(0, .62, 0), Vector3(2.1, .78, .86), m, .03)
	K.box(Vector3(0, 1.06, 0), Vector3(2.4, .12, 1.06), m, .03)
	if cloth:
		K.solid = false
		K.box(Vector3(0, 1.125, 0), Vector3(.9, .015, 1.09), "velvet", .004)
		K.box(Vector3(0, .82, .545), Vector3(.9, .62, .02), "velvet", .004)
		K.solid = true
	K.pop()
func tomb(p: Vector3, ry := 0.0, m := "ashlar") -> void:
	K.push(Transform3D(Basis(Vector3.UP, deg_to_rad(ry)), p))
	K.box(Vector3(0, .36, 0), Vector3(1.05, .72, 2.2), m, .03)
	K.box(Vector3(0, .80, 0), Vector3(1.22, .16, 2.4), m, .05)
	K.solid = false
	K.blob(Vector3(0, .95, .1), Vector3(.25, .15, .75), m, .06, 14)
	K.blob(Vector3(0, 1.0, -.82), Vector3(.12, .13, .15), m, .04, 12)
	K.solid = true
	K.pop()
	covers.append(p)
## a hand wheel on a wall. cb runs when it has been turned; the turned state is remembered under key
func valve(p: Vector3, ry: float, key: String, label: String, cb: Callable, spin := 3.2) -> Node3D:
	var w := piece(func(q):
		q.push(Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0, -.24)))
		q.lathe(Vector3.ZERO, [Vector2(.30, 0), Vector2(.30, .03), Vector2(.09, .05), Vector2(.06, .32), Vector2(0, .32)], 12, "iron")
		q.pop()
		var c := PackedVector3Array()
		for i in 25:
			c.append(Vector3(cos(TAU * i / 24) * .42, sin(TAU * i / 24) * .42, .02))
		var sq := [Vector2(-.028, -.028), Vector2(.028, -.028), Vector2(.028, .028), Vector2(-.028, .028)]
		q.sweep(c, sq, Vector3.BACK, "rust", true)
		for i in 5:
			var a := TAU * i / 5
			q.sweep(PackedVector3Array([Vector3.ZERO, Vector3(cos(a) * .42, sin(a) * .42, .02)]), sq, Vector3.BACK, "rust", true)
	, p, false)
	w.rotation.y = deg_to_rad(ry)
	light(p + w.basis * Vector3(0, .7, .55), Color(1, .5, .22), 2.0, 4.5, {flick = .1})
	if has(key):
		return w
	use(p, label, func():
		mark(key)
		S.at("valve", p, 2, 30)
		create_tween().tween_property(w, "rotation:z", TAU * 2, spin).set_trans(Tween.TRANS_SINE)
		G.player.shake(.3)
		await G.wait(spin * .8)
		cb.call()
	, {r = 2.6})
	return w
## remembered without a candle: for places that have none
func ckpt(sid: String, p: Vector3, yaw: float) -> void:
	starts[sid] = [p, yaw]
	if G.run.cp == sid:
		return
	mark("sh_" + sid)
	G.run.cp = sid
	G.run.notoday = true
	G.run.hp = maxf(G.run.hp, G.max_hp() * .5)
	G.save_run()
	UI.note("REMEMBERED", "")
## the tall one, seen and not fought: stands at a, drifts to b, reaches, and goes out like a lamp
func apparition(a: Vector3, b: Vector3, hold := 4.0, sc := .82) -> void:
	var ry := rad_to_deg(atan2(-(b - a).x, -(b - a).z)) + 180.0
	var f := npc("fathom", a, ry, "levitate-idle", sc)
	var dv := (b - a).normalized()
	var l := light(a + Vector3.UP * 1.9 + dv * .9, Color(.55, .85, 1), 0.0, 10, {fog = 7, shadow = true})
	create_tween().tween_property(l, "light_energy", 6.0, 1.4)
	S.at("fathom_alert", a + Vector3.UP * 1.5, 2, 45)
	S.at("rope_drag", a, 2, 30)
	lamp_gutter = 1.6
	await G.wait(1.4)
	if not is_instance_valid(f.root):
		return
	create_tween().tween_property(f.root, "position", b, 3.6).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(l, "position", b + Vector3.UP * 1.9 + dv * .9, 3.6).set_trans(Tween.TRANS_SINE)
	await G.wait(3.8)
	S.at("fathom_reach", b + Vector3.UP * 1.5, 2, 40)
	await G.wait(hold)
	if not is_instance_valid(f.root):
		return
	lamp_gutter = .8
	create_tween().tween_property(l, "light_energy", 0.0, .5)
	await G.wait(.45)
	if is_instance_valid(f.root):
		f.root.queue_free()
## a leak: steam forced out along dv
func steam(p: Vector3, dv := Vector3.UP, s := 1.0, c := Color(.8, .75, .7, .10)) -> void:
	var g := GPUParticles3D.new()
	g.amount = 14
	g.lifetime = 2.6
	g.preprocess = 2.6
	var m := ParticleProcessMaterial.new()
	m.direction = dv
	m.spread = 12
	m.initial_velocity_min = 1.2 * s
	m.initial_velocity_max = 2.2 * s
	m.gravity = Vector3(0, .5, 0)
	m.damping_min = .5
	m.damping_max = .9
	m.scale_min = .5 * s
	m.scale_max = 1.1 * s
	m.angle_min = 0
	m.angle_max = 360
	var cv := Curve.new()
	cv.add_point(Vector2(0, .25))
	cv.add_point(Vector2(1, 1))
	var ct := CurveTexture.new()
	ct.curve = cv
	m.scale_curve = ct
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0, .15, 1])
	gr.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var gt := GradientTexture1D.new()
	gt.gradient = gr
	m.color_ramp = gt
	g.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 1.6
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.albedo_texture = load("res://assets/fx/smoke%d.png" % (randi() % 4))
	mt.albedo_color = c
	mt.vertex_color_use_as_albedo = true
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mt.proximity_fade_enabled = true
	mt.proximity_fade_distance = .7
	q.material = mt
	g.draw_pass_1 = q
	g.position = p
	g.visibility_aabb = AABB(Vector3.ONE * -5 * s, Vector3.ONE * 10 * s)
	add_child(g)
var skyn: MeshInstance3D
func sky(sun: Vector3, mode := 0.0, power := 1.0) -> ShaderMaterial:
	skyn = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 380
	sm.height = 760
	sm.radial_segments = 32
	sm.rings = 16
	skyn.mesh = sm
	var mt := ShaderMaterial.new()
	mt.shader = M.sh("sky")
	mt.set_shader_parameter("sun", sun)
	mt.set_shader_parameter("mode", mode)
	mt.set_shader_parameter("power", power)
	mt.render_priority = -100
	skyn.material_override = mt
	skyn.cast_shadow = 0
	skyn.extra_cull_margin = 16000
	skyn.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(skyn)
	return mt
## answered prayers, coming down: slow burning sheets of paper
func letters(p: Vector3, s: Vector3, n := 60) -> void:
	var g := GPUParticles3D.new()
	g.amount = n
	g.lifetime = 16
	g.preprocess = 16
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(s.x * .5, s.y * .45, s.z * .5)
	m.gravity = Vector3(0, -.05, 0)
	m.initial_velocity_min = .05
	m.initial_velocity_max = .3
	m.direction = Vector3(0, -1, 0)
	m.spread = 60
	m.turbulence_enabled = true
	m.turbulence_noise_strength = .8
	m.turbulence_noise_scale = 4
	m.particle_flag_rotate_y = true
	m.angle_min = -180
	m.angle_max = 180
	m.angular_velocity_min = -60
	m.angular_velocity_max = 60
	m.scale_min = .6
	m.scale_max = 1.3
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0, .1, .6, .85, 1])
	gr.colors = PackedColorArray([Color(1, .8, .6, 0), Color(.9, .75, .6, 1), Color(1.0, .6, .3, 1), Color(1.0, .25, .05, 1), Color(.1, .02, 0, 0)])
	var gt := GradientTexture1D.new()
	gt.gradient = gr
	m.color_ramp = gt
	g.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(.13, .18)
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mt.albedo_texture = M.tex("res://assets/tex/paper.jpg")
	mt.vertex_color_use_as_albedo = true
	mt.emission_enabled = true
	mt.emission = Color(1, .35, .08)
	mt.emission_texture = M.tex("res://assets/tex/paper.jpg")
	mt.emission_energy_multiplier = .55
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.material = mt
	g.draw_pass_1 = q
	g.position = p
	g.visibility_aabb = AABB(-s * .5 - Vector3.ONE, s + Vector3.ONE * 2)
	add_child(g)
func rain(p: Vector3, s: Vector3, n := 900, c := Color(.6, .7, .8, .22)) -> void:
	var g := GPUParticles3D.new()
	g.amount = n
	g.lifetime = s.y / 13.0
	g.preprocess = 1.0
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(s.x * .5, .5, s.z * .5)
	m.direction = Vector3(.06, -1, .03)
	m.spread = 1.0
	m.initial_velocity_min = 12.0
	m.initial_velocity_max = 14.0
	m.gravity = Vector3.ZERO
	g.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(.008, .42)
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.albedo_color = c
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.material = mt
	g.draw_pass_1 = q
	g.position = p + Vector3.UP * s.y * .5
	g.visibility_aabb = AABB(Vector3(-s.x * .5, -s.y, -s.z * .5), s)
	add_child(g)
## one of the three things hell gives him
func power(k: String) -> void:
	if k in G.run.powers:
		return
	G.run.powers.append(k)
	var t: Array = {tether = ["THE TETHER", "The rope he hanged his guilt on. It will bring you things"], caul = ["THE CAUL", "Born with it. It drinks what is meant for you, and gives it back"], keening = ["THE KEENING", "The sound you made at the funeral. Walls remember it"]}[k]
	S.ui("weapon_get")
	S.play("tether" if k == "tether" else ("caul_in" if k == "caul" else "keening"), -4)
	UI.unreal = 1.0
	UI.banner(t[0], t[1])
	await G.wait(1.2)
	var n := {tether = "drag the living to you, or yourself to a red ring", caul = "stand in it. Let them shoot", keening = "stagger everything near. Cracked walls will not survive it"}
	teach(UI.keycap(k) + "  " + n[k], func(): return G.player.cds[k] > 0, 14)
## a line of teaching that stays until the thing has been done
func teach(s: String, done_: Callable, tmax := 16.0) -> void:
	UI.hint_txt = s
	var t0 := 0.0
	while t0 < tmax and not done_.call() and not done and UI.hint_txt == s:
		await get_tree().create_timer(.15).timeout
		t0 += .15
	if UI.hint_txt == s:
		UI.hint_txt = ""

# ------------------------------------------------------------------ water
func water(x0: float, z0: float, x1: float, z1: float, y: float, kind := "dread", o := {}) -> Dictionary:
	var m := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(x1 - x0, z1 - z0)
	p.subdivide_width = clampi(int((x1 - x0) * 1.2), 1, 90)
	p.subdivide_depth = clampi(int((z1 - z0) * 1.2), 1, 90)
	m.mesh = p
	var mt := M.water(kind)
	m.material_override = mt
	m.position = Vector3((x0 + x1) * .5, y, (z0 + z1) * .5)
	m.cast_shadow = 0
	add_child(m)
	var rp := []
	rp.resize(8)
	rp.fill(Vector4.ZERO)
	var w := {x0 = x0, z0 = z0, x1 = x1, z1 = z1, y = y, kind = kind, safe = o.get("safe", false), bot = o.get("bot", y - 30.0), mesh = m, mat = mt, rp = rp, ri = 0}
	waters.append(w)
	if kind == "lava":
		light(Vector3((x0 + x1) * .5, y + 1.2, (z0 + z1) * .5), Color(1, .3, .06), 3.0, maxf(x1 - x0, z1 - z0) * .8 + 4, {flick = .08, fog = 1.0})
	return w
func set_water(w: Dictionary, y: float, time := 0.0) -> void:
	if time <= 0:
		w.y = y
		w.mesh.position.y = y
	else:
		create_tween().tween_method(func(v): w.y = v; w.mesh.position.y = v, w.y, y, time)
func water_at(p: Vector3) -> Dictionary:
	for w in waters:
		if p.x > w.x0 and p.x < w.x1 and p.z > w.z0 and p.z < w.z1 and p.y < w.y + .6 and p.y > w.bot:
			return w
	return {}
func ripple(p: Vector3, s := 1.0) -> void:
	var w := water_at(p)
	if w.is_empty():
		return
	w.rp[w.ri % 8] = Vector4(p.x, p.z, fmod(G.t, 3600.0), s)
	w.ri += 1
	w.mat.set_shader_parameter("ripples", w.rp)

# ------------------------------------------------------------------ interaction
func use(p, text, cb: Callable, o := {}) -> Dictionary:
	var i := {on = true, node = p if p is Node3D else null, off = o.get("off", Vector3.ZERO) if p is Node3D else p, r = o.get("r", 2.3), text = text, cb = cb, once = o.get("once", true), lamp = o.get("lamp", false)}
	interacts.append(i)
	return i
## box volume; cb runs when the player enters. Remembered across deaths once a shrine has been passed.
func trig(p: Vector3, s: Vector3, cb: Callable, o := {}) -> Dictionary:
	tc += 1
	var k: String = o.get("id", "t%d" % tc)
	var q := {p = p, s = s * .5, cb = cb, once = o.get("once", true), id = k, on = not (o.get("once", true) and has(k)), inn = false}
	trigs.append(q)
	return q
func say(p: Vector3, s: Vector3, ids, o := {}) -> void:
	trig(p, s, func(): S.say(ids, o))
# votive rack: lights as he comes near, and remembers him
func shrine(sid: String, p: Vector3, ry := 0.0, o := {}) -> void:
	starts[sid] = [p + Basis(Vector3.UP, deg_to_rad(ry)) * Vector3(0, .05, 1.5), ry + 180.0]
	var b := Basis(Vector3.UP, deg_to_rad(ry))
	K.push(Transform3D(b, p))
	K.solid = false
	for i in 3:
		K.box(Vector3(0, .62 + i * .20, -.20 * i + .1), Vector3(1.1, .035, .18), "iron", .01)
	for x in [-.52, .52]:
		K.sweep(PackedVector3Array([Vector3(x, 0, .22), Vector3(x, .60, .14), Vector3(x, 1.25, -.36), Vector3(x, 1.4, -.38)]), [Vector2(-.018, -.018), Vector2(.018, -.018), Vector2(.018, .018), Vector2(-.018, .018)], Vector3.RIGHT, "iron", true)
	K.solid = true
	K.pop()
	var lit: bool = G.run.cp == sid or has("sh_" + sid)
	var holder := Node3D.new()
	add_child(holder)
	holder.transform = Transform3D(b, p)
	var fls := []
	for i in 3:
		for j in 7:
			var q := Vector3(-.45 + j * .15, .64 + i * .20, -.20 * i + .1)
			var h := randf_range(.05, .13)
			inst("wax", Transform3D(Basis.IDENTITY.scaled(Vector3(1, h / .14, 1)), holder.transform * q))
			var m := MeshInstance3D.new()
			m.mesh = _mm_mesh("flame")[0]
			m.material_override = _mm_mesh("flame")[1]
			m.cast_shadow = 0
			m.position = q + Vector3.UP * h
			m.visible = lit
			holder.add_child(m)
			fls.append(m)
	var l := light(p + b * Vector3(0, 1.35, .3), Color(1, .58, .24), 1.7 if lit else 0.0, 7.5, {fog = 1.2})
	navbox(Transform3D(b, p), Vector3(-.55, 0, -.4), Vector3(.55, 1.3, .25))
	block(p + b * Vector3(0, .6, -.1), Vector3(1.1, 1.2, .5)).rotation.y = deg_to_rad(ry)
	if lit:
		fl.append([l, 1.7, .12, randf() * 99])
	trig(p + b * Vector3(0, 1, 1.3), o.get("size", Vector3(5, 3, 5)), _shrine.bind(sid, p, lit, fls, l), {id = "cp_" + sid})
func _shrine(sid: String, p: Vector3, lit: bool, fls: Array, l: OmniLight3D) -> void:
	if G.run.cp == sid:
		return
	mark("sh_" + sid)
	G.run.cp = sid
	G.run.notoday = true
	G.run.hp = maxf(G.run.hp, G.max_hp() * .5)
	G.add_dread(-20)
	G.save_run()
	S.at("shrine", p, 0, 30)
	UI.note("THE CANDLES KNOW YOU", "Remembered")
	if lit:
		return
	create_tween().tween_property(l, "light_energy", 1.7, 1.2)
	for f in fls:
		f.visible = true
		await get_tree().create_timer(.05).timeout
func note(nid: String, p: Vector3, ry := 0.0, wall := false) -> void:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(.22, .30)
	m.mesh = q
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = M.tex("res://assets/tex/paper.jpg")
	mt.albedo_color = Color(.9, .84, .72)
	mt.roughness = .9
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	mt.emission_enabled = true
	mt.emission = Color(.30, .25, .18)
	mt.emission_energy_multiplier = .22
	m.material_override = mt
	add_child(m)
	m.position = p
	m.rotation = Vector3(0 if wall else -PI / 2 + .02, deg_to_rad(ry), 0)
	m.cast_shadow = 0
	_glint(m, Color(1, .86, .6), .5)
	use(p, func(): return "Read  [i]%s[/i]" % Data.L[nid][0], func(): G.add_lore(nid); S.play("paper", -6), {once = false, r = 2.2})
func tape(i: int, p: Vector3, ry := 0.0) -> void:
	var c := prop("cassette_player", p + Vector3.UP * .11, ry, 1.0, {col = false})
	_glint(c, Color(1, .4, .2), .6)
	use(p + Vector3.UP * .1, "Play Captain Hale's tape", func(): S.play("tape_click", -4); S.say("tp%d" % i, {gap = .6}); G.give("insight", 1); if i == 6: G.study("fathom", .2))
func toy(i: int, p: Vector3, ry := 0.0) -> void:
	if i in G.run.toys:
		return
	var n: Node3D
	if i == 0:
		n = prop("rubber_duck_toy", p, ry, .55, {col = false})
	elif i == 1:
		n = prop("carved_wooden_elephant", p, ry, 1.6, {col = false})
	else:
		var c := Color.from_hsv(fmod(i * .137, 1.0), .55, .55)
		n = piece(func(k): k.lathe(Vector3.ZERO, [[Vector2(.05, 0), Vector2(.07, .04), Vector2(.02, .11), Vector2(0, .12)], [Vector2(.045, 0), Vector2(.05, .05), Vector2(.03, .09), Vector2(.035, .13), Vector2(0, .15)], [Vector2(.02, 0), Vector2(.07, .03), Vector2(.07, .05), Vector2(.015, .09), Vector2(0, .14)]][i % 3], 12, "leather", false), p, false)
		for m in n.find_children("*", "MeshInstance3D", true, false):
			m.material_override = M.plain(c, .45)
	_glint(n, Color(.7, .85, 1), .9)
	S.loop3("musicbox_far", n, -13, 7)
	use(n, "Pick up  [i]%s[/i]" % Data.TOYS[i], func(): G.add_toy(i); G.add_dread(-15); n.queue_free(), {off = Vector3.UP * .06})
func _glint(n: Node3D, c: Color, s := 1.0) -> void:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * .22 * s
	m.mesh = q
	var mt := Fx.pmat("spark" if false else "dot", true, false, false, .05).duplicate()
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mt.albedo_color = Color(c, .22)
	m.material_override = mt
	m.cast_shadow = 0
	m.top_level = false
	n.add_child(m)
	m.global_position = n.global_position + Vector3.UP * .05
	m.visibility_range_end = 14
	m.set_meta("gl", c)
	fade_l.append(m)
## kinds: iron bone ichor relic tincture bomb tallow insight, a weapon id (ammo), or "gun:<id>"
func pick(kind: String, p: Vector3, n := 1, o := {}) -> void:
	var k := ""
	if not o.get("loose", false):
		pc += 1
		k = "p%d" % pc
		if has(k):
			return
	var r := Node3D.new()
	add_child(r)
	r.position = p
	var c := Color(1, .8, .5)
	var spin := false
	var gun := kind.begins_with("gun:")
	match kind:
		"ichor":
			_vial(r, Color(1, .12, .04))
			c = Color(1, .2, .08)
		"tincture":
			_vial(r, Color(.25, 1, .35))
			c = Color(.3, 1, .4)
		"tallow":
			_wax(r)
			c = Color(1, .8, .4)
		"relic":
			_reliq(r)
			c = Color(1, .75, .25)
		"bone":
			_part(r, "bones", "femur")
		"iron":
			_child(r, "ornate_medieval_dagger", Vector3(0, .02, 0), Vector3(PI / 2, randf() * 6, 0), .8)
		"bomb":
			_part(r, "bomb", "")
		"shotgun":
			for i in 3:
				_part(r, "casings", "shell", Vector3((i - 1) * .05, .02, 0), 1.6)
		"revolver":
			for i in 3:
				_part(r, "casings", "big", Vector3((i - 1) * .04, .02, 0), 1.8)
		"censer":
			_part(r, "casings", "grenade", Vector3(0, .04, 0), 1.6)
		"harpoon":
			_part(r, "harpoon", "spear", Vector3(0, .03, 0))
		"vigil":
			_child(r, "vintage_oil_lamp", Vector3.ZERO, Vector3.ZERO, .45)
		"choir":
			_vial(r, Color(.5, .7, 1))
			c = Color(.5, .7, 1)
		"insight":
			_vial(r, Color(.8, .8, 1))
			c = Color(.8, .85, 1)
		_:
			if gun:
				spin = o.get("spin", true)
				var w := kind.substr(4)
				if w == "pistol":
					_child(r, "service_pistol", Vector3.ZERO, Vector3(0, 0, PI / 2 if not spin else 0.0), 1.0, "_a")
				else:
					_part(r, w, "", Vector3.ZERO, 1.0, ["hell"])
			else:
				_child(r, "ammo_box", Vector3.ZERO, Vector3(0, randf() * 6, 0), .8)
	_glint(r, c, 1.1 if not gun else 2.0)
	if gun:
		light(p + Vector3.UP * .4, Color(1, .8, .55), 1.4, 4, {parent = r, flick = .05}).position = Vector3.UP * .5
	var q := {n = r, kind = kind, amt = n, k = k, spin = spin, y = p.y, cb = o.get("cb", Callable())}
	picks.append(q)
	if gun:
		use(r, "Take the " + Data.W[kind.substr(4)].name, func(): _take(q), {r = 2.4, off = Vector3.UP * .1})
func _vial(r: Node3D, c: Color) -> void:
	var n := Node3D.new()
	r.add_child(n)
	var k := Kit.new(n)
	k.solid = false
	k.lathe(Vector3.ZERO, [Vector2(0, 0), Vector2(.03, 0), Vector2(.036, .02), Vector2(.036, .07), Vector2(.014, .10), Vector2(.014, .13), Vector2(.02, .135), Vector2(.0, .14)], 10, "leather")
	k.commit(n)
	for m in n.get_children():
		m.material_override = _vm(c)
func _vm(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c * .35
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 1.4
	m.roughness = .08
	m.metallic_specular = .8
	return m
func _wax(r: Node3D) -> void:
	for i in 4:
		var m := MeshInstance3D.new()
		var w := _mm_mesh("wax")
		m.mesh = w[0]
		m.material_override = w[1]
		m.position = Vector3((i % 2) * .07 - .035, 0, (i / 2) * .07 - .035)
		m.scale = Vector3(1, randf_range(.6, 1.4), 1)
		r.add_child(m)
func _reliq(r: Node3D) -> void:
	var n := Node3D.new()
	r.add_child(n)
	var k := Kit.new(n)
	k.solid = false
	k.lathe(Vector3.ZERO, [Vector2(.07, 0), Vector2(.075, .015), Vector2(.03, .03), Vector2(.02, .07), Vector2(.05, .09), Vector2(.055, .16), Vector2(.03, .19), Vector2(.012, .22), Vector2(.018, .24), Vector2(0, .26)], 8, "gold")
	k.commit(n)
func _part(r: Node3D, file: String, part: String, p := Vector3.ZERO, s := 1.0, hide := []) -> void:
	var path := "res://assets/weapons/%s.glb" % file
	if not ResourceLoader.exists(path):
		return
	var n: Node3D = load(path).instantiate()
	r.add_child(n)
	n.scale = Vector3.ONE * s
	var v := M.view(file)
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = v.get_shader_parameter("t_col")
	sm.normal_enabled = true
	sm.normal_texture = v.get_shader_parameter("t_nor")
	var om = v.get_shader_parameter("t_orm")
	sm.roughness = 1
	sm.roughness_texture = om
	sm.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	sm.metallic = 1
	sm.metallic_texture = om
	sm.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	var ctr := Vector3.ZERO
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var nm: String = m.name.to_lower().trim_suffix("_")
		m.material_override = sm
		if (part and nm != part) or nm in hide:
			m.visible = false
		elif part:
			ctr = m.mesh.get_aabb().get_center()
	n.position = p - ctr * s
func _child(r: Node3D, n: String, p: Vector3, rot: Vector3, s: float, only := "") -> void:
	var c: Node3D = _tmpl(n).duplicate()
	r.add_child(c)
	c.position = p
	c.rotation = rot
	c.scale = Vector3.ONE * s
	if only:
		for m in c.find_children("*", "MeshInstance3D", true, false):
			m.visible = m.name.to_lower().ends_with(only) or m.name.contains("loaded")
func _take(q: Dictionary) -> void:
	var k: String = q.kind
	var nm := ""
	if k.begins_with("gun:"):
		G.give_weapon(k.substr(4))
	elif Data.W.has(k):
		var g := G.give_ammo(k, q.amt)
		if g <= 0 and k in G.run.weapons:
			return
		nm = Data.W[k].ammo
		S.play("pick_ammo", -4)
		UI.note("+%d  %s" % [q.amt, nm.to_upper()])
	elif k == "tallow":
		if G.run.tallow > 88:
			return
		G.run.tallow = 100.0
		S.play("pick_item", -4)
		UI.note("TALLOW", "The lamp is full")
	else:
		G.give(k, q.amt)
		S.play("pick_item" if k != "relic" else "musicbox_ding", -4)
		UI.note("+%d  %s" % [q.amt, {iron = "IRON", bone = "BONE", ichor = "ICHOR", relic = "RELIQUARY", tincture = "TINCTURE", bomb = "CENSER BOMB", insight = "INSIGHT"}.get(k, k.to_upper())])
	if q.k:
		mark(q.k)
	for i in picks.size():
		if is_same(picks[i], q):
			picks.remove_at(i)
			break
	if is_instance_valid(q.n):
		q.n.queue_free()
	if q.cb.is_valid():
		q.cb.call()
# ammunition for what he is short of
func drop(p: Vector3, _e) -> void:
	if randf() > .30 * G.diff().drops:
		return
	var best := ""
	var bv := 9.0
	for w in G.run.weapons:
		var v: float = float(G.run.ammo.get(w, 0)) / G.ammo_max(w) + randf() * .5
		if v < bv:
			bv = v
			best = w
	if G.run.hp < G.max_hp() * .4 and G.run.tincture < 2 and randf() < .35:
		pick("tincture", _down(p), 1, {loose = true})
	elif best:
		pick(best, _down(p), maxi(int(Data.W[best].mag * randf_range(.4, .8)), 1) if Data.W[best].mag > 1 else 2, {loose = true})
func drop_ammo(p: Vector3, w: String, n: int) -> void:
	if randf() < .55 and w in G.run.weapons:
		pick(w, _down(p), n, {loose = true})
func _down(p: Vector3) -> Vector3:
	var h := G.ray(p + Vector3.UP * .4, p + Vector3.DOWN * 6, 1)
	return h.position + Vector3.UP * .03 if h else p

# ------------------------------------------------------------------ things that hide from the dark
func text(s: String, p: Vector3, ry := 0.0, size := .28, col := Color(1, .30, .12), always := false) -> void:
	var l := Label3D.new()
	l.text = s
	l.font = load("res://assets/fonts/RockSalt-Regular.ttf") if ResourceLoader.exists("res://assets/fonts/RockSalt-Regular.ttf") else UI.hand
	l.font_size = 96
	l.pixel_size = size / 96.0
	l.modulate = Color(col, 0.0 if not always else .85)
	l.outline_size = 0
	l.position = p
	l.rotation.y = deg_to_rad(ry)
	l.shaded = always
	l.double_sided = false
	l.alpha_cut = Label3D.ALPHA_CUT_DISABLED
	add_child(l)
	if not always:
		texts.append([l, col])
## a wall that only the focused lantern can burn away. ry = facing
func veil(p: Vector3, ry: float, w: float, h: float, m := "stone", cb := Callable()) -> void:
	vc += 1
	var k := "v%d" % vc
	secrets += 1
	if has(k):
		return
	var n := piece(func(q): q.box(Vector3(0, h * .5, 0), Vector3(w, h, .5), m, .01), p)
	n.rotation.y = deg_to_rad(ry)
	veils.append({n = n, k = k, v = 0.0, p = p + Vector3.UP * h * .5, h = h, w = w, cb = cb, said = false, i = veils.size()})
func keenwall(p: Vector3, ry: float, w: float, h: float, m := "rock", cb := Callable()) -> void:
	vc += 1
	var k := "v%d" % vc
	secrets += 1
	if has(k):
		return
	var n: Node3D = load("res://scripts/keenwall.gd").new()
	add_child(n)
	n.position = p
	n.rotation.y = deg_to_rad(ry)
	n.make(w, h, m)
	n.done.connect(func(): mark(k); G.give("insight", 1); if cb.is_valid(): cb.call())
func anchor(p: Vector3) -> void:
	anchors.append(p)
	K.solid = false
	K.lathe(p + Vector3.UP * .06, [Vector2(.10, 0), Vector2(.12, .05), Vector2(.05, .12), Vector2(0, .12)], 8, "iron")
	K.solid = true
	var m := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = .10
	tm.outer_radius = .14
	m.mesh = tm
	m.material_override = M.glow(Color(1, .12, .05), 2.2)
	m.position = p + Vector3.DOWN * .08
	m.rotation = Vector3(PI / 2, randf(), 0)
	m.cast_shadow = 0
	add_child(m)
	light(p + Vector3.DOWN * .3, Color(1, .12, .05), .7, 3.5)

# ------------------------------------------------------------------ doors
func door(p: Vector3, ry := 0.0, kind := "castle", o := {}) -> Door:
	dc += 1
	var d := Door.new()
	d.L = self
	d.key = "d%d" % dc
	add_child(d)
	d.position = p
	d.rotation.y = deg_to_rad(ry)
	d.make(kind, o)
	doors.append(d)
	return d
func exit(p: Vector3, s: Vector3, cb := Callable()) -> void:
	trig(p, s, leave if not cb.is_valid() else cb, {once = false, id = "exit%d" % tc})
func leave(time := 1.6) -> void:
	if done:
		return
	done = true
	UI.do_fade(1, time)
	G.player.locked = true
	S.music("", 0, 2.0)
	await get_tree().create_timer(time + .2).timeout
	G.main.next()

# ------------------------------------------------------------------ enemies
func spawn(k: String, p: Vector3, o := {}) -> Enemy:
	var e := Foes.make(k, o)
	e.position = p + Vector3.UP * .05
	e.rotation.y = deg_to_rad(o.get("ry", randf() * 360.0))
	add_child(e)
	if o.get("alert", false):
		e.alert = 1.0
		e.state = "chase"
		e.last = G.player.global_position if G.player else p
		e.see_t = 0
	match o.get("fx", ""):
		"mist":
			Fx.burst("smoke", p + Vector3.UP, Vector3.UP, 1, 1.3)
			S.at("spawn_mist", p, 2, 40)
			if e.mesh:
				e.mesh.set_instance_shader_parameter("dissolve", 1.0)
				e.create_tween().tween_method(func(v): if is_instance_valid(e): e.mesh.set_instance_shader_parameter("dissolve", v), 1.0, 0.0, 1.1)
		"water":
			Fx.burst("splash", p + Vector3.UP * .4, Vector3.UP, 1, 2)
			S.at("surface", p, 2, 40)
			ripple(p, 2.5)
		"fire":
			Fx.burst("fireball", p + Vector3.UP, Vector3.UP, 1, .8)
			Fx.flash(p + Vector3.UP, Color(1, .4, .1), 10, 10, .4)
			S.at("fire_burst", p, 2, 40)
	return e
## o: waves [[ [kind,pos,opts], ... ], ...], doors to seal, done callback
func fight(k: String, o: Dictionary) -> void:
	if has("f_" + k) or fights.has(k):
		return
	var f := {k = k, o = o, w = -1, alive = [], t = 0.0, wait = o.get("wait", .6)}
	fights[k] = f
	fight_on = f
	for d in o.get("doors", []):
		d.seal(true)
	if o.has("track"):
		S.music(o.track, 2)
func _fights(d: float) -> void:
	for k in fights.keys():
		var f: Dictionary = fights[k]
		f.alive = f.alive.filter(func(e): return is_instance_valid(e) and not e.dead)
		for e in f.alive:
			_stray(e, d)
		f.wait -= d
		if f.wait > 0:
			continue
		var W: Array = f.o.waves
		if f.alive.size() <= f.o.get("left", 0 if f.w >= W.size() - 1 else 1):
			if f.w < W.size() - 1:
				f.w += 1
				f.wait = 1.0
				var wv: Array = W[f.w]
				var n := 0
				for e in wv:
					if G.diff().n < 1 and n > 2 and n % 4 == 3:
						n += 1
						continue
					var op: Dictionary = {alert = true, fx = "mist"}
					if e.size() > 2:
						op.merge(e[2], true)
					var x = e
					get_tree().create_timer(n * .35 + .05, false).timeout.connect(func(): if not done and fights.has(k): f.alive.append(spawn(x[0], x[1], op)))
					n += 1
				f.wait = n * .35 + 1.2
			elif f.alive.is_empty():
				fights.erase(k)
				fight_on = null
				mark("f_" + k)
				for q in f.o.get("doors", []):
					q.seal(false)
				if f.o.get("quiet", true):
					S.sting("sting_clear", -6)
				if f.o.has("done"):
					f.o.done.call()
				if randf() < .35:
					S.say("cb%d" % randi_range(2, 3))
## nothing in a sealed fight may sulk out of reach: if it has not seen him for a while, it comes to him
func _stray(e: Enemy, d: float) -> void:
	if e.boss or e.dormant or e.def.get("ai", "") == "lurk" or e.alert < 1:
		return
	var P: Vector3 = G.player.global_position
	var u: float = e.get_meta("unseen", 0.0) + d
	if e.seen or e.global_position.distance_to(P) < 5:
		u = 0
	e.set_meta("unseen", u)
	if u < 16:
		return
	e.set_meta("unseen", 6.0)
	var fly: bool = e.def.has("fly")
	for i in 10:
		var a := randf() * TAU
		var q := P + Vector3(cos(a), 0, sin(a)) * randf_range(7, 13)
		if fly:
			q.y += 3.0
			if not G.ray(G.player.eye(), q, 1).is_empty():
				continue
		else:
			q = navp(q)
			if absf(q.y - P.y) > 3 or q.distance_to(P) < 5.5 or not G.ray(q + Vector3.UP * .5, q + Vector3.UP * 1.9, 1).is_empty():
				continue
			var pt := NavigationServer3D.map_get_path(nav_map, q, P, true)
			if pt.is_empty() or pt[-1].distance_to(navp(P)) > 1.2:
				continue
			if i < 7 and G.sees(G.player.eye(), q + Vector3.UP * 1.4) and G.player.fwd().dot((q - P).normalized()) > .3:
				continue
		Fx.burst("mist", e.center(), Vector3.UP, 1.2, 1.4)
		e.global_position = q + Vector3.UP * .05
		e.velocity = Vector3.ZERO
		e.repath = 0
		e.wake(P)
		Fx.burst("mist", e.center(), Vector3.UP, 1.4, 1.6)
		return
func shout(src: Enemy, r: float, _k := "") -> void:
	for e in get_tree().get_nodes_in_group("enemy"):
		if e != src and e.alert < 1 and not e.sleeping and e.global_position.distance_to(src.global_position) < r:
			e.wake(src.last)
func noise(p: Vector3, r: float) -> void:
	for e in get_tree().get_nodes_in_group("enemy"):
		if e.global_position.distance_to(p) < r and (r > 20 or absf(e.global_position.y - p.y) < 4):
			e.hear(p, r)
func navp(p: Vector3) -> Vector3:
	return NavigationServer3D.map_get_closest_point(nav_map, p)
func away(p: Vector3, from: Vector3, d: float) -> Vector3:
	return navp(p + (p - from).normalized().rotated(Vector3.UP, randf_range(-.6, .6)) * d)
func cover_for(e: Enemy, P: Vector3):
	var best = null
	var bs := -9e9
	var others := get_tree().get_nodes_in_group("enemy")
	for c in covers:
		if absf(c.y - e.global_position.y) > 3:
			continue
		var dp: float = c.distance_to(P)
		if dp < 4.5 or dp > 26:
			continue
		var s := navp(c + (c - P).normalized() * 1.15)
		if s.distance_to(c) > 2.2:
			continue
		var de := e.global_position.distance_to(s)
		if de > 20:
			continue
		var sc := -de - absf(dp - 11) * .6 + randf() * 5
		for q in others:
			if q != e and (q.goal as Vector3).distance_to(s) < 1.6:
				sc -= 14
		if sc > bs:
			bs = sc
			best = s
	return best
func corpse(e: Enemy) -> void:
	corpses.append(e)
	if corpses.size() > [4, 8, 12, 18][G.quality()]:
		var o = corpses.pop_front()
		if is_instance_valid(o):
			var tw := create_tween()
			tw.tween_method(func(v): if is_instance_valid(o): o.mesh.set_instance_shader_parameter("dissolve", v), 0.0, 1.05, 2.0)
			tw.tween_callback(func(): if is_instance_valid(o): o.queue_free())
func boss_bar(e: Enemy) -> void:
	UI.boss(Data.B[e.kind].name.to_upper(), clampf(e.hp / e.maxhp, 0, 1) if is_instance_valid(e) and not e.dead else 0.0)

# ------------------------------------------------------------------ staging
func cine(on: bool) -> void:
	G.cinematic = on
	UI.bars(on)
	UI.show_hud(not on)
	if on:
		G.player.velocity = Vector3.ZERO
		G.player.arsenal.visible = false
	else:
		G.player.arsenal.visible = true
		G.player.cine_look = null
		if ccam:
			ccam.current = false
			G.player.cam.current = true
func shot(a: Vector3, la: Vector3, b: Vector3, lb: Vector3, time: float, fov := 55.0) -> void:
	if not ccam:
		ccam = Camera3D.new()
		ccam.near = .03
		ccam.far = 420
		add_child(ccam)
	ccam.fov = fov
	ccam.current = true
	var t0 := 0.0
	while t0 < time:
		var u := smoothstep(0, 1, t0 / time) * .7 + t0 / time * .3
		var p := a.lerp(b, u) + Vector3(sin(G.t * .7), sin(G.t * .93), 0) * .012
		ccam.look_at_from_position(p, la.lerp(lb, u))
		await get_tree().process_frame
		t0 += get_process_delta_time() * (6.0 if G.bot else 1.0)
		if skip_shot():
			break
func skip_shot() -> bool:
	return Input.is_action_just_pressed("jump")
func look(at, time := 0.0) -> void:
	G.player.cine_look = at
	if time > 0:
		await G.wait(time)
		G.player.cine_look = null
func knock3(p: Vector3, vol := 4.0) -> void:
	for i in 3:
		S.at("knock", p, vol, 70, .01)
		if i < 2:
			await get_tree().create_timer(.85).timeout

func _process(d: float) -> void:
	if skyn and G.player:
		skyn.global_position = get_viewport().get_camera_3d().global_position if get_viewport().get_camera_3d() else G.player.global_position
	t += d
	if not G.player or done:
		return
	var P: Vector3 = G.player.global_position
	var E: Vector3 = G.player.eye()
	lamp_gutter = move_toward(lamp_gutter, 0, d * .8)
	for q in fl:
		if not is_instance_valid(q[0]):
			continue
		var l: Light3D = q[0]
		if l.is_inside_tree() and l.global_position.distance_squared_to(P) < 1600:
			var s: float = q[3]
			var n := sin(G.t * 9.1 + s) * .5 + sin(G.t * 14.7 + s * 2.0) * .3 + sin(G.t * 27.3 + s * 3.0) * .2
			l.light_energy = q[1] * (1.0 + n * q[2] - lamp_gutter * randf() * .6)
	for q in trigs:
		if q.on:
			var v: Vector3 = (P + Vector3.UP * .8 - q.p).abs()
			var inside: bool = v.x < q.s.x and v.y < q.s.y + .8 and v.z < q.s.z
			if inside and not q.inn and not G.player.dead:
				q.inn = true
				if q.once:
					q.on = false
					mark(q.id)
				q.cb.call()
			elif not inside:
				q.inn = false
	for q in picks.duplicate():
		if not is_instance_valid(q.n):
			picks.erase(q)
		else:
			if q.spin:
				q.n.rotation.y += d * .7
				q.n.position.y = q.y + sin(G.t * 1.6) * .04
			if not q.kind.begins_with("gun:") and q.n.global_position.distance_to(P + Vector3.UP * .4) < 1.45:
				_take(q)
	for q in texts:
		var l2: Label3D = q[0]
		var a: float = clampf(G.player.lit(l2.global_position) * (.6 + G.player.focus), 0, 1)
		l2.modulate = Color(q[1] * (1.0 + a), lerpf(l2.modulate.a, a, 1 - exp(-5 * d)))
	for m in fade_l:
		if is_instance_valid(m) and m.visible:
			m.scale = Vector3.ONE * (.8 + .35 * sin(G.t * 2.6 + m.get_instance_id() % 7))
	for v in veils.duplicate():
		var L: float = G.player.lit(v.p) if v.p.distance_to(E) < 7 else 0.0
		if v.p.distance_to(E) < 5 and not v.said:
			v.said = true
			S.at("draught", v.p, 0, 9)
			if v.i == 0 and not G.flag("draught"):
				G.set_flag("draught")
				S.say("cb8")
		if L > .6 and G.player.focus > .5:
			v.v += d / 1.6
			if randf() < d * 14:
				Fx.burst("embers", v.p + v.n.global_basis * Vector3(randf_range(-.5, .5) * v.w, randf_range(-.5, .5) * v.h, .3), v.n.global_basis.z, .4)
			if v.v > 1:
				veils.erase(v)
				mark(v.k)
				S.at("veil_burn", v.p, 4, 40)
				Fx.burst("embers", v.p, Vector3.UP, 1, 1.5)
				Fx.burst("smoke", v.p, Vector3.UP, 1, 1.2)
				v.n.queue_free()
				G.give("insight", 1)
				UI.note("SECRET", "The wall was only a story it told")
				if v.cb.is_valid():
					v.cb.call()
	_fights(d)
	live(d)
	_tension(d)
func _tension(d: float) -> void:
	tens_t -= d
	if tens_t > 0:
		return
	tens_t = .5
	var s := 0
	for e in get_tree().get_nodes_in_group("enemy"):
		if e.alert >= 1 and not e.dormant and e.global_position.distance_to(G.player.global_position) < 40:
			s = 2
			break
		elif e.global_position.distance_to(G.player.global_position) < 18:
			s = maxi(s, 1)
	if fights.size():
		s = 2
	if is_instance_valid(fathom):
		s = maxi(s, 1)
	if s < tens:
		tens_t = 3.0
		tens -= 1
	else:
		tens = s
	S.tension(tens)
