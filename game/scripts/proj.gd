class_name Proj
extends Node3D
## Every moving thing that hurts. Script-stepped so the Hush makes it beautiful.
var kind := ""; var vel := Vector3.ZERO; var o := {}; var life := 6.0; var t := 0.0; var g := 0.0; var trail: MeshInstance3D; var pts := []; var stuck := false; var hits := []; var light: OmniLight3D; var body: Node3D; var bounces := 0; var tw := 0.02; var tcol := Color(4, 2, .8); var tlen := 10; var last_nm := Vector3.UP
static func spawn(k: String, p: Vector3, v: Vector3, opt := {}) -> Proj:
	var x := Proj.new()
	x.kind = k
	x.vel = v
	x.o = opt
	Fx.root.add_child(x)
	x.global_position = p
	x._init2()
	return x
func _spr(tx: String, s: float, col: Color, add := true) -> void:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(s, s)
	m.mesh = q
	var mt := Fx.pmat(tx, add, false, false, .1)
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mt.albedo_color = col
	m.material_override = mt
	m.cast_shadow = 0
	add_child(m)
	body = m
func _lit(c: Color, e: float, r: float) -> void:
	light = OmniLight3D.new()
	light.light_color = c
	light.light_energy = e
	light.omni_range = r
	light.omni_attenuation = 1.5
	add_child(light)
func _mdl(file: String, part := "", s := 1.0) -> void:
	var n: Node3D = load("res://assets/weapons/%s.glb" % file).instantiate()
	add_child(n)
	n.scale = Vector3.ONE * s
	var v := M.view(file)
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = v.get_shader_parameter("t_col")
	sm.normal_enabled = true
	sm.normal_texture = v.get_shader_parameter("t_nor")
	sm.metallic = .9
	sm.roughness = .4
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var nm: String = m.name.to_lower().trim_suffix("_")
		if part and nm != part:
			m.visible = false
		else:
			m.material_override = sm
	body = n
func _init2() -> void:
	match kind:
		"bullet":
			life = 2.0
			tcol = Color(5, 2.6, .9)
			tw = .016
			tlen = 6
		"spear":
			life = 30
			g = 3.0
			_mdl("harpoon", "spear")
			body.position = Vector3(0, -.048, .35)
			tcol = Color(.5, .5, .5)
			tw = .008
			tlen = 14
		"censer":
			life = 3.2
			g = 11.0
			_mdl("casings", "grenade", 1.25)
			body.position = Vector3(-.4, 0, 0) * 1.25
			_lit(Color(1, .5, .2), 1.5, 5)
			tcol = Color(2.5, .8, .2)
			tw = .02
		"bomb":
			life = 1.9
			g = 13.0
			_mdl("bomb")
			_lit(Color(1, .5, .2), 1.5, 5)
			tcol = Color(2.5, .8, .2)
			tw = .02
		"note":
			life = 2.5
			_spr("dot", .30, Color(2.2, 3.2, 5))
			_lit(Color(.6, .75, 1), 3, 7)
			tcol = Color(1.2, 1.9, 4.5)
			tw = .05
			tlen = 14
		"stigma":
			life = 3.5
			_spr("dot", .22, Color(6, .7, .3))
			_lit(Color(1, .15, .05), 3, 6)
			tcol = Color(5, .5, .2)
			tw = .03
			tlen = 26
		"black":
			life = 5
			_spr("smoke3", 1.1, Color(0, 0, 0, 1), false)
			_lit(Color(.4, .3, 1), 2, 9)
			tcol = Color(.2, .1, .5)
			tw = .1
		"lick":
			life = .5
			_spr("smoke%d" % (randi() % 3), .5, Color(4.5, 1.6, .35))
			body.rotation.z = randf() * TAU
		"ichor":
			life = 2
			g = 12.0
			_spr("dot", .22, Color(6, 1.6, .3))
			tcol = Color(4, .9, .15)
			tw = .03
		"bile":
			life = 4
			g = 9.5
			_spr("dot", .5, Color(.7, 1.5, .25))
			_lit(Color(.5, 1, .2), 1.6, 5)
			tcol = Color(.5, 1.1, .2)
			tw = .06
		"fire":
			life = 5
			_spr("smoke1", .8, Color(5, 1.7, .35))
			_lit(Color(1, .45, .12), 4, 9)
			tcol = Color(4, 1.0, .2)
			tw = .12
		"soulf":
			life = 5
			_spr("smoke1", .7, Color(.8, 1.8, 5))
			_lit(Color(.4, .6, 1), 4, 9)
			tcol = Color(.6, 1.2, 4)
			tw = .10
		"egren":
			life = 2.3
			g = 13.0
			_mdl("casings", "grenade", 1.4)
			body.position = Vector3(-.4, 0, 0) * 1.4
			_lit(Color(1, .35, .1), 2, 6)
			tcol = Color(2.5, .5, .1)
			tw = .02
		"pipe":
			life = 5
			g = 0
			_mdl("harpoon", "spear", 1.8)
			tcol = Color(1.5, 1.6, 2)
			tw = .03
	if kind != "lick":
		trail = MeshInstance3D.new()
		trail.top_level = true
		trail.mesh = ImmediateMesh.new()
		trail.cast_shadow = 0
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		trail.material_override = m
		add_child(trail)
		trail.global_transform = Transform3D.IDENTITY
	pts = [o.get("from", global_position)]
	if vel.length() > .1 and body:
		_aim()
func _aim() -> void:
	if vel.length() > .5:
		var d := vel.normalized()
		global_basis = Basis.looking_at(d, Vector3.UP if absf(d.y) < .98 else Vector3.RIGHT)
func _process(d: float) -> void:
	t += d
	if t > life:
		_expire()
		return
	if stuck:
		if kind == "spear" and is_instance_valid(o.get("en")) and o.en.dead:
			pass
		return
	if kind == "lick":
		global_position += vel * d
		vel *= exp(-2.5 * d)
		vel.y += 2.5 * d
		body.scale = Vector3.ONE * (.4 + t * 5.0)
		body.material_override.albedo_color = Color(4.5, 1.6, .35) * (1 - t / life)
		return
	if is_instance_valid(o.get("tgt")) and not o.tgt.dead:
		var w: Vector3 = (o.tgt.head_pos() if o.tgt.def.get("h", 1) < 2.2 else o.tgt.center()) - global_position
		vel = vel.lerp(w.normalized() * vel.length(), 1 - exp(-(2.0 + t * 9.0) * d)).normalized() * vel.length()
	vel.y -= g * d
	var a := global_position
	var b := a + vel * d
	if _step(a, b):
		return
	global_position = b
	if kind in ["spear", "pipe", "bullet"]:
		_aim()
	elif body and kind in ["censer", "bomb", "egren"]:
		rotate_object_local(Vector3.RIGHT, d * 9)
	if kind == "black":
		_pull(d)
	if kind == "fire" and randf() < d * 14:
		Fx.burst("embers", a, -vel, .15)
	pts.append(b)
	while pts.size() > tlen:
		pts.pop_front()
	_draw_trail()
func _draw_trail() -> void:
	if not trail or not G.player:
		return
	var im: ImmediateMesh = trail.mesh
	im.clear_surfaces()
	if pts.size() < 2:
		return
	var e: Vector3 = G.player.eye()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var wk := tw * (1.0 + G.hush * 1.3)
	for i in pts.size():
		var u := float(i) / (pts.size() - 1)
		var dv: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)])
		var s := dv.cross(e - pts[i]).normalized() * wk * (.25 + .75 * u)
		im.surface_set_color(Color(tcol.r, tcol.g, tcol.b, u * u))
		im.surface_add_vertex(pts[i] + s)
		im.surface_set_color(Color(tcol.r, tcol.g, tcol.b, u * u))
		im.surface_add_vertex(pts[i] - s)
	im.surface_end()
func _step(a: Vector3, b: Vector3) -> bool:
	var L := a.distance_to(b)
	if L < 1e-5:
		return false
	var dv := (b - a) / L
	var mine: bool = o.get("own") == G.player
	if mine:
		var h = preload("res://scripts/arsenal.gd").trace(a, dv, L, hits)
		if h.is_empty():
			return false
		if h.has("e"):
			if kind == "note":
				hits.append(h.e)
				UI.hitmark(h.e.hit(o.dmg, {pos = h.pos, dir = dv, part = h.part, force = 9.0, limb = 1.4, kind = "bullet", src = G.player}))
				Fx.burst("soul", h.pos, -dv, .5, .6)
				S.at("note_hit", h.pos, 0)
				return hits.size() > o.get("pierce", 0) and _kill()
			if kind == "spear":
				return _impale(h, dv)
			if kind == "stigma" or kind == "ichor":
				UI.hitmark(h.e.hit(o.dmg, {pos = h.pos, dir = dv, part = h.part, force = 6.0, kind = "bullet" if kind == "stigma" else "fire", burn = 3.0, src = G.player}))
				Fx.burst("sparks", h.pos, -dv)
				return _kill()
			if kind == "black":
				return false
			_expire()
			return true
		if h.has("b"):
			h.b.hit(o.get("dmg", 30), {pos = h.pos, dir = dv, kind = "bullet"})
			if kind in ["censer", "bomb"]:
				_expire()
				return true
			return _kill() if kind != "spear" else false
		return _world(h, dv)
	# hostile
	var p = G.player
	if p and not p.dead:
		var s = Enemy.seg(a, dv, p.global_position + Vector3.UP * .3, p.eye())
		var rr: float = {bullet = .30, bile = .55, fire = .6, soulf = .55, pipe = .5, egren = .3}.get(kind, .4)
		if s.t <= L and s.dist < rr and kind != "egren":
			p.hurt(o.dmg, a - dv * 4)
			S.play("hit_bullet" if kind == "bullet" else "hit_player", -2)
			if kind in ["fire", "soulf", "bile"]:
				_splash(b)
				return _kill()
			return _kill()
		if kind == "bullet" and not o.has("wz") and s.dist < 1.3 and s.t <= L:
			o.wz = 1
			S.at("whizz", p.eye() + (a + dv * s.t - p.eye()).normalized() * .6, -4, 12)
	var h := G.ray(a, b, 1)
	if h:
		h.pos = h.position
		return _world(h, dv)
	return false
func _world(h: Dictionary, dv: Vector3) -> bool:
	match kind:
		"bullet":
			Fx.impact(h, dv)
			return _kill()
		"spear":
			global_position = h.pos - dv * .12
			_aim()
			stuck = true
			life = 25
			S.at("spear_wall", h.pos, 2, 50)
			Fx.burst("dust", h.pos, h.normal)
			Fx.burst("sparks", h.pos, h.normal)
			trail.mesh.clear_surfaces()
			G.player.arsenal.spears.append(self)
			return true
		"censer", "bomb", "egren":
			if o.get("field", false) or (kind == "censer" and bounces > 0):
				last_nm = h.normal
				global_position = h.pos + h.normal * .1
				_expire()
				return true
			vel = vel.bounce(h.normal) * .42
			global_position = h.pos + h.normal * .06
			bounces += 1
			S.at("bomb_bounce", h.pos, -6, 25)
			return true
		"black":
			vel = Vector3.ZERO
			global_position = h.pos + h.normal * .6
			return true
		"bile", "ichor", "fire", "soulf":
			_splash(h.pos)
			last_nm = h.normal
			if kind == "bile":
				Fx.decal("blood%d" % (randi() % 5), h.pos, h.normal, 1.4)
			return _kill()
	Fx.burst("sparks", h.pos, h.normal)
	return _kill()
func _splash(p: Vector3) -> void:
	match kind:
		"bile":
			Fx.burst("bile", p, Vector3.UP)
			S.at("splat", p, 0)
			Haz.make(p, 1.3, 9.0, 3.5, "bile", null)
		"fire":
			Fx.burst("fireball", p, Vector3.UP, .7, .6)
			Fx.flash(p, Color(1, .5, .2), 8, 9, .25)
			S.at("fire_burst", p, 0)
			if G.player.center().distance_to(p) < 1.8:
				G.player.hurt(o.dmg * .5, p)
		"soulf":
			Fx.burst("soul", p, Vector3.UP)
			Fx.flash(p, Color(.4, .6, 1), 8, 9, .25)
			S.at("fire_burst", p, 0)
		"ichor":
			Fx.burst("embers", p, Vector3.UP, .4)
			Haz.make(p, .7, 20.0, 2.6, "fire", o.get("own"))
func _impale(h: Dictionary, dv: Vector3) -> bool:
	var e: Enemy = h.e
	var r = e.hit(o.dmg, {pos = h.pos, dir = dv, part = h.part, force = 26.0, limb = .8, kind = "bullet", src = G.player, stagger = true})
	UI.hitmark(r)
	S.at("spear_flesh", h.pos, 3, 50)
	hits.append(e)
	if e.def.has("fly") and is_instance_valid(e) and not e.dead:
		e.teth_t = 0
		e.stagger(2.6, dv)
		e.set_meta("grounded", 3.0)
	# carries through the dead and nails the wall
	if r == 2 or e.dead:
		vel *= .8
		return false
	stuck = true
	reparent(e)
	G.player.arsenal.spears.append(self)
	trail.queue_free()
	trail = null
	life = 14
	return true
func _pull(d: float) -> void:
	body.scale = Vector3.ONE * (1.0 + sin(t * 20) * .1)
	if t > .55:
		vel = vel.lerp(Vector3.ZERO, 1 - exp(-6 * d))
	if t < 3.4:
		for e in get_tree().get_nodes_in_group("enemy"):
			var v: Vector3 = global_position - e.center()
			if v.length() < 10 and not e.boss:
				e.velocity = v.normalized() * 8.0 * (1.2 - v.length() / 12.0)
				e.move_and_slide()
				e.stag = maxf(e.stag, .3)
				if randf() < d * 4:
					Fx.tracer(e.center(), global_position, Color(.3, .2, 1.2), .03, .2)
	else:
		Fx.explode(global_position, 7.0, o.dmg, G.player, Color(.45, .4, 1), false)
		_kill()
func _expire() -> void:
	if stuck:
		queue_free()
		return
	match kind:
		"censer", "bomb":
			Fx.explode(global_position, o.r, o.dmg, G.player)
			if o.get("field", false):
				Haz.make(global_position, 3.2, 42.0, 7.5, "fire", G.player)
			if o.get("twice", false):
				var p := global_position
				for i in 3:
					Proj.spawn("censer", p + Vector3.UP * .5, G.rv(4) + Vector3.UP * 5, {dmg = o.dmg * .4, own = G.player, r = 3.4})
		"egren":
			Fx.explode(global_position, 4.6, o.dmg, o.get("own"))
	_kill()
func _kill() -> bool:
	queue_free()
	return true
