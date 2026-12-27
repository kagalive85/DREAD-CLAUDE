extends Node3D
## First-person hands and guns. All motion is procedural: springs, two-bone IK and small choreographed reloads.
var pl: CharacterBody3D
# name -> {root, parts{}, rest{}}
var guns := {}
var gun: Node3D; var cur := ""; var nextw := ""
var ads := 0.0; var up := 0.0; var cd := 0.0; var rel := -1.0; var rel_w := ""; var altcd := 0.0; var spread := 0.0; var rec := Vector3.ZERO; var rec_v := Vector3.ZERO; var sway := Vector2.ZERO; var sway_v := Vector2.ZERO; var heat := 0.0; var act := 0.0; var spin := 0.0; var trig := false; var buff := 0.0
var melee_t := -1.0; var melee_hit := false; var cast_t := -1.0; var cast_k := ""; var reach_t := -1.0; var dip_t := -1.0; var bomb_t := -1.0; var bomb_n := false; var toggle_ads := false
var arms: Node3D; var sk: Skeleton3D; var bi := {}; var rest := {}; var lan: Node3D; var knife: Node3D; var bombm: Node3D; var lan_v := 0.0; var muzzle: OmniLight3D; var flame_snd: AudioStreamPlayer; var spears := []
var curl := {l = .5, r = .8}
# hip, ads (gun origin in camera space); grip = right wrist in gun space; fore = left wrist in gun space; muz = muzzle
const H := {
	pistol = {hip = Vector3(.120, -.142, -.36), ads = Vector3(0, -.094, -.31), grip = Vector3(.020, .008, .094), fore = Vector3(-.036, -.014, .088), muz = Vector3(0, .055, -.20), one = true, sup = true},
	shotgun = {hip = Vector3(.145, -.185, -.30), ads = Vector3(0, -.140, -.24), ax = .054, grip = Vector3(.022, -.012, .300), fore = Vector3(-.028, -.035, -.150), muz = Vector3(0, .062, -.58)},
	carbine = {hip = Vector3(.140, -.180, -.33), ads = Vector3(0, -.156, -.27), ax = .030, grip = Vector3(.020, -.055, .165), fore = Vector3(-.030, -.030, -.130), muz = Vector3(0, .05, -.52)},
	harpoon = {hip = Vector3(.150, -.180, -.34), ads = Vector3(0, -.108, -.26), grip = Vector3(.020, -.075, .125), fore = Vector3(-.032, -.045, -.150), muz = Vector3(0, .048, -.70)},
	revolver = {hip = Vector3(.125, -.150, -.40), ads = Vector3(0, -.120, -.36), ax = .036, grip = Vector3(.020, .008, .128), fore = Vector3(-.036, -.018, .122), muz = Vector3(0, .055, -.30), one = true, sup = true},
	censer = {hip = Vector3(.155, -.200, -.33), ads = Vector3(0, -.150, -.26), grip = Vector3(.020, -.065, .140), fore = Vector3(-.034, -.055, -.170), muz = Vector3(0, .046, -.42)},
	vigil = {hip = Vector3(.160, -.170, -.34), ads = Vector3(.05, -.150, -.30), grip = Vector3(.020, -.078, .130), fore = Vector3(-.026, -.080, -.200), muz = Vector3(0, .02, -.50)},
	choir = {hip = Vector3(.150, -.205, -.36), ads = Vector3(0, -.170, -.30), grip = Vector3(.020, -.055, .125), fore = Vector3(-.060, -.030, -.140), muz = Vector3(0, .06, -.58)},
}
func _ready() -> void:
	var s = load("res://assets/creatures/arms.glb") if ResourceLoader.exists("res://assets/creatures/arms.glb") else null
	if s:
		arms = s.instantiate()
		add_child(arms)
		arms.rotation.y = PI
		sk = arms.find_children("*", "Skeleton3D", true, false)[0]
		for m in arms.find_children("*", "MeshInstance3D", true, false):
			m.material_override = M.view("arms")
			_vm(m)
		for i in sk.get_bone_count():
			bi[sk.get_bone_name(i)] = i
			rest[sk.get_bone_name(i)] = sk.get_bone_global_rest(i)
	lan = _load("lantern")
	lan.visible = false
	knife = _load("knife")
	knife.visible = false
	bombm = _load("bomb")
	bombm.visible = false
	muzzle = OmniLight3D.new()
	muzzle.light_energy = 0
	muzzle.omni_range = 11
	muzzle.shadow_enabled = true
	muzzle.omni_attenuation = 1.2
	add_child(muzzle)
	var f := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(.035, .06)
	q.center_offset = Vector3(0, .03, 0)
	f.mesh = q
	var fm: ShaderMaterial = M.fire().duplicate()
	fm.set_shader_parameter("vm", 1.0)
	f.material_override = fm
	f.position = Vector3(0, -.225, 0)
	f.cast_shadow = 0
	lan.add_child(f)
	if G.run.cur:
		equip(G.run.cur)
	elif G.run.weapons.size():
		equip(G.run.weapons[0])
func _vm(m: MeshInstance3D) -> void:
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.layers = 1
	m.extra_cull_margin = 2.0
	m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
func _load(n: String) -> Node3D:
	var r := Node3D.new()
	add_child(r)
	var p := "res://assets/weapons/%s.glb" % n
	if not ResourceLoader.exists(p):
		return r
	var s: Node3D = load(p).instantiate()
	r.add_child(s)
	var parts := {}
	var rs := {}
	for m in s.find_children("*", "MeshInstance3D", true, false):
		_vm(m)
		var nm: String = m.name.to_lower().trim_suffix("_")
		m.material_override = M.view("service_pistol") if (n == "pistol" and nm != "hell") else M.view(n)
		parts[nm] = m
		rs[nm] = m.transform
	r.set_meta("parts", parts)
	r.set_meta("rest", rs)
	return r
func part(n: String) -> Node3D:
	return gun.get_meta("parts", {}).get(n) if gun else null
func offs(n: String, o: Vector3, rot := Vector3.ZERO) -> void:
	var p := part(n)
	if p:
		var r: Transform3D = gun.get_meta("rest")[n]
		p.transform = Transform3D(Basis.from_euler(rot), o) * r
func equip(w: String, force := false) -> void:
	if not (w in G.run.weapons) or (w == cur and not force):
		return
	nextw = w
	rel = -1
	S.play("holster", -12)
func _swap() -> void:
	if gun:
		gun.visible = false
	cur = nextw
	nextw = ""
	G.run.cur = cur
	if not guns.has(cur):
		guns[cur] = _load(cur)
	gun = guns[cur]
	gun.visible = true
	var hl = part("hell")
	if hl:
		hl.visible = G.forged(cur)
	for m in gun.get_meta("parts", {}).values():
		m.material_override = M.view("service_pistol") if (cur == "pistol" and m != hl) else M.view(cur)
	S.play("draw_" + cur if S.lib.has("draw_" + cur) else "draw", -8)
	UI.ammo_t = 4
func drop() -> void:
	nextw = ""
	cur = ""
	var tw := create_tween()
	tw.tween_property(self, "position", Vector3(.1, -.6, .1), .5)
func zoom() -> float:
	return Data.W[cur].zoom if cur else .85
func busy_reload() -> bool:
	return rel >= 0
func spread_px() -> float:
	return 7.0 + (Data.W[cur].spread * 9.0 if cur else 0.0) * lerpf(1.0, .35, ads) + spread * 9.0
func sway_in(v: Vector2) -> void:
	sway_v += v * .0009
func reach() -> void:
	reach_t = 0.0
func cast(k: String) -> void:
	cast_t = 0.0
	cast_k = k
func dip() -> void:
	dip_t = 0.0

func _process(d: float) -> void:
	if pl.dead:
		return
	var rd := d / maxf(Engine.time_scale, .05)
	var gd := d * (1.0 + G.hush * 1.2)
	_timers(gd, rd)
	var free: bool = not (pl.locked or G.cinematic or UI.is_open())
	if free:
		_inp(gd)
	else:
		trig = false
	_flame(trig and cur == "vigil" and cd > 0 and rel < 0)
	_pose(gd, rd)
	act = move_toward(act, 0, rd)
	muzzle.light_energy = move_toward(muzzle.light_energy, 0, rd * 130)
func _timers(gd: float, rd: float) -> void:
	cd -= gd
	altcd -= gd
	buff -= rd
	spread = lerpf(spread, clampf(pl.speeds * .16, 0, 1.4) + (1.5 if not pl.is_on_floor() and not pl.swim else 0.0), 1 - exp(-6 * gd))
	heat = move_toward(heat, 0, gd * .22)
	up = move_toward(up, 0.0 if (nextw or pl.swim or G.cinematic) else 1.0, rd * (4.6 if nextw else 3.4))
	if nextw and up <= .02:
		_swap()
	if rel >= 0:
		_reload_tick(gd)
	if melee_t >= 0:
		melee_t += gd * 2.4
		if melee_t > .30 and not melee_hit:
			melee_hit = true
			_melee()
	if melee_t > 1:
		melee_t = -1
	if cast_t >= 0:
		cast_t += rd * 1.7
		if cast_t > 1:
			cast_t = -1
	if reach_t >= 0:
		reach_t += rd * 2.4
		if reach_t > 1:
			reach_t = -1
	if dip_t >= 0:
		dip_t += rd * 1.1
		if dip_t > 1:
			dip_t = -1
	if bomb_t >= 0:
		bomb_t += gd * 1.9
		if bomb_t > .5 and not bomb_n:
			bomb_n = true
			_throw()
	if bomb_t > 1:
		bomb_t = -1
func _inp(d: float) -> void:
	var b = pl.bot_brain
	for i in 8:
		if Input.is_action_just_pressed("w%d" % (i + 1)):
			equip(Data.ORDER[i])
	if Input.is_action_just_pressed("wnext"):
		_cyc(1)
	if Input.is_action_just_pressed("wprev"):
		_cyc(-1)
	if G.settings.toggle_aim:
		if Input.is_action_just_pressed("aim"):
			toggle_ads = not toggle_ads
	var want: bool = (toggle_ads if G.settings.toggle_aim else pl.inp("aim")) and cur != "" and rel < 0 and not pl.sprinting and melee_t < 0 and up > .8
	ads = move_toward(ads, 1.0 if want else 0.0, d * 5.5)
	if Input.is_action_just_pressed("melee") or (b and b.tap("melee")):
		if melee_t < 0 and not pl.swim:
			melee_t = 0
			melee_hit = false
			S.play("knife_swing", -4)
	if Input.is_action_just_pressed("bomb") or (b and b.tap("bomb")):
		if G.run.bomb > 0 and bomb_t < 0 and not pl.swim:
			bomb_t = 0
			bomb_n = false
			G.run.bomb -= 1
			UI.ammo_t = 4
			S.play("bomb_pin", -6)
	if cur == "" or up < .85:
		trig = false
		return
	if Input.is_action_just_pressed("reload") or (b and b.tap("reload")):
		start_reload()
	var W: Dictionary = Data.W[cur]
	var held: bool = pl.inp("fire")
	var just: bool = held and not trig
	trig = held
	if just:
		buff = .22
	if rel >= 0 and just and W.get("shell", false) and G.run.clip[cur] > 0:
		rel = -1
	if (held and W.auto) or buff > 0:
		if cd <= 0 and rel < 0 and melee_t < 0 and bomb_t < 0:
			buff = 0
			fire()
	if Input.is_action_just_pressed("alt") or (b and b.tap("alt")):
		if altcd <= 0 and rel < 0:
			alt()
func _cyc(s: int) -> void:
	var L: Array = Data.ORDER.filter(func(w): return w in G.run.weapons)
	if L.size() < 2:
		return
	equip(L[posmod(L.find(nextw if nextw else cur) + s, L.size())])
func muz() -> Vector3:
	return gun.global_transform * H[cur].muz if gun else pl.eye()

# ------------------------------------------------------------------ firing
func fire() -> void:
	var W: Dictionary = Data.W[cur]
	if G.run.clip.get(cur, 0) <= 0:
		S.play("dry", -6)
		cd = .25
		start_reload()
		return
	G.run.clip[cur] -= 1
	cd = W.rate
	UI.ammo_t = 4
	act = 1.0
	var dm: float = W.dmg * (1.25 if G.has("i8") and G.forged(cur) else 1.0)
	var km := (.5 if G.has("i3") and ads > .5 else 1.0) * lerpf(1.0, .7, ads)
	pl.recoil(W.kick * km)
	rec_v += Vector3(randf_range(-.02, .02), .02, .11) * W.kick * .55
	heat = minf(heat + W.kick * .02, 1)
	G.level.noise(pl.global_position, 34.0 * W.loud)
	var sp: float = (W.spread * lerpf(1.0, .32, ads) + spread * lerpf(1.0, .3, ads)) * (.5 if G.has("i3") and ads > .5 else 1.0)
	var m := muz()
	var f: Vector3 = pl.fwd()
	if W.get("flame", false):
		_burn(dm, m, f)
		return
	S.play("fire_" + cur, 1.0, .04)
	S.at("tail_" + G.level.tail, pl.eye(), -5 + W.loud * 2, 90, .03)
	_flash(W)
	if cur != "harpoon":
		pl.shake(.05 * W.loud)
		if W.loud > 1.4:
			UI.flash = .025
	match cur:
		"harpoon":
			Proj.spawn("spear", pl.eye() + f * .4, _dir(f, sp) * 78.0, {dmg = dm, own = pl, limb = 3.0, from = m})
		"censer":
			Proj.spawn("censer", m, _dir(f, sp) * 27.0 + Vector3.UP * 2.0, {dmg = dm, own = pl, r = 5.4})
		"choir":
			Proj.spawn("note", m, _dir(f, sp) * 62.0, {dmg = dm, own = pl, pierce = 2})
		_:
			for i in W.get("pellets", 1):
				_shot(pl.eye(), _dir(f, sp), dm, W, m, i)
			if cur != "revolver":
				var p := gun.global_transform * Vector3(.025, .06, .02)
				Fx.casing(p, pl.cam.global_basis * Vector3(randf_range(1.2, 2.2), randf_range(1.2, 2.0), randf_range(-.3, .5)) + pl.velocity, "shell" if cur == "shotgun" else "brass")
	if cur == "shotgun":
		get_tree().create_timer(.26).timeout.connect(func(): S.play("pump", -3))
func _dir(f: Vector3, deg: float) -> Vector3:
	var a := randf() * TAU
	var r := deg_to_rad(deg) * sqrt(randf()) * .62
	var b: Basis = pl.cam.global_basis
	return (f + b.x * cos(a) * r + b.y * sin(a) * r).normalized()
func _flash(W: Dictionary) -> void:
	var m := muz()
	muzzle.position = to_local(m) + Vector3(0, .02, -.1)
	muzzle.light_color = Color(1, .72, .42) if cur != "choir" else Color(.75, .85, 1)
	muzzle.light_energy = 5.5 * W.loud
	var f: Vector3 = pl.fwd()
	if cur == "choir":
		Fx.burst("soul", m, f, .4, .5)
		return
	if cur != "harpoon":
		Fx.burst("muzzle", m + f * .05, f, 1, W.loud)
		Fx.burst("sparks", m, f, .4, .6)
	Fx.burst("wisp", m, f + Vector3.UP * .4, 1, W.loud)
static func trace(o: Vector3, dirv: Vector3, rng: float, skip: Array = []) -> Dictionary:
	var h := G.ray(o, o + dirv * rng, 1)
	var L: float = h.position.distance_to(o) if h else rng
	var best := {}
	for e in G.get_tree().get_nodes_in_group("enemy"):
		if e in skip:
			continue
		var q: Dictionary = e.ray_test(o, dirv, L)
		if q and q.t < L:
			L = q.t
			best = q
			best.e = e
	for b in G.get_tree().get_nodes_in_group("breakable"):
		var v: Vector3 = b.global_position + b.get_meta("c", Vector3.ZERO) - o
		var t := v.dot(dirv)
		if t > 0 and t < L and (v - dirv * t).length() < b.get_meta("r", .35):
			L = t
			best = {b = b, pos = o + dirv * t, t = t}
	if best:
		return best
	if h:
		h.t = L
		h.pos = h.position
		return h
	return {}
func _shot(o: Vector3, dv: Vector3, dm: float, W: Dictionary, m: Vector3, i := 0, bounce := 0, seen: Array = []) -> void:
	var n: int = 1 + int(W.get("pierce", 0)) + (3 if bounce > 0 else 0)
	var end = o + dv * W.range
	var cs := o
	var hits := []
	while n > 0:
		var h := trace(cs, dv, W.range, hits + seen)
		if h.is_empty():
			break
		end = h.pos
		if h.has("e"):
			var fall := clampf(1.25 - h.t / (W.range * .8), .35, 1.0) if W.get("pellets", 1) > 1 else 1.0
			_hit(h, dv, dm * fall, W)
			hits.append(h.e)
			cs = h.pos
			n -= 1
			if W.get("pierce", 0) == 0 and bounce == 0:
				break
		elif h.has("b"):
			h.b.hit(dm, {pos = h.pos, dir = dv, kind = "bullet"})
			break
		else:
			Fx.impact(h, dv, 1.5 if dm > 60 else 1.0)
			if bounce > 0:
				var nd := dv.bounce(h.normal)
				var tg = null
				var bd := 30.0
				for e in get_tree().get_nodes_in_group("enemy"):
					var v: Vector3 = e.center() - h.pos
					if v.length() < bd and not (e in hits) and G.sees(h.pos + h.normal * .1, e.center()):
						bd = v.length()
						tg = e
				if tg:
					nd = (tg.head_pos() - h.pos).normalized()
				Fx.tracer(m, h.pos, Color(5, .6, .2), .02, .5)
				_shot(h.pos + h.normal * .06, nd, dm * .85, W, h.pos, 0, bounce - 1, [])
				return
			break
	if i % 3 == 0:
		Fx.tracer(m, end, Color(5, 3.2, 1.3) if not G.forged(cur) else Color(6, 1.2, .3), .012 + dm * .00006 + G.hush * .012, .05 if bounce == 0 else .5)
func _hit(h: Dictionary, dv: Vector3, dm: float, W: Dictionary) -> void:
	var r: int = h.e.hit(dm, {pos = h.pos, dir = dv, part = h.part, force = W.force, limb = W.limb, kind = "bullet", src = pl})
	UI.hitmark(r)
	if cur == "pistol" and G.forged("pistol") and is_instance_valid(h.e) and not h.e.dead:
		h.e.marks = mini(h.e.marks + 1, 6)
		h.e.set_mark()
func _burn(dm: float, m: Vector3, f: Vector3) -> void:
	muzzle.position = to_local(m)
	muzzle.light_color = Color(1, .5, .16)
	muzzle.light_energy = 5
	if randf() < .5:
		Proj.spawn("lick", m, f * 13.0 + G.rv(1.4) + pl.velocity * .5, {dmg = 0, own = pl})
	for e in get_tree().get_nodes_in_group("enemy"):
		var v: Vector3 = e.center() - pl.eye()
		var L := v.length()
		if L < 9.5 + e.radius and f.dot(v / L) > .86 - .3 / maxf(L, 1) and G.sees(pl.eye(), e.center()):
			e.hit(dm * (1.3 - L / 14.0), {pos = e.center() + G.rv(.2), dir = f, force = .4, kind = "fire", burn = 3.5, src = pl, quiet = true})
			if randf() < .2:
				UI.hitmark(0)
	for b in get_tree().get_nodes_in_group("breakable"):
		if (b.global_position - pl.eye()).length() < 8 and f.dot((b.global_position - pl.eye()).normalized()) > .9:
			b.hit(dm, {pos = b.global_position, dir = f, kind = "fire"})
func _flame(on: bool) -> void:
	if on and not flame_snd:
		flame_snd = S.play("flame_loop", 0, 0)
	elif not on and flame_snd:
		flame_snd.stop()
		flame_snd = null
		S.play("flame_end", -4)

func alt() -> void:
	if not G.forged(cur):
		S.ui("ui_deny")
		return
	var k := .5 if G.has("i8") else 1.0
	var C: int = G.run.clip[cur]
	var cost: int = ceili({pistol = 0, shotgun = 3, carbine = 9, harpoon = 0, revolver = 2, censer = 2, vigil = 40, choir = 8}[cur] * k)
	if C < cost:
		S.play("dry", -6)
		start_reload()
		return
	var W: Dictionary = Data.W[cur]
	var f: Vector3 = pl.fwd()
	var m := muz()
	altcd = 1.1
	UI.ammo_t = 4
	G.level.noise(pl.global_position, 40)
	match cur:
		"pistol":
			var any := false
			for e in get_tree().get_nodes_in_group("enemy"):
				if e.marks > 0:
					any = true
					var n: int = e.marks
					e.marks = 0
					e.set_mark()
					Fx.burst("sparks", e.center())
					Fx.burst("fireball", e.center(), Vector3.UP, .6, .5)
					Fx.flash(e.center(), Color(1, .5, .15), 8, 8, .2)
					e.hit(38.0 * n, {pos = e.center(), dir = f, force = 4.0 * n, kind = "mark", limb = 2.0, src = pl})
			if any:
				S.play("alt_pistol", 1)
				pl.shake(.25)
			else:
				S.ui("ui_deny")
			return
		"shotgun":
			S.play("alt_shotgun", 2)
			_flash(W)
			pl.recoil(9)
			pl.shake(.35)
			for i in 12:
				Proj.spawn("lick", m, _dir(f, 26) * randf_range(10, 17), {dmg = 0, own = pl})
			for i in 7:
				Proj.spawn("ichor", m, _dir(f, 20) * randf_range(9, 16) + Vector3.UP * 2, {dmg = 12, own = pl})
			for e in get_tree().get_nodes_in_group("enemy"):
				var v: Vector3 = e.center() - pl.eye()
				if v.length() < 9 and f.dot(v.normalized()) > .72 and G.sees(pl.eye(), e.center()):
					e.hit(95.0 * (1.2 - v.length() / 11.0), {pos = e.center(), dir = f, force = 16.0, kind = "fire", burn = 6.0, limb = 2.0, src = pl})
		"carbine":
			S.play("alt_carbine", 1)
			var T := get_tree().get_nodes_in_group("enemy").filter(func(e): return f.dot((e.center() - pl.eye()).normalized()) > .55)
			T.sort_custom(func(a, b): return f.dot((a.center() - pl.eye()).normalized()) > f.dot((b.center() - pl.eye()).normalized()))
			for i in 3:
				Proj.spawn("stigma", m, _dir(f, 16) * 24.0, {dmg = 62.0, own = pl, tgt = T[i % T.size()] if T.size() else null})
			pl.recoil(3)
		"harpoon":
			spears = spears.filter(func(s): return is_instance_valid(s))
			if spears.is_empty():
				S.ui("ui_deny")
				return
			for s in spears:
				Fx.explode(s.global_position, 5.5, 190, pl, Color(1, .35, .12))
				s.queue_free()
			spears.clear()
			return
		"revolver":
			S.play("alt_revolver", 2)
			_flash(W)
			pl.recoil(12)
			pl.shake(.4)
			UI.flash = .08
			_shot(pl.eye(), f, W.dmg * 1.5, W, m, 0, 4)
		"censer":
			S.play("alt_censer", 1)
			_flash(W)
			pl.recoil(6)
			Proj.spawn("censer", m, f * 24.0 + Vector3.UP * 2.0, {dmg = 90, own = pl, r = 4.5, field = true})
		"vigil":
			S.play("alt_vigil", 1)
			var a: Vector3 = pl.global_position + Vector3(f.x, 0, f.z).normalized() * 4.0
			var sd := Vector3(-f.z, 0, f.x).normalized()
			for i in range(-4, 5):
				var p := a + sd * i * 1.15
				var h := G.ray(p + Vector3.UP * 1.5, p + Vector3.DOWN * 3, 1)
				if h and G.sees(pl.eye(), h.position + Vector3.UP * .6):
					Haz.make(h.position, 1.1, 34.0, 7.0, "fire", pl)
		"choir":
			S.play("alt_choir", 2)
			pl.recoil(8)
			pl.shake(.3)
			Proj.spawn("black", m, f * 15.0, {dmg = 210, own = pl})
	G.run.clip[cur] = maxi(C - cost, 0)
	act = 1.0
	rec_v += Vector3(0, .03, .5)
func _melee() -> void:
	var f: Vector3 = pl.fwd()
	var h := trace(pl.eye(), f, 2.3)
	if not h.has("e"):
		for e in get_tree().get_nodes_in_group("enemy"):
			var v: Vector3 = e.center() - pl.eye()
			if v.length() < 2.3 + e.radius and f.dot(v.normalized()) > .62:
				h = {e = e, pos = e.center() - v.normalized() * e.radius, part = "torso"}
				break
	pl.shake(.14)
	var dm := 48.0 * (2.0 if G.has("f6") else 1.0)
	if pl.slide > 0:
		dm *= 1.8
	if h.has("e"):
		var was: bool = h.e.dead
		UI.hitmark(h.e.hit(dm, {pos = h.pos, dir = f, part = h.part, force = 11.0 if pl.slide <= 0 else 22.0, limb = 1.5, kind = "melee", src = pl, stagger = true}))
		S.play("knife_flesh", 0)
		Fx.burst("blood", h.pos, -f)
		if G.has("f3") and h.e.dead and not was:
			G.run.hp = minf(G.run.hp + 12, G.max_hp())
	elif h.has("b"):
		h.b.hit(dm, {pos = h.pos, dir = f, kind = "melee"})
	elif h:
		S.play("knife_stone", -4)
		Fx.burst("sparks", h.pos, h.normal)
func _throw() -> void:
	S.play("throw", -4)
	Proj.spawn("bomb", pl.eye() + pl.cam.global_basis * Vector3(-.2, 0, -.4), pl.fwd() * 13.5 + Vector3.UP * 3.4 + pl.velocity * .4, {dmg = 170, own = pl, r = 5.6, twice = G.has("i7")})

# ------------------------------------------------------------------ reloads
func start_reload() -> void:
	if rel >= 0 or cur == "":
		return
	var W: Dictionary = Data.W[cur]
	if G.run.clip[cur] >= W.mag or G.run.ammo[cur] <= 0:
		if G.run.ammo[cur] <= 0 and G.run.clip[cur] <= 0:
			if not S.busy() and randf() < .3:
				S.say(["cb1", "cb5"].pick_random())
		return
	rel = 0
	ads = 0
	S.play("reload_%s_a" % cur, -3)
func _reload_tick(d: float) -> void:
	var W: Dictionary = Data.W[cur]
	var p := rel
	rel += d / W.reload * (1.33 if G.has("i1") else 1.0)
	if W.get("shell", false):
		if p < .6 and rel >= .6:
			G.run.clip[cur] += 1
			G.run.ammo[cur] -= 1
			UI.ammo_t = 4
			S.play("shell_in", -3)
		if rel >= 1:
			rel = 0.0 if (G.run.clip[cur] < W.mag and G.run.ammo[cur] > 0) else -1.0
			if rel < 0:
				S.play("pump", -3)
				act = .8
				cd = .3
		return
	if p < .5 and rel >= .5:
		S.play("reload_%s_b" % cur, -2)
	if p < .82 and rel >= .82:
		S.play("reload_%s_c" % cur, -2)
		rec_v += Vector3(0, -.02, .10)
	if rel >= 1:
		var n := mini(W.mag - G.run.clip[cur], G.run.ammo[cur])
		G.run.clip[cur] += n
		G.run.ammo[cur] -= n
		rel = -1
		UI.ammo_t = 4

# ------------------------------------------------------------------ pose
static func bump(x: float, a: float, b: float, c: float, e: float) -> float:
	return smoothstep(a, b, x) * (1.0 - smoothstep(c, e, x))
func _pose(d: float, rd: float) -> void:
	sway_v = sway_v.lerp(Vector2.ZERO, 1 - exp(-12 * rd))
	sway = sway.lerp(sway_v * 6.0, 1 - exp(-10 * rd))
	rec_v -= rec * 260.0 * d
	rec_v *= exp(-17.0 * d)
	rec += rec_v * d * 1.6
	var ae := smoothstep(0.0, 1.0, ads)
	var bk := clampf(pl.speeds / 5.5, 0, 1.1) * (1.0 if pl.is_on_floor() else 0.0) * lerpf(1.0, .10, ae)
	var b: float = pl.bob
	var h: Dictionary = H.get(cur, {hip = Vector3(.14, -.2, -.35), ads = Vector3(0, -.1, -.3), grip = Vector3.ZERO, fore = Vector3.ZERO, muz = Vector3.ZERO})
	var pos: Vector3 = h.hip.lerp(h.ads, ae)
	var spr := 1.0 if pl.sprinting else 0.0
	spin = lerpf(spin, spr, 1 - exp(-9 * rd))
	pos += Vector3(cos(b * .5) * .011, -absf(sin(b * .5)) * .013, 0) * bk + Vector3(-sway.x, sway.y, 0) * lerpf(.55, .2, ae) + Vector3(sin(G.t * .9) * .0012, sin(G.t * 1.3) * .0018, 0) * lerpf(1, .5, ae)
	pos += Vector3(rec.x * .4, rec.y * .3, rec.z) * lerpf(1.0, .75, ae)
	pos += Vector3(-.03, -.035, .04) * spin
	var rot := Vector3(rec.z * .85 + sway.y * .9, -sway.x * 1.4, -sway.x * 1.2 + cos(b * .5) * .010 * bk) + Vector3(-.10, .62, .12) * spin
	rot.z += pl.crouch * .06 * (1 - ae)
	rot.x += h.get("ax", 0.0) * ae
	var lb := 0.0
	var lt := Vector3(-.16, -.42, -.10)
	var fore: Vector3 = h.fore
	var tilt := 0.0
	if gun:
		for k in gun.get_meta("rest", {}):
			if k != "hell":
				gun.get_meta("parts")[k].transform = gun.get_meta("rest")[k]
		if act > 0:
			match cur:
				"pistol":
					offs("slide", Vector3(0, 0, .024) * bump(1 - act, .0, .03, .06, .14))
					offs("hammer", Vector3.ZERO)
				"shotgun":
					offs("pump", Vector3(0, 0, .085) * bump(1 - act, .30, .42, .52, .68))
					offs("bolt", Vector3(0, 0, .06) * bump(1 - act, .30, .42, .52, .68))
					fore += Vector3(0, 0, .085) * bump(1 - act, .30, .42, .52, .68)
					rot.z += .10 * bump(1 - act, .25, .45, .5, .75)
				"carbine":
					offs("bolt", Vector3(0, 0, .035) * bump(1 - act, 0, .03, .05, .1))
				"choir":
					offs("bellows", Vector3(0, 0, -.03) * bump(1 - act, 0, .08, .15, .4))
		if cur == "harpoon":
			var sp = part("spear")
			if sp:
				sp.visible = G.run.clip.get("harpoon", 0) > 0 or rel > .55
		if cur == "revolver":
			var cy = part("cylinder")
			if cy:
				var a := (6 - int(G.run.clip.get(cur, 0))) * TAU / 6.0 - (smoothstep(0, .3, act) * TAU / 6.0 if act > .6 else 0.0)
				var c := Vector3(0, .046, 0)
				cy.transform = Transform3D(Basis.IDENTITY, c) * Transform3D(Basis(Vector3.BACK, a), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -c) * gun.get_meta("rest")["cylinder"]
		if rel >= 0:
			var x := rel
			tilt = bump(x, 0, .18, .8, 1.0)
			lb = bump(x, .10, .30, .52, .78)
			pos += Vector3(-.02, .02, .03) * tilt
			rot += Vector3(.26, .16, -.38) * tilt
			match cur:
				"pistol", "carbine":
					var o := Vector3(0, -.30, .05) * smoothstep(.16, .34, x) * (1 - smoothstep(.46, .66, x))
					offs("mag", o)
					var mp = part("mag")
					if mp:
						mp.visible = not (x > .33 and x < .46)
						offs("slide" if cur == "pistol" else "bolt", Vector3(0, 0, .028) * bump(x, .02, .06, .82, .86))
						fore = fore.lerp(Vector3(-.01, -.16, -.03) if cur == "pistol" else Vector3(-.01, -.20, -.07), bump(x, .3, .5, .66, .8))
				"shotgun":
					lb = 1.0 - bump(x, .25, .5, .7, .95)
					fore = Vector3(-.01, -.055, .06)
					rot += Vector3(.10, .1, -.25)
					tilt = 1
				"revolver":
					var cy = part("cylinder")
					var op := bump(x, .08, .2, .74, .84)
					if cy:
						cy.transform = cy.transform.translated(Vector3(-.030, -.012, 0) * op)
						fore = fore.lerp(Vector3(-.06, .02, -.01), op)
				"harpoon":
					var sp = part("spear")
					if sp:
						offs("spear", Vector3(0, 0, -.42) * (1 - smoothstep(.5, .85, x)))
						sp.visible = x > .5
						fore = fore.lerp(Vector3(-.02, .02, -.62 + .3 * smoothstep(.55, .85, x)), bump(x, .4, .55, .82, .95))
				"censer":
					offs("barrel", Vector3(0, 0, -.05) * tilt)
					fore = fore.lerp(Vector3(-.03, .02, -.05), bump(x, .35, .5, .7, .9))
				"choir":
					offs("bellows", Vector3(0, 0, .05 * sin(x * 20)) * tilt)
		var K := M.view(cur)
		K.set_shader_parameter("heat", heat * (.8 if cur != "vigil" else 1.6))
	var mm := bump(melee_t, 0, .12, .5, 1.0) if melee_t >= 0 else 0.0
	var cc := bump(cast_t, 0, .15, .55, 1.0) if cast_t >= 0 else 0.0
	var bb := bump(bomb_t, 0, .2, .6, 1.0) if bomb_t >= 0 else 0.0
	var rr := bump(reach_t, 0, .3, .5, 1.0) if reach_t >= 0 else 0.0
	var dd := bump(dip_t, 0, .2, .7, 1.0) if dip_t >= 0 else 0.0
	var busy := maxf(maxf(mm, cc), maxf(bb, maxf(rr, dd)))
	pos += Vector3(.05, -.05, .05) * busy
	rot += Vector3(-.12, -.25, -.12) * mm
	var e := 1.0 - smoothstep(0, 1, up)
	pos += Vector3(.03, -.34, .08) * e
	rot.x += -.9 * e
	if gun:
		gun.transform = Transform3D(Basis.from_euler(Vector3(rot.x, rot.y, rot.z)), pos)
	_arms(rd, h, fore, lb, lt, mm, cc, bb, rr, dd, ae)
func _arms(rd: float, h: Dictionary, fore: Vector3, lb: float, lt: Vector3, mm: float, cc: float, bb: float, rr: float, dd: float, ae: float) -> void:
	if not sk:
		return
	var gt: Transform3D = gun.transform if gun else Transform3D(Basis.IDENTITY, Vector3(.14, -.5, -.3))
	var lamp1: bool = pl.lamp_on and (cur == "" or h.get("one", false)) and G.run.lantern and not pl.swim
	var show_r := cur != "" and up > .01
	var gr: Transform3D = Transform3D(gt.basis, gt * h.grip) if show_r else Transform3D(Basis.IDENTITY, Vector3(.28, -.62, -.08))
	var gb := gr.basis
	_solve("r", Vector3(.19, -.24, .10), gr.origin, gb * Vector3(-.12, .06, -1), gb * Vector3(-1, -.10, .06), Vector3(.7, -1, .25))
	var p2: Vector3 = gt * fore
	var fd: Vector3
	var pd: Vector3
	if h.get("sup", false):
		fd = gt.basis * Vector3(.42, .10, -.9)
		pd = gt.basis * Vector3(.95, .20, .30)
	else:
		fd = gt.basis * Vector3(.62, .30, -.72)
		pd = gt.basis * Vector3(.25, 1, .10)
	var cu := .85
	if cur == "" and not lamp1:
		p2 = Vector3(-.28, -.62, -.08)
	lan_v = move_toward(lan_v, 1.0 if lamp1 else 0.0, rd * 4.5)
	var ls := smoothstep(0.0, 1.0, lan_v) * (1 - maxf(maxf(mm, bb), maxf(rr, maxf(dd, lb))))
	var lp = Vector3(-.330 + cos(pl.bob * .5) * .010, .020 - absf(sin(pl.bob * .5)) * .012, -.62) + Vector3(-sway.x, sway.y, 0) * .4 + Vector3(.06, .10, -.10) * pl.focus - Vector3(.05, .05, 0) * ae
	if lan_v > .01:
		p2 = p2.lerp(lp + Vector3(-.01, .015, .085), ls)
		fd = fd.lerp(Vector3(.12, -.22, -1), ls)
		pd = pd.lerp(Vector3(.25, -1, .1), ls)
	if lb > 0:
		p2 = p2.lerp(lt, lb)
		fd = fd.lerp(Vector3(.3, -.5, -.8), lb)
	if mm > 0:
		var x := smoothstep(.08, .62, melee_t)
		p2 = p2.lerp(Vector3(lerpf(-.42, .30, x), lerpf(.02, -.14, x), -.42 - .12 * sin(x * PI)), mm)
		fd = fd.lerp(Vector3(.9, .1, -.5), mm)
		pd = pd.lerp(Vector3(.2, -.2, 1), mm)
		cu = 1.15
	if bb > 0:
		var x := smoothstep(.1, .6, bomb_t)
		p2 = p2.lerp(Vector3(-.26, lerpf(-.10, .16, sin(x * PI * .7)), lerpf(-.22, -.60, x)), bb)
		fd = fd.lerp(Vector3(0, .5, -1), bb)
		pd = pd.lerp(Vector3(.5, .2, -.8), bb)
	if rr > 0:
		p2 = p2.lerp(Vector3(-.12, -.10, -.56), rr)
		fd = fd.lerp(Vector3(.1, .2, -1), rr)
		pd = pd.lerp(Vector3(.2, -1, -.2), rr)
		cu = lerpf(cu, .2, rr)
	if dd > 0:
		p2 = p2.lerp(Vector3(-.10, -.10 + .05 * dd, -.24), dd)
		fd = fd.lerp(Vector3(.5, .8, -.1), dd)
		pd = pd.lerp(Vector3(.8, -.2, .5), dd)
		cu = 1.0
	if cc > 0:
		p2 = p2.lerp(Vector3(-.10, -.07, -.52) + G.rv(.004), cc)
		fd = fd.lerp(Vector3(.1, .9, -.4), cc)
		pd = pd.lerp(Vector3(0, .2, -1), cc)
		cu = lerpf(cu, .28, cc)
	_solve("l", Vector3(-.19, -.24, .10), p2, fd, pd, Vector3(-.4, -1, .3))
	curl.l = lerpf(curl.l, cu, 1 - exp(-14 * rd))
	_fingers("l", curl.l)
	_fingers("r", .92)
	M.view("arms").set_shader_parameter("veins", maxf(cc, pl.caul_v * .8) + G.dread01() * G.dread01() * .55)
	M.view("arms").set_shader_parameter("blood", clampf(.08 + UI.lens * .7, 0, .8))
	var ht := hand_x("l")
	lan.visible = lan_v > .05 and ls > .3
	if lan.visible:
		var sw := Vector3(sway.y * 2 + pl.velocity.dot(pl.global_basis.z) * .012, 0, sway.x * 2.5 + sin(pl.bob * .5) * .06)
		lan.transform = Transform3D(Basis.from_euler(sw), ht * Vector3(0, 0, 0) + _hand_dir("l") * .085 + Vector3(0, -.012, 0))
	knife.visible = mm > .15
	if knife.visible:
		knife.transform = Transform3D(Basis.looking_at(Vector3(.55, .5, -.7), Vector3.UP), ht.origin + _hand_dir("l") * .08)
	bombm.visible = bb > .1 and bomb_t < .5
	if bombm.visible:
		bombm.transform = Transform3D(Basis.IDENTITY, ht.origin + _hand_dir("l") * .10 + Vector3(0, .03, 0))
	var to_r := Vector3(.06, .02, 0)
func hand_x(s: String) -> Transform3D:
	return arms.transform * _skx() * sk.get_bone_global_pose(bi["hand_" + s])
func _hand_dir(s: String) -> Vector3:
	return (arms.transform * _skx() * sk.get_bone_global_pose(bi["middle_01_" + s]).origin - arms.transform * _skx() * sk.get_bone_global_pose(bi["hand_" + s]).origin).normalized()
var _skc := Transform3D.IDENTITY; var _skd := false
func _skx() -> Transform3D:
	if not _skd:
		_skd = true
		var n: Node = sk
		_skc = Transform3D.IDENTITY
		while n != arms:
			_skc = n.transform * _skc
			n = n.get_parent()
	return _skc
static func fr(x: Vector3, y: Vector3) -> Basis:
	x = x.normalized()
	y = (y - x * y.dot(x)).normalized()
	return Basis(x, y, x.cross(y))
func _solve(s: String, sh: Vector3, tgt: Vector3, fdir: Vector3, palm: Vector3, pole: Vector3) -> void:
	var inv := (arms.transform * _skx()).affine_inverse()
	var S0 := inv * sh
	var T0 := inv * tgt
	var ib := inv.basis
	fdir = ib * fdir
	palm = ib * palm
	pole = ib * pole
	var u: Transform3D = rest["upperarm_" + s]
	var l: Transform3D = rest["lowerarm_" + s]
	var h: Transform3D = rest["hand_" + s]
	var mid: Transform3D = rest["middle_01_" + s]
	var a := u.origin.distance_to(l.origin)
	var b := l.origin.distance_to(h.origin)
	var v := T0 - S0
	var L := clampf(v.length(), .08, (a + b) * .996)
	if v.length() > L:
		S0 = T0 - v.normalized() * L
		v = T0 - S0
	var x := v.normalized()
	var y := (pole - x * pole.dot(x)).normalized()
	var ca := (a * a + L * L - b * b) / (2 * a * L)
	var E := S0 + x * ca * a + y * sqrt(maxf(1 - ca * ca, 0)) * a
	var p0 := Vector3(0, 0, -1)
	var F0 := fr(l.origin - u.origin, p0)
	var F1 := fr(E - S0, y)
	# the collar would stretch when the arm reaches past its length: tuck it into the shoulder
	sk.set_bone_global_pose(bi["clavicle_" + s], Transform3D(rest["clavicle_" + s].basis.scaled(Vector3.ONE * .05), S0))
	sk.set_bone_global_pose(bi["upperarm_" + s], Transform3D(F1 * F0.inverse() * u.basis, S0))
	var G0 := fr(h.origin - l.origin, p0)
	var G1 := fr(T0 - E, y)
	var Rl := G1 * G0.inverse()
	var H0 := fr(mid.origin - h.origin, Vector3.DOWN)
	var H1 := fr(fdir, palm)
	var Hb := H1 * H0.inverse() * h.basis
	var dl := (T0 - E).normalized()
	var pa := Rl * Vector3.DOWN
	pa = (pa - dl * pa.dot(dl)).normalized()
	var pb := palm - dl * palm.dot(dl)
	if pb.length() > .1:
		var an := pa.signed_angle_to(pb.normalized(), dl)
		Rl = Basis(dl, clampf(an, -2.4, 2.4) * .55) * Rl
	sk.set_bone_global_pose(bi["lowerarm_" + s], Transform3D(Rl * l.basis, E))
	sk.set_bone_global_pose(bi["hand_" + s], Transform3D(Hb, T0))
func _fingers(s: String, c: float) -> void:
	var h: Transform3D = rest["hand_" + s]
	var fd: Vector3 = (rest["middle_01_" + s].origin - h.origin).normalized()
	var ax := fd.cross(Vector3.DOWN).normalized()
	var k := 0
	for f in ["index", "middle", "ring", "pinky"]:
		for i in [1, 2, 3]:
			var n := "%s_0%d_%s" % [f, i, s]
			if not bi.has(n):
				continue
			var R: Transform3D = sk.get_bone_rest(bi[n])
			var la: Vector3 = (rest[n].basis.inverse() * ax).normalized()
			var am: float = [0.0, .95, 1.25, .9][i] * c * (1.0 + k * .05)
			if s == "r" and f == "index" and i == 1:
				am *= .55
			sk.set_bone_pose_rotation(bi[n], R.basis.get_rotation_quaternion() * Quaternion(la, am))
		k += 1
	for i in [1, 2, 3]:
		var n := "thumb_0%d_%s" % [i, s]
		if bi.has(n):
			var R: Transform3D = sk.get_bone_rest(bi[n])
			var la: Vector3 = (rest[n].basis.inverse() * (ax * .35 + Vector3.UP * (.95 if s == "l" else -.95))).normalized()
			sk.set_bone_pose_rotation(bi[n], R.basis.get_rotation_quaternion() * Quaternion(la, [0, .55, .35, .45][i] * c))
