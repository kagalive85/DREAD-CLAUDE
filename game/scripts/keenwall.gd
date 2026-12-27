extends Node3D
## Cracked masonry: the Keening, or enough powder, brings it down.
signal done
var w := 2.0; var h := 2.4; var hp := 160.0; var over := false; var mat := "rock"
func make(ww: float, hh: float, m: String) -> void:
	w = ww
	h = hh
	mat = m
	add_to_group("keenwall")
	add_to_group("breakable")
	add_to_group("smash")
	set_meta("c", Vector3.UP * h * .5)
	set_meta("r", w * .5)
	var k := Kit.new(self)
	k.nav = false
	var ns := FastNoiseLite.new()
	ns.frequency = .9
	var nx := maxi(int(w / .5), 2)
	var ny := maxi(int(h / .5), 2)
	for i in nx:
		for j in ny:
			var s := Vector3(w / nx, h / ny, .5 + ns.get_noise_2d(i * 3.1, j * 2.3) * .25)
			k.box(Vector3(-w * .5 + (i + .5) * w / nx, (j + .5) * h / ny, ns.get_noise_2d(j * 2.0, i * 3.0) * .12), s * Vector3(.97, .97, 1), m, .04)
	k.commit(self)
	var g := OmniLight3D.new()
	g.light_color = Color(.5, .7, 1)
	g.light_energy = .35
	g.omni_range = 3
	g.position = Vector3(0, h * .5, .6)
	add_child(g)
func hit(d: float, i := {}) -> int:
	hp -= d * (3.0 if i.get("kind", "") == "blast" else .15)
	if hp <= 0:
		shatter()
	return 0
func shatter() -> void:
	if over:
		return
	over = true
	var c := global_position + Vector3.UP * h * .5
	S.at("wall_break", c, 5, 70)
	Fx.burst("dust", c, global_basis.z, 1, 3)
	Fx.burst("dust", c, -global_basis.z, 1, 3)
	Fx.burst("chips", c, global_basis.z, 1, 2)
	G.player.shake(.5)
	for i in 14:
		var b := RigidBody3D.new()
		b.collision_layer = 32
		b.collision_mask = 1
		var s := randf_range(.12, .34)
		var m := MeshInstance3D.new()
		var bx := BoxMesh.new()
		bx.size = Vector3(s, s * randf_range(.6, 1), s * randf_range(.6, 1.2))
		m.mesh = bx
		m.material_override = M.arch(mat)
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = bx.size
		cs.shape = sh
		b.add_child(m)
		b.add_child(cs)
		G.level.add_child(b)
		b.global_position = global_position + global_basis * Vector3(randf_range(-.5, .5) * w, randf() * h, 0)
		b.linear_velocity = G.rv(2.5) + (global_position - G.player.global_position).normalized() * 3
		b.angular_velocity = G.rv(5)
	done.emit()
	UI.note("SECRET", "Something behind the stone")
	queue_free()
