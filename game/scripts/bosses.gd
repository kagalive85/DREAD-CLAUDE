class_name Bosses
## The Abbot, the Raft, the Cantor, the Organist, and the one who answers.
static func make(k: String) -> Enemy:
	match k:
		"abbot":
			return Abbot.new()
		"raft":
			return Raft.new()
		"cantor":
			return Cantor.new()
		"organist":
			return Organist.new()
		"answerer":
			return Answerer.new()
	return Enemy.new()

class Boss extends Enemy:
	signal fell
	var phase := 0
	var bag := []
	var arena := Vector3.ZERO
	var arad := 14.0
	var cd := 1.5
	var said := {}
	var minions := []
	var open_t := 0.0
	var intro := true
	var said_t := 0.0
	const BD := {
		abbot = {hp = 1750, walk = 1.5, run = 2.9, dmg = 40, reach = 3.4, h = 2.0, r = .8, ai = "boss", idle = "tired-hunched", awalk = ["walk-large"], arun = "walk-large", atk = ["attack-ground-pound"], cdw = 2, snd = "abbot", girth = 2.0, wspd = 1.25, rspd = 1.5, scale = 1.62, heavy = true},
		raft = {hp = 1800, walk = 0, run = 0, dmg = 34, reach = 6.5, h = 4.6, r = 1.25, ai = "boss", snd = "raft", girth = 1, scale = 1.25, heavy = true},
		cantor = {hp = 1900, walk = 4, run = 7, dmg = 24, reach = 2.6, h = 2.1, r = .7, ai = "boss", idle = "levitate-idle", awalk = ["levitate-idle"], arun = "flying-forward", atk = ["spell-simple-shoot"], cdw = 2, snd = "cantor", girth = 1.15, wspd = 3, rspd = 9, scale = 1.9, fly = 3.2, bloodless = true, heavy = true},
		organist = {hp = 2300, walk = 1.6, run = 3, dmg = 30, reach = 3.2, h = 2.2, r = .7, ai = "boss", idle = "levitate-idle", awalk = ["walk-large"], arun = "walk-large", atk = ["two-handed-overhead-slam"], cdw = 2, snd = "organist", girth = 1.1, wspd = 1.3, rspd = 1.5, scale = 1.6, heavy = true},
		answerer = {hp = 3400, walk = 2.0, run = 4.2, dmg = 38, reach = 3.6, h = 2.3, r = .8, ai = "boss", idle = "angry", awalk = ["walk"], arun = "walk-large", atk = ["two-handed-horizontal-swing"], cdw = 2, snd = "answerer", girth = 1.15, wspd = 1.35, rspd = 1.6, scale = 2.0, heavy = true, bloodless = true}}
	func setup(k: String, o := {}) -> void:
		boss = true
		kind = k
		opts = o
		def = BD[k].duplicate()
		hp = def.hp * lerpf(.75, 1.3, G.run.diff / 3.0)
		maxhp = hp
		scl = def.scale
		radius = def.r
		arena = o.get("arena", Vector3.ZERO)
		arad = o.get("arad", 14.0)
		alert = 1
		opts.noloot = true
	func _ready2() -> void:
		state = "chase"
		_bossup()
	func _bossup() -> void:
		pass
	func _process(d: float) -> void:
		said_t -= d
		if G.level and not intro:
			UI.boss(Data.B[kind].name.to_upper(), clampf(hp / maxhp, 0, 1))
	func line(id: String, gap := 6.0) -> void:
		if said_t <= 0 and not said.has(id):
			said[id] = 1
			said_t = gap
			S.say(id, {at = self, vol = 7})
	func next_attack(list: Array) -> String:
		if bag.is_empty():
			bag = list.duplicate()
			bag.shuffle()
		return bag.pop_back()
	func add(k: String, n: int, o := {}) -> void:
		minions = minions.filter(func(e): return is_instance_valid(e) and not e.dead)
		if minions.size() > 5:
			return
		for i in n:
			var a := randf() * TAU
			var p: Vector3 = G.level.navp(arena + Vector3(cos(a), 0, sin(a)) * arad * randf_range(.55, .9))
			if p.distance_to(G.player.global_position) < 4:
				p = G.level.navp(arena + (arena - G.player.global_position).normalized() * arad * .7)
				var q := {alert = true, fx = "mist"}
				q.merge(o, true)
				minions.append(G.level.spawn(k, p, q))
	func die(dv: Vector3, force: float, k: String, dm: float) -> void:
		dead = true
		remove_from_group("enemy")
		collision_layer = 0
		hp = 0
		UI.boss("", 0)
		G.run.kills[kind] = 1
		G.run.study[kind] = 1.0
		G.enemy_died.emit(self)
		for m in minions:
			if is_instance_valid(m) and not m.dead:
				m.hit(9999, {pos = m.center(), dir = Vector3.UP, force = 6.0, kind = "caul"})
		G.time_scale = .3
		Engine.time_scale = .3
		Fx.shock(center(), 14, 1.2, Color(1, .7, .5, .7))
		G.player.shake(.8)
		S.at("boss_die", center(), 6, 120)
		vox("die", 6)
		S.sting("sting_boss")
		get_tree().create_timer(1.6, true, false, true).timeout.connect(func(): G.time_scale = 1.0; Engine.time_scale = 1.0)
		G.give("relic", 1)
		G.give("iron", 25)
		G.give("bone", 25)
		G.give("ichor", 25)
		G.give("insight", 4)
		_fall(dv)
		fell.emit()
	func _fall(dv: Vector3) -> void:
		Fx.pool(global_position, 4)
		again("death-a" if ap.has_animation("death-a") else "hit-knockback", .15, .55)
		for i in 5:
			Fx.burst("gore", center() + G.rv(.7), G.rv(1), 1, 1.5)
	func _bleed(pos: Vector3, dv: Vector3, dm: float, i: Dictionary) -> void:
		super(pos, dv, dm, i)
	func ring(p: Vector3, spd := 9.0, r := 22.0, dm := 28.0, col := Color(1, .5, .2)) -> void:
		Ring.make(p, spd, r, dm, col)
	func mark_ground(p: Vector3, r: float, t: float, cb: Callable, col := Color(1, .15, .05)) -> void:
		var m := MeshInstance3D.new()
		var q := PlaneMesh.new()
		q.size = Vector2.ONE * r * 2.3
		m.mesh = q
		var mt: StandardMaterial3D = Fx.pmat("ring", true, false, false, 0).duplicate()
		mt.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
		mt.albedo_color = Color(col.r * 3, col.g * 3, col.b * 3, .9)
		m.material_override = mt
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Fx.root.add_child(m)
		m.global_position = p + Vector3.UP * .07
		m.scale = Vector3.ONE * .2
		var tw := m.create_tween()
		tw.tween_property(m, "scale", Vector3.ONE, t).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func(): cb.call(p); m.queue_free())

## a wave along the floor: jump it, or put stone in the way
class Ring extends Node3D:
	var spd := 9.0
	var r := .5
	var mx := 20.0
	var dm := 28.0
	var hitp := false
	var m: MeshInstance3D
	var mt: StandardMaterial3D
	static func make(p: Vector3, s: float, x: float, d: float, col: Color) -> void:
		var n := Ring.new()
		n.spd = s
		n.mx = x
		n.dm = d
		Fx.root.add_child(n)
		n.global_position = p
		n.m = MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = .93
		t.outer_radius = 1.0
		t.rings = 64
		t.ring_segments = 8
		n.m.mesh = t
		n.mt = StandardMaterial3D.new()
		n.mt.shading_mode = 0
		n.mt.blend_mode = 1
		n.mt.albedo_color = Color(col.r * 3, col.g * 3, col.b * 3, .8)
		n.mt.transparency = 1
		n.m.material_override = n.mt
		n.m.cast_shadow = 0
		n.add_child(n.m)
	func _process(d: float) -> void:
		r += spd * d
		m.scale = Vector3(r, 1.0 + r * .10, r)
		mt.albedo_color.a = .8 * (1 - r / mx)
		if randf() < d * 20:
			var a := randf() * TAU
			Fx.burst("dust", global_position + Vector3(cos(a), 0, sin(a)) * r, Vector3.UP, .4, 1.2)
		var p = G.player
		var v: Vector3 = p.global_position - global_position
		if not hitp and absf(Vector2(v.x, v.z).length() - r) < .55 and v.y < .55 and v.y > -1.5:
			hitp = true
			if G.sees(global_position + Vector3.UP * .6, p.global_position + Vector3.UP * .6):
				p.hurt(dm, global_position)
				p.velocity += Vector3(v.x, 0, v.z).normalized() * 7 + Vector3.UP * 3
		if r > mx:
			queue_free()

class Abbot extends Boss:
	func _armor(dm: float, i: Dictionary) -> float:
		if i.get("part", "") == "head":
			if open_t > 0:
				Fx.burst("sparks", i.get("pos", center()), Vector3.UP)
				return dm * 1.5
			S.at("bell_ping", i.get("pos", center()), 0, 50)
			Fx.burst("sparks", i.get("pos", center()), -i.get("dir", Vector3.UP))
			return dm * .30
		return dm * (1.0 if open_t <= 0 else 1.35)
	func brain(d: float) -> void:
		open_t -= d
		cd -= d
		var L := pl_d()
		var f := hp / maxhp
		if f < .68 and phase == 0:
			phase = 1
			line("os6")
			add("drowned", 4, {fx = "", lying = true, trip = 99})
			cd = 1.0
		if f < .34 and phase == 1:
			phase = 2
			line("os7")
			add("flagellant", 1)
			add("drowned", 3, {fx = "", lying = true, trip = 99})
		match state:
			"toll":
				stop(d)
				if st > 1.05 and not atk_done:
					atk_done = true
					open_t = 3.2
					S.at("bell_toll", center(), 8, 140)
					G.player.shake(.8)
					UI.unreal = .5
					for i in 1 + phase:
						get_tree().create_timer(i * .75, false).timeout.connect(func(): if not dead: ring(global_position + Vector3.UP * .15, 8.5 + phase * 1.2, 24, 30); S.at("bell_toll", center(), 4, 140))
				if st > hold:
					state = "chase"
					cd = 1.6 - phase * .35
			"attack":
				stop(d)
				if st < hold * .4:
					turn(pl_v(), d, 3.5)
				if st > hold * .46 and not atk_done:
					atk_done = true
					Fx.shock(global_position + face * 2, 6, .5, Color(.8, .7, .6, .5))
					Fx.burst("dust", global_position + face * 2, Vector3.UP, 1, 3)
					S.at("slam", center(), 6, 80)
					G.player.shake(clampf(1.3 - L / 14, 0, 1))
					if L < 5.0:
						G.player.hurt(def.dmg, center())
						G.player.velocity += pl_v().normalized() * 7 + Vector3.UP * 4
				if st > hold:
					state = "chase"
					cd = 1.2
			# throws his weight after the ball
			"roll":
				if st < .8:
					stop(d)
					turn(pl_v(), d, 6)
				else:
					velocity.x = face.x * 10.5
					velocity.z = face.z * 10.5
					anim("walk-large", .1, 2.6)
					G.player.shake(.03)
					if not atk_done and L < 2.6:
						atk_done = true
						G.player.hurt(def.dmg * .9, center())
						G.player.velocity += face * 10 + Vector3.UP * 4
						S.at("hit_heavy", center(), 4)
				if st > 2.2 or (st > 1.0 and is_on_wall()):
					if is_on_wall():
						S.at("bell_toll", center(), 2, 120)
						open_t = 3.5
						G.player.shake(.6)
						stag = 1.6
						again("hit-knockback", .1, .5)
					state = "chase"
					cd = 1.5
			_:
				state = "chase"
				goal = G.player.global_position
				if L > 3.0:
					steer(def.walk * (1.0 + phase * .3) if L < 9 else def.run, d)
					loco()
				else:
					stop(d)
					turn(pl_v(), d)
					loco()
				if cd <= 0:
					st = 0
					atk_done = false
					var a := next_attack(["toll", "roll", "slam", "toll"])
					if a == "slam" and L > 6:
						a = "roll"
					if L < 4 and a == "roll":
						a = "slam"
					match a:
						"toll":
							state = "toll"
							hold = again("help-one-arm", .2, .75) + .2
							hold = maxf(hold, 2.4)
							vox("attack", 4)
							line(["os4", "os5"].pick_random(), 9)
						"roll":
							state = "roll"
							vox("charge", 5)
							anim("angry", .2)
						"slam":
							state = "attack"
							hold = again("attack-ground-pound", .15, .95) * .92
							vox("attack", 4)

class Raft extends Boss:
	var knots := []
	var up := 0.0
	var wy := 0.0
	var spots := []
	var lean := 0.0
	var core := 0.0
	var bob := 0.0
	func _bossup() -> void:
		collision_mask = 0
		spots = opts.get("spots", [global_position])
		wy = opts.get("y", global_position.y)
		state = "rise"
		mod.custom = _pose
		def.fly = 0
		for i in 6:
			caps.append(["torso", bi["s%d" % i], bi.get("s%d" % (i + 1), -1), (1.0 - i * .11) * scl, .3])
		_knots()
	func _knots() -> void:
		for k in knots:
			if is_instance_valid(k.n):
				k.n.queue_free()
		knots = []
		for i in 4:
			var at := BoneAttachment3D.new()
			at.bone_name = "s%d" % (i + 1)
			sk.add_child(at)
			var n := MeshInstance3D.new()
			var s := SphereMesh.new()
			s.radius = .22
			s.height = .44
			n.mesh = s
			n.material_override = G.level._vm(Color(1, .12, .04))
			at.add_child(n)
			var a := i * 1.9 - 1.2
			n.position = Vector3(sin(a), 0, cos(a)) * (.98 - i * .10)
			var l := OmniLight3D.new()
			l.light_color = Color(1, .15, .05)
			l.omni_range = 4
			l.light_energy = 2
			n.add_child(l)
			knots.append({n = n, hp = maxhp * .055})
	func head_pos() -> Vector3:
		return bone("s5") + Vector3.UP * .6
	func center() -> Vector3:
		return global_position + Vector3.UP * 2.6 * up
	func ray_test(o: Vector3, dd: Vector3, L: float) -> Dictionary:
		if up < .35:
			return {}
		for i in knots.size():
			var k: Dictionary = knots[i]
			if is_instance_valid(k.n):
				var R := Enemy.seg(o, dd, k.n.global_position, k.n.global_position + Vector3.UP * .05)
				if R.dist < .42 and R.t < L:
					return {t = R.t - .3, pos = o + dd * (R.t - .3), part = "knot%d" % i, bone = 0}
		var r := super(o, dd, L)
		if not r.is_empty() and r.pos.y > bone("s5").y - .1:
			r.part = "head"
		return r
	func hit(dm: float, i := {}) -> int:
		if dead:
			return 0
		var p: String = i.get("part", "")
		if i.get("kind", "") == "blast":
			for q in knots.size():
				if is_instance_valid(knots[q].n):
					_knot(q, dm * .5)
					break
		if p.begins_with("knot"):
			_knot(int(p.substr(4)), dm)
			i = i.duplicate()
			i.part = "torso"
			super(dm * .8, i)
			return 1
		i = i.duplicate()
		if p == "head" and core <= 0:
			i.part = "torso"
		return super(dm * (.28 if core <= 0 else 1.0), i)
	func _knot(q: int, dm: float) -> void:
		var k: Dictionary = knots[q]
		if not is_instance_valid(k.n):
			return
		k.hp -= dm
		Fx.burst("gore", k.n.global_position, Vector3.UP, 1, 1.2)
		if k.hp <= 0:
			Fx.gibs(k.n.global_position, Vector3.UP, 7, 5)
			S.at("raft_scream", center(), 6, 90)
			k.n.queue_free()
			line(["ci6", "ci7"].pick_random())
			if knots.filter(func(x): return is_instance_valid(x.n) and not x.n.is_queued_for_deletion()).is_empty():
				core = 9.0
				state = "stunned"
				st = 0
				line("ci8")
				UI.note("IT HAS LET GO", "The head. Now.")
	func _pose(s: Skeleton3D) -> void:
		for i in range(1, 6):
			var b: int = bi["s%d" % i]
			var r := s.get_bone_rest(b).basis.get_rotation_quaternion()
			s.set_bone_pose_rotation(b, r * Quaternion(Vector3.RIGHT, lean * .16 + sin(G.t * 1.3 - i * .6) * .035) * Quaternion(Vector3.BACK, cos(G.t * .9 - i * .5) * .04))
	func _physics_process(d: float) -> void:
		if dead or G.cinematic:
			up = move_toward(up, 1.0, d * .4) if not dead else up
			global_position.y = wy - 6.2 * (1 - smoothstep(0, 1, up)) - .5
			return
		st += d
		cd -= d
		core -= d
		hurt_v = move_toward(hurt_v, 0, d * 3)
		mesh.set_instance_shader_parameter("hurt", hurt_v)
		if core <= 0 and core + d > 0:
			_knots()
			state = "dive"
			st = 0
		var f := hp / maxhp
		if f < .6 and phase == 0:
			phase = 1
			add("drowned", 4)
		if f < .3 and phase == 1:
			phase = 2
			add("drowned", 5)
		var L := pl_d()
		if state != "strike":
			face = Vector3(sin(lerp_angle(atan2(face.x, face.z), atan2(pl_v().x, pl_v().z), 1 - exp(-2.2 * d))), 0, cos(lerp_angle(atan2(face.x, face.z), atan2(pl_v().x, pl_v().z), 1 - exp(-2.2 * d))))
			global_basis = Basis.looking_at(face, Vector3.UP)
		match state:
			"rise":
				up = move_toward(up, 1, d * .8)
				lean = lerpf(lean, 0, d * 3)
				if st < d * 2:
					G.level.ripple(global_position, 4)
					S.at("raft_rise", global_position, 6, 90)
					Fx.burst("splash", Vector3(global_position.x, wy + .2, global_position.z), Vector3.UP, 1, 4)
				if up >= 1:
					state = "idle"
					cd = 1.0
			"dive":
				up = move_toward(up, 0, d * .8)
				if up <= 0 and st > 1.6:
					global_position = spots.filter(func(x): return x.distance_to(global_position) > 2 or spots.size() < 2).pick_random()
					state = "rise"
					st = 0
					var v: Vector3 = pl_v()
					face = Vector3(v.x, 0, v.z).normalized()
			"idle":
				lean = lerpf(lean, 0, 1 - exp(-3 * d))
				if cd <= 0:
					st = 0
					atk_done = false
					state = next_attack(["throw", "throw", "strike", "pull", "dive"])
					if state == "strike" and L > def.reach + 2.5:
						state = "throw"
				if state == "strike":
					vox("attack", 6)
				if state == "pull":
					line("ci6", 10)
					S.at("raft_scream", center(), 4, 90)
			"strike":
				lean = lerpf(lean, -.6 if st < .9 else 4.4, 1 - exp(-(3 if st < .9 else 11) * d))
				if st > 1.12 and not atk_done:
					atk_done = true
					S.at("slam", global_position + face * 4, 6, 90)
					G.player.shake(.7)
					G.level.ripple(global_position + face * 4, 5)
					Fx.burst("splash", global_position + face * 4.5 + Vector3.UP, Vector3.UP, 1, 4)
					var pv: Vector3 = pl_v()
					if L < def.reach + 1.2 and face.dot(Vector3(pv.x, 0, pv.z).normalized()) > .72:
						G.player.hurt(def.dmg * 1.2, center())
						G.player.velocity += face * 6 + Vector3.UP * 3
				if st > 2.3:
					state = "idle"
					cd = 1.3
			"throw":
				lean = lerpf(lean, -1.2 if fmod(st, .9) < .55 else 1.6, 1 - exp(-8 * d))
				var n := int(st / .9)
				if n > int((st - d) / .9) and n <= 2 + phase:
					var from := head_pos()
					var to: Vector3 = G.player.center() + G.player.velocity * .5
					var v := to - from
					var T := clampf(v.length() / 15.0, .5, 1.7)
					Proj.spawn("bile", from, Vector3(v.x / T, v.y / T + 4.75 * T, v.z / T), {dmg = 22, own = self})
					S.at("raft_throw", from, 4, 70)
					if randf() < .35 and minions.size() < 5:
						get_tree().create_timer(T, false).timeout.connect(func(): if not dead: minions.append(G.level.spawn("drowned", G.level.navp(to), {alert = true, fx = "water"})))
				if st > .9 * (3.6 + phase):
					state = "idle"
					cd = 1.4
			"pull":
				lean = lerpf(lean, 1.5, 1 - exp(-3 * d))
				var pv: Vector3 = global_position - G.player.global_position
				pv.y = 0
				if st > .6 and L > 3.5 and G.sees(center(), G.player.center()):
					G.player.velocity += pv.normalized() * d * 34
					UI.unreal = maxf(UI.unreal, .4)
					if randf() < d * 9:
						Fx.tracer(center() + G.rv(1), G.player.center(), Color(.5, .1, .08), .03, .25)
				if L < 4.2 and not atk_done and st > .8:
					atk_done = true
					G.player.hurt(def.dmg, center())
					G.player.velocity -= pv.normalized() * 12 - Vector3.UP * 3
				if st > 3.0:
					state = "idle"
					cd = 1.0
			"stunned":
				lean = lerpf(lean, 2.4, 1 - exp(-2 * d))
		global_position.y = wy - 6.2 * (1 - smoothstep(0, 1, up)) - .5
	func _fall(dv: Vector3) -> void:
		for i in 5:
			get_tree().create_timer(i * .3, false).timeout.connect(func(): Fx.gibs(center() + G.rv(1.6), dv, 8, 6))
		var tw := create_tween()
		tw.tween_property(self, "global_position:y", wy - 9.0, 6.0).set_ease(Tween.EASE_IN)

class Cantor extends Boss:
	var ang := 0.0
	var note := 0.0
	var li: OmniLight3D
	var n := 0
	func _bossup() -> void:
		mod.custom = _wings
		mat.set_shader_parameter("emi", 7.0)
		li = OmniLight3D.new()
		li.light_color = Color(1, .55, .2)
		li.omni_range = 18
		li.light_energy = 4
		add_child(li)
		li.position.y = 3
	func _wings(s: Skeleton3D) -> void:
		for k in bi:
			if k.begins_with("upperarm") and "_x" in k:
				var i: int = bi[k]
				var sg := 1.0 if "_l" in k else -1.0
				var g := s.get_bone_global_pose(i)
				s.set_bone_global_pose(i, Transform3D(Basis(Vector3.BACK, sg * sin(G.t * (3.0 + note * 9) + float(k.right(1)) * .8) * (.30 + note * .1)) * g.basis, g.origin))
	func _armor(dm: float, i: Dictionary) -> float:
		return dm * ((1.6 if i.get("part", "") == "head" else 1.1) if open_t > 0 else .62)
	func ai(d: float) -> void:
		brain(d)
	func brain(d: float) -> void:
		cd -= d
		open_t -= d
		li.light_energy = 4 + note * 9
		var f := hp / maxhp
		if f < .66 and phase == 0:
			phase = 1
			line("ca8")
			add("shade", 2)
		if f < .33 and phase == 1:
			phase = 2
			line("ca9")
			add("suppliant", 3)
		ang += d * (.30 + phase * .10)
		var tg := arena + Vector3(cos(ang), 0, sin(ang)) * arad * .55 + Vector3.UP * (4.2 + sin(G.t * .7) * 1.0)
		if open_t > 0:
			tg.y = arena.y + 2.0
		var vel := (tg - global_position).limit_length(3) * (1.6 if state == "chase" else .5)
		velocity = velocity.lerp(vel, 1 - exp(-2 * d))
		turn(pl_v(), d, 5)
		match state:
			# holds the note, mouth open: the moment to answer it
			"note":
				note = move_toward(note, 1, d * 1.5)
				open_t = .3
				if st > 1.0 and fmod(st, .55) < d:
					n += 1
					var a := head_pos()
					var dv: Vector3 = (G.player.center() - a).normalized()
					for i in 3 + phase * 2:
						Proj.spawn("soulf" if n % 2 else "fire", a, dv.rotated(Vector3.UP, (i - (2 + phase * 2) * .5) * .19) * 12.5, {dmg = def.dmg, own = self})
					S.at("cantor_note", a, 4, 90)
				if st > 4.2:
					state = "chase"
					note = 0
					cd = 1.6
			"pillars":
				note = move_toward(note, .5, d)
				if fmod(st, .4) < d and st < 2.6:
					var p: Vector3 = G.level.navp(G.player.global_position + G.player.velocity * .6 + G.rv(2.5) * Vector3(1, 0, 1))
					mark_ground(p, 1.6, .95, func(q): Fx.burst("fireball", q + Vector3.UP, Vector3.UP, 1, 1.2); Haz.make(q, 1.5, 26, 3.2 + phase, "fire", self); S.at("fire_burst", q, 2, 60); if G.player.global_position.distance_to(q) < 1.9: G.player.hurt(def.dmg * 1.1, q))
				if st > 3.4:
					state = "chase"
					cd = 1.4
					note = 0
			"wave":
				note = 1
				if st > .9 and not atk_done:
					atk_done = true
					for i in 2 + phase:
						get_tree().create_timer(i * .9, false).timeout.connect(func(): if not dead: ring(Vector3(arena.x, arena.y + .15, arena.z), 9, arad * 1.6, 24, Color(.6, .8, 1)); S.at("cantor_ring", center(), 4, 90))
				open_t = .3
				if st > 3.4:
					state = "chase"
					note = 0
					cd = 1.4
			_:
				state = "chase"
				note = move_toward(note, 0, d)
				anim("levitate-idle", .4)
				if cd <= 0:
					st = 0
					atk_done = false
					state = next_attack(["note", "pillars", "wave", "note"])
					vox("attack", 5)
					again("spell-simple-shoot" if state != "wave" else "zombie-yell", .3, .5)
					line("ca7", 14)
	func _fall(_dv: Vector3) -> void:
		_ash()
		line("ca10")
		said_t = 0

class Organist extends Boss:
	var pipes := []
	var li: OmniLight3D
	var shield := true
	var pt := 0.0
	var spots := []
	func _bossup() -> void:
		li = OmniLight3D.new()
		li.light_color = Color(.6, .7, 1)
		li.omni_range = 12
		li.light_energy = 2.5
		add_child(li)
		li.position.y = 3
		mod.custom = _arms
		spots = opts.get("spots", [arena])
		for p in opts.get("pipes", []):
			var q := PipeBank.new()
			G.level.add_child(q)
			q.global_position = p
			q.look_at(Vector3(arena.x, p.y, arena.z), Vector3.UP, true)
			q.make(self)
			pipes.append(q)
	func _arms(s: Skeleton3D) -> void:
		for k in bi:
			if k.begins_with("upperarm") and "_x" in k:
				var i: int = bi[k]
				var sg := 1.0 if "_l" in k else -1.0
				var g := s.get_bone_global_pose(i)
				s.set_bone_global_pose(i, Transform3D(Basis(Vector3.RIGHT, sin(G.t * 4.0 + sg * 1.3 + float(k.right(1))) * .22) * Basis(Vector3.BACK, sg * .25 * sin(G.t * 2.1)) * g.basis, g.origin))
	func _armor(dm: float, i: Dictionary) -> float:
		if shield:
			Fx.burst("soul", i.get("pos", center()), -i.get("dir", Vector3.UP), .4)
			S.at("ward", i.get("pos", center()), -4, 40)
			return dm * .06
		return dm * (1.35 if open_t > 0 else 1.0)
	func piped() -> void:
		pipes = pipes.filter(func(p): return is_instance_valid(p) and not p.dead)
		line(["wo5", "wo6"].pick_random(), 4)
		if pipes.is_empty():
			shield = false
			open_t = 12
			stag = 2.6
			again("hit-knockback", .1, .45)
			S.at("raft_scream", center(), 4, 90)
			UI.note("HE IS OUT OF TUNE", "")
	func brain(d: float) -> void:
		cd -= d
		pt -= d
		open_t -= d
		var f := hp / maxhp
		var L := pl_d()
		if f < .6 and phase == 0:
			phase = 1
			add("shriven", 2)
			line("wo6")
		if f < .3 and phase == 1:
			phase = 2
			add("suppliant", 4)
		if not shield and open_t <= 0 and phase < 2 and pipes.is_empty():
			pass
		match state:
			"spikes":
				stop(d)
				turn(pl_v(), d, 3)
				if fmod(st, .16) < d and st > .4 and st < 2.0:
					var k := (st - .4) / 1.6
					var dv := face
					var p: Vector3 = G.level.navp(global_position + dv * (2.5 + k * 17))
					mark_ground(p, .9, .35, _spike)
				if st > 2.7:
					state = "chase"
					cd = 1.2
			"volley":
				stop(d)
				turn(pl_v(), d, 6)
				if fmod(st, .28) < d and st > .5 and st < 2.4 + phase * .5:
					var a := head_pos() + Vector3(randf_range(-1.4, 1.4), randf_range(.6, 1.6), 0).rotated(Vector3.UP, rig.global_rotation.y)
					Proj.spawn("soulf", a, (G.player.center() + G.player.velocity * .3 - a).normalized() * 14.0, {dmg = def.dmg * .4, own = self})
					S.at("organ_note", a, 2, 90, .3)
				if st > 3.2 + phase * .5:
					state = "chase"
					cd = 1.3
			"chord":
				stop(d)
				if st > 1.1 and not atk_done:
					atk_done = true
					S.at("organ_chord", center(), 8, 140)
					G.player.shake(.6)
					for i in 2 + phase:
						get_tree().create_timer(i * .6, false).timeout.connect(func(): if not dead: ring(global_position + Vector3.UP * .15, 10, 24, 26, Color(.6, .75, 1)))
				if st > 2.8:
					state = "chase"
					cd = 1.4
			"attack":
				attack_tick(d)
			"blink":
				stop(d)
				mesh.set_instance_shader_parameter("dissolve", clampf(st * 2.2, 0, 1) if st < .5 else clampf(1.6 - st * 1.4, 0, 1))
				if st > .5 and not atk_done:
					atk_done = true
					global_position = spots.reduce(func(a, b): return a if a.distance_to(G.player.global_position) > b.distance_to(G.player.global_position) else b) if randf() < .6 else spots.pick_random()
				if st > 1.2:
					mesh.set_instance_shader_parameter("dissolve", 0.0)
					state = "chase"
					cd = .5
			_:
				state = "chase"
				goal = G.player.global_position
				if L > 5:
					steer(def.walk, d)
					loco()
				else:
					stop(d)
					turn(pl_v(), d)
					loco()
				if cd <= 0:
					st = 0
					atk_done = false
					var a := next_attack(["spikes", "volley", "chord", "blink", "volley", "spikes"])
					if L < 3.4 and randf() < .6:
						start_attack("two-handed-overhead-slam", 1.0)
						return
					state = a
					vox("attack", 4)
					if a == "blink":
						S.at("shade_vanish", center(), 4, 60)
					else:
						again("singing" if a == "chord" else "spell-simple-shoot", .2, .7)
	func _spike(p: Vector3) -> void:
		var n := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = .05
		c.bottom_radius = .26
		c.height = 3.2
		n.mesh = c
		n.material_override = M.arch("rust")
		Fx.root.add_child(n)
		n.global_position = p + Vector3.DOWN * 1.8
		n.rotation = G.rv(.16)
		S.at("pipe_erupt", p, 0, 40, .2)
		Fx.burst("dust", p, Vector3.UP, 1, 1.5)
		var tw := n.create_tween()
		tw.tween_property(n, "global_position:y", p.y + 1.3, .09)
		tw.tween_interval(1.6)
		tw.tween_property(n, "global_position:y", p.y - 2.0, .5)
		tw.tween_callback(n.queue_free)
		var v: Vector3 = G.player.global_position - p
		if Vector2(v.x, v.z).length() < 1.05 and absf(v.y) < 2:
			G.player.hurt(def.dmg, p)
			G.player.velocity += Vector3.UP * 6
	func _fall(dv: Vector3) -> void:
		super(dv)
		line("wo8")
		said_t = 0

class PipeBank extends Node3D:
	var hp := 260.0
	var dead := false
	var bs
	var l: OmniLight3D
	func make(b) -> void:
		bs = b
		add_to_group("breakable")
		set_meta("c", Vector3.UP * 1.8)
		set_meta("r", 1.1)
		hp *= G.diff().hp
		var k := Kit.new(self)
		k.nav = false
		for i in 7:
			var x := (i - 3) * .3
			var h := 3.6 - absf(i - 3) * .5
			k.lathe(Vector3(x, 0, 0), [Vector2(.02, 0), Vector2(.12, .5), Vector2(.12, h), Vector2(.14, h + .03), Vector2(.10, h + .02)], 10, "rust" if i % 2 else "plate")
		k.box(Vector3(0, .25, 0), Vector3(2.4, .5, .6), "iron", .04)
		k.commit(self)
		l = OmniLight3D.new()
		l.light_color = Color(.55, .7, 1)
		l.light_energy = 3
		l.omni_range = 7
		l.position = Vector3(0, 2, .8)
		add_child(l)
		S.loop3("pipe_hum", self, 0, 26, Vector3(0, 2, 0))
	func _process(_d: float) -> void:
		if l and is_instance_valid(bs):
			l.light_energy = 3 + sin(G.t * 7) * .6
			if randf() < .05 and not dead and not bs.dead:
				Fx.tracer(global_position + Vector3.UP * 3, bs.head_pos(), Color(.5, .8, 2.4), .03, .3)
	func hit(d: float, i := {}) -> int:
		if dead:
			return 0
		hp -= d
		Fx.burst("sparks", i.get("pos", global_position + Vector3.UP * 2), -i.get("dir", Vector3.UP))
		S.at("hit_metal", global_position + Vector3.UP * 2, 0, 50)
		if hp <= 0:
			dead = true
			remove_from_group("breakable")
			Fx.explode(global_position + Vector3.UP * 2, 3.5, 30, self, Color(.5, .7, 1), false)
			S.at("pipe_break", global_position, 6, 90)
			if is_instance_valid(bs):
				bs.piped()
			var tw := create_tween()
			tw.tween_property(self, "rotation:x", -1.35, .8).set_ease(Tween.EASE_IN)
			tw.tween_property(self, "position:y", position.y - 1.6, 2.0)
			tw.tween_callback(queue_free)
		return 1

class Answerer extends Boss:
	## First he is a drowned diver with a father's face. Then he is himself. Then he is only a voice in the dark.
	var li: OmniLight3D
	var chest: SpotLight3D
	var tele := 0.0
	var on_phase: Callable
	var lock := false
	var vis := 1.0
	var n := 0
	func _bossup() -> void:
		li = OmniLight3D.new()
		li.light_color = Color(1, .5, .2)
		li.omni_range = 14
		li.light_energy = 3
		add_child(li)
		li.position.y = 3.2
		chest = SpotLight3D.new()
		chest.light_color = Color(1, .72, .42)
		chest.spot_range = 22
		chest.spot_angle = 34
		chest.light_energy = 4
		chest.shadow_enabled = true
		chest.light_volumetric_fog_energy = 4
		add_child(chest)
		chest.position = Vector3(0, 2.9, -.5)
		mat.set_shader_parameter("emi", 6.0)
		# your own drowned body, worn like a coat
		var r := Enemy.load_rig("diver")
		skin = r.mesh
		skin.owner = null
		skin.reparent(sk, false)
		skin.skeleton = NodePath("..")
		r.root.queue_free()
		r.mat.set_shader_parameter("emi", 3.0)
		mesh.visible = false
	var skin: MeshInstance3D
	func _armor(dm: float, i: Dictionary) -> float:
		if lock:
			return 0
		if phase == 2 and vis < .3 and not i.get("kind", "") in ["fire", "blast", "keen"]:
			return dm * .25
		return dm * (1.4 if open_t > 0 else .9)
	func hit(dm: float, i := {}) -> int:
		var gate: float = [.66, .30, 0.0][phase] * maxhp
		if hp - dm * 3 < gate and phase < 2 and hp - dm < gate:
			hp = gate
			_shift()
			return 1
		return super(dm, i)
	func _shift() -> void:
		phase += 1
		lock = true
		state = "shift"
		st = 0
		stag = 0
		again("angry", .2, .8)
		S.at("devil_roar", center(), 8, 140)
		G.player.shake(1)
		UI.unreal = 1
		if skin:
			skin.queue_free()
			skin = null
			mesh.visible = true
			for i in 5:
				Fx.burst("gore", center() + G.rv(1.0), G.rv(1), 2.4, 3)
			S.at("gore_burst", center(), 8, 90)
		ring(global_position + Vector3.UP * .15, 11, 28, 22, Color(1, .4, .15))
		if on_phase.is_valid():
			on_phase.call(phase)
	func brain(d: float) -> void:
		cd -= d
		open_t -= d
		tele -= d
		var L := pl_d()
		if phase == 2:
			var l: float = G.player.lit(center())
			vis = move_toward(vis, 1.0 if l > .3 or state in ["door", "slam"] else 0.0, d * 2.4)
			mesh.set_instance_shader_parameter("umbral", 1.0)
			li.light_energy = 1.0 + vis * 3
			if l > .5 and G.player.focus > .5:
				hit(22 * d, {pos = center(), dir = Vector3.UP, kind = "keen", quiet = true, force = .1})
				velocity *= .97
		match state:
			"shift":
				stop(d)
				if st > 2.6:
					lock = false
					state = "chase"
					cd = .8
			# three lines of fire, one gap
			"questions":
				stop(d)
				turn(pl_v(), d, 3)
				if fmod(st, .7) < d and st > .5 and n < 3 + phase:
					n += 1
					var a := center() + Vector3.UP
					var gap := randi() % 7
					for i in 9:
						if i != gap:
							Proj.spawn("fire", a, (G.player.center() - a).normalized().rotated(Vector3.UP, (i - 4) * .16) * 11.5, {dmg = def.dmg * .42, own = self})
							S.at("seraph_shoot", a, 5, 90)
				if st > 3.6 + phase * .6:
					state = "chase"
					cd = 1.1
			# the door in his chest opens and the Dread looks out
			"door":
				stop(d)
				turn(pl_v(), d, 1.5)
				open_t = .3
				chest.light_energy = lerpf(chest.light_energy, 26, 1 - exp(-3 * d))
				if st > 1.0:
					var v: Vector3 = G.player.center() - (global_position + Vector3.UP * 2.9)
					if v.length() < 21 and face.dot(Vector3(v.x, 0, v.z).normalized()) > .86 and G.sees(global_position + Vector3.UP * 2.9, G.player.eye()):
						G.player.hurt(24 * d, center())
						G.add_dread(18 * d)
						UI.unreal = maxf(UI.unreal, .7)
						G.player.velocity += -v.normalized() * d * 12
				if st > 3.8:
					state = "chase"
					cd = 1.2
			"slam":
				stop(d)
				if st < hold * .4:
					turn(pl_v(), d, 5)
				if st > hold * .45 and not atk_done:
					atk_done = true
					S.at("slam", center(), 6, 90)
					G.player.shake(.7)
					ring(global_position + face + Vector3.UP * .15, 11, 20, 24, Color(1, .4, .15))
					if L < 5.2:
						G.player.hurt(def.dmg, center())
						G.player.velocity += pl_v().normalized() * 8 + Vector3.UP * 4
				if st > hold:
					state = "chase"
					cd = .9
			"rain":
				stop(d)
				if fmod(st, .3) < d and st < 3.0:
					mark_ground(G.level.navp(G.player.global_position + G.player.velocity * .7 + G.rv(3) * Vector3(1, 0, 1)), 1.5, .9, func(q): Fx.burst("fireball", q + Vector3.UP, Vector3.UP, 1, 1.1); Haz.make(q, 1.3, 24, 2.6, "soul" if phase == 2 else "fire", self); S.at("fire_burst", q, 1, 60); if G.player.global_position.distance_to(q) < 1.8: G.player.hurt(def.dmg * .8, q))
				if st > 3.6:
					state = "chase"
					cd = 1.0
			"echo":
				stop(d)
				if st > .8 and not atk_done:
					atk_done = true
					add([["drowned", "suppliant", "shriven"], ["flagellant", "shade", "seraph"], ["shade", "shade", "suppliant"]][phase].pick_random(), 2 + (1 if phase == 0 else 0))
				if st > 1.6:
					state = "chase"
					cd = 1.6
			"blink":
				stop(d)
				mesh.set_instance_shader_parameter("dissolve", clampf(st * 2.6, 0, 1) if st < .45 else clampf(1.6 - st * 1.6, 0, 1))
				if st > .45 and not atk_done:
					atk_done = true
					var a := randf() * TAU
					global_position = G.level.navp(arena + Vector3(cos(a), 0, sin(a)) * arad * .6)
					turn(pl_v(), 1, 99)
				if st > 1.0:
					mesh.set_instance_shader_parameter("dissolve", 0.0)
					state = "chase"
					cd = .25
			_:
				state = "chase"
				chest.light_energy = lerpf(chest.light_energy, 4, 1 - exp(-3 * d))
				goal = G.player.global_position
				if L > 4:
					steer(def.walk if L < 10 else def.run, d)
					loco()
				else:
					stop(d)
					turn(pl_v(), d)
					loco()
				if cd <= 0:
					st = 0
					atk_done = false
					n = 0
					var a := next_attack([["questions", "slam", "blink", "echo", "questions"], ["questions", "door", "slam", "rain", "blink", "echo"], ["blink", "door", "rain", "slam", "blink", "questions"]][phase])
					if a == "slam" and L > 7:
						a = "blink"
					state = a
					vox("attack", 5)
					if a == "slam":
						hold = again("two-handed-overhead-slam", .15, .95) * .92
					elif a == "blink":
						S.at("shade_vanish", center(), 5, 70)
					else:
						again({questions = "spell-simple-shoot", door = "angry", rain = "zombie-yell", echo = "help-one-arm"}[a], .2, .8)
	func _fall(_dv: Vector3) -> void:
		chest.light_energy = 0
		li.light_energy = 0
		again("death-a", .2, .5)
