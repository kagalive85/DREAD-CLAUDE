extends Level
## Development room: one of everything.
func build() -> void:
	if G.args.has("pose"):
		_posebed()
		return
	air({dens = .035, amb = Color(.10, .12, .15), ambe = .5})
	starts[""] = [Vector3(0, .1, 9), 0.0]
	room({x = 0, z = 0, w = 16, d = 22, h = 8, bays = [3, 4], cols = "cluster", n = [[0, 2.4, 3.6]], e = [[-3, 1.6, 2.6], [5, 1.4, 4, {y = 2.4}]], wall = G.args.get("wall", "stone"), floor = G.args.get("floor", "flag")})
	room({x = 0, z = -17, w = 10, d = 12, h = 7, wall = "bonewall", floor = "dirt", skip = "s", bays = [2, 2]})
	for q in [Vector3(-6, 0, 4), Vector3(6, 0, -8), Vector3(-6, 0, -6), Vector3(3, 0, -20)]:
		candles(q, 14, .6)
	torch(Vector3(-7.6, 2.6, 0), 90)
	torch(Vector3(7.6, 2.6, 0), -90)
	brazier(Vector3(-3.5, 0, -14), "soul")
	water(-8, 6, -3, 11, .3, "dread")
	shrine("a", Vector3(6.6, 0, 7), -90)
	door(Vector3(0, 0, -11), 0, "castle")
	spot(Vector3(5, 7, 5), Vector3(0, 0, 0), Color(.6, .8, 1), 8, 20, 22)
	prop("gothic_statue", Vector3(-6.5, 0, -2), 90)
	prop("dining_table", Vector3(2, 0, 2), 10)
	prop("treasure_chest", Vector3(4.5, 0, 0), -30)
	note("ab_rule", Vector3(2, .9, 2))
	pick("gun:shotgun", Vector3(-2, 1, 4))
	pick("ichor", Vector3(-1, .05, 5))
	toy(4, Vector3(1.4, .9, 2))
	skulls(Vector3(3, 0, -15), 30, 1.2, .2)
	ossuary(Vector3(-4, 1, -22.5), Vector3(4, 1, -22.5), 5, 0)
	dust(Vector3(0, 2, 0), Vector3(14, 5, 18))
	route = [Vector3(0, 0, 0), Vector3(0, 0, -10), Vector3(0, 0, -20)]
func begin(_c: String) -> void:
	if G.args.has("pose"):
		return
	var k: String = G.args.get("foe", "drowned")
	var n := int(G.args.get("n", "1"))
	for i in n:
		var e := spawn(k, Vector3((i - (n - 1) * .5) * 1.8, 0, float(G.args.get("dist", "4.5"))), {ry = 180, alert = G.args.has("alert")})
		e.set_physics_process(not G.args.has("freeze"))
		if G.args.has("freeze") and e.ap:
			e.anim(G.args.get("anim", e.def.get("idle", "")), 0)
	G.player.lamp_on = G.args.has("lamp")
	if G.args.has("kill"):
		await G.wait(.5)
		for e in get_tree().get_nodes_in_group("enemy"):
			e.hit(9999, {pos = e.center(), dir = Vector3(0, 0, -1), part = "head", force = 9.0, kind = G.args.kill})
	if G.args.has("fire"):
		await G.wait(.4)
		G.player.arsenal.fire()
	if G.args.has("stat"):
		while true:
			await G.wait(2.0)
			for e in get_tree().get_nodes_in_group("enemy"):
				print("STAT %.1f %s hp %.0f st %s al %.1f pos %s anim %s | player %.0f dread %.0f" % [G.t, e.kind, e.hp, e.state, e.alert, e.global_position.snapped(Vector3.ONE * .1), e.ap.current_animation if e.ap else "", G.run.hp, G.run.dread])

# ------------------------------------------------------------------ a plain bright room for posing hands and guns:  pose=pistol,shotgun:ads,pistol:rel.4,...
func _posebed() -> void:
	air({dens = .0, amb = Color(.5, .52, .56), ambe = 1.0})
	starts[""] = [Vector3(0, .1, 3), 0.0]
	room({x = 0, z = 0, w = 8, d = 9, h = 4, ceil = "flat", bays = [1, 1], wall = "stone", floor = "flag"})
	light(Vector3(-1.5, 2.6, 2.0), Color(1, .92, .8), 5, 9)
	light(Vector3(2.0, 2.2, 3.4), Color(.7, .82, 1), 3, 9)
	light(Vector3(0, 2, -2), Color(1, .9, .8), 3, 9)
func live(_d: float) -> void:
	if not G.args.has("pose") or G.main.busy:
		return
	var a: PackedStringArray = String(G.args.shot).split(",")
	var ps: PackedStringArray = String(G.args.pose).split(",")
	var k := 0
	while k < a.size() - 1 and int(a[k]) < G.main.shot_n:
		k += 1
	var q := ps[mini(k, ps.size() - 1)].split(":")
	var ar = G.player.arsenal
	G.player.lamp_on = "lamp" in q
	if ar.cur != q[0]:
		ar.nextw = q[0]
		ar._swap()
	ar.up = 1
	ar.rel = -1.0
	ar.melee_t = -1.0
	ar.cast_t = -1.0
	ar.bomb_t = -1.0
	ar.ads = 0.0
	ar.lan_v = 1.0 if "lamp" in q else 0.0
	for x in q:
		if x == "ads":
			ar.ads = 1.0
		for m in [["rel", "rel"], ["mel", "melee_t"], ["cast", "cast_t"], ["bomb", "bomb_t"], ["reach", "reach_t"], ["dip", "dip_t"]]:
			if x.begins_with(m[0]):
				ar.set(m[1], float(x.substr(m[0].length())))
