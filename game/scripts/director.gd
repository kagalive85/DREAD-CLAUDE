extends Node
## The part of the game that is watching you back. Paces ambience, false alarms and the things at the edge of the lamp.
var L: Level; var amb := []; var amb_t := 6.0; var wh_t := 40.0; var ev_t := 55.0; var calm := 0.0; var quiet := false; var last := ""; var ghost: Node3D; var ghost_t := 0.0
func _process(d: float) -> void:
	if not G.player or G.player.dead or G.cinematic or quiet:
		return
	var fightn: bool = L.tens >= 2
	calm = 0.0 if fightn else calm + d
	amb_t -= d
	if amb_t < 0 and amb.size():
		amb_t = randf_range(5, 15)
		var a := randf() * TAU
		S.at(amb.pick_random(), G.player.eye() + Vector3(cos(a), randf_range(-.1, .5), sin(a)) * randf_range(9, 20), randf_range(-12, -3), 40, .15)
	wh_t -= d * (.3 + G.dread01() * 2.2)
	if wh_t < 0 and not fightn:
		wh_t = randf_range(30, 70)
		S.whisper()
		if G.dread01() > .5:
			UI.unreal = maxf(UI.unreal, .3)
	if ghost:
		_ghost(d)
	if L.is_hub or fightn or calm < 12 or not G.settings.scares:
		return
	ev_t -= d * (.7 + G.dread01())
	if ev_t < 0:
		ev_t = randf_range(38, 85)
		event()
func event() -> void:
	var o := ["steps", "gutter", "knock", "figure", "breath", "door", "figure"]
	o.erase(last)
	var k: String = o.pick_random()
	last = k
	var P: Vector3 = G.player.global_position
	var back: Vector3 = -G.player.fwd()
	back.y = 0
	back = back.normalized()
	match k:
		"steps":
			for i in randi_range(4, 7):
				S.at("step_wet", P + back * (7.0 - i * .8), -5, 20)
				await get_tree().create_timer(.52).timeout
		"gutter":
			L.lamp_gutter = 1.6
			S.at("draught", G.player.eye() + back * 2, 0, 14)
			G.add_dread(4)
		"knock":
			L.knock3(P + back * 14 + Vector3.UP, 0)
		"breath":
			S.at("breath_close", G.player.eye() + back * .7, -3, 6)
		"door":
			S.at("door_slam", P + back * 22, 0, 60)
		"figure":
			figure()
## somebody standing at the end of the light who was never there
func figure() -> void:
	if ghost:
		return
	var f: Vector3 = G.player.fwd()
	f.y = 0
	f = f.normalized().rotated(Vector3.UP, randf_range(-.5, .5))
	var p: Vector3 = L.navp(G.player.global_position + f * randf_range(13, 20))
	if p.distance_to(G.player.global_position) < 9 or absf(p.y - G.player.global_position.y) > 3 or not G.sees(G.player.eye(), p + Vector3.UP * 1.6):
		return
	var r = Enemy.load_rig("shade")
	ghost = r.root
	L.add_child(ghost)
	ghost.global_position = p
	ghost.look_at(Vector3(G.player.global_position.x, p.y, G.player.global_position.z), Vector3.UP, true)
	r.ap.play("tired-hunched" if randf() < .5 else "levitate-idle")
	r.mesh.set_instance_shader_parameter("umbral", .0)
	r.mat.set_shader_parameter("tint", Color(.02, .02, .025))
	ghost.set_meta("m", r.mesh)
	ghost_t = 0
func _ghost(d: float) -> void:
	if not is_instance_valid(ghost):
		ghost = null
		return
	ghost_t += d
	var c := ghost.global_position + Vector3.UP * 1.4
	var L2 := c.distance_to(G.player.eye())
	if ghost.has_meta("go") or L2 < 7 or G.player.lit(c) > .55 or ghost_t > 9:
		if not ghost.has_meta("go"):
			ghost.set_meta("go", 1)
			S.at("shade_vanish", c, -4, 30)
			G.add_dread(5)
			var m: MeshInstance3D = ghost.get_meta("m")
			var g := ghost
			ghost = null
			var tw := g.create_tween()
			tw.tween_method(func(v): m.set_instance_shader_parameter("dissolve", v), 0.0, 1.05, .35)
			tw.tween_callback(g.queue_free)
