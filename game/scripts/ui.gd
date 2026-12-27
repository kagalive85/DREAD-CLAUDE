extends CanvasLayer
## Everything on the glass.
const FD := "res://assets/fonts/"
var fell: Font; var felli: Font; var fellsc: Font; var barlow: Font; var barlowm: Font; var barlowb: Font; var hand: Font; var crayon: Font; var typew: Font
var post_layer: CanvasLayer; var post: ColorRect; var pm: ShaderMaterial
var hud: Control; var hd: Control; var ves: ColorRect; var vm: ShaderMaterial
var sub_l: RichTextLabel; var bark_l: RichTextLabel; var sub_t := 0.0; var bark_t := 0.0
var prompt_l: RichTextLabel; var prompt_txt := ""
var ban: Control; var ban_a: Label; var ban_b: Label; var ban_q := []; var ban_busy := false
var note_box: VBoxContainer
var obj_l: Label; var obj_t := 0.0; var obj_txt := ""
var boss_n := ""; var boss_v := 0.0; var boss_show := 0.0; var boss_lag := 0.0
var fade := 0.0; var fade_to := 0.0; var fade_sp := 1.0
var hit_t := 0.0; var hit_kind := 0; var dirs := []; var ammo_t := 0.0; var hurt := 0.0; var flash := 0.0; var lens := 0.0; var wetg := 0.0; var barsv := 0.0; var bars_to := 0.0; var unreal := 0.0; var heat := 0.0
var menu: Control; var menu_kind := ""
var title_card: Control
var t := 0.0
var load_scr: Control
var grade := {lift = Vector3.ZERO, gain = Vector3.ONE, sat = 1.0, contrast = 1.0}
const BONE := Color(.88, .84, .77)
const DIM := Color(.62, .59, .54)
const EMBER := Color(1.0, .55, .24)
const BLOODC := Color(.78, .10, .06)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 5
	fell = load(FD + "IMFeENrm28P.ttf")
	felli = load(FD + "IMFeENit28P.ttf")
	fellsc = load(FD + "IMFeENsc28P.ttf")
	barlow = load(FD + "BarlowCondensed-Regular.ttf")
	barlowm = load(FD + "BarlowCondensed-Medium.ttf")
	barlowb = load(FD + "BarlowCondensed-SemiBold.ttf")
	hand = load(FD + "NothingYouCouldDo.ttf")
	crayon = load(FD + "ReenieBeanie.ttf")
	typew = load(FD + "SpecialElite-Regular.ttf")
	post_layer = CanvasLayer.new()
	post_layer.layer = 1
	add_child(post_layer)
	post = ColorRect.new()
	post.set_anchors_preset(Control.PRESET_FULL_RECT)
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pm = ShaderMaterial.new()
	pm.shader = load("res://shaders/post.gdshader")
	pm.set_shader_parameter("noise_t", load("res://assets/tex/noise.png"))
	post.material = pm
	post_layer.add_child(post)
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud)
	hd = Control.new()
	hd.set_anchors_preset(Control.PRESET_FULL_RECT)
	hd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hd.draw.connect(_draw_hud)
	hud.add_child(hd)
	ves = ColorRect.new()
	ves.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	ves.offset_left = 46
	ves.offset_right = 176
	ves.offset_top = -232
	ves.offset_bottom = -42
	ves.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vm = ShaderMaterial.new()
	vm.shader = load("res://shaders/vesica.gdshader")
	vm.set_shader_parameter("nz", load("res://assets/tex/noise.png"))
	ves.material = vm
	hud.add_child(ves)
	sub_l = _rich(30)
	sub_l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sub_l.offset_left = 380
	sub_l.offset_right = -380
	sub_l.offset_top = -210
	sub_l.offset_bottom = -96
	add_child(sub_l)
	bark_l = _rich(24)
	bark_l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bark_l.offset_left = 380
	bark_l.offset_right = -380
	bark_l.offset_top = -92
	bark_l.offset_bottom = -50
	add_child(bark_l)
	prompt_l = _rich(25)
	prompt_l.set_anchors_preset(Control.PRESET_CENTER)
	prompt_l.offset_left = -400
	prompt_l.offset_right = 400
	prompt_l.offset_top = 90
	prompt_l.offset_bottom = 170
	hud.add_child(prompt_l)
	obj_l = _lab("", 26, fell, BONE)
	obj_l.position = Vector2(58, 52)
	hud.add_child(obj_l)
	note_box = VBoxContainer.new()
	note_box.position = Vector2(58, 104)
	hud.add_child(note_box)
	ban = Control.new()
	ban.set_anchors_preset(Control.PRESET_FULL_RECT)
	ban.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ban.modulate.a = 0
	add_child(ban)
	ban_a = _lab("", 46, fellsc, BONE)
	ban_b = _lab("", 25, felli, DIM)
	for q in [[ban_a, 190, 60], [ban_b, 250, 80]]:
		q[0].set_anchors_preset(Control.PRESET_TOP_WIDE)
		q[0].offset_top = q[1]
		q[0].offset_bottom = q[1] + q[2]
		q[0].offset_left = 420
		q[0].offset_right = -420
		q[0].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		q[0].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ban.add_child(q[0])
	G.objective.connect(objective)
	show_hud(false)
func _lab(s: String, size: int, f: Font, c := BONE) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .85))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_constant_override("shadow_outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
func _rich(size: int) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.scroll_active = false
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_override("normal_font", fell)
	r.add_theme_font_override("italics_font", felli)
	r.add_theme_font_override("bold_font", fellsc)
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("italics_font_size", size)
	r.add_theme_font_size_override("bold_font_size", size - 2)
	r.add_theme_color_override("default_color", BONE)
	r.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .9))
	r.add_theme_constant_override("shadow_offset_y", 2)
	r.add_theme_constant_override("shadow_offset_x", 1)
	r.add_theme_constant_override("shadow_outline_size", 7)
	r.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	return r
func show_hud(b: bool) -> void:
	hud.visible = b and G.settings.hud

# ------------------------------------------------------------------ messages
func subtitle(who: String, text: String, dur := 3.0) -> void:
	if not G.settings.subs or text == "":
		sub_l.text = ""
		sub_t = 0
		return
	var c := {"CALLUM": "d9c7a5", "NELL": "9fc4d6", "THE ANSWERER": "d2553a", "BROTHER ANSELM": "d8a95e", "SISTER MAUD": "b9a48c"}
	var col: String = c.get(who.to_upper(), "b8a99a")
	var fs := int(30 * G.settings.sub_size)
	sub_l.add_theme_font_size_override("normal_font_size", fs)
	sub_l.text = "[center][font_size=%d][color=#%s]%s[/color][/font_size]\n%s[/center]" % [int(fs * .72), col, who.to_upper(), text]
	sub_t = dur + .25
	sub_l.modulate.a = 0
func bark(who: String, text: String, dur := 1.5) -> void:
	if G.settings.subs:
		bark_l.text = "[center][color=#a59a8c][i]%s[/i][/color][/center]" % text
		bark_t = dur + .4
var hint_txt := ""
func prompt(s: String) -> void:
	if s != prompt_txt:
		prompt_txt = s
		prompt_l.text = "[center]%s[/center]" % s if s else ""
func keycap(a: String) -> String:
	return "[font=res://assets/fonts/BarlowCondensed-SemiBold.ttf][color=#ff9a4a] %s [/color][/font]" % G.key(a).to_upper()
func banner(a: String, b := "") -> void:
	ban_q.append([a, b])
	_next_ban()
func _next_ban() -> void:
	if ban_busy or ban_q.is_empty():
		return
	ban_busy = true
	var q: Array = ban_q.pop_front()
	ban_a.text = q[0]
	ban_b.text = q[1]
	var tw := create_tween()
	tw.tween_property(ban, "modulate:a", 1.0, .5)
	tw.tween_interval(2.6 + q[1].length() * .022)
	tw.tween_property(ban, "modulate:a", 0.0, .7)
	tw.tween_callback(func(): ban_busy = false; _next_ban())
func note(a: String, b := "") -> void:
	var h := HBoxContainer.new()
	h.add_child(_lab(a + "  ", 20, barlowm, EMBER))
	h.add_child(_lab(b, 22, fell, BONE))
	note_box.add_child(h)
	if note_box.get_child_count() > 5:
		note_box.get_child(0).queue_free()
	h.modulate.a = 0
	var tw := h.create_tween()
	tw.tween_property(h, "modulate:a", 1.0, .2)
	tw.tween_interval(2.6)
	tw.tween_property(h, "modulate:a", 0.0, .6)
	tw.tween_callback(h.queue_free)
func objective(s: String) -> void:
	if s != obj_txt:
		obj_txt = s
		obj_l.text = s
		obj_t = 7.0
		if s:
			S.ui("objective", -10)
func blood_lens(a: float) -> void:
	lens = clampf(lens + a, 0, 1)
	hurt = maxf(hurt, a * .35)
func hitmark(k: int) -> void:
	hit_t = .22
	hit_kind = maxi(k, hit_kind if hit_t > 0 else 0)
func damage_from(p: Vector3) -> void:
	dirs.append([p, 1.4])
	if dirs.size() > 6:
		dirs.pop_front()
func do_fade(to: float, time := 1.0) -> void:
	fade_to = to
	fade_sp = 1.0 / maxf(time, .01)
	if time <= 0.01:
		fade = to
func faded(to: float, time := 1.0) -> void:
	do_fade(to, time)
	await get_tree().create_timer(time).timeout
func bars(b: bool) -> void:
	bars_to = 1.0 if b else 0.0
func boss(n: String, v: float) -> void:
	boss_n = n
	boss_v = v
func card(a: String, b: String) -> void:
	if title_card:
		title_card.queue_free()
	title_card = Control.new()
	title_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	title_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title_card)
	var l := _lab(a, 78, fellsc, BONE)
	var m := _lab(b, 30, felli, DIM)
	var tm := ShaderMaterial.new()
	tm.shader = load("res://shaders/title.gdshader")
	tm.set_shader_parameter("nz", load("res://assets/tex/noise.png"))
	l.material = tm
	for q in [[l, -90, 100], [m, 18, 50]]:
		q[0].set_anchors_preset(Control.PRESET_HCENTER_WIDE)
		q[0].offset_top = q[1]
		q[0].offset_bottom = q[1] + q[2]
		q[0].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_card.add_child(q[0])
	title_card.modulate.a = 0
	var tw := title_card.create_tween()
	tw.tween_property(title_card, "modulate:a", 1.0, 1.6)
	tw.tween_interval(2.6)
	tw.tween_property(title_card, "modulate:a", 0.0, 1.8)
	tw.tween_callback(title_card.queue_free)
	tw.parallel().tween_method(func(v): tm.set_shader_parameter("eat", v), 0.0, .4, .1)
	S.ui("title_hit", -4)

func _process(d: float) -> void:
	t += d
	fade = move_toward(fade, fade_to, fade_sp * d)
	barsv = move_toward(barsv, bars_to, d * 1.4)
	hurt = move_toward(hurt, 0, d * .8)
	flash = move_toward(flash, 0, d * 5)
	lens = move_toward(lens, 0, d * .25)
	wetg = move_toward(wetg, 0, d * .18)
	hit_t -= d
	if hit_t <= 0:
		hit_kind = 0
	sub_t -= d
	sub_l.modulate.a = move_toward(sub_l.modulate.a, 1.0 if sub_t > 0 else 0.0, d * 5)
	sub_l.offset_top = -210 - 62 * barsv
	sub_l.offset_bottom = -96 - 62 * barsv
	bark_t -= d
	bark_l.modulate.a = move_toward(bark_l.modulate.a, 1.0 if bark_t > 0 else 0.0, d * 5)
	obj_t -= d
	obj_l.modulate.a = move_toward(obj_l.modulate.a, 1.0 if obj_t > 0 or Input.is_action_pressed("kit") else 0.0, d * 2)
	for x in dirs:
		x[1] -= d
	dirs = dirs.filter(func(x): return x[1] > 0)
	ammo_t -= d
	boss_show = move_toward(boss_show, 1.0 if boss_n else 0.0, d)
	boss_lag = lerpf(boss_lag, boss_v, 1 - exp(-2.2 * d))
	var p = G.player if is_instance_valid(G.player) else null
	var hp: float = G.run.hp / G.max_hp()
	var sp := {dread = pow(G.dread01(), 1.4), hush = G.hush, hurt = maxf(hurt, .32 * smoothstep(.38, .05, hp) if p else 0.0), wetglass = maxf(wetg, lens * .3), under = p.under if p else 0.0, grain = G.settings.grain, flash = flash, unreal = unreal, heat = heat, caul = p.caul_v if p else 0.0, t = fmod(t, 900.0), bright = G.settings.bright, fade = fade, bars = barsv, lift = grade.lift, gain = grade.gain, sat = grade.sat, contrast = grade.contrast}
	for k in sp:
		pm.set_shader_parameter(k, sp[k])
	hud.modulate.a = 0.0 if menu else 1.0
	if hud.visible:
		vm.set_shader_parameter("hp", hp)
		vm.set_shader_parameter("dread", G.dread01())
		vm.set_shader_parameter("t", t)
		vm.set_shader_parameter("hurt", hurt)
		vm.set_shader_parameter("has_hush", G.run.hush)
		if p:
			vm.set_shader_parameter("hush", p.breath)
			vm.set_shader_parameter("hushing", G.hush)
			vm.set_shader_parameter("air", p.air)
		hd.queue_redraw()
func _str(s: String, pos: Vector2, size: int, f: Font, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	hd.draw_string_outline(f, pos, s, al, w, size, 5, Color(0, 0, 0, .55 * c.a))
	hd.draw_string(f, pos, s, al, w, size, c)
func _draw_hud() -> void:
	var p = G.player
	if not is_instance_valid(p) or G.cinematic:
		return
	var sz := hd.size
	var c := sz * .5
	var w: String = G.run.cur
	var ar = p.arsenal
	# crosshair
	if w and not p.dead:
		var ads: float = ar.ads
		var sp: float = clampf(ar.spread_px(), 3, 90)
		var a := .85 * (1.0 - ads * .9)
		var col := Color(.95, .92, .86, a)
		if w == "shotgun" or w == "vigil":
			hd.draw_arc(c, sp + 6, 0, TAU, 40, Color(col, a * .55), 1.4, true)
			hd.draw_circle(c, 1.4, col)
		else:
			for v in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
				hd.draw_line(c + v * (sp + 1), c + v * (sp + 8), Color(0, 0, 0, a * .5), 3.5, true)
				hd.draw_line(c + v * (sp + 1), c + v * (sp + 8), col, 1.5, true)
			hd.draw_circle(c, 1.2, col)
		if hit_t > 0:
			var hc: Color = [Color(1, 1, 1), Color(1, .75, .3), Color(1, .12, .06)][hit_kind]
			hc.a = hit_t / .22
			var o := 9.0 + (1 - hc.a) * 7
			for v in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
				hd.draw_line(c + v * o * .7, c + v * (o * .7 + 7 + hit_kind * 2), hc, 2.0, true)
	for q in dirs:
		var l: Vector3 = p.global_transform.affine_inverse() * q[0]
		var an := atan2(l.x, -l.z) - PI / 2
		hd.draw_arc(c, 178, an - .22, an + .22, 14, Color(.85, .07, .03, minf(q[1], 1) * .75), 7, true)
	# ammo
	var showa := clampf(ammo_t, 0, 1)
	if G.settings.hud and w:
		var W: Dictionary = Data.W[w]
		var x := sz.x - 62
		var y := sz.y - 62
		var al := .35 + .65 * showa
		var cl := int(G.run.clip.get(w, 0))
		var rs := int(G.run.ammo.get(w, 0))
		var low: bool = cl <= W.mag * .25
		var cc := Color(1.0, .30, .16, al) if low else Color(BONE, al)
		var sr := str(rs)
		var rw := barlow.get_string_size(sr, 0, -1, 34).x
		_str(sr, Vector2(x - rw, y), 34, barlow, Color(DIM, al))
		hd.draw_line(Vector2(x - rw - 14, y - 34), Vector2(x - rw - 24, y + 4), Color(DIM, al * .7), 1.5, true)
		var cs := str(cl)
		var cw := barlowb.get_string_size(cs, 0, -1, 74).x
		_str(cs, Vector2(x - rw - 36 - cw, y), 74, barlowb, cc)
		var nm: String = (W.hell if G.forged(w) else W.name)
		_str(nm, Vector2(x - 600, y - 72), 22, fellsc, Color(EMBER if G.forged(w) else DIM, al), HORIZONTAL_ALIGNMENT_RIGHT, 600)
		var it := [["T", G.run.tincture, "heal", Color(.55, .85, .5)], ["G", G.run.bomb, "bomb", EMBER]]
		var ix := x
		for q in it:
			if q[1] > 0:
				_str("%s %d" % [G.key(q[2]), q[1]], Vector2(ix - 60, y + 34), 21, barlowm, Color(q[3], al), HORIZONTAL_ALIGNMENT_RIGHT, 60)
				ix -= 64
	if G.run.lantern:
		var lx := 196.0
		var ly := sz.y - 62.0
		hd.draw_line(Vector2(lx, ly), Vector2(lx + 120, ly), Color(.2, .18, .16, .5), 2)
		hd.draw_line(Vector2(lx, ly), Vector2(lx + 1.2 * G.run.tallow, ly), Color(1, .72, .36, .85 if p.lamp_on else .4), 2)
		_str("TALLOW", Vector2(lx, ly - 8), 15, barlowm, Color(DIM, .7))
	var px := 196.0
	for q in [["tether", "TETHER"], ["caul", "CAUL"], ["keening", "KEENING"]]:
		if q[0] in G.run.powers:
			var rd: float = p.cd01(q[0])
			_str(G.key(q[0]) + " " + q[1], Vector2(px, sz.y - 96), 18, barlowm, Color(1, .42, .30, .9) if rd >= 1 else Color(DIM, .4))
			px += barlowm.get_string_size(G.key(q[0]) + " " + q[1], 0, -1, 18).x + 18
	if boss_show > .01:
		var bw := 760.0
		var bx := c.x - bw / 2
		var by := sz.y - 34.0
		_str(boss_n, Vector2(bx, by - 12), 26, fellsc, Color(BONE, boss_show), HORIZONTAL_ALIGNMENT_CENTER, bw)
		hd.draw_line(Vector2(bx, by), Vector2(bx + bw, by), Color(.12, .02, .02, .8 * boss_show), 5)
		hd.draw_line(Vector2(bx, by), Vector2(bx + bw * clampf(boss_lag, 0, 1), by), Color(.9, .6, .35, .6 * boss_show), 5)
		hd.draw_line(Vector2(bx, by), Vector2(bx + bw * clampf(boss_v, 0, 1), by), Color(.82, .08, .04, boss_show), 5)

# ------------------------------------------------------------------ menus
func _btn(s: String, cb: Callable, size := 34, f: Font = null, al := HORIZONTAL_ALIGNMENT_LEFT) -> Button:
	var b := Button.new()
	b.text = s
	b.flat = true
	b.alignment = al
	b.add_theme_font_override("font", f if f else fellsc)
	b.add_theme_font_size_override("font_size", size)
	b.focus_mode = Control.FOCUS_ALL
	for q in [["font_color", DIM], ["font_hover_color", BONE], ["font_focus_color", BONE], ["font_pressed_color", EMBER], ["font_hover_pressed_color", EMBER], ["font_disabled_color", Color(.32, .30, .28)]]:
		b.add_theme_color_override(q[0], q[1])
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.pressed.connect(func(): S.ui("ui_click"); cb.call())
	b.mouse_entered.connect(func(): if not b.disabled: S.ui("ui_hover", -14); b.grab_focus())
	return b
func _open(kind: String, dim := .72) -> Control:
	close_menu(false)
	menu_kind = kind
	menu = Control.new()
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	var bg := ColorRect.new()
	bg.color = Color(.004, .004, .006, dim)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.add_child(bg)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu.modulate.a = 0
	create_tween().tween_property(menu, "modulate:a", 1.0, .18)
	return menu
func close_menu(resume := true) -> void:
	if menu:
		menu.queue_free()
		menu = null
	menu_kind = ""
	if resume:
		get_tree().paused = false
		if is_instance_valid(G.player):
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func is_open() -> bool:
	return menu != null
func _focus_first(n: Node) -> void:
	for b in n.find_children("*", "Button", true, false):
		if not b.disabled:
			b.grab_focus()
			return
func _col(parent: Control, x: float, y: float, sep := 4) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.position = Vector2(x, y)
	v.add_theme_constant_override("separation", sep)
	parent.add_child(v)
	return v

func main_menu() -> void:
	show_hud(false)
	_open("main", 0.0)
	var g := TextureRect.new()
	var gt := GradientTexture2D.new()
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0, .55])
	gr.colors = PackedColorArray([Color(0, 0, 0, .82), Color(0, 0, 0, 0)])
	gt.gradient = gr
	g.texture = gt
	g.set_anchors_preset(Control.PRESET_FULL_RECT)
	g.stretch_mode = TextureRect.STRETCH_SCALE
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(g)
	var l := _lab("DREAD", 232, fellsc)
	l.position = Vector2(112, 150)
	var tm := ShaderMaterial.new()
	tm.shader = load("res://shaders/title.gdshader")
	tm.set_shader_parameter("nz", load("res://assets/tex/noise.png"))
	l.material = tm
	menu.add_child(l)
	var tw := l.create_tween().set_loops()
	tw.tween_method(func(v): tm.set_shader_parameter("t", v), 0.0, 400.0, 400.0)
	var s := _lab("Three knocks are grief." if not G.profile.finished else "Go up, Nell.", 32, felli, DIM)
	s.position = Vector2(128, 408)
	menu.add_child(s)
	var v := _col(menu, 124, 520, 6)
	if G.has_save():
		v.add_child(_btn("CONTINUE", func(): G.main.continue_game(), 42))
	v.add_child(_btn("HOLD THE DOOR" if G.profile.finished else "LET IT IN", func(): difficulty(), 42))
	v.add_child(_btn("SETTINGS", func(): settings_menu("main"), 42))
	v.add_child(_btn("CREDITS", func(): credits_menu(), 42))
	v.add_child(_btn("LEAVE", func(): get_tree().quit(), 42))
	_focus_first(v)
	var ver := _lab("Headphones. Lights off.", 22, felli, Color(DIM, .6))
	ver.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	ver.position = Vector2(128, -70) + Vector2(0, menu.size.y)
	ver.offset_left = 128
	ver.offset_top = -72
	menu.add_child(ver)
func difficulty() -> void:
	_open("diff", .55)
	var t0 := _lab("HOW MUCH CAN YOU CARRY?", 56, fellsc)
	t0.position = Vector2(124, 190)
	menu.add_child(t0)
	var v := _col(menu, 124, 320, 20)
	for i in 4:
		var q = G.DIFFS[i]
		var b := _btn(q.name, func(): G.main.new_game(i), 44)
		var bx := VBoxContainer.new()
		bx.add_child(b)
		bx.add_child(_lab(q.desc, 25, felli, Color(DIM, .85)))
		v.add_child(bx)
		if i == 1:
			b.call_deferred("grab_focus")
	v.add_child(_btn("BACK", func(): main_menu(), 30))
func pause_menu() -> void:
	get_tree().paused = true
	_open("pause", .66)
	S.ui("ui_open")
	var t0 := _lab("STILL HERE?", 76, fellsc)
	t0.position = Vector2(124, 200)
	menu.add_child(t0)
	var v := _col(menu, 124, 350, 8)
	v.add_child(_btn("RETURN", func(): close_menu(), 40))
	v.add_child(_btn("LAST CHECKPOINT", func(): close_menu(); G.main.retry(), 40))
	v.add_child(_btn("SETTINGS", func(): settings_menu("pause"), 40))
	v.add_child(_btn("ABANDON THE DESCENT", func(): close_menu(); G.main.to_menu(), 40))
	_focus_first(v)
	var k := _col(menu, 1130, 215, 3)
	k.add_child(_lab("CONTROLS", 24, barlowm, EMBER))
	for q in [["fwd", "Move   W A S D"], ["sprint", "Sprint"], ["crouch", "Crouch, slide"], ["jump", "Jump"], ["fire", "Fire"], ["aim", "Aim"], ["alt", "Hellforged fire  (or B)"], ["reload", "Reload"], ["melee", "Strike"], ["bomb", "Censer bomb"], ["hush", "The Hush"], ["lantern", "Lantern"], ["use", "Use; hold near a wall of writing"], ["heal", "Tincture"], ["tether", "The Tether"], ["caul", "The Caul"], ["keening", "The Keening"], ["kit", "Kit, research, codex"]]:
		var h := HBoxContainer.new()
		var a := _lab(G.key(q[0]) if q[0] != "fwd" else "WASD", 23, barlowb, BONE)
		a.custom_minimum_size.x = 110
		h.add_child(a)
		h.add_child(_lab(q[1] if q[0] != "fwd" else "Move", 23, fell, DIM))
		k.add_child(h)
func settings_menu(back: String) -> void:
	_open("settings", .82 if back == "pause" else .7)
	var t0 := _lab("SETTINGS", 64, fellsc)
	t0.position = Vector2(124, 90)
	menu.add_child(t0)
	var A := _col(menu, 124, 200, 7)
	var B := _col(menu, 1010, 200, 7)
	var opt := func(p: Control, n: String, key: String, names: Array, vals: Array):
		var h := HBoxContainer.new()
		var a := _lab(n, 27, fell, DIM)
		a.custom_minimum_size.x = 330
		h.add_child(a)
		var b: Button
		var idx := func():
			var j := vals.find(G.settings[key])
			return maxi(j, 0)
		b = _btn(names[idx.call()], func(): var j: int = (idx.call() + 1) % vals.size(); G.settings[key] = vals[j]; b.text = names[j]; G.main.apply_settings(), 27, fell)
		h.add_child(b)
		p.add_child(h)
	var sl := func(p: Control, n: String, key: String, lo: float, hi: float):
		var h := HBoxContainer.new()
		var a := _lab(n, 27, fell, DIM)
		a.custom_minimum_size.x = 330
		h.add_child(a)
		var s := HSlider.new()
		s.min_value = lo
		s.max_value = hi
		s.step = (hi - lo) / 40.0
		s.value = G.settings[key]
		s.custom_minimum_size = Vector2(300, 34)
		s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var st := StyleBoxFlat.new()
		st.bg_color = Color(.24, .21, .19)
		st.content_margin_top = 1
		st.content_margin_bottom = 1
		var sf := StyleBoxFlat.new()
		sf.bg_color = EMBER
		s.add_theme_stylebox_override("slider", st)
		s.add_theme_stylebox_override("grabber_area", sf)
		s.add_theme_stylebox_override("grabber_area_highlight", sf)
		h.add_child(s)
		var vl := _lab("  %.2f" % G.settings[key], 23, barlow, DIM)
		h.add_child(vl)
		s.value_changed.connect(func(x): G.settings[key] = x; vl.text = "  %.2f" % x; G.main.apply_settings())
		p.add_child(h)
	A.add_child(_lab("PICTURE", 22, barlowm, EMBER))
	opt.call(A, "Quality", "quality", ["Low", "Medium", "High", "Ultra"], [0, 1, 2, 3])
	opt.call(A, "Automatic resolution", "governor", ["Off", "On"], [false, true])
	opt.call(A, "Target frame rate", "target_fps", ["30", "45", "60", "90"], [30, 45, 60, 90])
	sl.call(A, "Render scale", "scale", .5, 1.0)
	opt.call(A, "Global illumination", "gi", ["Off", "On (heavy)"], [false, true])
	opt.call(A, "Fullscreen", "fullscreen", ["Off", "On"], [false, true])
	opt.call(A, "V-sync", "vsync", ["Off", "On"], [false, true])
	sl.call(A, "Brightness", "bright", .6, 1.8)
	sl.call(A, "Film grain", "grain", 0, 1)
	sl.call(A, "Field of view", "fov", 65, 105)
	B.add_child(_lab("SOUND", 22, barlowm, EMBER))
	sl.call(B, "Master", "master", 0, 1)
	sl.call(B, "Music", "music", 0, 1)
	sl.call(B, "Effects", "sfx", 0, 1)
	sl.call(B, "Voices", "voice", 0, 1)
	opt.call(B, "Subtitles", "subs", ["Off", "On"], [false, true])
	sl.call(B, "Subtitle size", "sub_size", .7, 1.6)
	B.add_child(_lab("BODY", 22, barlowm, EMBER))
	sl.call(B, "Look speed", "sens", .2, 3)
	opt.call(B, "Invert look", "invert", ["Off", "On"], [false, true])
	sl.call(B, "Camera shake", "shake", 0, 1.5)
	opt.call(B, "Blood", "blood", ["None", "Full"], [0.0, 1.0])
	opt.call(B, "Sudden frights", "scares", ["Fewer", "As intended"], [false, true])
	opt.call(B, "Heads-up display", "hud", ["Off", "On"], [false, true])
	var bb := _btn("BACK", func(): G.save_cfg(); (pause_menu() if back == "pause" else main_menu()), 38)
	bb.position = Vector2(120, 930)
	menu.add_child(bb)
	bb.grab_focus()
func credits_menu() -> void:
	_open("credits", .86)
	var s := ScrollContainer.new()
	s.position = Vector2(124, 120)
	s.size = Vector2(1500, 780)
	menu.add_child(s)
	var l := _lab(credits_text(), 25, fell, BONE)
	s.add_child(l)
	var bb := _btn("BACK", func(): main_menu(), 38)
	bb.position = Vector2(120, 940)
	menu.add_child(bb)
	bb.grab_focus()
func credits_text() -> String:
	return FileAccess.get_file_as_string("res://data/credits.txt") if FileAccess.file_exists("res://data/credits.txt") else "DREAD"
func death() -> void:
	show_hud(false)
	_open("death", 0.0)
	var l := _lab(G.pick(["THE DREAD TAKES YOU", "SOMEBODY ANSWERED", "YOU LET GO", "STILL. COLD. QUIET."]), 74, fellsc, Color(.72, .12, .08))
	l.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	l.offset_top = -90
	l.offset_bottom = 10
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu.add_child(l)
	var m := _lab(G.pick(Data.TIPS), 28, felli, DIM)
	m.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	m.offset_top = 20
	m.offset_bottom = 60
	m.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu.add_child(m)
	var b := _btn("BREATHE", func(): G.main.retry(), 40, null, HORIZONTAL_ALIGNMENT_CENTER)
	b.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	b.offset_top = 110
	b.offset_bottom = 170
	menu.add_child(b)
	b.grab_focus()
func loading(on: bool, title := "", sub := "") -> void:
	if load_scr:
		load_scr.queue_free()
		load_scr = null
	if not on:
		return
	load_scr = Control.new()
	load_scr.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(load_scr)
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	load_scr.add_child(bg)
	var a := _lab(title, 60, fellsc)
	a.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	a.offset_left = 110
	a.offset_top = -270
	load_scr.add_child(a)
	var b := _lab(sub, 28, felli, DIM)
	b.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	b.offset_left = 116
	b.offset_top = -190
	load_scr.add_child(b)
	var c := _lab(G.pick(Data.TIPS), 26, felli, Color(EMBER, .75))
	c.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	c.offset_left = 116
	c.offset_top = -110
	load_scr.add_child(c)

# ------------------------------------------------------------------ reading
func read(id: String) -> void:
	var L: Array = Data.L[id]
	get_tree().paused = true
	_open("read", .78)
	S.ui("paper")
	var f := fell
	if L[1].contains("crayon") or L[1].contains("purple"):
		f = crayon
	elif L[1].contains("your own hand") or L[1] == "Ellen":
		f = hand
	elif L[1].contains("R.E.") or L[1].contains("Hospital") or L[0].contains("bill"):
		f = typew
	var pn := PanelContainer.new()
	var sb := StyleBoxTexture.new()
	sb.texture = load("res://assets/tex/paper.jpg")
	sb.modulate_color = Color(.80, .74, .64)
	for s in 4:
		sb.set_content_margin(s, 74)
	pn.add_theme_stylebox_override("panel", sb)
	pn.set_anchors_preset(Control.PRESET_CENTER)
	pn.custom_minimum_size = Vector2(760, 420)
	pn.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pn.grow_vertical = Control.GROW_DIRECTION_BOTH
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	pn.add_child(v)
	var ink := Color(.10, .065, .045)
	var a := _lab(L[0], 42, fellsc, ink)
	var b := _lab(L[1], 24, felli, Color(ink, .7))
	var c := _lab(L[2], 31 if f != crayon else 44, f, ink)
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c.custom_minimum_size.x = 640
	for x in [a, b, c]:
		x.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
		v.add_child(x)
	menu.add_child(pn)
	var e := _btn("PUT IT BACK", func(): close_menu(), 30, null, HORIZONTAL_ALIGNMENT_CENTER)
	e.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	e.offset_top = -100
	e.offset_bottom = -50
	menu.add_child(e)
	e.grab_focus()
	if G.bot:
		await get_tree().create_timer(.2).timeout
		close_menu()

# ------------------------------------------------------------------ the Kit
var tab := "CRAFT"
func kit(tb := "") -> void:
	if tb:
		tab = tb
	get_tree().paused = true
	_open("kit", .86)
	S.ui("ui_open", -8)
	var bar := HBoxContainer.new()
	bar.position = Vector2(118, 66)
	bar.add_theme_constant_override("separation", 40)
	menu.add_child(bar)
	for n in ["CRAFT", "ARSENAL", "RESEARCH", "BESTIARY", "CODEX"]:
		var b := _btn(n, func(): kit(n), 36)
		if n == tab:
			b.add_theme_color_override("font_color", EMBER)
			b.add_theme_color_override("font_focus_color", EMBER)
		bar.add_child(b)
	var rs := HBoxContainer.new()
	rs.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	rs.offset_left = -760
	rs.offset_right = -110
	rs.offset_top = 76
	rs.alignment = BoxContainer.ALIGNMENT_END
	rs.add_theme_constant_override("separation", 26)
	menu.add_child(rs)
	for q in [["IRON", "iron"], ["BONE", "bone"], ["ICHOR", "ichor"], ["RELIQUARY", "relic"], ["INSIGHT", "insight"]]:
		var h := HBoxContainer.new()
		h.add_child(_lab(q[0] + " ", 18, barlowm, DIM))
		h.add_child(_lab(str(G.run[q[1]]), 28, barlowb, BONE))
		rs.add_child(h)
	var ln := ColorRect.new()
	ln.color = Color(.5, .4, .3, .35)
	ln.position = Vector2(118, 132)
	ln.size = Vector2(1684, 1)
	menu.add_child(ln)
	var hint := _lab("%s to close" % G.key("kit"), 20, barlow, Color(DIM, .7))
	hint.position = Vector2(120, 1016)
	menu.add_child(hint)
	call("_tab_" + tab.to_lower())
func _cost(c: Dictionary) -> String:
	var o := []
	for k in [["iron", "Iron"], ["bone", "Bone"], ["ichor", "Ichor"], ["relic", "Reliquary"], ["insight", "Insight"]]:
		if int(c.get(k[0], 0)) > 0:
			o.append("%d %s" % [c[k[0]], k[1]])
	return "   ".join(o)
func _tab_craft() -> void:
	var v := _col(menu, 124, 180, 10)
	var i := 0
	for r in Data.CRAFT:
		if r.need and not (r.need in G.run.weapons):
			continue
		var have := ""
		var full := false
		if r.id.begins_with("am_"):
			var w: String = r.need
			have = "%d / %d" % [int(G.run.ammo.get(w, 0)), G.ammo_max(w)]
			full = int(G.run.ammo.get(w, 0)) >= G.ammo_max(w)
		elif r.id == "tallow":
			have = "%d%%" % int(G.run.tallow)
			full = G.run.tallow > 98
		else:
			have = str(G.run[r.id])
			full = G.run[r.id] >= 5
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 30)
		var b := _btn("%s  x%d" % [r.name, r.n], func(): _craft(r), 32, fell)
		b.custom_minimum_size.x = 430
		b.disabled = full or not G.can_pay(r)
		h.add_child(b)
		var a := _lab(have, 25, barlowm, DIM)
		a.custom_minimum_size.x = 130
		h.add_child(a)
		var cc := _lab(_cost(r), 25, barlow, EMBER if G.can_pay(r) else BLOODC)
		cc.custom_minimum_size.x = 330
		h.add_child(cc)
		if r.has("desc"):
			h.add_child(_lab(r.desc, 23, felli, DIM))
		v.add_child(h)
		i += 1
	var tip := _lab("Everything here was somebody. Waste nothing.", 26, felli, Color(DIM, .7))
	tip.position = Vector2(124, 960)
	menu.add_child(tip)
	_focus_first(v)
func _craft(r: Dictionary) -> void:
	if not G.can_pay(r):
		return
	G.pay({iron = r.iron, bone = r.bone, ichor = r.ichor})
	S.ui("craft")
	if r.id.begins_with("am_"):
		G.give_ammo(r.need, r.n)
	elif r.id == "tallow":
		G.run.tallow = 100.0
	else:
		G.give(r.id, 1)
	kit("CRAFT")
func _tab_arsenal() -> void:
	var v := _col(menu, 124, 170, 8)
	var hub: bool = G.level and G.level.get("is_hub") == true
	for w in Data.ORDER:
		if not (w in G.run.weapons):
			v.add_child(_lab("...", 30, fell, Color(DIM, .4)))
			continue
		var W: Dictionary = Data.W[w]
		var f := G.forged(w)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 26)
		var n := _lab(W.hell if f else W.name, 33, fellsc, EMBER if f else BONE)
		n.custom_minimum_size.x = 380
		h.add_child(n)
		var d := _lab(W.hdesc if f else W.desc, 24, felli, DIM)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(760, 66)
		h.add_child(d)
		if not f:
			if hub:
				var b := _btn("REFORGE", func(): _forge(w), 30)
				b.disabled = not G.can_pay(W.cost)
				h.add_child(b)
			h.add_child(_lab(_cost(W.cost), 23, barlow, EMBER if G.can_pay(W.cost) else BLOODC))
		v.add_child(h)
	if not hub:
		var tip := _lab("Maud's forge, in the Lamp Room, can make these worse.", 26, felli, Color(DIM, .7))
		tip.position = Vector2(124, 960)
		menu.add_child(tip)
	_focus_first(v)
func _forge(w: String) -> void:
	if G.can_pay(Data.W[w].cost):
		G.pay(Data.W[w].cost)
		G.run.forged.append(w)
		S.ui("forge", 0)
		G.player.arsenal.equip(w, true)
		G.save_run()
		if G.level.has_method("on_forge"):
			G.level.on_forge(w)
	kit("ARSENAL")
func _tab_research() -> void:
	var can: bool = G.level and G.level.get("is_hub") == true
	var cv := Control.new()
	cv.position = Vector2(0, 0)
	cv.set_anchors_preset(Control.PRESET_FULL_RECT)
	cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(cv)
	var pos := {}
	var info := _lab("", 27, fell, BONE)
	var infb := _lab("", 24, felli, DIM)
	info.position = Vector2(124, 905)
	infb.position = Vector2(124, 945)
	menu.add_child(info)
	menu.add_child(infb)
	var lay := [Vector2(0, 0), Vector2(-95, 105), Vector2(95, 105), Vector2(-150, 225), Vector2(60, 235), Vector2(175, 215), Vector2(-90, 350), Vector2(20, 480)]
	for b in 3:
		var hx := 440.0 + b * 520.0
		var hl := _lab(Data.BRANCH[b], 40, fellsc, [Color(.86, .30, .24), Color(.78, .74, .68), Color(.56, .52, .82)][b])
		hl.position = Vector2(hx - 60, 160)
		menu.add_child(hl)
		for i in 8:
			var id: String = "fid"[b] + str(i + 1)
			var N: Dictionary = Data.R[id]
			pos[id] = Vector2(hx, 262) + lay[i]
			var own := G.has(id)
			var ok: bool = not N.has("pre") or G.has(N.pre)
			var bt := _btn("", func(): _learn(id), 10)
			bt.position = pos[id] - Vector2(26, 26)
			bt.size = Vector2(52, 52)
			menu.add_child(bt)
			var sh := func():
				info.text = N.name + ("   (known)" if own else "   %d Insight" % N.cost)
				infb.text = N.desc if ok or own else "Learn what comes before it."
			bt.focus_entered.connect(sh)
			bt.mouse_entered.connect(sh)
			if b == 0 and i == 0:
				bt.call_deferred("grab_focus")
	cv.draw.connect(func():
		for id in Data.R:
			var N: Dictionary = Data.R[id]; var own := G.has(id); var col: Color = [Color(.86, .22, .16), Color(.85, .78, .66), Color(.55, .50, .95)][N.br]
			if N.has("pre"): cv.draw_line(pos[N.pre], pos[id], Color(col, .8 if own else .18), 2.0, true)
		for id in Data.R:
			var N: Dictionary = Data.R[id]; var own := G.has(id); var ok: bool = not N.has("pre") or G.has(N.pre); var col: Color = [Color(.86, .22, .16), Color(.85, .78, .66), Color(.55, .50, .95)][N.br]
			cv.draw_circle(pos[id], 21, Color(.02, .02, .02)); cv.draw_arc(pos[id], 21, 0, TAU, 40, Color(col, 1.0 if own else (.6 if ok else .2)), 2.5 if own else 1.5, true)
			if own: cv.draw_circle(pos[id], 13, col); cv.draw_circle(pos[id], 26, Color(col, .12))
			elif ok and G.run.insight >= N.cost: cv.draw_arc(pos[id], 14 + sin(t * 3) * 2, 0, TAU, 30, Color(EMBER, .7), 1.5, true)
			var fw := fell.get_string_size(N.name, 0, -1, 20).x; cv.draw_string(fell, pos[id] + Vector2(-fw / 2, 46), N.name, 0, -1, 20, Color(BONE if own else DIM, 1.0 if ok else .4)))
	if not can:
		var tip := _lab("Research is written at the lectern in the Lamp Room.", 26, felli, Color(DIM, .7))
		tip.position = Vector2(1180, 945)
		menu.add_child(tip)
func _learn(id: String) -> void:
	var N: Dictionary = Data.R[id]
	if G.has(id) or (N.has("pre") and not G.has(N.pre)) or G.run.insight < N.cost:
		S.ui("ui_deny")
		return
	if not (G.level and G.level.get("is_hub") == true):
		S.ui("ui_deny")
		return
	G.run.insight -= N.cost
	G.run.research.append(id)
	S.ui("research")
	if id in ["f1", "f8"]:
		G.run.hp = G.max_hp()
	G.save_run()
	kit("RESEARCH")
func _tab_bestiary() -> void:
	var v := _col(menu, 124, 170, 3)
	var box := _col(menu, 640, 180, 14)
	var a := _lab("", 52, fellsc)
	var st := _lab("", 23, barlowm, EMBER)
	var tx := _lab("", 30, fell, BONE)
	tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tx.custom_minimum_size.x = 980
	var wk := _lab("", 27, felli, EMBER)
	for x in [a, st, tx, wk]:
		box.add_child(x)
	for k in Data.B:
		var kn := G.knows(k)
		var B: Dictionary = Data.B[k]
		var b := _btn(B.name if kn else "unknown", func(): pass, 29, fell)
		b.disabled = kn == 0
		v.add_child(b)
		var sh := func():
			a.text = B.name
			st.text = "KILLED %d      STUDIED %d%%" % [int(G.run.kills.get(k, 0)), int(100 * G.run.study.get(k, 0.0))]
			tx.text = B.text if kn == 2 else B.text.substr(0, 90) + "...\n\nHold the lantern on it, or cut enough of them open."
			wk.text = "Weakness: " + B.weak if kn == 2 else ""
		b.focus_entered.connect(sh)
		b.mouse_entered.connect(func(): if kn: sh.call())
	_focus_first(v)
func _tab_codex() -> void:
	var s := ScrollContainer.new()
	s.position = Vector2(124, 165)
	s.size = Vector2(620, 820)
	menu.add_child(s)
	var v := VBoxContainer.new()
	s.add_child(v)
	var box := _col(menu, 800, 180, 12)
	var a := _lab("", 44, fellsc)
	var b2 := _lab("", 24, felli, DIM)
	var c := _lab("", 30, fell)
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c.custom_minimum_size.x = 900
	for x in [a, b2, c]:
		box.add_child(x)
	v.add_child(_lab("%d of %d pages.   %d of 21 of her things." % [G.run.lore.size(), Data.L.size(), G.run.toys.size()], 22, barlowm, EMBER))
	for id in Data.L:
		if id in G.run.lore:
			var L: Array = Data.L[id]
			var b := _btn(L[0], func(): pass, 28, fell)
			v.add_child(b)
			var sh := func():
				a.text = L[0]
				b2.text = L[1]
				c.text = L[2]
			b.focus_entered.connect(sh)
	if G.run.toys.size():
		v.add_child(_lab("\nNELL'S THINGS", 22, barlowm, EMBER))
		for i in G.run.toys:
			v.add_child(_lab(Data.TOYS[i], 26, felli, DIM))
	_focus_first(v)
func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("kit") and menu_kind == "kit":
		close_menu()
		get_viewport().set_input_as_handled()
	elif e.is_action_pressed("pause") or (e.is_action_pressed("ui_cancel") and menu_kind in ["kit", "read"]):
		if menu_kind in ["pause", "kit", "read"]:
			close_menu()
			get_viewport().set_input_as_handled()
		elif menu_kind == "" and is_instance_valid(G.player) and not G.player.dead and not load_scr:
			pause_menu()
			get_viewport().set_input_as_handled()
	elif e.is_action_pressed("use") and menu_kind == "read":
		close_menu()
		get_viewport().set_input_as_handled()
