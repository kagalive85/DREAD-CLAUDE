extends Node
## Global state: profile, run, settings, input, helpers.
signal res_changed
signal objective(text)
signal enemy_died(e)
const SAVE := "user://dread_save.json"
const CFG := "user://dread_settings.json"
const DIFFS := [
	{name = "PILGRIM", desc = "For the story. The dark is still dark.", hurt = .45, hp = .75, aim = .55, drops = 1.5, n = .8},
	{name = "DIVER", desc = "Tense, fair, frightening. The way it was made to be played.", hurt = 1.0, hp = 1.0, aim = 1.0, drops = 1.0, n = 1.0},
	{name = "OSTIARY", desc = "They hit like the sea. They flank like soldiers.", hurt = 1.55, hp = 1.2, aim = 1.35, drops = .8, n = 1.15},
	{name = "UNANSWERED", desc = "One hour of air. No mercy, and little powder.", hurt = 2.3, hp = 1.35, aim = 1.7, drops = .55, n = 1.3},
]
var settings := {quality = 2, scale = 1.0, governor = true, target_fps = 45, fullscreen = true, vsync = true, fov = 82.0, sens = 1.0, invert = false, bright = 1.0, grain = .5, shake = 1.0, blood = 1.0, subs = true, sub_size = 1.0, master = .9, music = .75, sfx = 1.0, voice = 1.0, scares = true, gi = false, toggle_aim = false, toggle_crouch = false, hud = true}
var profile := {finished = false, best = 0}
var run := {}
var main: Node
var level: Node3D
var player: CharacterBody3D
# the Hush
var time_scale := 1.0
# 0..1 eased
var hush := 0.0
# unscaled game clock
var t := 0.0
# automated playthrough
var bot := false
var args := {}
var cinematic := false
var rng := RandomNumberGenerator.new()

func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		var kv = a.trim_prefix("--").split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_inputs()
	load_cfg()
	new_run(1)
	bot = args.has("bot")

func _process(d: float) -> void:
	if get_tree().paused:
		return
	t += d
	RenderingServer.global_shader_parameter_set("g_time", fmod(t, 3600.0))
	RenderingServer.global_shader_parameter_set("g_dread", dread01())

func new_run(diff := 1) -> void:
	run = {diff = diff, step = 0, cp = "", hp = 100.0, dread = 0.0, tallow = 100.0, iron = 12, bone = 6, ichor = 4, relic = 0, insight = 0, tincture = 1, bomb = 0, weapons = [], cur = "", forged = [], ammo = {}, clip = {}, powers = [], research = [], kills = {}, study = {}, lore = [], toys = [], time = 0.0, deaths = 0, flags = {}, hush = false, lantern = false, notoday = true}

## balance runs: who hurts, and where a player would have died
var bh := {}
func bot_hurt(a: float, from: Vector3) -> void:
	var k := "hazard"
	var b := 3.2
	for e in get_tree().get_nodes_in_group("enemy"):
		var L: float = e.center().distance_to(from)
		if L < b:
			b = L
			k = e.kind
	bh[k] = bh.get(k, 0.0) + a
	if run.hp <= 0:
		print("  WOULD DIE t=%d by %s at %v  %s" % [int(level.t), k, player.global_position.round(), str(bh).replace(".000000", "")])
		run.hp = max_hp()
		bh.deaths = bh.get("deaths", 0) + 1
func diff() -> Dictionary:
	return DIFFS[clampi(run.diff, 0, 3)]
func has(node: String) -> bool:
	return node in run.research
func max_hp() -> float:
	return 100.0 + (25.0 if has("f1") else 0.0) + (50.0 if has("f8") else 0.0)
func dread01() -> float:
	return clampf(run.get("dread", 0.0) / 100.0, 0.0, 1.0)
func add_dread(v: float) -> void:
	run.dread = clampf(run.dread + v * (1.0 if v < 0 else [.7, 1.0, 1.15, 1.3][run.diff]), 0.0, 100.0)
func forged(w: String) -> bool:
	return w in run.forged
func ammo_max(w: String) -> int:
	return int(Data.W[w].max * (1.5 if has("i2") else 1.0))
func give_ammo(w: String, n: int) -> int:
	var a: int = int(run.ammo.get(w, 0))
	var b: int = mini(a + n, ammo_max(w))
	run.ammo[w] = b
	res_changed.emit()
	return b - a
func give(kind: String, n: int) -> void:
	run[kind] = int(run.get(kind, 0)) + n
	res_changed.emit()
func can_pay(c: Dictionary) -> bool:
	for k in ["iron", "bone", "ichor", "relic", "insight"]:
		if int(c.get(k, 0)) > int(run.get(k, 0)):
			return false
	return true
func pay(c: Dictionary) -> void:
	for k in ["iron", "bone", "ichor", "relic", "insight"]:
		run[k] = int(run.get(k, 0)) - int(c.get(k, 0))
	res_changed.emit()
func give_weapon(w: String, silent := false) -> void:
	if w in run.weapons:
		give_ammo(w, Data.W[w].mag)
		return
	run.weapons.append(w)
	run.clip[w] = int(Data.W[w].mag)
	run.ammo[w] = maxi(int(run.ammo.get(w, 0)), int(Data.W[w].mag) * (1 if Data.W[w].mag > 1 else 6))
	res_changed.emit()
	if not silent:
		UI.banner(Data.W[w].name.to_upper(), Data.W[w].desc)
		S.ui("weapon_get")
	if player:
		player.arsenal.equip(w)
func knows(kind: String) -> int:
	return 0 if not run.study.has(kind) else (2 if run.study[kind] >= 1.0 else 1)
func study(kind: String, amt: float) -> void:
	if not Data.B.has(kind):
		return
	var a: float = run.study.get(kind, 0.0)
	if a >= 1.0:
		return
	var b := minf(a + amt, 1.0)
	run.study[kind] = b
	if a == 0.0:
		UI.note("NEW ENTRY", Data.B[kind].name)
	if b >= 1.0:
		give("insight", 2)
		UI.banner("STUDIED: " + Data.B[kind].name.to_upper(), "Weakness: " + Data.B[kind].weak + "   +2 Insight")
		S.ui("study")
func add_lore(id: String) -> void:
	var fresh: bool = not (id in run.lore)
	if fresh:
		run.lore.append(id)
		give("insight", 1)
	UI.read(id)
func add_toy(i: int) -> void:
	if i in run.toys:
		return
	run.toys.append(i)
	give("insight", 2)
	give("relic", 1 if run.toys.size() % 5 == 0 else 0)
	UI.banner(TOY(i), "One of Nell's things.   %d / 21" % run.toys.size())
	S.play("musicbox_ding", -4.0)
func TOY(i: int) -> String:
	return Data.TOYS[i].to_upper()
func flag(f: String) -> bool:
	return run.flags.has(f)
func set_flag(f: String) -> void:
	run.flags[f] = 1

# ------------------------------------------------------------------ save
func save_run() -> void:
	if args.has("nosave"):
		return
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({run = run, profile = profile}))
		f.close()
func has_save() -> bool:
	return FileAccess.file_exists(SAVE) and _read(SAVE).has("run") and int(_read(SAVE).run.get("step", 0)) >= 0 and _read(SAVE).run.get("cp", "") != ""
func _read(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var j = JSON.parse_string(FileAccess.get_file_as_string(p))
	return j if j is Dictionary else {}
func load_run() -> bool:
	var d := _read(SAVE)
	if not d.has("run"):
		return false
	new_run(1)
	for k in d.run:
		run[k] = d.run[k]
	for k in ["diff", "step", "iron", "bone", "ichor", "relic", "insight", "tincture", "bomb", "deaths"]:
		run[k] = int(run[k])
	run.toys = run.toys.map(func(x): return int(x))
	return true
func save_profile() -> void:
	var d := _read(SAVE)
	d.profile = profile
	d.run = run
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))
func load_cfg() -> void:
	var c := _read(CFG)
	for k in c:
		if settings.has(k):
			settings[k] = type_convert(c[k], typeof(settings[k]))
	var p = _read(SAVE).get("profile", {})
	for k in p:
		profile[k] = p[k]
func save_cfg() -> void:
	var f := FileAccess.open(CFG, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(settings))

# ------------------------------------------------------------------ input
func _inputs() -> void:
	var K := {fwd = KEY_W, back = KEY_S, left = KEY_A, right = KEY_D, jump = KEY_SPACE, sprint = KEY_SHIFT, crouch = KEY_CTRL, use = KEY_E, reload = KEY_R, melee = KEY_F, bomb = KEY_G, hush = KEY_Q, lantern = KEY_V, tether = KEY_C, caul = KEY_X, keening = KEY_Z, heal = KEY_T, kit = KEY_TAB, pause = KEY_ESCAPE, w1 = KEY_1, w2 = KEY_2, w3 = KEY_3, w4 = KEY_4, w5 = KEY_5, w6 = KEY_6, w7 = KEY_7, w8 = KEY_8, shot = KEY_F12}
	for a in K:
		InputMap.add_action(a, .3)
		var e := InputEventKey.new()
		e.physical_keycode = K[a]
		InputMap.action_add_event(a, e)
	var MB := {fire = MOUSE_BUTTON_LEFT, aim = MOUSE_BUTTON_RIGHT, alt = MOUSE_BUTTON_MIDDLE, wnext = MOUSE_BUTTON_WHEEL_DOWN, wprev = MOUSE_BUTTON_WHEEL_UP, lantern = MOUSE_BUTTON_XBUTTON1}
	for a in MB:
		if not InputMap.has_action(a):
			InputMap.add_action(a, .3)
		var e := InputEventMouseButton.new()
		e.button_index = MB[a]
		InputMap.action_add_event(a, e)
	var e2 := InputEventKey.new()
	e2.physical_keycode = KEY_B
	InputMap.action_add_event("alt", e2)
	var JB := {jump = JOY_BUTTON_A, crouch = JOY_BUTTON_B, reload = JOY_BUTTON_X, use = JOY_BUTTON_X, wnext = JOY_BUTTON_Y, hush = JOY_BUTTON_LEFT_SHOULDER, sprint = JOY_BUTTON_LEFT_STICK, melee = JOY_BUTTON_RIGHT_STICK, lantern = JOY_BUTTON_DPAD_UP, heal = JOY_BUTTON_DPAD_DOWN, keening = JOY_BUTTON_DPAD_RIGHT, kit = JOY_BUTTON_BACK, pause = JOY_BUTTON_START}
	for a in JB:
		var e := InputEventJoypadButton.new()
		e.button_index = JB[a]
		e.device = -1
		InputMap.action_add_event(a, e)
	for q in [["left", JOY_AXIS_LEFT_X, -1], ["right", JOY_AXIS_LEFT_X, 1], ["fwd", JOY_AXIS_LEFT_Y, -1], ["back", JOY_AXIS_LEFT_Y, 1], ["fire", JOY_AXIS_TRIGGER_RIGHT, 1], ["aim", JOY_AXIS_TRIGGER_LEFT, 1]]:
		var e := InputEventJoypadMotion.new()
		e.axis = q[1]
		e.axis_value = q[2]
		e.device = -1
		InputMap.action_add_event(q[0], e)
	for q in [["lookl", JOY_AXIS_RIGHT_X, -1], ["lookr", JOY_AXIS_RIGHT_X, 1], ["looku", JOY_AXIS_RIGHT_Y, -1], ["lookd", JOY_AXIS_RIGHT_Y, 1]]:
		InputMap.add_action(q[0], .15)
		var e := InputEventJoypadMotion.new()
		e.axis = q[1]
		e.axis_value = q[2]
		e.device = -1
		InputMap.action_add_event(q[0], e)
func key(a: String) -> String:
	for e in InputMap.action_get_events(a):
		if e is InputEventKey:
			return OS.get_keycode_string(e.physical_keycode)
		if e is InputEventMouseButton:
			return {1: "LMB", 2: "RMB", 3: "MMB"}.get(e.button_index, "Mouse")
	return a

# ------------------------------------------------------------------ helpers
func r(a: float, b: float) -> float:
	return randf_range(a, b)
func pick(a: Array):
	return a[randi() % a.size()] if a.size() else null
func rv(k := 1.0) -> Vector3:
	return Vector3(randf_range(-k, k), randf_range(-k, k), randf_range(-k, k))
func damp(a, b, k: float, d: float):
	return lerp(a, b, 1.0 - exp(-k * d))
func ray(from: Vector3, to: Vector3, mask := 1, ex: Array = []) -> Dictionary:
	if not level:
		return {}
	var q := PhysicsRayQueryParameters3D.create(from, to, mask)
	q.exclude = ex
	q.hit_back_faces = false
	q.hit_from_inside = false
	return level.get_world_3d().direct_space_state.intersect_ray(q)
func sees(a: Vector3, b: Vector3) -> bool:
	return ray(a, b, 1).is_empty()
func wait(s: float) -> Signal:
	return get_tree().create_timer(s, false).timeout
func quality() -> int:
	return int(settings.quality)

# ------------------------------------------------------------------ controller: two buttons with a tap and a hold
const HOLD := {JOY_BUTTON_RIGHT_SHOULDER: ["bomb", "alt"], JOY_BUTTON_DPAD_LEFT: ["tether", "caul"]}
var jb := {}
func _act(a: String, on: bool) -> void:
	var e := InputEventAction.new()
	e.action = a
	e.pressed = on
	Input.parse_input_event(e)
func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton and HOLD.has(e.button_index):
		var q: Array = HOLD[e.button_index]
		if e.pressed:
			jb[e.button_index] = 0.0
			await get_tree().create_timer(.24, true, false, true).timeout
			if jb.get(e.button_index, -1.0) == 0.0:
				jb[e.button_index] = 1.0
				_act(q[1], true)
		elif jb.has(e.button_index):
			var held: bool = jb[e.button_index] == 1.0
			jb.erase(e.button_index)
			if held:
				_act(q[1], false)
			else:
				_act(q[0], true)
				await get_tree().process_frame
				_act(q[0], false)
