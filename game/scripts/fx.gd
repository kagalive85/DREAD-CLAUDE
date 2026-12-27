extends Node
## Particles, decals, gore, light flashes, explosions. Everything is pooled.
var pools := {}
var decals := []
var di := 0
var debris := []
var root: Node
var gib_mesh := {}
const MAXD := [60, 110, 180, 260]
const T := "res://assets/fx/"

func reset(r: Node) -> void:
	root = r
	pools.clear()
	decals.clear()
	debris.clear()
	di = 0
func _curve(a: Array) -> CurveTexture:
	var c := Curve.new()
	c.max_value = 4.0
	for p in a:
		c.add_point(Vector2(p[0], p[1]))
	var t := CurveTexture.new()
	t.curve = c
	return t
func _grad(a: Array) -> GradientTexture1D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(a.map(func(p): return p[0]))
	g.colors = PackedColorArray(a.map(func(p): return p[1]))
	var t := GradientTexture1D.new()
	t.gradient = g
	return t
func pmat(tx: String, add := false, lit := false, align := false, soft := .3) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(T + tx + ".png")
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED if align else BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if add:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	if not lit:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	else:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		m.roughness = .4
	if soft > 0:
		m.proximity_fade_enabled = true
		m.proximity_fade_distance = soft
	return m
## kind table: tex, additive, lit, count, life, speed(min,max), spread, gravity, scale(min,max), scale curve, colours, damping, align
const K := {
	blood = {tex = "drop", lit = true, n = 26, life = .75, v = [1.5, 6.5], sp = 34.0, g = -11.0, s = [.03, .13], sc = [[0, .5], [.2, 1], [1, .7]], col = [[0, Color(1.6, 1, 1, 1)], [.7, Color(1.2, 1, 1, 1)], [1, Color(1, 1, 1, 0)]], d = 1.0, align = true},
	mist = {tex = "smoke0", lit = true, n = 9, life = .8, v = [.3, 1.6], sp = 60.0, g = -.8, s = [.25, .7], sc = [[0, .4], [1, 1.5]], col = [[0, Color(.42, .01, .01, .65)], [1, Color(.22, .005, .005, 0)]], d = 2.0},
	gore = {tex = "drop", lit = true, n = 60, life = 1.2, v = [2.0, 9.0], sp = 85.0, g = -13.0, s = [.05, .24], sc = [[0, .6], [.2, 1], [1, .8]], col = [[0, Color(1.6, 1, 1, 1)], [.8, Color(1.2, 1, 1, 1)], [1, Color(1, 1, 1, 0)]], d = .6, align = true},
	bile = {tex = "drop", n = 40, life = .9, v = [1.0, 5.0], sp = 70.0, g = -9.0, s = [.05, .2], sc = [[0, .6], [1, .9]], col = [[0, Color(2.6, 40, 6, 1)], [1, Color(1.0, 18, 3, 0)]], d = 1.0, align = true},
	sparks = {tex = "spark", add = true, n = 16, life = .42, v = [3.0, 11.0], sp = 48.0, g = -9.0, s = [.05, .17], sc = [[0, 1], [1, .2]], col = [[0, Color(5, 3.4, 1.6, 1)], [1, Color(3, .5, .05, 0)]], d = 1.0, align = true},
	dust = {tex = "smoke1", lit = true, n = 8, life = 1.5, v = [.3, 1.8], sp = 45.0, g = .15, s = [.25, .75], sc = [[0, .3], [.3, 1], [1, 1.6]], col = [[0, Color(.42, .40, .37, .5)], [1, Color(.3, .29, .27, 0)]], d = 2.4},
	chips = {tex = "drop", lit = true, n = 14, life = .9, v = [1.5, 6.0], sp = 50.0, g = -12.0, s = [.015, .055], sc = [[0, 1], [1, 1]], col = [[0, Color(1.2, 40, 30, 1)], [1, Color(1.0, 34, 26, 1)]], d = .3},
	embers = {tex = "dot", add = true, n = 24, life = 2.2, v = [.4, 2.6], sp = 80.0, g = 1.0, s = [.015, .05], sc = [[0, 1], [1, .1]], col = [[0, Color(5, 1.8, .4, 1)], [1, Color(2, .2, .02, 0)]], d = .8, turb = 1.0},
	fireball = {tex = "smoke2", add = true, n = 26, life = .65, v = [1.0, 6.5], sp = 180.0, g = 2.0, s = [.6, 1.8], sc = [[0, .3], [.25, 1], [1, 1.4]], col = [[0, Color(5.5, 3.4, 1.4, 1)], [.35, Color(3.4, .9, .12, .85)], [1, Color(.5, .05, .01, 0)]], d = 4.0},
	smoke = {tex = "smoke3", lit = true, n = 14, life = 2.8, v = [.4, 2.4], sp = 180.0, g = .7, s = [.8, 2.2], sc = [[0, .3], [.4, 1], [1, 1.7]], col = [[0, Color(.10, .09, .085, .75)], [1, Color(.06, .055, .05, 0)]], d = 2.0},
	muzzle = {tex = "smoke2", add = true, n = 7, life = .07, v = [.4, 2.4], sp = 20.0, g = 0.0, s = [.07, .22], sc = [[0, .7], [1, 1.2]], col = [[0, Color(7, 4.4, 1.9, 1)], [1, Color(3, .8, .1, 0)]], d = 0.0},
	wisp = {tex = "smoke0", lit = true, n = 4, life = .9, v = [.2, .7], sp = 20.0, g = .5, s = [.05, .16], sc = [[0, .4], [1, 2.2]], col = [[0, Color(.5, .5, .5, .20)], [1, Color(.4, .4, .4, 0)]], d = 1.0},
	splash = {tex = "drop", lit = true, n = 26, life = .7, v = [1.5, 5.0], sp = 32.0, g = -12.0, s = [.03, .12], sc = [[0, .7], [1, .9]], col = [[0, Color(.8, 34, 32, .8)], [1, Color(.6, 24, 24, 0)]], d = .5, align = true},
	soul = {tex = "smoke1", add = true, n = 20, life = 1.6, v = [.3, 2.0], sp = 180.0, g = .9, s = [.15, .55], sc = [[0, .4], [.3, 1], [1, .2]], col = [[0, Color(.5, 1.0, 2.2, .8)], [1, Color(.04, .12, .5, 0)]], d = 1.4, turb = 1.6},
	dark = {tex = "smoke3", n = 26, life = 1.5, v = [.4, 3.0], sp = 180.0, g = .2, s = [.4, 1.2], sc = [[0, .5], [.3, 1], [1, 1.5]], col = [[0, Color(0, 0, 0, .9)], [1, Color(.01, 0, .01, 0)]], d = 2.0, turb = 1.0},
}
func _make(k: String) -> GPUParticles3D:
	var q: Dictionary = K[k]
	var p := GPUParticles3D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = .96
	p.amount = q.n
	p.lifetime = q.life
	p.fixed_fps = 60
	p.visibility_aabb = AABB(Vector3(-7, -7, -7), Vector3(14, 14, 14))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ParticleProcessMaterial.new()
	m.direction = Vector3(0, 0, -1)
	m.spread = q.sp
	m.initial_velocity_min = q.v[0]
	m.initial_velocity_max = q.v[1]
	m.gravity = Vector3(0, q.g, 0)
	m.scale_min = q.s[0]
	m.scale_max = q.s[1]
	m.scale_curve = _curve(q.sc)
	m.color_ramp = _grad(q.col)
	m.damping_min = q.d
	m.damping_max = q.d * 1.5
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = .05
	if q.get("align", false):
		m.particle_flag_align_y = true
	else:
		m.angle_min = -180
		m.angle_max = 180
		m.angular_velocity_min = -50
		m.angular_velocity_max = 50
	if q.has("turb"):
		m.turbulence_enabled = true
		m.turbulence_noise_strength = q.turb
		m.turbulence_noise_scale = 2.0
	p.process_material = m
	var me := QuadMesh.new()
	me.size = Vector2(.45, 1) if q.get("align", false) else Vector2(1, 1)
	me.material = pmat(q.tex, q.get("add", false), q.get("lit", false), q.get("align", false), 0.0 if q.s[1] < .3 else .35)
	p.draw_pass_1 = me
	if q.get("align", false):
		p.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY
	return p
func burst(k: String, pos: Vector3, dir := Vector3.UP, amt := 1.0, scale := 1.0) -> GPUParticles3D:
	if not is_instance_valid(root):
		return null
	if (k in ["blood", "gore", "mist"]) and G.settings.blood < .1:
		k = "dust"
	if not pools.has(k):
		pools[k] = {i = 0, a = []}
	var pl: Dictionary = pools[k]
	var p: GPUParticles3D
	if pl.a.size() < 9:
		p = _make(k)
		root.add_child(p)
		pl.a.append(p)
	else:
		p = pl.a[pl.i % pl.a.size()]
		pl.i += 1
	if dir.length_squared() < .001:
		dir = Vector3.UP
	dir = dir.normalized()
	p.global_transform = Transform3D(Basis.looking_at(dir, Vector3.UP if absf(dir.y) < .98 else Vector3.RIGHT), pos).scaled_local(Vector3.ONE * scale)
	p.amount_ratio = clampf(amt, .05, 1.0)
	p.restart()
	return p
func decal(tx: String, pos: Vector3, n: Vector3, size := .5, depth := .35, rot := true, life := 0.0, parent: Node3D = null) -> Decal:
	if not is_instance_valid(root):
		return null
	if tx.begins_with("blood") and G.settings.blood < .1:
		return null
	if n.length_squared() < .01:
		n = Vector3.UP
	var d: Decal
	var cap: int = MAXD[G.quality()]
	if decals.size() < cap or not is_instance_valid(decals[di % decals.size()]):
		d = Decal.new()
		d.cull_mask = 1
		d.upper_fade = .25
		d.lower_fade = .25
		d.distance_fade_enabled = true
		d.distance_fade_begin = 26
		d.distance_fade_length = 8
		root.add_child(d)
		if decals.size() < cap:
			decals.append(d)
	else:
		d = decals[di % decals.size()]
		di += 1
		if d.has_meta("tw") and d.get_meta("tw"):
			d.get_meta("tw").kill()
	d.texture_albedo = load(T + tx + ".png")
	d.texture_orm = load(T + "gloss.png") if tx.begins_with("blood") or tx in ["pool", "hand"] else null
	d.size = Vector3(size, depth, size)
	d.modulate = Color.WHITE
	d.normal_fade = .35
	var up := n.normalized()
	var x := up.cross(Vector3.FORWARD if absf(up.z) < .9 else Vector3.RIGHT).normalized()
	var b := Basis(x, up, x.cross(up))
	if rot:
		b = b.rotated(up, randf() * TAU)
	d.global_transform = Transform3D(b, pos)
	d.visible = true
	return d
func splat(pos: Vector3, dir: Vector3, dist := 3.2, size := 1.0) -> void:
	var h := G.ray(pos, pos + dir.normalized() * dist, 1)
	if h:
		decal("blood%d" % (randi() % 5), h.position, h.normal, size * randf_range(.7, 1.5) * (.6 + h.position.distance_to(pos) * .2))
func pool(pos: Vector3, size := 1.6) -> void:
	var h := G.ray(pos + Vector3.UP * .4, pos + Vector3.DOWN * 2.5, 1)
	if not h:
		return
	var d := decal("pool", h.position, h.normal, .1)
	if not d:
		return
	var tw := d.create_tween()
	tw.tween_property(d, "size", Vector3(size, .35, size), 7.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	d.set_meta("tw", tw)
func flash(pos: Vector3, col: Color, e := 6.0, r := 9.0, life := .09, shadow := false) -> void:
	if not is_instance_valid(root):
		return
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = e
	l.omni_range = r
	l.shadow_enabled = shadow
	l.omni_attenuation = 1.4
	l.light_volumetric_fog_energy = 1.0
	root.add_child(l)
	l.global_position = pos
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, life).set_ease(Tween.EASE_IN)
	tw.tween_callback(l.queue_free)
func tracer(a: Vector3, b: Vector3, col := Color(5, 3.2, 1.3), w := .012, life := .06) -> void:
	if not is_instance_valid(root) or a.distance_to(b) < .5:
		return
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = w
	c.bottom_radius = w * .3
	c.height = 1
	c.radial_segments = 5
	c.rings = 1
	m.mesh = c
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.albedo_color = col
	m.material_override = mt
	root.add_child(m)
	var L := a.distance_to(b)
	var d := (b - a) / L
	var seg := minf(L, 9.0 if life < .2 else L)
	m.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, d) if absf(d.y) < .999 else Basis.IDENTITY), a + d * seg * .5).scaled_local(Vector3(1, seg, 1))
	var tw := m.create_tween()
	if seg < L:
		tw.set_parallel()
		tw.tween_property(m, "global_position", b - d * seg * .5, minf(L / 260.0, .2) / maxf(1.0 - G.hush * .85, .1))
	tw.tween_property(mt, "albedo_color:a", 0.0, life if seg >= L else maxf(life, L / 260.0) / maxf(1.0 - G.hush * .85, .1))
	tw.chain().tween_callback(m.queue_free)
func shock(pos: Vector3, r := 5.0, life := .45, col := Color(1, .8, .6, .5)) -> void:
	if not is_instance_valid(root):
		return
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	m.mesh = q
	var mt := pmat("ring", true, false, false, .5)
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mt.albedo_color = col
	m.material_override = mt
	root.add_child(m)
	m.global_position = pos
	m.scale = Vector3.ONE * .1
	var tw := m.create_tween().set_parallel()
	tw.tween_property(m, "scale", Vector3.ONE * r, life).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(mt, "albedo_color:a", 0.0, life)
	tw.chain().tween_callback(m.queue_free)
func explode(pos: Vector3, r: float, dmg: float, src: Node = null, col := Color(1, .55, .2), burn := true) -> void:
	burst("fireball", pos, Vector3.UP, 1, r / 4.0)
	burst("smoke", pos, Vector3.UP, 1, r / 4.0)
	burst("embers", pos, Vector3.UP, 1, r / 3.0)
	burst("sparks", pos, Vector3.UP, 1, 1.6)
	shock(pos, r)
	flash(pos + Vector3.UP * .3, col, 22, r * 4, .5, true)
	S.at("explosion", pos, 4, 90)
	var h := G.ray(pos + Vector3.UP * .3, pos + Vector3.DOWN * 2, 1)
	if h:
		decal("scorch", h.position, h.normal, r * .9)
	if G.player:
		G.player.shake(clampf(1.5 - pos.distance_to(G.player.global_position) / (r * 4), 0, 1) * 1.1)
	for e in get_tree().get_nodes_in_group("enemy"):
		var c: Vector3 = e.center()
		var d := c.distance_to(pos)
		if d < r + e.radius and (d < 1.5 or G.sees(pos + Vector3.UP * .4, c)):
			e.hit(dmg * clampf(1.15 - d / (r * 1.25), .15, 1.0), {pos = c, dir = (c - pos).normalized(), force = 22.0, kind = "blast", src = src, burn = 3.0 if burn else 0.0})
	for b in get_tree().get_nodes_in_group("breakable"):
		if b.global_position.distance_to(pos) < r:
			b.hit(dmg, {pos = pos, dir = Vector3.UP, kind = "blast"})
	if G.player and src != G.player:
		var d: float = G.player.eye().distance_to(pos)
		if d < r and G.sees(pos + Vector3.UP * .4, G.player.eye()):
			G.player.hurt(dmg * .42 * (1.0 - d / r), pos)
	elif G.player:
		var d: float = G.player.eye().distance_to(pos)
		if d < r * .7:
			G.player.hurt(dmg * .12 * (1.0 - d / r), pos)
	if G.level:
		G.level.noise(pos, 40.0)

# ------------------------------------------------------------------ gore
func _gibs() -> void:
	var s = load("res://assets/weapons/gibs.glb")
	if not s:
		return
	var n: Node = s.instantiate()
	var m := M.view("gibs").duplicate() as ShaderMaterial
	var cm := ShaderMaterial.new()
	cm.shader = M.sh("creature")
	for k in ["t_col", "t_nor", "t_orm"]:
		cm.set_shader_parameter(k, m.get_shader_parameter(k))
	for c in n.find_children("*", "MeshInstance3D", true, false):
		var bb: AABB = c.mesh.get_aabb()
		gib_mesh[c.name.to_lower().trim_suffix("_")] = [c.mesh, bb.get_center()]
	gib_mesh["mat"] = cm
	n.free()
func gib(pos: Vector3, vel: Vector3, kind := "", scale := 1.0) -> RigidBody3D:
	if not is_instance_valid(root) or G.settings.blood < .1:
		return null
	if gib_mesh.is_empty():
		_gibs()
	if gib_mesh.is_empty():
		return null
	var k: String = kind if kind else "chunk%d" % (randi() % 6)
	if not gib_mesh.has(k):
		return null
	var b := RigidBody3D.new()
	b.collision_layer = 32
	b.collision_mask = 1
	b.mass = .8
	b.continuous_cd = true
	b.contact_monitor = true
	b.max_contacts_reported = 1
	var m := MeshInstance3D.new()
	m.mesh = gib_mesh[k][0]
	m.position = -gib_mesh[k][1] * scale
	m.scale = Vector3.ONE * scale
	m.material_override = gib_mesh.mat
	b.add_child(m)
	var c := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = .05 * scale
	c.shape = sp
	b.add_child(c)
	root.add_child(b)
	b.global_position = pos
	b.linear_velocity = vel
	b.angular_velocity = G.rv(14)
	b.body_entered.connect(func(_x): if b.linear_velocity.length() > 1.4 and randf() < .55: splat(b.global_position, Vector3.DOWN if randf() < .6 else b.linear_velocity, 1.0, .55); S.at("gore_drip", b.global_position, -8, 14))
	debris.append(b)
	if debris.size() > [16, 30, 48, 70][G.quality()]:
		var o = debris.pop_front()
		if is_instance_valid(o):
			o.queue_free()
	return b
func gibs(pos: Vector3, dir: Vector3, n := 8, force := 5.0) -> void:
	burst("gore", pos, dir + Vector3.UP * .4)
	burst("mist", pos, Vector3.UP, 1, 1.6)
	S.at("gore_burst", pos, 2, 40)
	for i in n:
		gib(pos + G.rv(.2), (dir * randf_range(.3, 1.2) + G.rv(.7) + Vector3.UP * .5) * force)
	for i in 5:
		splat(pos, dir + G.rv(.9), 4.5, 1.4)
	splat(pos, Vector3.DOWN, 3, 2.0)
	if G.player and G.player.eye().distance_to(pos) < 3.0:
		UI.blood_lens(1.0 - G.player.eye().distance_to(pos) / 3.0)
func casing(pos: Vector3, vel: Vector3, kind := "brass") -> void:
	if not is_instance_valid(root):
		return
	if not gib_mesh.has("c_brass"):
		var s = load("res://assets/weapons/casings.glb")
		if not s:
			return
		var n: Node = s.instantiate()
		for c in n.find_children("*", "MeshInstance3D", true, false):
			gib_mesh["c_" + c.name.to_lower().trim_suffix("_")] = [c.mesh, c.mesh.get_aabb().get_center()]
		var o := M.view("casings")
		var sm := StandardMaterial3D.new()
		sm.albedo_texture = o.get_shader_parameter("t_col")
		sm.metallic = 1
		sm.roughness = .3
		gib_mesh["cmat"] = sm
		n.free()
	if not gib_mesh.has("c_" + kind):
		return
	var b := RigidBody3D.new()
	b.collision_layer = 32
	b.collision_mask = 1
	b.mass = .05
	b.contact_monitor = true
	b.max_contacts_reported = 1
	var m := MeshInstance3D.new()
	m.mesh = gib_mesh["c_" + kind][0]
	m.position = -gib_mesh["c_" + kind][1]
	m.material_override = gib_mesh.cmat
	b.add_child(m)
	var c := CollisionShape3D.new()
	var sp := CylinderShape3D.new()
	sp.radius = .006
	sp.height = .02
	c.shape = sp
	c.rotation.x = PI / 2
	b.add_child(c)
	root.add_child(b)
	b.global_position = pos
	b.linear_velocity = vel
	b.angular_velocity = G.rv(30)
	b.body_entered.connect(func(_x): if not b.has_meta("s"): b.set_meta("s", 1); S.at("shell_drop" if kind == "shell" else "casing", b.global_position, -10, 10))
	get_tree().create_timer(9.0, false).timeout.connect(func(): if is_instance_valid(b): b.queue_free())
func impact(h: Dictionary, dir: Vector3, w := 1.0) -> void:
	burst("dust", h.position, h.normal, .6, .8 * w)
	burst("chips", h.position, h.normal)
	if randf() < .5:
		burst("sparks", h.position, h.normal, .5, .7)
	decal("hole", h.position, h.normal, .16 * w, .2)
	S.at("impact_stone", h.position, -5, 40)
