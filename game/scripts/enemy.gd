class_name Enemy
extends CharacterBody3D
## Base demon: rig, animation, hit capsules, dismemberment, senses, navigation, squads.
const D := {
	drowned = {hp = 95, walk = .95, run = 2.7, dmg = 17, reach = 1.55, h = 1.8, r = .36, ai = "melee", idle = "zombie-idle", awalk = ["zombie-walk", "zombie-walk-2", "zombie-walk-3"], arun = "zombie-run", atk = ["zombie-scratch", "melee-hook"], cdw = 1.3, snd = "drowned", drop = [1, 2, 3], girth = 1.05, wspd = .95, rspd = 2.8},
	suppliant = {hp = 52, walk = 2.2, run = 6.4, dmg = 14, reach = 1.5, h = .9, r = .38, ai = "leap", idle = "crawl", awalk = ["crawl"], arun = "crawl", atk = ["jump-attack"], cdw = 1.7, snd = "suppliant", drop = [0, 2, 2], girth = .85, crawl = true, wspd = .9, rspd = .9},
	gorger = {hp = 190, walk = 1.0, run = 1.7, dmg = 18, reach = 1.9, h = 1.95, r = .52, ai = "spit", idle = "zombie-idle-2", awalk = ["walk-large"], arun = "walk-large", atk = ["zombie-yell"], cdw = 3.2, snd = "gorger", drop = [0, 2, 6], girth = 1.5, wspd = 1.15, rspd = 1.15, scale = 1.12},
	shriven = {hp = 105, walk = 1.7, run = 4.3, dmg = 7.5, reach = 1.6, h = 1.82, r = .36, ai = "gun", idle = "rifle-idle", awalk = ["rifle-walk"], arun = "rifle-run", atk = ["rifle-fire"], cdw = 1.4, snd = "shriven", drop = [5, 1, 1], girth = 1.1, wspd = 1.5, rspd = 3.9},
	shade = {hp = 80, walk = 1.5, run = 3.7, dmg = 22, reach = 1.7, h = 2.0, r = .34, ai = "shade", idle = "levitate-idle", awalk = ["levitate-idle"], arun = "flying-forward", atk = ["zombie-scratch"], cdw = 1.6, snd = "shade", drop = [0, 1, 5], girth = .8, wspd = 1.5, rspd = 9.0, scale = 1.05, bloodless = true},
	flagellant = {hp = 210, walk = 1.9, run = 5.3, dmg = 21, reach = 2.7, h = 1.85, r = .38, ai = "berserk", idle = "dizzy", awalk = ["walk-injured"], arun = "sprint", atk = ["two-handed-horizontal-swing", "one-hand-slash-combo"], cdw = 1.45, snd = "flagellant", drop = [4, 3, 3], girth = 1.05, wspd = 1.2, rspd = 5.6, scale = 1.06},
	congregation = {hp = 880, walk = 1.35, run = 4.7, dmg = 44, reach = 2.9, h = 2.7, r = .85, ai = "brute", idle = "angry", awalk = ["walk-large"], arun = "jog", atk = ["attack-ground-pound", "two-handed-overhead-slam"], cdw = 2.2, snd = "congregation", drop = [4, 12, 10], girth = 2.0, wspd = 1.5, rspd = 3.6, scale = 1.32, heavy = true},
	doorbearer = {hp = 460, walk = 1.15, run = 2.3, dmg = 34, reach = 2.4, h = 2.25, r = .6, ai = "shield", idle = "idle-shield", awalk = ["walk"], arun = "walk", atk = ["shield-oneshot", "shield-dash-rm"], cdw = 2.4, snd = "doorbearer", drop = [16, 4, 3], girth = 1.35, wspd = 1.3, rspd = 1.3, scale = 1.22, heavy = true},
	thurible = {hp = 130, walk = 1.4, run = 2.4, dmg = 0, reach = 0, h = 1.2, r = .42, ai = "censer", snd = "thurible", drop = [6, 3, 4], girth = 1.0, rigid = true, fly = 2.5},
	lamprey = {hp = 330, walk = 3.4, run = 5.4, dmg = 34, reach = 3.2, h = 2.6, r = .5, ai = "lurk", snd = "lamprey", drop = [0, 4, 9], girth = 1.0, scale = 1.0},
	seraph = {hp = 230, walk = 3.4, run = 6.5, dmg = 14, reach = 2.0, h = 2.0, r = .5, ai = "fly", idle = "levitate-idle", awalk = ["levitate-idle"], arun = "flying-forward", atk = ["spell-simple-shoot"], cdw = 2.4, snd = "seraph", drop = [2, 3, 8], girth = 1.1, wspd = 3.0, rspd = 9, scale = 1.2, fly = 4.2, bloodless = true},
}
const CAPS := [["head", "head", "", .125, .10], ["torso", "pelvis", "spine_02", .165, 0], ["torso", "spine_02", "neck_01", .185, 0], ["arm_l", "upperarm_l", "lowerarm_l", .07, 0], ["arm_l", "lowerarm_l", "hand_l", .062, .08], ["arm_r", "upperarm_r", "lowerarm_r", .07, 0], ["arm_r", "lowerarm_r", "hand_r", .062, .08], ["leg_l", "thigh_l", "calf_l", .095, 0], ["leg_l", "calf_l", "foot_l", .075, .05], ["leg_r", "thigh_r", "calf_r", .095, 0], ["leg_r", "calf_r", "foot_r", .075, .05]]
const CUT := {head = "neck_01", arm_l = "upperarm_l", arm_r = "upperarm_r", leg_l = "calf_l", leg_r = "calf_r"}
var kind := "drowned"; var def: Dictionary; var hp := 100.0; var maxhp := 100.0; var radius := .4; var dead := false
var rig: Node3D; var sk: Skeleton3D; var ap: AnimationPlayer; var mesh: MeshInstance3D; var mat: ShaderMaterial; var bi := {}; var caps := []; var limb := {}; var gone := {}; var mod: SkeletonModifier3D
var state := "idle"; var st := 0.0; var seen := false; var alert := 0.0; var last := Vector3.ZERO; var see_t := 0.0; var think := 0.0; var path := PackedVector3Array(); var pi := 0; var repath := 0.0; var goal := Vector3.ZERO; var atk_cd := 0.0; var atk_done := false; var hold := 0.0; var stag := 0.0; var burn := 0.0; var marks := 0; var blind := 0.0; var teth: Node3D; var teth_t := 0.0; var hurt_v := 0.0; var voice_t := 0.0; var face := Vector3.FORWARD; var woundi := 0; var wounds := []; var warded := 0.0; var sleeping := false; var walk_an := ""; var speed_now := 0.0; var knock := Vector3.ZERO; var dormant := false; var boss := false; var enc = null; var lite := 0; var stun_acc := 0.0; var wander := Vector3.ZERO; var step_t := 0.0; var scl := 1.0; var opts := {}
static var lib: AnimationLibrary
static var lens := {}
static var meshes := {}

static func library() -> AnimationLibrary:
	if lib:
		return lib
	var s: Node = load("res://assets/anims/human.glb").instantiate()
	var a: AnimationPlayer = s.find_children("*", "AnimationPlayer", true, false)[0]
	lib = a.get_animation_library(a.get_animation_library_list()[0]).duplicate(true)
	for n in lib.get_animation_list():
		var an := lib.get_animation(n)
		lens[n] = an.length
		an.loop_mode = Animation.LOOP_LINEAR if n in ["crawl", "jog", "sprint", "walk", "run-stealth", "kneel", "pray", "hammering", "singing", "drumming", "dizzy", "angry", "rope-pull", "tired-hunched", "sit-ground-crying", "swim-fwd"] or "idle" in n or "walk" in n or "run" in n or "strafe" in n or "talking" in n or "flying" in n else Animation.LOOP_NONE
	s.free()
	return lib
## meshes get their rest pose in CUSTOM0 so wounds stay where they were made
static func body_mesh(src: Mesh, nm: String, nb: int) -> Mesh:
	if meshes.has(nm):
		return meshes[nm]
	var a := src.surface_get_arrays(0)
	a[Mesh.ARRAY_CUSTOM0] = (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).to_byte_array().to_float32_array()
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, null, nm, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	im.generate_lods(60, 25, [])
	meshes[nm] = im.get_mesh()
	return meshes[nm]
static func load_rig(n: String) -> Dictionary:
	var s: Node3D = load("res://assets/creatures/%s.glb" % n).instantiate()
	var k: Skeleton3D = s.find_children("*", "Skeleton3D", true, false)[0]
	var m: MeshInstance3D = s.find_children("*", "MeshInstance3D", true, false)[0]
	m.mesh = body_mesh(m.mesh, n, k.get_bone_count())
	var mt := M.creature(n)
	m.material_override = mt
	m.extra_cull_margin = 1.5
	var p := AnimationPlayer.new()
	s.add_child(p)
	p.root_node = p.get_path_to(s) if false else NodePath("..")
	p.add_animation_library("", library())
	var hip := k.find_bone("pelvis")
	if hip >= 0:
		k.motion_scale = 1.0
	return {root = s, sk = k, mesh = m, mat = mt, ap = p}

func setup(k: String, o := {}) -> void:
	kind = k
	opts = o
	def = D.get(k, {})
	hp = def.get("hp", 100) * G.diff().hp * o.get("hpk", 1.0)
	maxhp = hp
	scl = def.get("scale", 1.0) * o.get("scale", 1.0) * (1.0 if boss else randf_range(.97, 1.04))
	radius = def.get("r", .4)
func _ready() -> void:
	add_to_group("enemy")
	collision_layer = 4
	collision_mask = 1
	floor_snap_length = .5
	floor_max_angle = deg_to_rad(55)
	var cs := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = radius * .8
	c.height = maxf(def.get("h", 1.8), radius * 1.7)
	cs.shape = c
	cs.position.y = c.height * .5
	add_child(cs)
	_build()
	face = -global_basis.z
	goal = global_position
	last = global_position
	voice_t = randf_range(2, 7)
	think = randf() * .3
	wander = global_position
	_ready2()
func _ready2() -> void:
	pass
func _build() -> void:
	if def.get("rigid", false):
		rig = Node3D.new()
		add_child(rig)
		var s: Node3D = load("res://assets/weapons/%s.glb" % kind).instantiate()
		rig.add_child(s)
		mesh = s.find_children("*", "MeshInstance3D", true, false)[0]
		var v := M.view(kind)
		mat = ShaderMaterial.new()
		mat.shader = M.sh("creature")
		for q in ["t_col", "t_nor", "t_orm", "t_emi"]:
			mat.set_shader_parameter(q, v.get_shader_parameter(q))
		mat.set_shader_parameter("emi", 6.0)
		mesh.material_override = mat
		rig.rotation.y = 0
		return
	var r := load_rig(opts.get("model", kind))
	rig = r.root
	sk = r.sk
	mesh = r.mesh
	mat = r.mat
	ap = r.ap
	add_child(rig)
	rig.rotation.y = PI
	rig.scale = Vector3.ONE * scl
	for i in sk.get_bone_count():
		bi[sk.get_bone_name(i)] = i
	for q in CAPS:
		if bi.has(q[1]):
			caps.append([q[0], bi[q[1]], bi.get(q[2], -1), q[3] * def.get("girth", 1.0) * scl, q[4]])
	limb = {head = maxhp * .30, arm_l = maxhp * .36, arm_r = maxhp * .36, leg_l = maxhp * .42, leg_r = maxhp * .42, torso = 9e9}
	wounds.resize(6)
	wounds.fill(Vector4.ZERO)
	mod = RigMod.new()
	mod.e = self
	sk.add_child(mod)
	if def.has("idle"):
		anim(def.idle, 0, randf_range(.9, 1.1))
		ap.seek(randf() * 1.5)
	if bi.has("upperarm_l"):
		_arms_extra()
func _arms_extra() -> void:
	pass
func anim(n: String, blend := .2, spd := 1.0) -> float:
	if not ap or not ap.has_animation(n):
		return .5
	if ap.current_animation == n and ap.is_playing() and lib.get_animation(n).loop_mode != 0:
		ap.speed_scale = spd
		return lens[n]
	ap.speed_scale = spd
	ap.play(n, blend)
	return lens[n] / maxf(spd, .01)
func again(n: String, blend := .12, spd := 1.0) -> float:
	if ap:
		ap.stop(true)
	return anim(n, blend, spd)
func center() -> Vector3:
	return global_position + Vector3.UP * def.get("h", 1.8) * .58 * scl
func head_pos() -> Vector3:
	return (sk.global_transform * sk.get_bone_global_pose(bi.head)).origin + Vector3.UP * .08 if sk and bi.has("head") else center() + Vector3.UP * .2
func bone(n: String) -> Vector3:
	return (sk.global_transform * sk.get_bone_global_pose(bi[n])).origin if bi.has(n) else center()

# ------------------------------------------------------------------ hit testing against posed bone capsules
func ray_test(o: Vector3, d: Vector3, L: float) -> Dictionary:
	if dormant:
		return {}
	var c := center()
	var t0 := clampf((c - o).dot(d), 0, L)
	var br: float = maxf(def.get("h", 1.8) * scl * .75, radius) + .45
	if (o + d * t0).distance_to(c) > br:
		return {}
	if caps.is_empty():
		return _ray_simple(o, d, L)
	var best := {}
	var bt := L
	var gx := sk.global_transform
	for q in caps:
		if gone.has(q[0]):
			continue
		var A: Transform3D = gx * sk.get_bone_global_pose(q[1])
		var a := A.origin
		var b: Vector3 = (gx * sk.get_bone_global_pose(q[2])).origin if q[2] >= 0 else a + A.basis.y.normalized() * .13 * scl
		if q[2] < 0:
			a += A.basis.y.normalized() * .02 * scl
		elif q[4] > 0:
			b += (b - a).normalized() * q[4] * scl
		var R: Dictionary = seg(o, d, a, b)
		if R.dist < q[3] and R.t > 0:
			var t: float = R.t - sqrt(maxf(q[3] * q[3] - R.dist * R.dist, 0))
			if t < bt:
				bt = t
				best = {t = t, pos = o + d * t, part = q[0], bone = q[1]}
	return best
func _ray_simple(o: Vector3, d: Vector3, L: float) -> Dictionary:
	var v := center() - o
	var t := v.dot(d)
	return {t = t - radius * .7, pos = o + d * (t - radius * .7), part = "head" if def.get("rigid", false) else "torso", bone = 0} if t > 0 and t < L and (v - d * t).length() < radius * 1.1 else {}
# closest approach between ray and segment
static func seg(o: Vector3, d: Vector3, a: Vector3, b: Vector3) -> Dictionary:
	var u := b - a
	var w := o - a
	var uu := u.dot(u)
	var ud := u.dot(d)
	var uw := u.dot(w)
	var dw := d.dot(w)
	var den := uu - ud * ud
	var s := 0.0
	if den > 1e-7:
		s = clampf((uw - ud * dw) / den, 0, 1)
	var t := maxf(-dw + ud * s, 0)
	return {t = t, dist = (o + d * t).distance_to(a + u * s)}

# ------------------------------------------------------------------ damage. returns 0 body, 1 crit, 2 kill
func hit(dm: float, i := {}) -> int:
	if dead or dormant:
		return 0
	var part: String = i.get("part", "torso")
	var k: String = i.get("kind", "")
	var crit := 0
	var dv: Vector3 = i.get("dir", Vector3.UP)
	var pos: Vector3 = i.get("pos", center())
	if warded > 0 and k != "melee":
		Fx.burst("soul", pos, -dv, .3, .6)
		S.at("ward", pos, -6)
		wake(pos)
		return 0
	dm = _armor(dm, i)
	if dm <= 0:
		return 0
	if part == "head":
		dm *= 2.15 * (1.4 if G.has("i4") else 1.0)
		crit = 1
	if G.knows(kind) == 2:
		dm *= 1.12
	if k == "fire" or k == "blast":
		dm *= def.get("fire", 1.0)
	hp -= dm
	hurt_v = minf(hurt_v + dm / 60.0, 1)
	if i.get("burn", 0.0) > 0:
		burn = maxf(burn, i.burn)
	if not i.get("quiet", false):
		_bleed(pos, dv, dm, i)
	var lk: float = i.get("limb", .6)
	if limb.has(part) and part != "torso" and k in ["bullet", "blast", "melee", "mark", "caul"]:
		limb[part] -= dm * lk
		if limb[part] <= 0 and not gone.has(part) and (part != "head" or hp <= 0):
			sever(part, dv)
	if k == "blast" and hp > 0 and randf() < .3:
		sever(["arm_l", "arm_r", "leg_l", "leg_r"].pick_random(), dv)
	stun_acc += dm / maxhp * (1.6 if i.get("stagger", false) else 1.0)
	if hp > 0 and stun_acc > (.24 if not def.get("heavy", false) else .30) and stag <= 0 and not (boss and state == "special"):
		stun_acc = 0
		stagger(.55 if not def.get("heavy", false) else 1.0, dv)
	knock += dv * minf(i.get("force", 3.0), 24) * (.05 if def.get("heavy", false) else .16) * Vector3(1, 0, 1)
	wake(G.player.global_position if G.player else pos)
	if G.level:
		G.level.shout(self, 14.0)
	if hp <= 0:
		die(dv, i.get("force", 4.0), k, dm)
		return 2
	if not i.get("quiet", false) and randf() < .5:
		vox("hurt", -2)
	return crit
func _armor(dm: float, _i: Dictionary) -> float:
	return dm
func _bleed(pos: Vector3, dv: Vector3, dm: float, i: Dictionary) -> void:
	if def.get("bloodless", false):
		Fx.burst("soul" if kind == "shade" else "embers", pos, -dv, .6)
		Fx.burst("sparks", pos, -dv, .4)
		S.at("hit_ash", pos, -4, 30)
		return
	if def.get("rigid", false):
		Fx.burst("chips", pos, -dv)
		Fx.burst("sparks", pos, -dv)
		S.at("hit_metal", pos, -2, 30)
		return
	var a := clampf(dm / 50.0, .25, 1)
	Fx.burst("blood" if kind != "gorger" else "bile", pos, -dv + G.rv(.3), a)
	Fx.burst("blood", pos, dv, a)
	Fx.burst("mist", pos, dv, a, .5 + a * .5)
	S.at("hit_flesh", pos, -3 + a * 3, 32)
	if randf() < .35 + a:
		Fx.splat(pos, dv + G.rv(.25), 4.0, .5 + a * .6)
	if sk:
		wound(pos, .05 + .05 * a * scl)
func wound(pos: Vector3, r: float) -> void:
	var best := -1
	var bd := 9e9
	for q in caps:
		var dd: float = (sk.global_transform * sk.get_bone_global_pose(q[1])).origin.distance_to(pos)
		if dd < bd and not gone.has(q[0]):
			bd = dd
			best = q[1]
	if best < 0:
		return
	var x := sk.get_bone_global_rest(best) * sk.get_bone_global_pose(best).affine_inverse() * sk.global_transform.affine_inverse()
	var p := x * pos
	wounds[woundi % 6] = Vector4(p.x, p.y, p.z, r)
	woundi += 1
	mat.set_shader_parameter("wounds", wounds)
func sever(part: String, dv: Vector3) -> void:
	if gone.has(part) or not CUT.has(part) or def.get("heavy", false) or boss or not bi.has(CUT[part]) or def.get("bloodless", false):
		return
	gone[part] = true
	var b: String = CUT[part]
	var p := bone(b)
	Fx.burst("gore", p, dv + Vector3.UP * .6)
	Fx.burst("mist", p, Vector3.UP, 1, 1.2)
	S.at("gore_sever", p, 3, 40)
	for k in (3 if part != "head" else 5):
		Fx.gib(p, dv * randf_range(1, 5) + G.rv(2.4) + Vector3.UP * 3.0, "", randf_range(.8, 1.3))
	for k in 3:
		Fx.splat(p, dv + G.rv(.8), 4, 1.1)
	var at := BoneAttachment3D.new()
	at.bone_name = sk.get_bone_name(sk.get_bone_parent(bi[b])) if part != "leg_l" and part != "leg_r" else ("thigh_l" if part == "leg_l" else "thigh_r")
	sk.add_child(at)
	if Fx.gib_mesh.has("stump"):
		var m := MeshInstance3D.new()
		m.mesh = Fx.gib_mesh.stump[0]
		m.material_override = Fx.gib_mesh.mat
		at.add_child(m)
		m.position = sk.get_bone_rest(bi[b]).origin - Fx.gib_mesh.stump[1]
	var pt := Fx._make("blood")
	pt.one_shot = false
	pt.explosiveness = 0
	pt.amount = 30
	at.add_child(pt)
	pt.position = sk.get_bone_rest(bi[b]).origin
	pt.emitting = true
	get_tree().create_timer(3.5, false).timeout.connect(func(): if is_instance_valid(pt): pt.emitting = false)
	if G.has("i6"):
		for e in get_tree().get_nodes_in_group("enemy"):
			if e != self and e.center().distance_to(p) < 4:
				e.hit(35, {pos = e.center(), dir = dv, kind = "fire", burn = 3.0})
	if part.begins_with("leg") and hp > 0 and def.get("idle", "") != "crawl":
		_legless()
	if part == "arm_r" and hp > 0:
		_disarm()
	if part == "head" and hp > 0:
		hp = 0
func _legless() -> void:
	opts.crawl = true
	def = def.duplicate()
	def.walk = .7
	def.run = 1.1
	def.awalk = ["crawl"]
	def.arun = "crawl"
	def.idle = "crawl"
	def.h = .6
	def.atk = ["crawl"]
	def.reach = 1.2
	if def.ai == "gun":
		def.ai = "melee"
		def.dmg = 9
		drop_gun()
	stagger(.7, Vector3.ZERO)
func _disarm() -> void:
	pass
func drop_gun() -> void:
	pass
func stagger(t: float, dv: Vector3) -> void:
	stag = t
	atk_cd = maxf(atk_cd, t + .3)
	state = "chase" if state in ["attack", "windup"] else state
	if ap and not opts.get("crawl", false):
		again("hit-knockback" if t > .8 else ("hit-chest" if randf() < .6 else "hit-head"), .06, 1.1 if t < .8 else .9)
func set_mark() -> void:
	mesh.set_instance_shader_parameter("mark", clampf(marks / 6.0, 0, 1) * 1.4)
func die(dv: Vector3, force: float, k: String, dm: float) -> void:
	dead = true
	remove_from_group("enemy")
	collision_layer = 0
	G.run.kills[kind] = int(G.run.kills.get(kind, 0)) + 1
	G.study(kind, .07)
	G.enemy_died.emit(self)
	if G.has("d3") and G.player:
		G.player.breath = minf(G.player.breath + .16, 1)
		vox("die", 2)
	_loot()
	set_mark()
	if G.level:
		G.level.shout(self, 18.0, "down")
	if (k == "blast" and dm > 60 or hp < -maxhp * .65 and k != "fire") and sk and not def.get("bloodless", false) and not def.get("heavy", false):
		Fx.gibs(center(), dv, 9, 4.0 + minf(force, 14) * .25)
		Fx.gib(center(), dv * 3 + Vector3.UP * 3, "ribs")
		Fx.gib(center(), dv * 2 + G.rv(2), "gut")
		if gone.has("head") == false:
			Fx.gib(head_pos(), dv * 4 + Vector3.UP * 4, "", 1.6)
		Fx.pool(global_position, 2.2)
		queue_free()
		return
	if def.get("bloodless", false):
		_ash()
		return
	Fx.pool(global_position + dv * .4, 1.8 * def.get("girth", 1.0))
	if sk:
		ragdoll(dv, force)
	else:
		queue_free()
func _ash() -> void:
	Fx.burst("embers", center())
	Fx.burst("soul" if kind == "shade" else "fireball", center(), Vector3.UP, .6, .7)
	if ap:
		anim("death-a", .1, .8)
	var tw := create_tween()
	tw.tween_method(func(v): mesh.set_instance_shader_parameter("dissolve", v), 0.0, 1.05, 1.5)
	tw.tween_callback(queue_free)
func _loot() -> void:
	if opts.get("noloot", false):
		return
	var dr: Array = def.get("drop", [1, 1, 1])
	var k: float = G.diff().drops * (1.5 if G.has("i5") else 1.0)
	G.give("iron", int(round(dr[0] * k * randf_range(.6, 1.2))))
	G.give("bone", int(round(dr[1] * k * randf_range(.6, 1.2))))
	G.give("ichor", int(round(dr[2] * k * randf_range(.6, 1.2))))
	if G.level:
		G.level.drop(global_position + Vector3.UP * .5, self)
func ragdoll(dv: Vector3, force: float) -> void:
	set_physics_process(false)
	if ap:
		ap.stop(true)
	var names := [["pelvis", "spine_02", .13, 9.0], ["spine_02", "neck_01", .15, 12.0], ["head", "", .11, 4.0], ["upperarm_l", "lowerarm_l", .055, 2.5], ["lowerarm_l", "hand_l", .045, 1.8], ["upperarm_r", "lowerarm_r", .055, 2.5], ["lowerarm_r", "hand_r", .045, 1.8], ["thigh_l", "calf_l", .075, 6.0], ["calf_l", "foot_l", .055, 3.5], ["thigh_r", "calf_r", .075, 6.0], ["calf_r", "foot_r", .055, 3.5]]
	if not bi.has("pelvis"):
		queue_free()
		return
	var sim := PhysicalBoneSimulator3D.new()
	sk.add_child(sim)
	var g: float = def.get("girth", 1.0)
	var bones := []
	var fv := dv.normalized() * clampf(force, 1.5, 24) * .42 + Vector3.UP * clampf(force * .06, .2, 1.6)
	for q in names:
		var part := ""
		for c in CUT:
			if CUT[c] == q[0] or (c == "head" and q[0] == "head") or (c == "arm_l" and q[0] == "lowerarm_l") or (c == "arm_r" and q[0] == "lowerarm_r"):
				part = c
		if gone.has(part):
			continue
		var pb := PhysicalBone3D.new()
		pb.bone_name = q[0]
		pb.collision_layer = 32
		pb.collision_mask = 1
		pb.mass = q[3] * g
		pb.friction = .9
		pb.angular_damp = 2.2
		pb.linear_damp = .15
		var ra := sk.get_bone_global_rest(bi[q[0]])
		var ln := .16 if q[1] == "" else ra.origin.distance_to(sk.get_bone_global_rest(bi[q[1]]).origin)
		var c := CollisionShape3D.new()
		var s := CapsuleShape3D.new()
		s.radius = q[2] * g * .85
		s.height = maxf(ln * .98, s.radius * 2.02)
		c.shape = s
		pb.add_child(c)
		pb.body_offset = Transform3D(Basis.IDENTITY, Vector3(0, ln * .5, 0))
		pb.joint_type = PhysicalBone3D.JOINT_TYPE_CONE if q[0] != "pelvis" else PhysicalBone3D.JOINT_TYPE_NONE
		pb.joint_offset = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(0, -ln * .5, 0))
		if q[0] != "pelvis":
			pb.set("joint_constraints/swing_span", 38.0 if q[0].begins_with("calf") or q[0].begins_with("lower") else 48.0)
			pb.set("joint_constraints/twist_span", 18.0)
		sim.add_child(pb)
		bones.append(pb)
	sim.physical_bones_start_simulation()
	for b in bones:
		b.linear_velocity = velocity * .5 + fv * randf_range(.8, 1.2)
		b.angular_velocity = G.rv(2.0)
	_corpse(sim, bones)
func _corpse(sim: PhysicalBoneSimulator3D, bones: Array) -> void:
	await get_tree().create_timer(5.5, false).timeout
	if not is_instance_valid(sim):
		return
	var pose := []
	for i in sk.get_bone_count():
		pose.append(sk.get_bone_global_pose(i))
	sim.physical_bones_stop_simulation()
	sim.queue_free()
	if mod:
		mod.active = false
	for i in sk.get_bone_count():
		sk.set_bone_global_pose(i, pose[i])
	set_process(false)
	if G.level:
		G.level.corpse(self)

# ------------------------------------------------------------------ senses
func wake(p: Vector3) -> void:
	if dormant:
		return
	last = p
	if alert < 1:
		alert = 1
		see_t = 0
		on_alert()
	sleeping = false
func on_alert() -> void:
	vox("alert", 1)
func hear(p: Vector3, _l: float) -> void:
	if not dead and not sleeping:
		if alert < 1:
			alert = .8
			last = p
			state = "search"
			st = 0
			_go(p)
		elif not seen:
			last = p
func sense(d: float) -> void:
	var p = G.player
	if not p or p.dead:
		seen = false
		return
	think -= d
	if think > 0:
		return
	think = .16 + randf() * .08
	var e: Vector3 = p.eye()
	var h := head_pos()
	var v := e - h
	var L := v.length()
	var was := seen
	seen = false
	if blind > 0:
		return
	var vis := 26.0 if alert < 1 else 60.0
	if alert < 1:
		vis *= (1.4 if p.lamp_on else .75) * (.6 if p.crouch > .5 else 1.0)
	if L < vis and (alert >= 1 or face.dot(v / L) > .25 or L < 2.6) and G.sees(h, e):
		seen = true
	if seen:
		last = p.global_position
		see_t = 0
		if alert < 1:
			alert = minf(alert + .16 * (3.2 if L < 9 else 1.2), 1)
			if alert >= 1:
				on_alert()
				if G.level:
					G.level.shout(self, 16.0)
	if was and not seen:
		see_t = 0
func vox(k: String, vol := 0.0) -> void:
	var n: String = def.get("snd", kind) + "_" + k
	if S.lib.has(n):
		S.at(n, head_pos(), vol, 48, .08)
func on_hush() -> void:
	pass
func keened(dv: Vector3, k: float) -> void:
	if boss:
		hit(60 * k, {dir = dv, kind = "keen", force = 4})
		return
	if G.has("d7") and maxhp < 150:
		hit(999, {dir = dv, force = 20.0, kind = "blast", pos = center()})
		return
	hit(30 * k, {dir = dv, kind = "keen", force = 16.0 * k})
	if not dead:
		stagger(1.5, dv)
		blind = 2.0
		knock += dv * 6 * k
func tethered(p: Node3D) -> void:
	teth = p
	teth_t = .75
	wake(p.global_position)
	if G.has("d5"):
		hit(45, {dir = Vector3.UP, kind = "melee"})

# ------------------------------------------------------------------ movement
func _go(p: Vector3) -> void:
	goal = p
	repath = 0
func steer(spd: float, d: float, look = null) -> float:
	repath -= d
	if repath <= 0 or path.is_empty():
		repath = .32 + randf() * .15
		path = NavigationServer3D.map_get_path(G.level.nav_map, global_position, goal, true)
		pi = 1
	var tgt := goal
	if path.size() > 1:
		while pi < path.size() - 1 and Vector2(path[pi].x - global_position.x, path[pi].z - global_position.z).length() < .45:
			pi += 1
		tgt = path[mini(pi, path.size() - 1)]
	var v := tgt - global_position
	v.y = 0
	var L := v.length()
	var dv := v / L if L > .05 else Vector3.ZERO
	if Vector2(goal.x - global_position.x, goal.z - global_position.z).length() < .35:
		dv = Vector3.ZERO
	for e in get_tree().get_nodes_in_group("enemy"):
		if e != self:
			var q: Vector3 = global_position - e.global_position
			q.y = 0
			var ql := q.length()
			if ql < radius + e.radius + .35 and ql > .01:
				dv += q / ql * (1.0 - ql / (radius + e.radius + .35)) * 1.1
	dv = dv.limit_length(1)
	var sv := dv * spd
	velocity.x = lerpf(velocity.x, sv.x, 1 - exp(-8 * d))
	velocity.z = lerpf(velocity.z, sv.z, 1 - exp(-8 * d))
	turn(dv if look == null else look, d, 7.0)
	return L
func turn(v: Vector3, d: float, k := 7.0) -> void:
	v.y = 0
	if v.length_squared() < .001:
		return
	v = v.normalized()
	face = face.slerp(v, 1 - exp(-k * d)).normalized() if face.dot(v) > -.98 else face.rotated(Vector3.UP, 3 * d)
	global_basis = Basis.looking_at(face, Vector3.UP)
func stop(d: float) -> void:
	velocity.x = lerpf(velocity.x, 0, 1 - exp(-9 * d))
	velocity.z = lerpf(velocity.z, 0, 1 - exp(-9 * d))
# choose walk/run/idle from real speed
func loco() -> void:
	var s := Vector2(velocity.x, velocity.z).length()
	if s < .25:
		anim(def.idle, .25)
	elif s < (def.walk + def.run) * .5 and s < def.run * .8:
		if walk_an == "":
			walk_an = def.awalk.pick_random()
		anim(walk_an, .25, s / def.wspd / scl)
	else:
		anim(def.arun, .2, s / def.rspd / scl)
func pl_v() -> Vector3:
	return G.player.global_position - global_position
func pl_d() -> float:
	var v := pl_v()
	return Vector2(v.x, v.z).length() + absf(v.y) * .5

func _physics_process(d: float) -> void:
	if dead or dormant:
		return
	st += d
	atk_cd -= d
	hold -= d
	hurt_v = move_toward(hurt_v, 0, d * 3)
	stun_acc = move_toward(stun_acc, 0, d * .10)
	warded -= d
	blind -= d
	voice_t -= d
	var far: float = global_position.distance_squared_to(G.player.global_position) if G.player else 0.0
	if G.cinematic:
		stop(d)
		if not def.has("fly"):
			velocity.y -= 14 * d
		move_and_slide()
		if ap:
			loco()
		return
	if burn > 0:
		burn -= d
		hp -= (13.0 if not boss else 6.0) * d * def.get("fire", 1.0)
		if randf() < d * 5:
			Fx.burst("embers", center() + G.rv(.3), Vector3.UP, .3)
		if hp <= 0:
			die(Vector3.UP, 1, "fire", 1)
			return
	mesh.set_instance_shader_parameter("hurt", hurt_v)
	mesh.set_instance_shader_parameter("burn", clampf(burn, 0, 1) * .8)
	if voice_t < 0 and far < 900:
		voice_t = randf_range(3.5, 9.0) * (1.0 if alert >= 1 else 1.7)
		vox("idle" if alert < 1 else "chase", -5)
	if G.player and far < 200 and (G.player.focus > .5 or G.player.arsenal.ads < .1):
		var l: float = G.player.lit(center())
		if l > .5 and G.player.focus > .6:
			G.study(kind, d * .12)
			_seared(l, d)
	if teth_t > 0 and is_instance_valid(teth):
		teth_t -= d
		var v: Vector3 = teth.eye() + teth.fwd() * 1.5 - center()
		velocity = v * 7.0
		if def.get("heavy", false) or boss:
			velocity *= .25
		move_and_slide()
		if teth_t <= 0 or v.length() < .7:
			teth_t = 0
			velocity *= .2
			stagger(1.1, Vector3.ZERO)
		return
	sense(d)
	see_t += d
	if stag > 0:
		stag -= d
		stop(d)
	else:
		ai(d)
	velocity += knock
	knock = knock.lerp(Vector3.ZERO, 1 - exp(-10 * d))
	if not def.has("fly"):
		velocity.y = velocity.y - 14 * d if not is_on_floor() else minf(velocity.y, 0)
	var py := global_position.y
	move_and_slide()
	if global_position.y < -140:
		queue_free()
	var sp := Vector2(velocity.x, velocity.z).length()
	if not def.has("fly"):
		step_t += sp * d
		if step_t > (1.3 if sp < 2.5 else 2.0) * scl:
			step_t = 0
			if far < 500:
				S.at("step_heavy" if def.get("heavy", false) else "step_wet", global_position, -4 if def.get("heavy", false) else -13, 24)
				if def.get("heavy", false) and far < 150:
					G.player.shake(.12)
func _seared(_l: float, _d: float) -> void:
	pass
func ai(d: float) -> void:
	match state:
		"idle":
			stop(d)
			if ap:
				loco()
			if alert >= 1:
				state = "chase"
				st = 0
			elif opts.has("patrol") and hold <= 0:
				_go(opts.patrol.pick_random())
				state = "walk"
				st = 0
		"walk":
			steer(def.walk, d)
			loco()
			if alert >= 1:
				state = "chase"
			elif st > 12 or global_position.distance_to(goal) < .8:
				state = "idle"
				hold = randf_range(2, 6)
		"search":
			steer(def.walk * 1.4, d)
			loco()
			if alert >= 1:
				state = "chase"
				st = 0
			elif st > 9 or global_position.distance_to(goal) < .9:
				state = "idle"
				alert = 0
				st = 0
		_:
			brain(d)
func brain(d: float) -> void:
	chase_melee(d)
func chase_melee(d: float) -> void:
	match state:
		"chase", "engage":
			state = "chase"
			var L := pl_d()
			goal = last if not seen else G.player.global_position
			if L < def.reach * .92 and seen:
				if atk_cd <= 0:
					start_attack()
				else:
					stop(d)
					turn(pl_v(), d)
					loco()
			else:
				steer(def.run if (L > 2.2 or def.run < 3) else def.walk * 1.6, d)
				loco()
			if not seen and see_t > 9:
				alert = .5
				state = "search"
				st = 0
				_go(last)
		"attack":
			attack_tick(d)
func start_attack(n := "", spd := 1.0) -> void:
	state = "attack"
	st = 0
	atk_done = false
	var a: String = n if n else def.atk.pick_random()
	hold = again(a, .12, spd) * .92
	vox("attack", 0)
func attack_tick(d: float) -> void:
	stop(d)
	if st < hold * .35:
		turn(pl_v(), d, 6)
	if st > hold * .42 and not atk_done:
		atk_done = true
		swing(def.dmg, def.reach)
	if st > hold:
		state = "chase"
		st = 0
		atk_cd = def.cdw * randf_range(.7, 1.3)
func swing(dm: float, reach: float, arc := .35) -> bool:
	S.at("swing", center(), -5, 20)
	var v := pl_v()
	if pl_d() < reach * 1.18 and face.dot(Vector3(v.x, 0, v.z).normalized()) > arc and G.sees(center(), G.player.center()):
		G.player.hurt(dm, center())
		S.at("hit_player", G.player.center(), 0, 20)
		return true
	return false
func _process(_d: float) -> void:
	pass
