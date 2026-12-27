extends CharacterBody3D
## Callum. Heavy boots, one lamp, and a breath he keeps forgetting to take.
var head: Node3D; var cam: Camera3D; var arsenal: Node3D; var lamp: SpotLight3D; var glowl: OmniLight3D; var shape: CollisionShape3D; var cap: CapsuleShape3D
var yaw := 0.0; var pitch := 0.0; var crouch := 0.0; var want_crouch := false; var slide := 0.0; var slide_dir := Vector3.ZERO
var prev_p := Vector3.ZERO; var cur_p := Vector3.ZERO; var bob := 0.0; var step_d := 0.0; var land := 0.0; var fall_v := 0.0; var air_t := 0.0; var coyote := 0.0
var trauma := 0.0; var kick := Vector2.ZERO; var kick_v := Vector2.ZERO; var lean := 0.0; var roll := 0.0
var breath := 1.0; var hushing := false; var air := 1.0; var under := 0.0; var swim := false; var wading := 0.0
var lamp_on := false; var focus := 0.0; var lan_hold := 0.0; var dead := false; var locked := false; var god := false; var no_hurt_t := 0.0
var cds := {tether = 0.0, caul = 0.0, keening = 0.0}; var caul_t := 0.0; var caul_v := 0.0; var caul_pool := 0.0
var teth := {}; var heal_t := 0.0; var regen_t := 0.0; var use_target := {}; var speed_mul := 1.0; var sprinting := false; var cine_look = null; var heart := 0.0; var ground := "stone"; var bot_brain: Node
const CDT := {tether = 5.0, caul = 16.0, keening = 14.0}
var fovk := 0.0
var speeds := 0.0

func _ready() -> void:
	god = G.args.has("god")
	collision_layer = 2
	collision_mask = 1 | 4
	add_to_group("player")
	floor_snap_length = .4
	floor_max_angle = deg_to_rad(52)
	shape = CollisionShape3D.new()
	cap = CapsuleShape3D.new()
	cap.radius = .32
	cap.height = 1.78
	shape.shape = cap
	shape.position.y = .89
	add_child(shape)
	head = Node3D.new()
	head.top_level = true
	add_child(head)
	cam = Camera3D.new()
	cam.near = .04
	cam.far = 420
	cam.fov = G.settings.fov
	head.add_child(cam)
	cam.make_current()
	lamp = SpotLight3D.new()
	lamp.light_color = Color(1.0, .79, .54)
	lamp.spot_range = 24
	lamp.spot_angle = 34
	lamp.spot_angle_attenuation = .75
	lamp.spot_attenuation = .85
	lamp.light_energy = 0
	lamp.shadow_enabled = true
	lamp.shadow_bias = .04
	lamp.shadow_normal_bias = 1.4
	lamp.light_volumetric_fog_energy = .55
	lamp.light_size = .03
	lamp.light_specular = .55
	lamp.light_projector = load("res://assets/fx/lamp.png") if ResourceLoader.exists("res://assets/fx/lamp.png") else null
	add_child(lamp)
	lamp.top_level = true
	glowl = OmniLight3D.new()
	glowl.light_color = Color(1.0, .66, .36)
	glowl.omni_range = 5.5
	glowl.light_energy = 0
	glowl.omni_attenuation = 1.5
	glowl.light_volumetric_fog_energy = .15
	glowl.light_specular = .3
	cam.add_child(glowl)
	glowl.position = Vector3(-.3, -.35, -.35)
	arsenal = load("res://scripts/arsenal.gd").new()
	arsenal.pl = self
	cam.add_child(arsenal)
	cur_p = global_position
	prev_p = cur_p
	G.player = self
func eye() -> Vector3:
	return head.global_position
func fwd() -> Vector3:
	return -cam.global_basis.z
func center() -> Vector3:
	return global_position + Vector3.UP * lerpf(1.1, .6, crouch)
func place(p: Vector3, y: float) -> void:
	global_position = p
	yaw = deg_to_rad(y)
	pitch = 0
	velocity = Vector3.ZERO
	cur_p = p
	prev_p = p
	head.global_position = p + Vector3.UP * 1.62
func shake(a: float) -> void:
	trauma = clampf(trauma + a * G.settings.shake, 0, 1.2)
func recoil(v: float) -> void:
	kick_v += Vector2(v * 1.0, randf_range(-.35, .35) * v)

func _unhandled_input(e: InputEvent) -> void:
	if dead or locked or G.cinematic:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s: float = .0021 * G.settings.sens * lerpf(1.0, .62, arsenal.ads)
		yaw -= e.relative.x * s
		pitch = clampf(pitch - e.relative.y * s * (-1.0 if G.settings.invert else 1.0), -1.5, 1.5)
		arsenal.sway_in(e.relative)
	if e.is_action_pressed("kit") and not UI.is_open():
		UI.kit()
		get_viewport().set_input_as_handled()
	if e.is_action_pressed("hush"):
		toggle_hush()
	if e.is_action_pressed("use"):
		use()
	if e.is_action_pressed("heal"):
		heal()
	if e.is_action_pressed("tether"):
		do_tether()
	if e.is_action_pressed("caul"):
		do_caul()
	if e.is_action_pressed("keening"):
		do_keening()
	if G.settings.toggle_crouch and e.is_action_pressed("crouch"):
		want_crouch = not want_crouch
func inp(a: String) -> bool:
	return not (dead or locked or G.cinematic or UI.is_open()) and (Input.is_action_pressed(a) or (bot_brain and bot_brain.held(a)))
func movev() -> Vector2:
	if dead or locked or G.cinematic or UI.is_open():
		return Vector2.ZERO
	if bot_brain:
		return bot_brain.move
	return Input.get_vector("left", "right", "fwd", "back")

func _physics_process(d: float) -> void:
	# the player is less slowed than the world
	prev_p = cur_p
	var rd := d / maxf(Engine.time_scale, .05)
	var pd := d * (1.0 + G.hush * 1.05)
	var iv := movev()
	var b := Basis(Vector3.UP, yaw)
	var wish := b * Vector3(iv.x, 0, iv.y)
	_water(d)
	if _climb(wish, pd):
		cur_p = global_position
		return
	_unwedge(wish, rd)
	if swim:
		_swim(wish, iv, pd)
		cur_p = global_position
		return
	var on := is_on_floor()
	if not G.settings.toggle_crouch:
		want_crouch = inp("crouch")
	sprinting = inp("sprint") and iv.y < -.3 and not want_crouch and arsenal.ads < .3 and wading < .7 and not arsenal.busy_reload()
	if want_crouch and slide <= 0 and on and crouch < .3 and Vector2(velocity.x, velocity.z).length() > 4.9:
		slide = .75
		slide_dir = Vector3(velocity.x, 0, velocity.z).normalized()
		S.play("slide", -6)
		shake(.08)
	var tc := 1.0 if (want_crouch or slide > 0) else 0.0
	if tc < crouch and _blocked_above():
		tc = 1.0
	crouch = move_toward(crouch, tc, pd * 6.5)
	cap.height = lerpf(1.78, 1.02, crouch)
	shape.position.y = cap.height * .5
	var sp := 3.75
	if sprinting:
		sp = 5.9 * (1.2 if G.has("f4") else 1.0)
	sp = lerpf(sp, 1.9, crouch * (0.0 if slide > 0 else 1.0)) * lerpf(1.0, .72, arsenal.ads) * lerpf(1.0, .52, clampf(wading, 0, 1)) * speed_mul
	var tv := wish * sp
	if slide > 0:
		slide -= pd
		tv = slide_dir * lerpf(3.0, 8.2 * (1.2 if G.has("f4") else 1.0), clampf(slide / .75, 0, 1))
		if not on:
			slide = 0
	var acc := 12.0 if on else 2.6
	velocity.x = lerpf(velocity.x, tv.x, 1 - exp(-acc * pd))
	velocity.z = lerpf(velocity.z, tv.z, 1 - exp(-acc * pd))
	coyote = .12 if on else coyote - pd
	if not on:
		velocity.y -= 14.0 * pd
		air_t += pd
		fall_v = minf(fall_v, velocity.y)
	else:
		if air_t > .18:
			land = clampf(-fall_v / 9.0, 0, 1)
			S.at("land", global_position, -6 + land * 6, 20)
			if fall_v < -12.5 and not G.has("f4"):
				hurt((-fall_v - 12.5) * 7.0, global_position)
		air_t = 0
		fall_v = 0
	if inp("jump") and coyote > 0 and crouch < .5:
		velocity.y = 5.0
		coyote = 0
		S.play("jump", -12)
		if bot_brain:
			bot_brain.release("jump")
	if teth.has("pull"):
		velocity = velocity.lerp((teth.pull - center()).normalized() * 17.0, 1 - exp(-9 * pd))
		teth.t -= pd
		if center().distance_to(teth.pull) < 1.8 or teth.t <= 0:
			teth.clear()
			velocity *= .45
			velocity.y = 3.5
	var v0 := velocity
	velocity *= pd / d
	_step_up(wish, d)
	move_and_slide()
	velocity = velocity / (pd / d) if pd > 0 else velocity
	if is_on_wall():
		velocity.y = minf(velocity.y, v0.y)
	cur_p = global_position
	speeds = Vector2(velocity.x, velocity.z).length()
	if on and speeds > .6 and slide <= 0:
		step_d += speeds * pd
		if step_d > lerpf(1.55, 2.25, clampf((speeds - 3) / 3, 0, 1)) - crouch * .4:
			step_d = 0
			footstep()
	if global_position.y < -160:
		die(global_position)
func _step_up(w: Vector3, d: float) -> void:
	if w.length_squared() < .1 or not is_on_floor():
		return
	var m := w.normalized() * .22
	if not test_move(global_transform, m):
		return
	var up := global_transform.translated(Vector3.UP * .42)
	if test_move(up, Vector3.ZERO) or test_move(up, m):
		return
	var c := KinematicCollision3D.new()
	if test_move(up.translated(m), Vector3.DOWN * .42, c):
		var h := .42 - c.get_travel().length()
		if h > .03 and c.get_normal().y > .7:
			global_position.y += minf(h + .02, .13)
## out of the water: press against any ledge within reach and he hauls himself up onto it
var cl_a := Vector3.ZERO; var cl_b := Vector3.ZERO; var cl_t := -1.0
func _climb(w: Vector3, d: float) -> bool:
	if cl_t >= 0:
		cl_t += d / .62
		var u := clampf(cl_t, 0, 1)
		global_position = Vector3(lerpf(cl_a.x, cl_b.x, smoothstep(.35, 1.0, u)), lerpf(cl_a.y, cl_b.y, smoothstep(0, .72, u)), lerpf(cl_a.z, cl_b.z, smoothstep(.35, 1.0, u)))
		velocity = Vector3.ZERO
		speeds = 0
		if cl_t >= 1:
			cl_t = -1
			swim = false
		return true
	if not (swim or wading > .3) or w.length_squared() < .1:
		return false
	var f := w.normalized()
	if not test_move(global_transform, f * .16):
		return false
	for r in [.5, .8, 1.15, 1.5]:
		var p := global_position + f * float(r)
		var h: Dictionary = G.ray(p + Vector3.UP * 2.6, p + Vector3.UP * .44, 1)
		if h.is_empty() or h.normal.y < .7:
			continue
		var g := Transform3D(global_basis, h.position + Vector3.UP * .05)
		if test_move(g, Vector3.ZERO):
			crouch = 1.0
			cap.height = 1.02
			shape.position.y = .51
			if test_move(g, Vector3.ZERO):
				continue
		if not G.ray(global_position + Vector3.UP * .5, Vector3(global_position.x, h.position.y + .9, global_position.z), 1).is_empty():
			continue
		# over the ledge, not through a wall
		if not G.ray(Vector3(global_position.x, h.position.y + .9, global_position.z), h.position + Vector3.UP * .9, 1).is_empty():
			continue
		# and onto a floor somebody could stand on, not the hollow between two walls
		var n: Vector3 = G.level.navp(h.position)
		if Vector2(n.x - h.position.x, n.z - h.position.z).length() > .6 or absf(n.y - h.position.y) > .7:
			continue
		cl_a = global_position
		cl_b = h.position + Vector3.UP * .03
		cl_t = 0
		S.play("surface", -6)
		S.at("step_water", global_position, 0, 20)
		G.level.ripple(global_position, 1.2)
		shake(.08)
		return true
	return false
## rough stone can swallow an elbow: if he pushes and nothing gives in any direction, set him back on the floor
var wdg_t := 0.0; var wdg_p := Vector3.ZERO
func _unwedge(w: Vector3, d: float) -> void:
	if w.length_squared() < .1 or global_position.distance_squared_to(wdg_p) > .0025:
		wdg_t = 0
		wdg_p = global_position
		return
	wdg_t += d
	if wdg_t < 1.2:
		return
	wdg_t = 0
	var n: Vector3 = G.level.navp(global_position)
	var off := Vector2(n.x - global_position.x, n.z - global_position.z).length()
	var held := true
	for i in 8:
		held = held and test_move(global_transform, Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 8) * .14)
	if (held or (off > .5 and absf(n.y - global_position.y) < .5)) and n.distance_to(global_position) < 4.0:
		global_position = n + Vector3.UP * .06
		velocity = Vector3.ZERO
func _blocked_above() -> bool:
	return not G.ray(global_position + Vector3.UP * .9, global_position + Vector3.UP * 1.85, 1).is_empty()
func footstep() -> void:
	var s := "step_" + ground
	if wading > .02:
		s = "step_water"
		G.level.ripple(global_position, .7)
	S.at(s if S.lib.has(s) else "step_stone", global_position + Vector3.UP * .1, (-10.0 if crouch < .5 else -20.0) + (4 if sprinting else 0), 25)
	if not crouch > .5:
		G.level.noise(global_position, 11.0 if sprinting else 5.0)
func _water(d: float) -> void:
	var w: Dictionary = G.level.water_at(global_position)
	wading = 0
	var e := head.global_position.y
	if w.is_empty():
		swim = false
		under = move_toward(under, 0, d * 4)
		air = move_toward(air, 1, d * .5)
		return
	var depth: float = w.y - global_position.y
	wading = clampf(depth / 1.0, 0, 1.2)
	var was := under > .5
	if depth > 1.45 and w.kind != "lava":
		swim = true
	elif depth < 1.2:
		swim = false
	var u := 1.0 if e < w.y - .03 else 0.0
	under = move_toward(under, u, d * 9)
	if u > .5 and not was:
		S.play("submerge", -2)
		UI.wetg = 1
	elif u < .5 and was:
		S.play("surface", -2)
		UI.wetg = 1.0
	if u > .5 and not w.get("safe", false):
		air = move_toward(air, 0, d / 26.0)
		if air <= 0:
			hurt(14 * d, global_position, true)
	else:
		air = move_toward(air, 1, d * .5)
	if w.kind == "dread" and depth > .35 and not G.has("f8"):
		G.add_dread(3.2 * d)
		if depth > .5:
			hurt(2.2 * d, global_position, true)
	if w.kind == "lava" and depth > .05:
		hurt(38 * d, global_position, true)
func _swim(wish: Vector3, iv: Vector2, d: float) -> void:
	var dirv := cam.global_basis * Vector3(iv.x, 0, iv.y)
	if inp("jump"):
		dirv.y += .9
	if inp("crouch"):
		dirv.y -= .9
	var sp := 3.3 if inp("sprint") else 2.3
	velocity = velocity.lerp(dirv.limit_length(1) * sp + Vector3(0, sin(G.t * .8) * .06, 0), 1 - exp(-2.4 * d))
	var w: Dictionary = G.level.water_at(global_position)
	if not w.is_empty() and global_position.y + 1.5 > w.y and velocity.y > 0 and not inp("jump"):
		velocity.y = 0
	if not w.is_empty() and head.global_position.y > w.y + .1 and inp("jump"):
		velocity.y = 3.6
	crouch = move_toward(crouch, .4, d * 3)
	move_and_slide()
	step_d += velocity.length() * d
	if step_d > 2.6:
		step_d = 0
		S.play("swim", -12)
	speeds = velocity.length()

func _process(d: float) -> void:
	var rd := d / maxf(Engine.time_scale, .05)
	if dead:
		_dead(rd)
		return
	# look (pad)
	if not (locked or G.cinematic):
		var lv := Input.get_vector("lookl", "lookr", "looku", "lookd")
		yaw -= lv.x * absf(lv.x) * rd * 3.4 * G.settings.sens
		pitch = clampf(pitch - lv.y * absf(lv.y) * rd * 2.5 * G.settings.sens, -1.5, 1.5)
	kick_v = kick_v.lerp(Vector2.ZERO, 1 - exp(-14 * rd))
	kick += kick_v * rd * 9
	kick = kick.lerp(Vector2.ZERO, 1 - exp(-6.5 * rd))
	trauma = move_toward(trauma, 0, rd * 1.5)
	land = move_toward(land, 0, rd * 3.4)
	if cine_look != null:
		var t: Vector3 = cine_look.global_position if cine_look is Node3D else cine_look
		var v := t - eye()
		var ty := atan2(-v.x, -v.z)
		var tp := atan2(v.y, Vector2(v.x, v.z).length())
		yaw = lerp_angle(yaw, ty, 1 - exp(-3.2 * rd))
		pitch = lerpf(pitch, tp, 1 - exp(-3.2 * rd))
	var f := Engine.get_physics_interpolation_fraction()
	var p := prev_p.lerp(cur_p, f)
	var mv := clampf(speeds / 5.5, 0, 1.2) * (1.0 if is_on_floor() and slide <= 0 else 0.0)
	bob += rd * lerpf(6.5, 11.0, clampf(speeds / 6, 0, 1)) * (1.0 if mv > .05 else 0.0)
	var bk := mv * lerpf(1.0, .25, arsenal.ads)
	var by := -absf(sin(bob * .5)) * .055 * bk
	var bx := cos(bob * .5) * .028 * bk
	head.global_position = p + Vector3.UP * (lerpf(1.64, .92, crouch) + by - land * .20 - slide * .1) + Basis(Vector3.UP, yaw) * Vector3(bx, 0, 0)
	var iv := movev()
	roll = lerpf(roll, -iv.x * .013 + (.055 if slide > 0 else 0.0), 1 - exp(-6 * rd))
	var tr := trauma * trauma
	var tt := G.t * 27.0
	var sh := Vector3(sin(tt * 1.13) + sin(tt * 2.31), sin(tt * 1.37 + 1) + sin(tt * 2.7), sin(tt * .93 + 2)) * tr * .022
	var idle := Vector2(sin(G.t * .62) * .0028, sin(G.t * .91 + .5) * .0036) * (1.0 + G.dread01() * 1.5)
	rotation.y = yaw
	head.rotation = Vector3(clampf(pitch + deg_to_rad(kick.x) + sh.x + idle.y + (land * .05), -1.55, 1.55), yaw + deg_to_rad(kick.y) + sh.y + idle.x, roll + sh.z)
	fovk = lerpf(fovk, (1.0 if sprinting else 0.0) - G.hush * .9, 1 - exp(-6 * rd))
	cam.fov = lerpf(G.settings.fov + fovk * 5.0, G.settings.fov * arsenal.zoom(), arsenal.ads)
	_hush(rd)
	_lamp(rd)
	_vitals(d, rd)
	_use(rd)
	_tether(d)
	for k in cds:
		cds[k] = maxf(cds[k] - d, 0)
func _dead(d: float) -> void:
	land = move_toward(land, 1, d * 1.2)
	head.global_position = head.global_position.lerp(global_position + Vector3.UP * .28, 1 - exp(-3.0 * d))
	head.rotation = head.rotation.lerp(Vector3(.12, yaw, 1.15), 1 - exp(-3.0 * d))
	lamp.light_energy = move_toward(lamp.light_energy, 0, d * 2)

# ------------------------------------------------------------------ the Hush
func toggle_hush() -> void:
	if not G.run.hush or dead:
		return
	if hushing:
		hushing = false
		S.play("hush_out", -3, 0, "UI")
		return
	if breath < .12:
		S.ui("ui_deny")
		return
	hushing = true
	S.play("hush_in", 0, 0, "UI")
	Fx.shock(eye() + fwd() * 2, 4, .6, Color(.6, .8, 1, .35))
	if G.run.powers.is_empty():
		pass
	get_tree().call_group("enemy", "on_hush")
func _hush(rd: float) -> void:
	if hushing:
		breath -= rd / (5.2 * (1.5 if G.has("d1") else 1.0))
		if breath <= 0:
			breath = 0
			hushing = false
			S.play("hush_out", -3, 0, "UI")
	elif breath < 1:
		breath = minf(breath + rd / 15.0, 1)
	var h := move_toward(G.hush, 1.0 if hushing else 0.0, rd * (3.2 if hushing else 2.2))
	if h != G.hush or hushing:
		G.hush = h
		Engine.time_scale = lerpf(1.0, .27, smoothstep(0, 1, h)) * G.time_scale
		Engine.physics_ticks_per_second = int(clampf(60.0 / Engine.time_scale, 60, 240))
		Engine.max_physics_steps_per_frame = 16
	if hushing:
		heart -= rd
		if heart <= 0:
			heart = .85
			S.play("heartbeat", -4, 0, "UI")

# ------------------------------------------------------------------ the lantern
func _lamp(rd: float) -> void:
	if G.run.lantern and not (locked or G.cinematic):
		if inp("lantern"):
			lan_hold += rd
		else:
			if lan_hold > 0 and lan_hold < .24:
				lamp_on = not lamp_on
				S.play("lantern_toggle", -8)
			lan_hold = 0
	var foc = lan_hold >= .24 and G.run.tallow > 0 and G.run.lantern
	if foc:
		lamp_on = true
	if G.run.tallow <= 0 and lamp_on:
		lamp_on = false
		S.play("lantern_out", -6)
		UI.note("TALLOW", "The lamp is out. Craft more, or find it.")
	focus = move_toward(focus, 1.0 if foc else 0.0, rd * 4.0)
	if lamp_on:
		G.run.tallow = maxf(G.run.tallow - rd * (.16 + focus * 1.5) * (.5 if G.has("d2") else 1.0), 0)
	var gut := 1.0
	if G.level.lamp_gutter > 0:
		gut = 1.0 - G.level.lamp_gutter * (.35 + .65 * randf())
	var on := (1.0 if lamp_on else 0.0) * gut
	var fl := .93 + .07 * sin(G.t * 11.0) * sin(G.t * 7.3) + randf_range(-.015, .015)
	lamp.light_energy = lerpf(lamp.light_energy, on * lerpf(3.4, 9.5, focus) * fl, 1 - exp(-14 * rd))
	lamp.spot_angle = lerpf(38, 14, focus)
	lamp.spot_range = lerpf(23, 32, focus) * (1.2 if G.has("d2") else 1.0)
	lamp.light_volumetric_fog_energy = lerpf(.35, 1.4, focus)
	lamp.visible = lamp.light_energy > .02
	glowl.light_energy = lerpf(glowl.light_energy, on * lerpf(.42, .15, focus) * fl, 1 - exp(-14 * rd))
	glowl.visible = lamp.visible
	var o := cam.global_transform * Vector3(-.26, -.20, -.12)
	var q := lamp.global_basis.get_rotation_quaternion().slerp(cam.global_basis.get_rotation_quaternion(), 1 - exp(-13 * rd))
	lamp.global_transform = Transform3D(Basis(q), o)
	RenderingServer.global_shader_parameter_set("g_lamp_pos", o)
	RenderingServer.global_shader_parameter_set("g_lamp_dir", -lamp.global_basis.z)
	RenderingServer.global_shader_parameter_set("g_lamp", clampf(lamp.light_energy / 3.4, 0, 2.2))
# how strongly the beam is on a point
func lit(p: Vector3) -> float:
	if lamp.light_energy < .4:
		return 0.0
	var v := p - lamp.global_position
	var L := v.length()
	if L > lamp.spot_range:
		return 0.0
	var a := (-lamp.global_basis.z).dot(v / L)
	return smoothstep(cos(deg_to_rad(lamp.spot_angle)), cos(deg_to_rad(lamp.spot_angle * .4)), a) * (1.0 + focus * 1.6)

# ------------------------------------------------------------------ vitals
func hurt(a: float, from: Vector3, raw := false) -> void:
	if dead or god or G.cinematic or locked:
		return
	if not raw:
		a *= G.diff().hurt
	if caul_t > 0:
		caul_pool += a
		Fx.burst("mist", eye() + fwd() * .7, -fwd())
		a *= .12
	G.run.hp -= a
	regen_t = 0
	if G.bot and G.args.has("bal"):
		G.bot_hurt(a, from)
	if not raw or a > 3:
		UI.hurt = clampf(UI.hurt + a / 38.0, 0, 1)
		shake(clampf(a / 45.0, .12, .7))
		UI.damage_from(from)
		if no_hurt_t <= 0:
			S.play("callum_hurt", -3, .06, "Voice")
			no_hurt_t = .45
	if G.run.hp <= 0:
		if G.has("f7") and G.run.notoday:
			G.run.notoday = false
			G.run.hp = G.max_hp() * .25
			breath = 1
			G.run.hush = true
			if not hushing:
				toggle_hush()
			S.say_now("cb6")
			UI.flash = .7
			return
		die(from)
func die(from: Vector3) -> void:
	if dead:
		return
	dead = true
	G.run.hp = 0
	G.run.deaths += 1
	hushing = false
	G.hush = 0
	Engine.time_scale = 1
	Engine.physics_ticks_per_second = 60
	S.hush_voice()
	S.play("callum_die", 0, 0, "Voice")
	S.sting("death_sting")
	arsenal.drop()
	UI.show_hud(false)
	await get_tree().create_timer(2.0).timeout
	UI.do_fade(1, 1.6)
	await get_tree().create_timer(1.8).timeout
	if is_inside_tree():
		(G.main.retry if G.bot and not G.args.has("die") else UI.death).call()
func heal() -> void:
	if G.run.tincture <= 0 or G.run.hp >= G.max_hp() - 1 or heal_t > 0:
		S.ui("ui_deny")
		return
	G.run.tincture -= 1
	heal_t = .9
	S.play("drink", -3)
	arsenal.dip()
	if G.has("f5"):
		G.add_dread(-G.run.dread * .5)
func _vitals(d: float, rd: float) -> void:
	no_hurt_t -= rd
	if heal_t > 0:
		heal_t -= rd
		G.run.hp = minf(G.run.hp + (60.0 if not G.has("f5") else 220.0) * rd / .9, G.max_hp())
	regen_t += d
	if G.has("f2") and regen_t > 5.0:
		var q := G.max_hp() / 4.0
		var top := ceilf(G.run.hp / q) * q
		if G.run.hp < top:
			G.run.hp = minf(G.run.hp + 6 * d, top)
	if G.run.hp < G.max_hp() * .28 and not hushing:
		heart -= rd
		if heart <= 0:
			heart = .95
			S.play("heartbeat", -8, 0, "UI")
	if caul_t > 0:
		caul_t -= d
		if caul_t <= 0:
			_caul_burst()
	caul_v = move_toward(caul_v, 1.0 if caul_t > 0 else 0.0, rd * 3)
	G.run.time += rd

# ------------------------------------------------------------------ hands
func _use(_rd: float) -> void:
	use_target = {}
	if G.cinematic or locked or not G.level:
		UI.prompt("")
		return
	var best := .80
	var e := eye()
	var f := fwd()
	for i in G.level.interacts:
		if not i.on or (i.node != null and not is_instance_valid(i.node)):
			continue
		var p: Vector3 = i.node.global_position + i.off if i.node else i.off
		var v: Vector3 = p - e
		var L := v.length()
		if L > i.r:
			continue
		var a = f.dot(v / L) + .10 * (1 - L / i.r)
		if i.get("lamp", false) and lit(p) < .15:
			continue
		if a > best:
			best = a
			use_target = i
	UI.prompt(UI.hint_txt if use_target.is_empty() else UI.keycap("use") + "  " + (use_target.text.call() if use_target.text is Callable else use_target.text))
func use() -> void:
	if use_target.is_empty():
		return
	var i := use_target
	use_target = {}
	if i.get("once", true):
		i.on = false
	arsenal.reach()
	i.cb.call()

# ------------------------------------------------------------------ dark powers
func cd01(k: String) -> float:
	return 1.0 - cds[k] / CDT[k]
func _pay(k: String, dread: float) -> bool:
	if not (k in G.run.powers) or cds[k] > 0 or dead:
		S.ui("ui_deny")
		return false
	if not (G.has("d8") and G.dread01() > .7):
		cds[k] = CDT[k] * lerpf(1.0, .7, G.dread01())
	G.add_dread(dread)
	arsenal.cast(k)
	return true
func do_tether() -> void:
	if cds.tether > 0 or not ("tether" in G.run.powers):
		S.ui("ui_deny")
		return
	var L := 17.0 * (1.5 if G.has("d5") else 1.0)
	var best = null
	var ba := .955
	for a in G.level.anchors:
		var v: Vector3 = a - eye()
		if v.length() < L * 1.6 and fwd().dot(v.normalized()) > ba + .01 and G.sees(eye(), a - v.normalized() * .6):
			ba = fwd().dot(v.normalized())
			best = a
	var en: Enemy = null
	if best == null:
		ba = .94
		for x in get_tree().get_nodes_in_group("enemy"):
			var v: Vector3 = x.center() - eye()
			if v.length() < L and fwd().dot(v.normalized()) > ba and G.sees(eye(), x.center()):
				ba = fwd().dot(v.normalized())
				en = x
	if best == null and en == null:
		S.ui("ui_deny")
		return
	if not _pay("tether", 6):
		return
	S.play("tether", 0)
	shake(.15)
	if best != null:
		teth = {pull = best, t = 1.6, a = best}
	else:
		teth = {en = en, t = .8}
		en.tethered(self)
	_chain()
func _chain() -> void:
	var m := MeshInstance3D.new()
	m.name = "chain"
	m.top_level = true
	var im := ImmediateMesh.new()
	m.mesh = im
	m.material_override = M.glow(Color(.9, .10, .05), 3.0)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	teth.m = m
func _tether(d: float) -> void:
	if teth.is_empty():
		var c := get_node_or_null("chain")
		if c:
			c.queue_free()
		return
	if teth.has("en"):
		teth.t -= d
		if teth.t <= 0 or not is_instance_valid(teth.en):
			var c = teth.m
			teth.clear()
			if is_instance_valid(c):
				c.queue_free()
		if teth.is_empty():
			return
	if not is_instance_valid(teth.get("m")):
		return
	var im: ImmediateMesh = teth.m.mesh
	im.clear_surfaces()
	var a := cam.global_transform * Vector3(-.28, -.22, -.5)
	var b: Vector3 = teth.en.center() if teth.has("en") else teth.a
	var n := 26
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var side := (b - a).cross(cam.global_basis.y).normalized()
	for i in n + 1:
		var u := float(i) / n
		var p := a.lerp(b, u) + Vector3.UP * sin(u * PI) * -.12 + side * sin(u * 26.0 + G.t * 30.0) * .05 * sin(u * PI)
		var w := .014 + .018 * absf(sin(u * n * PI * .5))
		im.surface_add_vertex(p + cam.global_basis.y * w)
		im.surface_add_vertex(p - cam.global_basis.y * w)
	im.surface_end()
func do_caul() -> void:
	if _pay("caul", 9):
		caul_t = 4.5
		caul_pool = 0
		S.play("caul_in", 0)
		UI.flash = .15
func _caul_burst() -> void:
	S.play("caul_out", 2)
	shake(.4)
	Fx.shock(center(), 9, .5, Color(1, .15, .08, .6))
	var k := (40.0 + caul_pool * 6.0) * (2.0 if G.has("d6") else 1.0)
	for e in get_tree().get_nodes_in_group("enemy"):
		var v: Vector3 = e.center() - center()
		if v.length() < 8.5:
			e.hit(k * (1.2 - v.length() / 9.0), {pos = e.center(), dir = v.normalized(), force = 20.0, kind = "caul"})
	for i in 6:
		Fx.burst("gore", center() + G.rv(.4), G.rv(1))
func do_keening() -> void:
	if not _pay("keening", 12):
		return
	S.play("keening", 3, 0)
	shake(.7)
	UI.flash = .22
	for i in 4:
		get_tree().create_timer(i * .07).timeout.connect(func(): Fx.shock(eye() + fwd() * (1.5 + i * 2.2), 4.0 + i * 2.5, .5, Color(.8, .85, 1, .5)))
	G.level.noise(global_position, 60)
	for e in get_tree().get_nodes_in_group("enemy"):
		var v: Vector3 = e.center() - eye()
		if v.length() < 17 and fwd().dot(v.normalized()) > .45:
			e.keened(v.normalized(), 1.0 - v.length() / 20.0)
	for b in get_tree().get_nodes_in_group("keenwall"):
		var v: Vector3 = b.global_position + Vector3.UP - eye()
		if v.length() < 9 and fwd().dot(v.normalized()) > .4:
			b.shatter()
