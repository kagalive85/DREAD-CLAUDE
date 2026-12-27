class_name Foes
## The eleven, and the one that follows.
static func make(k: String, o := {}) -> Enemy:
	var e: Enemy
	match k:
		"drowned":
			e = Drowned.new()
		"suppliant":
			e = Suppliant.new()
		"gorger":
			e = Gorger.new()
		"shriven":
			e = Shriven.new()
		"shade":
			e = Shade.new()
		"flagellant":
			e = Flagellant.new()
		"congregation":
			e = Congregation.new()
		"doorbearer":
			e = Doorbearer.new()
		"thurible":
			e = Thurible.new()
		"lamprey":
			e = Lamprey.new()
		"seraph":
			e = Seraph.new()
		"fathom":
			e = Fathom.new()
		_:
			e = Bosses.make(k)
	e.setup(k, o)
	return e

class Drowned extends Enemy:
	func _ready2() -> void:
		if opts.get("lying", false):
			state = "lying"
			anim("zombie-rise", 0)
			ap.seek(.01, true)
			ap.pause()
			sleeping = true
	func _seared(_l: float, d: float) -> void:
		hp -= 3 * d
	func ai(d: float) -> void:
		if state == "lying":
			stop(d)
			if alert >= 1 or (G.player and pl_d() < opts.get("trip", 4.5)):
				state = "rise"
				st = 0
				alert = 1
				hold = again("zombie-rise", 0, 1.25)
				vox("alert", 0)
			return
		if state == "rise":
			stop(d)
			if st > hold:
				state = "chase"
				st = 0
			return
		super(d)

class Suppliant extends Enemy:
	func _ready2() -> void:
		mod.custom = func(s: Skeleton3D):
			var i: int = bi["neck_01"]
			var g := s.get_bone_global_pose(i)
			s.set_bone_global_pose(i, Transform3D(Basis(g.basis.y.normalized(), PI) * g.basis, g.origin))
		if opts.get("ceiling", false):
			state = "ceil"
			rig.rotation = Vector3(0, PI, PI)
			rig.position.y = .1
			sleeping = true
			def = def.duplicate()
			def.fly = 0
	func ai(d: float) -> void:
		if state == "ceil":
			velocity = Vector3.ZERO
			anim("crawl", .1, .15)
			if alert >= 1 or pl_d() < opts.get("trip", 5.0):
				def.erase("fly")
				state = "drop"
				st = 0
				vox("alert", 3)
				alert = 1
				create_tween().tween_property(rig, "rotation", Vector3(0, PI, 0), .28)
			return
		if state == "drop":
			velocity.y -= 8 * d
			if is_on_floor() and st > .2:
				state = "chase"
				S.at("land_wet", global_position, 0)
			return
		super(d)
	func brain(d: float) -> void:
		match state:
			"windup":
				stop(d)
				turn(pl_v(), d, 12)
				anim("crawl", .1, .2)
				rig.position.y = -.12 * smoothstep(0, .3, st)
				if st > .42:
					state = "leap"
					st = 0
					atk_done = false
					vox("attack", 3)
					var v := pl_v()
					var L := maxf(Vector2(v.x, v.z).length(), 1)
					velocity = Vector3(v.x, 0, v.z).normalized() * clampf(L * 1.9, 6, 12) + Vector3.UP * clampf(3.2 + v.y * 1.5, 2, 7)
					rig.position.y = 0
					again("jump-attack", .08, 1.4)
			"leap":
				if not atk_done and center().distance_to(G.player.center()) < 1.35:
					atk_done = true
					G.player.hurt(def.dmg, center())
					S.at("hit_player", G.player.center())
					velocity *= -.25
					velocity.y = 2.5
				if st > .25 and is_on_floor():
					state = "chase"
					atk_cd = randf_range(.9, 2.0)
					st = 0
					anim("crawl", .1, 1.2)
				elif st > 2:
					state = "chase"
			"attack":
				attack_tick(d)
			_:
				state = "chase"
				var L := pl_d()
				goal = G.player.global_position if seen else last
				if seen and L < 6.5 and L > 1.2 and atk_cd <= 0:
					state = "windup"
					st = 0
				elif L < 1.4 and atk_cd <= 0:
					state = "windup"
					st = .2
				else:
					var sd := pl_v().cross(Vector3.UP).normalized() * sin(G.t * 2.2 + get_instance_id()) * 3.0
					steer(def.run, d) if L > 8 else _weave(sd, d)
					anim("crawl", .1, clampf(velocity.length() / def.rspd * .55, .3, 4.2))
				if not seen and see_t > 9:
					alert = .5
					state = "search"
					st = 0
	func _weave(sd: Vector3, d: float) -> void:
		goal += sd
		steer(def.run * (.8 if atk_cd > .5 else 1.0), d)

class Gorger extends Enemy:
	func brain(d: float) -> void:
		var L := pl_d()
		match state:
			"spit":
				stop(d)
				turn(pl_v(), d, 5)
				if st > .75 and not atk_done:
					atk_done = true
					_spit()
				if st > hold:
					state = "chase"
					atk_cd = randf_range(2.2, 3.8)
			"vomit":
				stop(d)
				turn(pl_v(), d, 2.0)
				if st > .5 and st < 1.8 and randf() < d * 26:
					Proj.spawn("bile", head_pos() + face * .3, face * randf_range(6, 9) + G.rv(1.2) + Vector3.UP, {dmg = 7, own = self})
				if st > 2.2:
					state = "chase"
					atk_cd = 2.5
			_:
				state = "chase"
				goal = G.player.global_position if seen else last
				if seen and atk_cd <= 0 and L < 4:
					state = "vomit"
					st = 0
					again("zombie-yell", .15, .9)
					vox("attack", 2)
				elif seen and atk_cd <= 0 and L < 22:
					state = "spit"
					st = 0
					atk_done = false
					hold = 1.7
					again("zombie-yell", .15, 1.3)
					vox("attack", 0)
				elif L < 6 and seen:
					goal = global_position - pl_v().normalized() * 4
					steer(def.run, d, pl_v())
					loco()
				elif L > 13 or not seen:
					steer(def.run, d)
					loco()
				else:
					stop(d)
					turn(pl_v(), d)
					loco()
	func _spit() -> void:
		for i in 3:
			var from := head_pos() + face * .3
			var to: Vector3 = G.player.center() + G.player.velocity * .5 * G.rng.randf()
			to += G.rv(.7) * i
			var v := to - from
			var T := clampf(v.length() / 13.0, .35, 1.4)
			Proj.spawn("bile", from, Vector3(v.x / T, v.y / T + 4.75 * T, v.z / T), {dmg = def.dmg * .7, own = self})
	func hit(dm: float, i := {}) -> int:
		if i.get("part", "") == "torso" and i.get("kind", "") != "fire":
			dm *= 1.35
		return super(dm, i)
	func die(dv: Vector3, force: float, k: String, dm: float) -> void:
		var c := center()
		super(dv, force, "blast", 100)
		Fx.burst("bile", c)
		Fx.burst("bile", c, G.rv(1))
		S.at("gorger_pop", c, 4, 50)
		Haz.make(global_position + Vector3.UP * .05, 2.6, 13, 5, "bile", self)
		for e in G.get_tree().get_nodes_in_group("enemy"):
			if e.center().distance_to(c) < 4.5:
				e.hit(120, {pos = e.center(), dir = (e.center() - c).normalized(), force = 14.0, kind = "blast"})
		if G.player.center().distance_to(c) < 3.6:
			G.player.hurt(30, c)

class Shriven extends Enemy:
	static var shooters := {}
	static var last_gren := 0.0
	static var last_bark := 0.0
	var gun: Node3D
	var ammo := 24
	var burst := 0
	var bt := 0.0
	var crouched := 0.0
	var spot := Vector3.ZERO
	var tactic := 0.0
	var panic := false
	var hushed := 0.0
	func _ready2() -> void:
		var at := BoneAttachment3D.new()
		at.bone_name = "hand_r"
		sk.add_child(at)
		gun = Node3D.new()
		at.add_child(gun)
		var g: Node3D = load("res://assets/weapons/carbine.glb").instantiate()
		gun.add_child(g)
		var v := M.view("carbine")
		var sm := StandardMaterial3D.new()
		sm.albedo_texture = v.get_shader_parameter("t_col")
		sm.metallic = .8
		sm.roughness = .45
		sm.normal_enabled = true
		sm.normal_texture = v.get_shader_parameter("t_nor")
		for m in g.find_children("*", "MeshInstance3D", true, false):
			if m.name.to_lower().begins_with("hell"):
				m.visible = false
			else:
				m.material_override = sm
		_fit_gun.call_deferred()
		ammo = randi_range(14, 24)
	# line the gun up with the rifle-idle pose: grip in the right hand, barrel through the left
	func _fit_gun() -> void:
		ap.play("rifle-fire")
		ap.seek(.05, true)
		sk.force_update_all_bone_transforms()
		var r := sk.get_bone_global_pose(bi["hand_r"])
		var l := sk.get_bone_global_pose(bi["hand_l"])
		var pr := r.origin + (sk.get_bone_global_pose(bi["middle_01_r"]).origin - r.origin) * .85
		var pl2 := l.origin + (sk.get_bone_global_pose(bi["middle_01_l"]).origin - l.origin) * .8
		var f := (pl2 - pr).normalized()
		f = (f + Vector3(0, 0, 1.2)).normalized()
		var b := Basis.looking_at(f, Vector3.UP)
		gun.transform = r.affine_inverse() * Transform3D(b, pr + b * Vector3(0, .055, -.10))
		anim(def.idle, 0)
	func muz() -> Vector3:
		return gun.global_transform * Vector3(0, .05, -.5)
	func _bark(k: String, n: int, p := .6) -> void:
		if G.t - last_bark > 2.4 and randf() < p:
			last_bark = G.t
			S.bark("sh_%s%d" % [k, randi() % n + 1], self, 2)
	func on_alert() -> void:
		_bark("spot", 3, 1.0)
		tactic = 0
	func on_hush() -> void:
		if alert >= 1 and randf() < .5:
			_bark("hush", 2, .8)
	func _disarm() -> void:
		drop_gun()
		def = def.duplicate()
		def.ai = "melee"
		def.idle = "idle-hurt"
		def.awalk = ["walk-injured"]
		def.arun = "sprint"
		def.atk = ["melee-hook"]
		def.dmg = 14
		def.reach = 1.6
	func drop_gun() -> void:
		if is_instance_valid(gun):
			if not gun.has_meta("off"):
				gun.set_meta("off", 1)
				gun.visible = false
				if G.level:
					G.level.drop_ammo(global_position + Vector3.UP * .4, "carbine", 6)
	func die(dv: Vector3, force: float, k: String, dm: float) -> void:
		for e in G.get_tree().get_nodes_in_group("enemy"):
			if e != self and e is Shriven and e.center().distance_to(center()) < 18:
				e._bark("down", 2, .5)
				if e.maxhp * .6 > e.hp or randf() < .2:
					e.panic = true
					e.tactic = 0
		shooters.erase(get_instance_id())
		drop_gun()
		super(dv, force, k, dm)
	func brain(d: float) -> void:
		if def.ai == "melee":
			chase_melee(d)
			return
		var L := pl_d()
		tactic -= d
		bt -= d
		crouched = move_toward(crouched, 0, d)
		mod.aimw = move_toward(mod.aimw, 1.0 if state == "fire" else 0.0, d * 4)
		var v: Vector3 = G.player.center() - muz()
		mod.aim = lerpf(mod.aim, atan2(v.y, Vector2(v.x, v.z).length()), 1 - exp(-8 * d))
		match state:
			"cover", "flank", "advance", "flee":
				var s := steer(def.run, d)
				loco()
				if global_position.distance_to(goal) < .9 or st > 7:
					state = "peek"
					st = 0
					hold = randf_range(.35, 1.1)
					if ammo <= 0:
						_reload()
				elif seen and L < 6 and state != "flee" and st > .6:
					state = "fire"
					st = 0
					_start_burst()
			"peek":
				stop(d)
				turn(last - global_position, d, 6)
				anim("crouch-idle", .22)
				if st > hold:
					if seen or G.sees(global_position + Vector3.UP * 1.62, G.player.eye()):
						if _token():
							state = "fire"
							st = 0
							_start_burst()
						else:
							hold = randf_range(.4, 1.0)
							st = 0
					elif see_t > 5:
						_pick()
					elif see_t < 4 and randf() < .5 and _token():
						state = "fire"
						st = 0
						_start_burst()
					else:
						hold = .5
						st = 0
			"fire":
				turn(G.player.global_position - global_position if seen else last - global_position, d, 9)
				if L > 7 or not seen:
					stop(d)
				else:
					var sd := face.cross(Vector3.UP) * (1.0 if get_instance_id() % 2 == 0 else -1.0)
					velocity.x = sd.x * 1.4
					velocity.z = sd.z * 1.4
				anim("rifle-fire", .15)
				if st > .32 and bt <= 0 and burst > 0:
					_shoot()
				if burst <= 0 and bt <= -.25:
					shooters.erase(get_instance_id())
					if ammo <= 0:
						_reload()
					elif randf() < .34 or panic:
						_pick()
					else:
						state = "peek"
						st = 0
						hold = randf_range(.5, 1.5) / G.diff().aim
			"reload":
				stop(d)
				anim("rifle-reload", .15, lens["rifle-reload"] / 2.1)
				if st > 2.1:
					ammo = 24
					state = "peek"
					st = 0
					hold = .3
			"gren":
				stop(d)
				turn(last - global_position, d, 9)
				if st > .62 and not atk_done:
					atk_done = true
					_throw()
				if st > 1.2:
					_pick()
			_:
				_pick()
	func _token() -> bool:
		for k in shooters.keys():
			if not is_instance_valid(instance_from_id(k)) or G.t - shooters[k] > 4:
				shooters.erase(k)
		if shooters.size() >= [1, 2, 3, 4][G.run.diff]:
			return false
		shooters[get_instance_id()] = G.t
		return true
	func _start_burst() -> void:
		burst = randi_range(3, 5) if not panic else 9
		bt = .12
	func _reload() -> void:
		state = "reload"
		st = 0
		_bark("reload", 2, .8)
		again("rifle-reload", .15)
		S.at("sh_reload", center(), -4, 25)
	func _shoot() -> void:
		if not is_instance_valid(gun):
			return
		burst -= 1
		ammo -= 1
		bt = .125
		var m := muz()
		var T: Vector3 = (G.player.center() + Vector3.UP * .25) if seen or see_t < .6 else last + Vector3.UP * 1.1
		var err = (.034 + .022 * clampf(G.player.speeds / 5.0, 0, 1.4) + .06 * G.hush + (.05 if panic else 0.0) + (.03 if st < .7 else 0.0)) / G.diff().aim
		var dv := (T - m).normalized()
		if G.ray(global_position + Vector3.UP * 1.3, m, 1):
			m = global_position + Vector3.UP * 1.45
		dv = (dv + G.rv(err)).normalized()
		Proj.spawn("bullet", m, dv * 74.0, {dmg = def.dmg, own = self})
		Fx.burst("muzzle", m, dv, 1, 1.2)
		Fx.flash(m, Color(1, .7, .38), 5, 9, .06)
		S.at("sh_fire", m, 3, 90, .05)
		if G.level:
			G.level.noise(m, 25)
	func _throw() -> void:
		last_gren = G.t
		var a := bone("hand_l") + Vector3.UP * .3
		var v := last + Vector3.UP * .2 - a
		var T := clampf(v.length() / 11.0, .6, 1.5)
		Proj.spawn("egren", a, Vector3(v.x / T, v.y / T + 6.5 * T, v.z / T), {dmg = 95, own = self})
	func _pick() -> void:
		st = 0
		if hp < maxhp * .3 and not panic and randf() < .4:
			panic = true
			_bark("panic", 2, 1)
		var L := pl_d()
		var P: Vector3 = G.player.global_position
		if panic and randf() < .6:
			state = "flee"
			goal = G.level.away(global_position, P, 11)
			repath = 0
			return
		if G.t - last_gren > 11 / G.diff().aim and see_t > 1.6 and see_t < 9 and L > 6 and L < 20 and randf() < .55:
			state = "gren"
			atk_done = false
			again("grenade-throw", .12, 1.5)
			_bark("gren", 2, 1)
			return
		var others := G.get_tree().get_nodes_in_group("enemy").filter(func(e): return e is Shriven and e != self and e.alert >= 1)
		var fl := others.filter(func(e): return e.state == "flank").size()
		if others.size() > 0 and fl < 1 + others.size() / 3 and randf() < .55 and L < 32:
			var f: Vector3 = G.player.fwd()
			f.y = 0
			var sd := f.cross(Vector3.UP).normalized() * signf(f.cross(Vector3.UP).dot(global_position - P) + .001)
			var g: Vector3 = G.level.navp(P + sd * randf_range(6, 11) - f.normalized() * randf_range(1, 6))
			if g.distance_to(P) > 3.5:
				state = "flank"
				goal = g
				repath = 0
				_bark("flank", 2, .9)
				return
		var c = G.level.cover_for(self, P)
		if c != null:
			state = "cover"
			goal = c
			repath = 0
			_bark("cover", 2, .22)
		elif not seen and see_t > 4:
			state = "advance"
			goal = G.level.navp(last + G.rv(3) * Vector3(1, 0, 1))
			repath = 0
			_bark("lost", 2, .5)
		else:
			state = "advance"
			goal = G.level.navp(P + (global_position - P).normalized().rotated(Vector3.UP, randf_range(-.9, .9)) * randf_range(7, 12))
			repath = 0
	var talkt := 6.0
	func ai(d: float) -> void:
		if alert < 1 and state in ["idle", "walk"]:
			talkt -= d
			if talkt < 0:
				talkt = randf_range(14, 26)
				if G.player and G.player.global_position.distance_to(global_position) < 22:
					_bark("idle", 5, .7)
		super(d)

class Shade extends Enemy:
	var vis := 0.0
	var phase := 0.0
	func _ready2() -> void:
		mesh.set_instance_shader_parameter("umbral", 1.0)
		collision_mask = 1
	func _armor(dm: float, i: Dictionary) -> float:
		return dm if vis > .35 or i.get("kind", "") in ["fire", "blast", "keen", "melee"] else 0.0
	func _physics_process(d: float) -> void:
		if not dead and G.player:
			var l: float = G.player.lit(center())
			vis = move_toward(vis, 1.0 if l > .35 else 0.0, d * (4 if l > .35 else .8))
			if l > .4 and G.player.focus > .5:
				hit((46.0 if G.has("d4") else 24.0) * d, {pos = center(), dir = Vector3.UP, kind = "keen", quiet = true, force = 0.1})
				hurt_v = .6
				if G.has("d4"):
					blind = .5
			if l > .5:
				velocity *= 1.0 - .55 * d * 6.0 * clampf(l, 0, 1)
		super(d)
		if not dead:
			rig.position.y = .12 + sin(G.t * 1.6 + get_instance_id()) * .10
	func brain(d: float) -> void:
		if state == "attack":
			attack_tick(d)
			return
		state = "chase"
		var L := pl_d()
		goal = G.player.global_position if seen or see_t < 3 else last
		if atk_cd > 0 and L < 5:
			phase += d
			var a := pl_v().normalized().rotated(Vector3.UP, 1.9)
			goal = global_position + a * 3
		if L < def.reach and atk_cd <= 0 and seen:
			start_attack()
			G.add_dread(6)
			return
		steer(def.run if vis < .4 else def.walk, d, pl_v())
		anim("flying-forward" if L > 4 else "levitate-idle", .4, .8)
		if randf() < d * .22 and L < 14:
			S.at("shade_whisper", center(), -4, 20)

class Flagellant extends Enemy:
	var chain: MeshInstance3D
	var swingv := 0.0
	func _ready2() -> void:
		chain = MeshInstance3D.new()
		chain.mesh = ImmediateMesh.new()
		chain.top_level = true
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(.18, .14, .12)
		m.metallic = .9
		m.roughness = .45
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		chain.material_override = m
		add_child(chain)
		chain.global_transform = Transform3D.IDENTITY
	func on_alert() -> void:
		super()
		stag = 0
		hold = again("zombie-yell", .1, 1.2)
		state = "scream"
		st = 0
	func brain(d: float) -> void:
		if state == "scream":
			stop(d)
			turn(pl_v(), d)
			if st > hold * .8:
				state = "chase"
			return
		if state == "attack":
			if st < hold * .5:
				var f := face * 3.0
				velocity.x = f.x
				velocity.z = f.z
			else:
				stop(d)
			turn(pl_v(), d, 5)
			if st > hold * .38 and not atk_done:
				atk_done = true
				swing(def.dmg, 3.1, .1)
				S.at("chain_whip", center(), 2, 35)
				swingv = 1
			if st > hold:
				state = "chase"
				atk_cd = randf_range(.25, .9)
			return
		chase_melee(d)
	func start_attack(n := "", spd := 1.0) -> void:
		super(n, 1.35)
	func _process(d: float) -> void:
		swingv = move_toward(swingv, 0, d * 2.2)
		if dead or not chain or gone.has("arm_r"):
			if chain:
				chain.visible = false
			return
		if G.player.global_position.distance_squared_to(global_position) > 1200:
			return
		var a := bone("hand_r")
		var im: ImmediateMesh = chain.mesh
		im.clear_surfaces()
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		var out := (face * (2.6 * swingv) + face.cross(Vector3.UP) * sin(swingv * 6) * 1.6 * swingv)
		var n := 22
		for i in n + 1:
			var u := float(i) / n
			var p := a + out * u + Vector3.DOWN * (1.0 - swingv) * minf(u * 1.8, 1.05) + -face * u * .5 * (1 - swingv)
			p.y = maxf(p.y, global_position.y + .03)
			var w := .022 * (.5 + absf(sin(u * n * PI * .5)))
			im.surface_add_vertex(p + Vector3(w, 0, w))
			im.surface_add_vertex(p - Vector3(w, 0, w))
		im.surface_end()

class Congregation extends Enemy:
	var ch := Vector3.ZERO
	func _armor(dm: float, i: Dictionary) -> float:
		var back: bool = face.dot(i.get("dir", Vector3.ZERO)) > .35
		return dm * (1.9 if back else .85)
	func brain(d: float) -> void:
		var L := pl_d()
		match state:
			"windup":
				stop(d)
				turn(pl_v(), d, 5)
				if st > 1.0:
					state = "charge"
					st = 0
					ch = Vector3(pl_v().x, 0, pl_v().z).normalized()
					atk_done = false
					vox("charge", 4)
			"charge":
				velocity.x = ch.x * 9.5
				velocity.z = ch.z * 9.5
				turn(ch, d, 10)
				anim("jog", .15, 2.2)
				G.player.shake(.035 if L < 14 else .01)
				if not atk_done and L < 2.4:
					atk_done = true
					G.player.hurt(def.dmg, center())
					G.player.velocity += ch * 9 + Vector3.UP * 3.5
					S.at("hit_heavy", center(), 3)
				for e in G.get_tree().get_nodes_in_group("enemy"):
					if e != self and e.global_position.distance_to(global_position) < 1.8:
						e.hit(150, {pos = e.center(), dir = ch, force = 16.0, kind = "blast"})
				for b in G.get_tree().get_nodes_in_group("smash"):
					if b.global_position.distance_to(global_position) < 2.6:
						b.shatter()
				if st > 2.1 or (is_on_wall() and st > .25):
					if is_on_wall():
						G.player.shake(.5)
						S.at("hit_heavy", center(), 4, 60)
						Fx.burst("dust", center() + ch, -ch, 1, 2.5)
						stagger(1.5, -ch)
					state = "chase"
					atk_cd = 1.2
			"attack":
				stop(d)
				if st < hold * .4:
					turn(pl_v(), d, 4)
				if st > hold * .46 and not atk_done:
					atk_done = true
					G.player.shake(clampf(1.2 - L / 12, 0, .8))
					S.at("slam", center(), 4, 60)
					Fx.shock(global_position + face * 1.6 + Vector3.UP * .2, 5, .4, Color(.7, .6, .5, .4))
					Fx.burst("dust", global_position + face * 1.6, Vector3.UP, 1, 2.2)
					if L < 4.4 and G.player.is_on_floor() or L < 2.8:
						G.player.hurt(def.dmg * clampf(1.4 - L / 5, .3, 1), center())
						G.player.velocity.y += 3
				if st > hold:
					state = "chase"
					atk_cd = def.cdw
			_:
				state = "chase"
				goal = G.player.global_position if seen else last
				if seen and L > 6 and L < 20 and atk_cd <= 0 and randf() < d * 1.4 and absf(pl_v().y) < 1.5:
					state = "windup"
					st = 0
					again("zombie-yell", .2, 1.6)
					vox("alert", 4)
				elif L < def.reach and atk_cd <= 0:
					start_attack("", .95)
				else:
					steer(def.walk * 1.7 if L < 9 else def.run * .8, d)
					loco()
	func start_attack(n := "", spd := 1.0) -> void:
		super(n, spd)

class Doorbearer extends Enemy:
	var door: MeshInstance3D
	func _ready2() -> void:
		var at := BoneAttachment3D.new()
		at.bone_name = "lowerarm_l"
		sk.add_child(at)
		door = MeshInstance3D.new()
		var k := Kit.new(Node3D.new())
		k.solid = false
		k.mat = "iron"
		k.box(Vector3.ZERO, Vector3(1.05, 1.85, .07), "iron", .02)
		for y in [-.62, .0, .62]:
			k.box(Vector3(0, y, .05), Vector3(1.08, .11, .05), "rust", .015)
		for x in [-.42, .42]:
			for y in 6:
				k.lathe(Vector3(x, -.8 + y * .31, .07), [Vector2(.03, 0), Vector2(.02, .02), Vector2(0, .03)], 6, "rust")
		k.box(Vector3(.36, 0, .09), Vector3(.05, .34, .05), "rust", .01)
		k.commit(null)
		door = MeshInstance3D.new()
		add_child(door)
		for c in k.root.get_children():
			c.owner = null
			k.root.remove_child(c)
			door.add_child(c)
			c.gi_mode = 0
		k.root.free()
		door.position = Vector3(-.12, 1.12, -.72) * scl
		door.rotation = Vector3(-.05, .12, 0)
	func _armor(dm: float, i: Dictionary) -> float:
		var front: bool = face.dot(i.get("dir", Vector3.ZERO)) < -.30 and stag <= 0 and state != "bashrec"
		var k: String = i.get("kind", "")
		if front and k in ["bullet", "fire", "melee"]:
			if dm > 150:
				return dm * .45
			var p: Vector3 = i.get("pos", center())
			Fx.burst("sparks", p, face)
			S.at("ricochet", p, -1, 40)
			stun_acc += dm / 900.0
			if stun_acc > .30:
				stun_acc = 0
				stagger(1.5, Vector3.ZERO)
				vox("hurt", 2)
			wake(G.player.global_position)
			return 0
		return dm * (1.6 if not front else .8)
	func brain(d: float) -> void:
		var L := pl_d()
		door.position.x = lerpf(door.position.x, (-.75 if stag > 0 else -.12) * scl, 1 - exp(-6 * d))
		match state:
			"bash":
				if st > .35 and st < .85:
					velocity.x = face.x * 9
					velocity.z = face.z * 9
					if not atk_done and L < 2.2:
						atk_done = true
						G.player.hurt(def.dmg, center())
						G.player.velocity += face * 8 + Vector3.UP * 2.5
						S.at("hit_heavy", center(), 3)
				else:
					stop(d)
					if st < .35:
						turn(pl_v(), d, 8)
				if st > 1.0:
					state = "bashrec"
					st = 0
			"bashrec":
				stop(d)
				if st > .9:
					state = "chase"
					atk_cd = def.cdw
			_:
				state = "chase"
				goal = G.player.global_position if seen else last
				if seen and L < 5.5 and atk_cd <= 0:
					state = "bash"
					st = 0
					atk_done = false
					again("shield-dash-rm", .1, 1.2)
					vox("attack", 3)
				else:
					steer(def.walk * (1.0 if L < 8 else 1.6), d, pl_v() if L < 12 else null)
					anim("walk" if velocity.length() > .3 else "idle-shield", .25, .9)

class Thurible extends Enemy:
	var li: OmniLight3D
	var ang := randf() * TAU
	var sm: GPUParticles3D
	var baseh := 2.5
	var rf := 99.0
	var rt := 0.0
	func _roof(d: float) -> float:
		rt -= d
		if rt < 0:
			rt = .3
			var r := G.ray(center(), center() + Vector3.UP * 9, 1)
			rf = r.position.y if r else center().y + 9
		return rf
	func _ready2() -> void:
		li = OmniLight3D.new()
		li.light_color = Color(1, .55, .22)
		li.omni_range = 9
		li.light_energy = 2.4
		li.shadow_enabled = false
		add_child(li)
		li.position.y = 1
		sm = Fx._make("dust")
		sm.one_shot = false
		sm.explosiveness = 0
		sm.amount = 18
		sm.lifetime = 3.0
		sm.local_coords = false
		add_child(sm)
		sm.position.y = .8
		sm.emitting = true
		rig.position.y = .8
		S.loop3("thurible_idle", self, -6, 20)
	func center() -> Vector3:
		return global_position + Vector3.UP * .85
	func _physics_process(d: float) -> void:
		if dead:
			return
		st += d
		hurt_v = move_toward(hurt_v, 0, d * 3)
		mesh.set_instance_shader_parameter("hurt", hurt_v)
		if G.cinematic:
			return
		if burn > 0:
			burn -= d
			hp -= 13 * d
			if hp <= 0:
				die(Vector3.UP, 1, "fire", 1)
				return
		if teth_t > 0 and is_instance_valid(teth):
			teth_t -= d
			velocity = (teth.eye() + teth.fwd() * 1.5 - center()) * 6
			move_and_slide()
			return
		sense(d)
		var c := Vector3.ZERO
		var n := 0
		if alert >= 1:
			for e in G.get_tree().get_nodes_in_group("enemy"):
				if e != self and not (e is Thurible) and not e.dormant and e.global_position.distance_to(global_position) < 11:
					c += e.global_position
					n += 1
					if G.sees(center(), e.center()):
						e.warded = .3
						if randf() < d * 2.5:
							Fx.tracer(center(), e.center(), Color(2, 1.0, .35), .02, .35)
		if n == 0:
			c = (G.player.global_position + (global_position - G.player.global_position).normalized() * 9) if alert >= 1 else wander
			n = 1
		ang += d * .5
		var g := c / n + Vector3(cos(ang), 0, sin(ang)) * 2.2
		g.y = minf(g.y + baseh, _roof(d) - 2.3)
		velocity = velocity.lerp((g - global_position).limit_length(1) * 2.6, 1 - exp(-1.6 * d)) + knock
		knock *= exp(-6 * d)
		move_and_slide()
		rig.rotation.y = lerp_angle(rig.rotation.y, atan2(pl_v().x, pl_v().z), 1 - exp(-3 * d))
		rig.rotation.z = sin(G.t * 1.7) * .16
		rig.rotation.x = cos(G.t * 1.3) * .10
	func die(dv: Vector3, force: float, k: String, dm: float) -> void:
		if dead:
			return
		var c := center()
		super(dv, force, k, dm)
		# chained censers go off one after another, never all inside one frame
		get_tree().create_timer(.06 + randf() * .12, false).timeout.connect(Fx.explode.bind(c, 3.5, 60.0, null, Color(1, .6, .25)))

class Lamprey extends Enemy:
	var up := 0.0
	var wy := 0.0
	var rt := 0.0
	var phase := 0.0
	func _ready2() -> void:
		def = def.duplicate()
		def.fly = 0
		state = "lurk"
		dormant = true
		if mod:
			mod.custom = _pose
		collision_mask = 0
		collision_layer = 0
		for i in 9:
			if bi.has("s%d" % i):
				caps.append(["torso", bi["s%d" % i], bi.get("s%d" % (i + 1), -1), .26, .1])
		rig.rotation.y = PI
	func head_pos() -> Vector3:
		return bone("s8")
	func center() -> Vector3:
		return global_position + Vector3.UP * 1.5 * up
	func _pose(s: Skeleton3D) -> void:
		for i in range(1, 9):
			var b: int = bi["s%d" % i]
			var r := s.get_bone_rest(b).basis.get_rotation_quaternion()
			var a := sin(G.t * 3.0 - i * .7) * .10 * up
			var lean := (.10 + .13 * phase) if i > 2 else -.05 * phase
			s.set_bone_pose_rotation(b, r * Quaternion(Vector3.RIGHT, lean) * Quaternion(Vector3.BACK, a))
	func ray_test(o: Vector3, dd: Vector3, L: float) -> Dictionary:
		return {} if up < .3 else super(o, dd, L)
	func _physics_process(d: float) -> void:
		if dead or G.cinematic:
			return
		st += d
		hurt_v = move_toward(hurt_v, 0, d * 3)
		mesh.set_instance_shader_parameter("hurt", hurt_v)
		mesh.set_instance_shader_parameter("burn", clampf(burn, 0, 1))
		atk_cd -= d
		burn -= d
		if burn > 0:
			hp -= 13 * d
			if hp <= 0:
				die(Vector3.UP, 1, "fire", 1)
				return
		var p = G.player
		var w: Dictionary = G.level.water_at(p.global_position)
		var inw: bool = not w.is_empty() and w.kind == "dread" and p.global_position.y < w.y - .05
		var v: Vector3 = p.global_position - global_position
		v.y = 0
		var L := v.length()
		if not w.is_empty():
			wy = w.y
		match state:
			"lurk":
				up = move_toward(up, 0, d * 1.5)
				dormant = up < .2
				if inw and L < 26:
					var nv := v.normalized() * (5.4 if L > 4 else 3.0)
					global_position += nv * d
					rt -= d
					if rt < 0:
						rt = .45
						G.level.ripple(global_position, 1.3)
						S.at("lamprey_swim", global_position, -4, 24)
					if L < 2.9 and atk_cd <= 0:
						state = "rise"
						st = 0
						dormant = false
						G.level.ripple(global_position, 3)
						vox("alert", 4)
						Fx.burst("splash", Vector3(global_position.x, wy, global_position.z), Vector3.UP, 1, 2.6)
				elif atk_cd < -4 and L < 12 and not inw:
					pass
			"rise":
				up = move_toward(up, 1, d * 2.8)
				phase = move_toward(phase, -.6, d * 2)
				if st > .75:
					state = "strike"
					st = 0
					atk_done = false
					vox("attack", 3)
			"strike":
				phase = move_toward(phase, 1.6, d * 9)
				if st > .16 and not atk_done:
					atk_done = true
					if L < def.reach:
						p.hurt(def.dmg, global_position)
						p.velocity += (global_position - p.global_position).normalized() * 3
						S.at("hit_player", p.center(), 2)
				if st > .7:
					state = "sway"
					st = 0
			"sway":
				phase = move_toward(phase, 0, d * 2)
				if st > 1.7:
					state = "lurk" if L > 3.6 or randf() < .4 else "strike"
					st = 0
					atk_done = false
					atk_cd = randf_range(2.0, 4.0)
		face = v.normalized() if L > .1 else face
		if state != "strike":
			global_basis = Basis.looking_at(global_basis.z.slerp(-face, 1 - exp(-5 * d)) * -1 if absf(global_basis.z.dot(face)) < .99 else face, Vector3.UP)
		global_position.y = wy - 3.4 * (1 - up) - .9
	func die(dv: Vector3, force: float, k: String, dm: float) -> void:
		dead = true
		remove_from_group("enemy")
		G.run.kills.lamprey = int(G.run.kills.get("lamprey", 0)) + 1
		G.study("lamprey", .12)
		G.enemy_died.emit(self)
		_loot()
		Fx.gibs(center(), dv, 10, 5)
		vox("die", 4)
		var tw := create_tween()
		tw.tween_property(self, "global_position:y", wy - 4.5, 2.4).set_ease(Tween.EASE_IN)
		tw.tween_callback(queue_free)

class Seraph extends Enemy:
	var ang := randf() * TAU
	var li: OmniLight3D
	var hgt := 4.2
	var volley := 0
	func _ready2() -> void:
		li = OmniLight3D.new()
		li.light_color = Color(1, .5, .16)
		li.omni_range = 12
		li.light_energy = 2.6
		add_child(li)
		li.position.y = 1.4
		mod.custom = _wings
		mat.set_shader_parameter("emi", 5.0)
		S.loop3("seraph_burn", self, -5, 26)
	func _wings(s: Skeleton3D) -> void:
		for k in bi:
			if k.begins_with("upperarm") and ("_x0" in k or "_x1" in k):
				var i: int = bi[k]
				var sg := 1.0 if "_l" in k else -1.0
				var g := s.get_bone_global_pose(i)
				s.set_bone_global_pose(i, Transform3D(Basis(Vector3.BACK, sg * sin(G.t * 5.2 + (.8 if "_x1" in k else 0.0)) * .42) * g.basis, g.origin))
	func ai(d: float) -> void:
		brain(d)
	func brain(d: float) -> void:
		if has_meta("grounded"):
			var g: float = get_meta("grounded") - d
			velocity.y -= 16 * d
			velocity.x *= .95
			velocity.z *= .95
			if g <= 0:
				remove_meta("grounded")
			else:
				set_meta("grounded", g)
			return
		if alert < 1:
			velocity = Vector3(0, sin(G.t), 0) * .3
			anim("levitate-idle")
			return
		var P: Vector3 = G.player.global_position
		ang += d * .42 * (1 if get_instance_id() % 2 == 0 else -1)
		var R := 9.5
		var tg := P + Vector3(cos(ang) * R, hgt + sin(G.t * .9) * .8, sin(ang) * R)
		var h := G.ray(P + Vector3.UP * 2, tg, 1)
		if h:
			tg = h.position + (P - h.position).normalized() * 1.2
		if state == "cast":
			velocity = velocity.lerp(Vector3.ZERO, 1 - exp(-3 * d))
			turn(pl_v(), d, 9)
			if st > .55 and volley > 0:
				volley -= 1
				st = .28
				var a := bone("hand_r")
				var lead: Vector3 = G.player.center() + G.player.velocity * .35 * G.diff().aim
				Proj.spawn("fire", a, (lead - a).normalized().rotated(Vector3.UP, randf_range(-.04, .04)) * 15.0, {dmg = def.dmg, own = self})
				S.at("seraph_shoot", a, 2, 60)
			if volley <= 0:
				state = "chase"
				atk_cd = randf_range(2.0, 3.6)
			return
		velocity = velocity.lerp((tg - global_position).limit_length(4) * 1.5, 1 - exp(-2.0 * d))
		turn(pl_v(), d, 5)
		anim("flying-forward" if velocity.length() > 3.5 else "levitate-idle", .4)
		if seen and atk_cd <= 0:
			state = "cast"
			st = 0
			volley = randi_range(2, 4)
			again("spell-simple-shoot", .15, .9)
			vox("attack", 2)
	func stagger(t: float, dv: Vector3) -> void:
		super(t, dv)
		if t > 1.0:
			set_meta("grounded", t + 1.0)
			stag = .1

class Fathom extends Enemy:
	## It cannot be killed. It is not hunting him.
	var rope: MeshInstance3D
	var spd := 1.45
	var reached := 0.0
	var wait := 0.0
	var on_reach: Callable
	var li: SpotLight3D
	var dragt := 0.0
	var pts := []
	var leash := 0.0
	func setup(k: String, o := {}) -> void:
		super(k, o)
		def = {h = 1.85, r = .5, ai = "fathom", idle = "tired-hunched", awalk = ["walk-large"], arun = "walk-large", walk = 1.5, run = 2.7, wspd = 1.25, rspd = 1.35, snd = "fathom", girth = 1.3, dmg = 38, reach = 2.0, heavy = true, atk = ["help-one-arm"]}
		hp = 9e9
		maxhp = 9e9
		scl = 1.52
	func _ready2() -> void:
		remove_from_group("enemy")
		add_to_group("fathom")
		li = SpotLight3D.new()
		li.light_color = Color(.75, .92, 1)
		li.spot_range = 20
		li.spot_angle = 26
		li.light_energy = o_l()
		li.shadow_enabled = true
		li.light_volumetric_fog_energy = 2.4
		add_child(li)
		li.position = Vector3(0, 2.05, -.55)
		li.rotation.x = -.08
		mat.set_shader_parameter("emi", 8.0)
		mat.set_shader_parameter("emi_col", Color(.8, .95, 1))
		mat.set_shader_parameter("wet", .7)
		rope = MeshInstance3D.new()
		rope.top_level = true
		rope.mesh = ImmediateMesh.new()
		rope.material_override = M.plain(Color(.36, .30, .20), .85)
		(rope.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
		add_child(rope)
		rope.global_transform = Transform3D.IDENTITY
		S.loop3("fathom_breath", self, 2, 26, Vector3(0, 2.4, 0))
		S.loop3("rope_drag", self, -7, 18)
		alert = 1
		state = "hunt"
	func o_l() -> float:
		return opts.get("light", 5.0)
	func sense(d: float) -> void:
		super(d)
		if G.player:
			last = G.player.global_position if see_t < 2 or opts.get("omni", true) else last
	func hit(_dm: float, i := {}) -> int:
		wait = maxf(wait, .35)
		hurt_v = .3
		Fx.burst("splash", i.get("pos", center()), -i.get("dir", Vector3.FORWARD))
		S.at("hit_metal", i.get("pos", center()), -2, 30)
		return 0
	func ai(d: float) -> void:
		var L := pl_d()
		G.add_dread(clampf(1.0 - L / 22.0, 0, 1) * 5.0 * d)
		dragt -= d
		if dragt < 0:
			dragt = randf_range(5, 10)
			S.bark("fa%d" % randi_range(1, 4), self, 4)
		if L < 14:
			UI.unreal = maxf(UI.unreal, .25 * (1 - L / 14))
			G.level.lamp_gutter = maxf(G.level.lamp_gutter, 1 - L / 14)
		if wait > 0:
			wait -= d
			stop(d)
			loco()
			return
		if state == "reach":
			stop(d)
			turn(pl_v(), d, 4)
			if st > .8 and not atk_done:
				atk_done = true
				if L < 2.7:
					_touch()
			if st > 2.4:
				state = "hunt"
				st = 0
			return
		if L < 2.1 and seen:
			state = "reach"
			st = 0
			atk_done = false
			again("help-one-arm", .3, .9)
			S.at("fathom_reach", center(), 3)
			return
		goal = last
		steer(opts.get("speed", def.walk) if L < 16 else def.run, d)
		loco()
	func _touch() -> void:
		if on_reach.is_valid():
			on_reach.call()
			return
		G.player.hurt(def.dmg / G.diff().hurt * lerpf(.8, 1.2, G.run.diff / 3.0), center())
		G.add_dread(22)
		G.player.velocity += -pl_v().normalized() * -7 + Vector3.UP * 2
		UI.unreal = 1
		wait = 3.0
	func _process(d: float) -> void:
		if not G.player:
			return
		var a := bone("hand_r")
		if pts.is_empty():
			for i in 30:
				pts.append(a - face * i * .28)
		pts[0] = a
		for i in range(1, 30):
			var p: Vector3 = pts[i]
			p.y = maxf(p.y - 2.5 * d, global_position.y + .03)
			var v: Vector3 = p - pts[i - 1]
			pts[i] = pts[i - 1] + v.normalized() * .28 if v.length() > .28 else p
		var im: ImmediateMesh = rope.mesh
		im.clear_surfaces()
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 30:
			var dv: Vector3 = pts[mini(i + 1, 29)] - pts[maxi(i - 1, 0)]
			var s := dv.cross(G.player.eye() - pts[i]).normalized() * .02
			im.surface_set_normal(Vector3.UP)
			im.surface_add_vertex(pts[i] + s)
			im.surface_set_normal(Vector3.UP)
			im.surface_add_vertex(pts[i] - s)
		im.surface_end()
