class_name Door
extends Node3D
## Doors that open, lock, seal with red wax, and sometimes knock.
var L: Level; var key := ""; var kind := "castle"; var leaves := []; var is_open := false; var locked := false; var sealed := false; var o := {}; var it := {}; var seal_l: OmniLight3D; var seal_m := []; var w := 2.0; var h := 2.9
func make(k: String, op := {}) -> void:
	kind = k
	o = op
	w = op.get("w", 1.9 if k in ["castle", "gate"] else 1.0)
	h = op.get("h", 2.8 if k in ["castle", "gate"] else 2.1)
	locked = op.get("locked", false)
	var m: String = op.get("mat", "oak")
	match k:
		"castle", "church":
			for s in [-1.0, 1.0]:
				_leaf(s, _castle.bind(m))
		"gate":
			for s in [-1.0, 1.0]:
				_leaf(s, _gate)
		"house":
			_leaf(-1.0, _house.bind(m), 1.0)
		"slab":
			_leaf(0.0, _slab.bind(o.get("mat", "ashlar")))
	it = L.use(self, func(): return ("Locked" if not o.has("why") else o.why) if locked else o.get("text", "Open"), _use, {off = Vector3(0, 1.1, 0), once = false, r = o.get("r", 2.4)})
	it.on = o.get("manual", true)
	if L.has(key) or o.get("open", false):
		open(true)
func _leaf(s: float, f: Callable, full := .5) -> void:
	var p := Node3D.new()
	add_child(p)
	p.position = Vector3(s * w * .5 if s != 0 else 0.0, 0, 0)
	if s > 0:
		p.scale.x = -1
	var k := Kit.new(p)
	k.nav = false
	k.solid = false
	f.call(k)
	k.commit(p)
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	var c := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	var lw := w if s == 0 or full > .9 else w * .5
	bx.size = Vector3(lw, h, .16 if kind != "slab" else .4)
	c.shape = bx
	b.add_child(c)
	add_child(b)
	b.position = Vector3(p.position.x + (0.0 if s == 0 else -s * lw * .5), h * .5, 0)
	leaves.append([p, b, s])
func _use() -> void:
	if sealed:
		S.at("door_locked", global_position, 0)
		return
	if locked:
		S.at("door_locked", global_position, 0)
		if o.has("on_locked"):
			o.on_locked.call()
		return
	open()
func unlock() -> void:
	locked = false
func open(now := false) -> void:
	if is_open:
		return
	is_open = true
	it.on = false
	if not now:
		S.at({castle = "door_heavy", church = "door_heavy", gate = "gate_open", house = "door_creak", slab = "stone_grind"}.get(kind, "door_heavy"), global_position + Vector3.UP, 2, 40)
	if o.get("keep", true):
		L.mark(key)
	var tm: float = o.get("time", 1.7 if kind != "house" else .9)
	var away := 1.0
	if G.player and not now:
		away = 1.0 if (global_transform.affine_inverse() * G.player.global_position).z > 0 else -1.0
	for q in leaves:
		var p: Node3D = q[0]
		var b: StaticBody3D = q[1]
		if now:
			b.collision_layer = 0
		else:
			get_tree().create_timer(tm * .35, false).timeout.connect(func(): if is_open and is_instance_valid(b): b.collision_layer = 0)
		if kind == "slab":
			if now:
				p.position.y = h + .1
			else:
				create_tween().tween_property(p, "position:y", h + .1, 2.6).set_trans(Tween.TRANS_SINE)
		else:
			var a: float = (1.75 if kind != "house" else 1.6) * away * (-1.0 if q[2] > 0 else 1.0)
			if now:
				p.rotation.y = a
			else:
				create_tween().tween_property(p, "rotation:y", a, tm).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if o.has("on_open") and not now:
		o.on_open.call()
func shut(slam := true) -> void:
	is_open = false
	it.on = o.get("manual", true)
	for q in leaves:
		q[1].collision_layer = 1
		var tw := create_tween()
		if kind == "slab":
			tw.tween_property(q[0], "position:y", 0.0, .5).set_ease(Tween.EASE_IN)
		else:
			tw.tween_property(q[0], "rotation:y", 0.0, .22 if slam else 1.2).set_ease(Tween.EASE_IN)
	if slam:
		S.at("door_slam", global_position + Vector3.UP, 4, 60)
		if G.player and G.player.global_position.distance_to(global_position) < 14:
			G.player.shake(.15)
## encounter seal: burning script across the arch until everyone is dead
func seal(on: bool) -> void:
	sealed = on
	if on and is_open:
		shut()
	it.on = not on and not is_open and o.get("manual", true)
	if on:
		seal_l = L.light(global_position + Vector3.UP * h * .5, Color(1, .10, .04), 2.2, 6, {flick = .2})
		for sg in [.22, -.22]:
			var m := MeshInstance3D.new()
			var q := QuadMesh.new()
			q.size = Vector2(w * .9, w * .9)
			m.mesh = q
			var mt := Fx.pmat("ring", true, false, false, .0).duplicate()
			mt.albedo_color = Color(4, .35, .1, .8)
			mt.cull_mode = BaseMaterial3D.CULL_DISABLED
			m.material_override = mt
			m.position = Vector3(0, h * .5, sg)
			add_child(m)
			seal_m.append(m)
		S.at("seal_on", global_position, 0, 40)
	else:
		if is_instance_valid(seal_l):
			seal_l.queue_free()
		for m in seal_m:
			if is_instance_valid(m):
				m.queue_free()
		seal_m.clear()
		S.at("seal_off", global_position, 0, 40)
		if o.get("after", true):
			open()

# ------------------------------------------------------------------ joinery
func _castle(q: Kit, m: String) -> void:
	var lw := w * .5
	for i in 4:
		q.box(Vector3(lw * (i + .5) / 4, h * .5, 0), Vector3(lw / 4 - .008, h, .10), m, .012)
	for y in [.18, .5, .82]:
		for z in [.065, -.065]:
			q.box(Vector3(lw * .5, h * y, z), Vector3(lw * .96, .10, .03), "iron", .01)
			for x in 4:
				q.lathe(Vector3(lw * (.14 + x * .24), h * y - .02, z), [Vector2(0, -.03), Vector2(.026, -.015), Vector2(.026, .015), Vector2(0, .03)], 6, "iron")
	for z in [.10, -.10]:
		q.lathe(Vector3(lw - .14, h * .42, z), [Vector2(.05, -.02), Vector2(.07, 0), Vector2(.05, .02)], 10, "iron")
func _gate(q: Kit) -> void:
	var lw := w * .5
	for i in 6:
		q.box(Vector3(lw * (i + .5) / 6, h * .5, 0), Vector3(.03, h, .03), "iron", .004)
		q.lathe(Vector3(lw * (i + .5) / 6, h, 0), [Vector2(.035, 0), Vector2(.02, .05), Vector2(0, .16)], 6, "iron")
	for y in [.06, .5, .94]:
		q.box(Vector3(lw * .5, h * y, 0), Vector3(lw, .06, .05), "iron", .01)
func _house(q: Kit, m: String) -> void:
	q.box(Vector3(w * .5, h * .5, 0), Vector3(w - .02, h, .05), m, .006)
	for y in [[.30, .42], [.76, .36]]:
		for z in [.028, -.028]:
			for x in [.29, .71]:
				q.box(Vector3(w * x, h * y[0], z), Vector3(w * .32, h * y[1], .012), m, .012)
	for z in [.05, -.05]:
		q.lathe(Vector3(w - .09, 1.0, z), [Vector2(0, -.035), Vector2(.03, -.02), Vector2(.03, .02), Vector2(0, .035)], 10, "gold")
func _slab(q: Kit, m: String) -> void:
	q.box(Vector3(0, h * .5, 0), Vector3(w, h, .35), m, .03)
	for i in 5:
		q.box(Vector3((i - 2) * w * .19, h * .5, .18), Vector3(w * .10, h * .8, .06), m, .02)
