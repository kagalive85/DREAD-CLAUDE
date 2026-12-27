extends Node
## Boot, menus, level flow, video settings, resolution governor.
const LV := "res://scripts/level.gd"
var world: Node; var busy := false; var gov_t := 0.0; var gov_s := 1.0; var ft := 0.016; var shot_n := 0

func _ready() -> void:
	G.main = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	world = Node.new()
	world.name = "World"
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	apply_settings()
	if DisplayServer.get_name() == "headless" and not (G.args.has("level") or G.args.has("bot")):
		return
	if G.args.has("level"):
		G.new_run(int(G.args.get("diff", "1")))
		_devkit(int(G.args.get("step", str(maxi(Data.PATH.find(G.args.level), 0)))))
		G.run.cp = G.args.get("cp", "")
		load_step()
		if G.args.has("die"):
			_dietest()
		return
	if G.args.has("bot"):
		new_game(int(G.args.get("diff", "1")))
		return
	to_menu()
# sensible kit for starting part-way through (testing only)
func _devkit(s: int) -> void:
	G.run.step = s
	if G.args.level == "testbed":
		s = 12
	var stage := (s + 1) / 2
	if s < 1:
		return
	G.run.lantern = true
	G.run.hush = true
	var ws := ["pistol", "shotgun", "carbine", "harpoon", "revolver", "censer", "vigil", "choir"].slice(0, clampi(stage + 1, 1, 8))
	if G.args.has("w") and not G.args.w in ws:
		ws.append(G.args.w)
	for w in ws:
		G.run.weapons.append(w)
		G.run.clip[w] = int(Data.W[w].mag)
		G.run.ammo[w] = G.ammo_max(w)
	G.run.powers = ["tether", "caul", "keening"].slice(0, clampi(stage - 1, 0, 3))
	G.run.tincture = 3
	G.run.bomb = 3
	G.run.cur = G.run.weapons[-1] if not G.args.has("w") else G.args.w
	for k in ["iron", "bone", "ichor"]:
		G.run[k] = 80
	if G.args.has("forge"):
		G.run.forged = G.run.weapons.duplicate()

# ------------------------------------------------------------------ flow
func new_game(diff: int) -> void:
	G.new_run(diff)
	load_step()
func continue_game() -> void:
	if G.load_run():
		load_step()
# back to the last candle
func retry() -> void:
	if not G.has_save() or not G.load_run():
		var d: int = G.run.diff
		var s: int = G.run.step
		G.new_run(d)
		G.run.step = s
	load_step()
func next() -> void:
	G.run.step += 1
	G.run.cp = ""
	if G.run.step >= Data.PATH.size():
		to_menu()
		return
	G.save_run()
	load_step()
func info() -> Dictionary:
	if G.args.get("level", "") == "testbed":
		return {id = "testbed", name = "TESTBED", sub = "", script = "res://scripts/levels/testbed.gd"}
	var i: String = Data.PATH[clampi(G.run.step, 0, Data.PATH.size() - 1)]
	for l in Data.LEVELS:
		if l.id == i:
			return l
	return {}
func _clear() -> void:
	G.time_scale = 1.0
	G.hush = 0
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = 60
	G.cinematic = false
	S.hush_voice()
	S.stop_loops(.5)
	UI.boss("", 0)
	UI.bars(false)
	UI.objective("")
	UI.hint_txt = ""
	UI.show_hud(false)
	# The old level still has steps queued this frame. Stop all of it, then free it whole and forget it in one go:
	# a release build does not survive an enemy looking for a player who is no longer there.
	world.process_mode = Node.PROCESS_MODE_DISABLED
	_drop.call_deferred()
	await get_tree().process_frame
	await get_tree().process_frame
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
func _drop() -> void:
	var old := world.get_children()
	for c in old:
		world.remove_child(c)
	G.player = null
	G.level = null
	Fx.reset(world)
	for c in old:
		c.free()
func load_step() -> void:
	if busy:
		return
	busy = true
	get_tree().paused = false
	UI.close_menu(false)
	var L := info()
	UI.do_fade(1, .01)
	UI.loading(true, L.name, L.sub)
	S.music("", 0, 1.0)
	await _clear()
	await get_tree().process_frame
	await get_tree().process_frame
	await _make(L.script, L.id)
	UI.loading(false)
	UI.do_fade(0, 1.4 if not G.args.has("shot") else .01)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not G.bot else Input.MOUSE_MODE_VISIBLE
	UI.show_hud(true)
	busy = false
	G.level.begin(G.run.cp)
	if G.args.has("path"):
		_pathdbg()
func _make(path: String, id: String) -> void:
	var t0 := Time.get_ticks_msec()
	var lv: Node3D = load(path).new()
	world.add_child(lv)
	G.level = lv
	Fx.reset(lv)
	lv.setup(id)
	lv.build()
	lv.finish()
	print("LEVEL %s built in %d ms" % [id, Time.get_ticks_msec() - t0])
	var p: CharacterBody3D = load("res://scripts/player.gd").new()
	lv.add_child(p)
	var s: Array = lv.starts.get(G.run.cp, lv.starts.get("", [Vector3.ZERO, 0.0]))
	if G.args.has("at"):
		var c: PackedFloat64Array = String(G.args.at).split_floats(",")
		s = [Vector3(c[0], c[1], c[2]), 0.0]
	p.place(s[0], s[1])
	if G.bot or G.args.has("botai"):
		var b: Node = load("res://scripts/bot.gd").new()
		p.add_child(b)
		p.bot_brain = b
	for i in 3:
		await get_tree().process_frame
	_shadercache(lv, p)
	for i in 3:
		await get_tree().process_frame
## draw one of everything once behind the loading screen, so nothing hitches the first time it appears
func _shadercache(lv: Node3D, p: Node3D) -> void:
	if DisplayServer.get_name() == "headless" or G.args.has("nowarm"):
		return
	var pos: Vector3 = p.eye() + p.fwd() * 2.0
	for k in Fx.K:
		Fx.burst(k, pos, Vector3.UP, .2, .2)
	Fx.decal("hole", pos, Vector3.UP, .1)
	Fx.shock(pos, .2, .1)
	var hz := Haz.make(pos, .3, 0, .4, "fire", self)
	hz.scale = Vector3.ONE * .1
func to_menu() -> void:
	if busy:
		return
	busy = true
	get_tree().paused = false
	UI.close_menu(false)
	UI.do_fade(1, .01)
	await _clear()
	var lv: Node3D = load("res://scripts/levels/menu.gd").new()
	world.add_child(lv)
	G.level = lv
	Fx.reset(lv)
	lv.setup("menu")
	lv.build()
	lv.finish()
	busy = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	lv.begin("")
	UI.main_menu()
	UI.do_fade(0, 3.0)

# ------------------------------------------------------------------ video
func apply_settings() -> void:
	var v := get_viewport()
	var q := G.quality()
	if DisplayServer.get_name() != "headless":
		if not G.args.has("shot"):
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if G.settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if G.settings.vsync else DisplayServer.VSYNC_DISABLED)
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if q >= 1 else Viewport.SCALING_3D_MODE_FSR
	if G.args.has("shot"):
		v.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	gov_s = float(G.args.get("res", G.settings.scale))
	v.scaling_3d_scale = gov_s
	v.fsr_sharpness = .3
	v.use_taa = false
	v.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if q == 0 else Viewport.SCREEN_SPACE_AA_DISABLED
	v.mesh_lod_threshold = [3.0, 1.6, 1.0, .7][q]
	v.positional_shadow_atlas_size = [1024, 2048, 4096, 4096][q]
	v.use_occlusion_culling = true
	RenderingServer.positional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][q])
	var fs: int = [32, 48, 64, 96][q]
	RenderingServer.environment_set_volumetric_fog_volume_size(fs, fs)
	RenderingServer.environment_set_volumetric_fog_filter_active(q >= 2)
	RenderingServer.environment_set_ssao_quality([RenderingServer.ENV_SSAO_QUALITY_VERY_LOW, RenderingServer.ENV_SSAO_QUALITY_LOW, RenderingServer.ENV_SSAO_QUALITY_MEDIUM, RenderingServer.ENV_SSAO_QUALITY_HIGH][q], q < 3, .5, 2, 50, 300)
	S.volumes()
	if G.level:
		G.level.quality()
		G.level.air({})
	Engine.max_fps = 0
func _process(d: float) -> void:
	if G.args.has("shot"):
		_shots()
		return
	if not G.settings.governor or busy or not G.level or DisplayServer.get_name() == "headless":
		return
	var rd := d / maxf(Engine.time_scale, .05)
	ft = lerpf(ft, minf(rd, .2), .04)
	gov_t += rd
	if gov_t < 1.2:
		return
	gov_t = 0
	var goal: float = 1.0 / G.settings.target_fps
	var s := gov_s
	if ft > goal * 1.06:
		s = maxf(gov_s - (.10 if ft > goal * 1.35 else .05), .5)
	elif ft < goal * .80:
		s = minf(gov_s + .04, G.settings.scale)
	if absf(s - gov_s) > .01:
		gov_s = s
		get_viewport().scaling_3d_scale = s
## --shot=N,N,N  saves frames to user://shot_k.png then quits   (visual checks)
func _shots() -> void:
	shot_n += 1
	var a: PackedStringArray = String(G.args.shot).split(",")
	var near := false
	for x in a:
		near = near or (int(x) >= shot_n and int(x) - shot_n < int(G.args.get("lead", "6")))
	RenderingServer.render_loop_enabled = near
	if G.args.has("prof") and near:
		print("SHOTF %d %d ms" % [shot_n, Time.get_ticks_msec()])
	# view=x,y,z,yaw,pitch;...  one camera position per shot
	if G.args.has("view") and G.player and not busy:
		var vs: PackedStringArray = String(G.args.view).split(";")
		var k := 0
		while k < a.size() - 1 and int(a[k]) < shot_n:
			k += 1
		var c: PackedFloat64Array = vs[mini(k, vs.size() - 1)].split_floats(",")
		G.player.place(Vector3(c[0], c[1], c[2]), c[3])
		G.player.pitch = deg_to_rad(c[4]) if c.size() > 4 else 0.0
	# ui=CRAFT;pause;settings : one page per shot
	if G.args.has("ui") and not busy:
		var us: PackedStringArray = String(G.args.ui).split(";")
		for i in mini(a.size(), us.size()):
			if shot_n == (int(a[i - 1]) + 1 if i > 0 else int(a[0]) - 12):
				match us[i]:
					"pause": UI.pause_menu()
					"settings": UI.settings_menu("main")
					"credits": UI.credits_menu()
					"main": pass
					_: UI.kit(us[i])
	for i in a.size():
		if int(a[i]) == shot_n:
			var im := get_viewport().get_texture().get_image()
			im.save_png(G.args.get("out", "user://shot") + "_%d.png" % i)
			print("SHOT %d" % i)
			if i == a.size() - 1:
				get_tree().quit()
func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("shot"):
		var im := get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir() + "/screenshots")
		im.save_png(OS.get_user_data_dir() + "/screenshots/dread_%d.png" % Time.get_unix_time_from_system())
		UI.note("PICTURE TAKEN", "")
## props and meshes kept between levels are ours to let go of, however the game is closed
func _exit_tree() -> void:
	for n in Level.pcache.values():
		if is_instance_valid(n):
			n.free()
	Level.pcache.clear()
	Level.mmc.clear()
	Enemy.meshes.clear()
	Enemy.lib = null
	Foes.Shriven.shooters.clear()
func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT and G.level and G.player and not G.bot and not UI.is_open() and not G.player.dead and not G.args.has("shot") and not G.cinematic:
		UI.pause_menu()

## die=seconds  times=n : is killed that long after each start, then clicks BREATHE like a person would   (development)
func _dietest() -> void:
	RenderingServer.render_loop_enabled = not G.args.has("nodraw")
	for n in int(G.args.get("times", "3")):
		while busy or not G.player:
			await get_tree().process_frame
		await get_tree().create_timer(float(G.args.die)).timeout
		print("DIE %d  hp %s  enemies %d" % [n, G.run.hp, get_tree().get_nodes_in_group("enemy").size()])
		G.player.god = false
		G.player.die(G.player.global_position + Vector3.FORWARD)
		while UI.menu_kind != "death":
			await get_tree().process_frame
		await get_tree().create_timer(1.0).timeout
		var b: Button = UI.menu.find_children("*", "Button", true, false)[0]
		var at := b.get_screen_transform() * (b.size * .5)
		for on in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = on
			e.position = at
			e.global_position = at
			Input.parse_input_event(e)
			await get_tree().process_frame
		await get_tree().process_frame
		var how := "click"
		if UI.menu_kind == "death":
			how = "enter"
			for on in [true, false]:
				var k := InputEventKey.new()
				k.keycode = KEY_ENTER
				k.physical_keycode = KEY_ENTER
				k.pressed = on
				Input.parse_input_event(k)
				await get_tree().process_frame
			await get_tree().process_frame
		print("BREATHE %d by %s: %s" % [n, how, "menu gone" if UI.menu_kind == "" else "STILL IN MENU"])
	while busy or not G.player:
		await get_tree().process_frame
	if G.bot:
		return
	await get_tree().create_timer(3.0).timeout
	UI.pause_menu()
	await get_tree().create_timer(.5, true).timeout
	_press("LAST CHECKPOINT")
	print("CHECKPOINT")
	while busy or not G.player:
		await get_tree().process_frame
	await get_tree().create_timer(3.0).timeout
	UI.pause_menu()
	await get_tree().create_timer(.5, true).timeout
	_press("ABANDON THE DESCENT")
	print("ABANDON")
	while busy or UI.menu_kind != "main":
		await get_tree().process_frame
	await get_tree().create_timer(2.0).timeout
	print("DIETEST OK")
	get_tree().quit()
func _press(t: String) -> void:
	for b in UI.menu.find_children("*", "Button", true, false):
		if b.text == t:
			b.pressed.emit()
			return
	print("NO BUTTON " + t)
## path=x,y,z;x,y,z;...  prints walkability between points   (development)
func _pathdbg() -> void:
	for i in 12:
		await get_tree().physics_frame
	var v := []
	for q in String(G.args.path).split(";"):
		var f := q.split_floats(",")
		v.append(Vector3(f[0], f[1], f[2]))
	for i in v.size() - 1:
		var p := NavigationServer3D.map_get_path(G.level.nav_map, v[i], v[i + 1], true)
		var r := G.ray(v[i] + Vector3.UP, v[i + 1] + Vector3.UP, 1)
		var e: float = p[p.size() - 1].distance_to(v[i + 1]) if p.size() else 999.0
		print("PATH %s > %s : %s end %s off %.1f | ray %s | floor %s" % [v[i], v[i + 1], "OK" if e < 1.2 else "BROKEN", p[p.size() - 1].snapped(Vector3.ONE * .1) if p.size() else null, e, r.position.snapped(Vector3.ONE * .1) if r else "clear", G.level._down(v[i + 1]).snapped(Vector3.ONE * .01)])
	get_tree().quit()
