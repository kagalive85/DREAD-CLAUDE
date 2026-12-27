extends Node
## Automated player for smoke tests: walks each level's route, uses what it is told to use, shoots what it sees.
var move := Vector2.ZERO; var keys := {}; var pl: CharacterBody3D; var ri := 0; var path := PackedVector3Array(); var pi := 0; var rp := 0.0; var stuck := 0.0; var lp := Vector3.ZERO; var t := 0.0; var wait := 0.0; var log_t := 0.0; var total := 0.0; var tgt: Enemy; var tk := 0.0; var fails := 0; var bd := 34.0
func _ready() -> void:
	pl = get_parent()
	pl.god = G.args.has("god") or not (G.args.has("mortal") or G.args.has("bal"))
	process_mode = Node.PROCESS_MODE_PAUSABLE
	Engine.time_scale = 1.0
func held(a: String) -> bool:
	return keys.get(a, false)
func release(a: String) -> void:
	keys[a] = false
func tap(a: String) -> bool:
	var v: bool = keys.get("tap_" + a, false)
	keys["tap_" + a] = false
	return v
func face(p: Vector3, d: float, k := 14.0) -> float:
	var v = p - pl.eye()
	var ty := atan2(-v.x, -v.z)
	var tp := atan2(v.y, Vector2(v.x, v.z).length())
	pl.yaw = lerp_angle(pl.yaw, ty, 1 - exp(-k * d))
	pl.pitch = lerpf(pl.pitch, tp, 1 - exp(-k * d))
	return pl.fwd().dot(v.normalized())
func _physics_process(d: float) -> void:
	if not G.level or G.level.done or pl.dead:
		move = Vector2.ZERO
		return
	t += d
	total += d
	move = Vector2.ZERO
	keys.fire = false
	keys.lantern = false
	keys.use = true
	keys.jump = pl.swim and (pl.under > .4 or pl.air < .5)
	if G.cinematic or pl.locked:
		return
	if not G.args.has("bal"):
		G.run.hp = maxf(G.run.hp, 60)
	G.run.tallow = 100
	for w in G.run.weapons:
		G.run.ammo[w] = maxi(int(G.run.ammo.get(w, 0)), int(Data.W[w].mag) * 2)
	tk -= d
	if tk < 0:
		tk = .2
		tgt = null
		bd = 34.0
		for e in get_tree().get_nodes_in_group("enemy"):
			if not e.dormant and not e.dead:
				var L: float = e.center().distance_to(pl.eye())
				if L < bd and G.sees(pl.eye(), e.center()):
					bd = L
					tgt = e
	if is_instance_valid(tgt) and not tgt.dead:
		if tgt is Foes.Shade or tgt.def.get("lamp", false):
			pl.lamp_on = true
			keys.lantern = true
		var a := face(tgt.head_pos() if tgt.def.get("h", 1.8) < 2.2 else tgt.center(), d, 16)
		if a > .985:
			keys.fire = fmod(t, .24) < .16
			if tgt.hp > 0 and G.args.has("fast"):
				tgt.hit(40.0 * d * 6, {pos = tgt.center(), dir = pl.fwd(), kind = "caul", quiet = true, force = .2})
		if pl.arsenal.cur != "" and int(G.run.clip.get(pl.arsenal.cur, 0)) == 0:
			pl.arsenal.start_reload()
		if bd < 5:
			move = Vector2(sin(t) * .6, 1)
		if (G.level.fights.size() or bd < 12) and pl.under < .4:
			return
	log_t += d
	if log_t > 12:
		log_t = 0
		print("  bot %s step %d/%d at %s t=%.0f en=%d fps=%d" % [G.level.id, ri, G.level.route.size(), pl.global_position.round(), total, get_tree().get_nodes_in_group("enemy").size(), Engine.get_frames_per_second()], " ", G.level.fights.keys(), " ", get_tree().get_nodes_in_group("enemy").slice(0, 2).map(func(e): return [e.kind, e.global_position.round(), e.state, int(e.hp)]))
	if ri >= G.level.route.size():
		return
	var r = G.level.route[ri]
	if r is Callable:
		if r.call():
			_nxt()
			return
		var nb = null
		for e in get_tree().get_nodes_in_group("enemy"):
			if not e.dormant and not e.dead and (nb == null or e.global_position.distance_to(pl.global_position) < nb.global_position.distance_to(pl.global_position)):
				nb = e
		if G.level.fights.is_empty() or nb == null:
			return
		r = [nb.global_position, "hunt"]
	var p: Vector3 = r if r is Vector3 else r[0]
	var mode: String = "" if r is Vector3 else r[1]
	var flat := Vector2(p.x - pl.global_position.x, p.z - pl.global_position.z).length()
	if mode == "use" and pl.eye().distance_to(p) < 2.6:
		face(p, d, 20)
		if not pl.use_target.is_empty():
			pl.use()
			_nxt()
			return
		wait += d
		if wait > 4:
			print("  bot: nothing to use at ", p)
			fails += 1
			_nxt()
		return
	if mode == "burn" and pl.eye().distance_to(p) < 5:
		face(p, d, 20)
		pl.lamp_on = true
		keys.lantern = true
		wait += d
		if wait > 3.5:
			_nxt()
		return
	if mode == "tele":
		pl.place(p, 0)
		_nxt()
		return
	if mode == "" and flat < 1.0 and absf(p.y - pl.global_position.y) < 2.2:
		_nxt()
		return
	if pl.swim:
		face(p + Vector3.UP * .4, d, 8)
		move = Vector2(0, -1)
		keys.sprint = true
	else:
		rp -= d
		if rp < 0:
			rp = .5
			path = NavigationServer3D.map_get_path(G.level.nav_map, pl.global_position, p, true)
			pi = 1
		while pi < path.size() - 1 and Vector2(path[pi].x - pl.global_position.x, path[pi].z - pl.global_position.z).length() < .5:
			pi += 1
		var q: Vector3 = path[pi] if pi < path.size() else p
		if pi >= path.size() - 1 and Vector2(q.x - pl.global_position.x, q.z - pl.global_position.z).length() < .4:
			q = p
		face(q + Vector3.UP * 1.6, d, 10)
		move = Vector2(0, -1)
		keys.sprint = true
	stuck += d
	if pl.global_position.distance_to(lp) > .6:
		lp = pl.global_position
		stuck = 0
	for x in G.level.doors:
		if not x.is_open and not x.sealed and not x.locked and x.it.on and x.global_position.distance_to(pl.global_position) < 2.6:
			x._use()
	if stuck > 1.2 and fmod(stuck, 1.0) < .1:
		keys.jump = true
	if stuck > 7:
		print("  bot STUCK %s step %d want %s at %s (door locked near: %s) - teleporting" % [G.level.id, ri, p, pl.global_position, G.level.doors.filter(func(x): return not x.is_open and x.global_position.distance_to(pl.global_position) < 5).size()])
		fails += 1
		stuck = 0
		pl.place(p + Vector3.UP * .2, 0)
		if mode in ["", "hunt"] and not G.level.route[ri] is Callable:
			_nxt()
func _nxt() -> void:
	ri += 1
	wait = 0
	stuck = 0
	rp = 0
	if ri >= G.level.route.size():
		print("  bot: route done in %s, %d problems, %.0f s" % [G.level.id, fails, total])
