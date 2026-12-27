class_name Haz
extends Node3D
## Lingering ground: hellfire, bile, soulfire.
var r := 1.0; var dps := 10.0; var life := 5.0; var kind := "fire"; var own: Node; var t := 0.0; var tick := 0.0; var fl := []; var li: OmniLight3D
static func make(p: Vector3, rad: float, d: float, l: float, k: String, who: Node) -> Haz:
	var h := Haz.new()
	h.r = rad
	h.dps = d
	h.life = l
	h.kind = k
	h.own = who
	Fx.root.add_child(h)
	h.global_position = p
	h._b()
	return h
func _b() -> void:
	if kind == "bile":
		li = null
		return
	var n := int(clampf(r * 4.0, 3, 14))
	for i in n:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		var s := randf_range(.7, 1.4) * clampf(r, .7, 1.4)
		q.size = Vector2(s * .8, s * 1.3)
		q.center_offset = Vector3(0, s * .62, 0)
		m.mesh = q
		m.material_override = M.fire("hell" if kind == "fire" else "soul")
		m.cast_shadow = 0
		var a := randf() * TAU
		m.position = Vector3(cos(a), 0, sin(a)) * sqrt(randf()) * r * .8
		add_child(m)
		fl.append(m)
		m.scale = Vector3.ONE * .01
	li = OmniLight3D.new()
	li.light_color = Color(1, .45, .12) if kind == "fire" else Color(.35, .55, 1)
	li.omni_range = 4.0 + r * 2.5
	li.position.y = .9
	add_child(li)
	S.loop3("fire_loop", self, -4, 16)
func _process(d: float) -> void:
	t += d
	tick -= d
	var k := smoothstep(0, .3, t) * smoothstep(life, life - .8, t)
	for m in fl:
		m.scale = Vector3.ONE * maxf(k, .01)
	if li:
		li.light_energy = k * (3.2 + sin(G.t * 13) * .5)
	if t > life:
		queue_free()
		return
	if tick <= 0:
		tick = .25
		if own == G.player or kind == "bile" and own:
			for e in get_tree().get_nodes_in_group("enemy"):
				var v: Vector3 = e.global_position - global_position
				if Vector2(v.x, v.z).length() < r + e.radius and absf(v.y) < 2.2:
					e.hit(dps * .25, {pos = e.center(), dir = Vector3.UP, kind = "fire", burn = 2.0, quiet = true, force = .1})
		var p = G.player
		if p:
			var v: Vector3 = p.global_position - global_position
			if Vector2(v.x, v.z).length() < r * .85 and absf(v.y) < 1.2:
				p.hurt(dps * .25 * (.35 if own == p else 1.0), global_position, true)
