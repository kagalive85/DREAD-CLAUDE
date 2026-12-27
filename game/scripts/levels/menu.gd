extends Level
## The first thing anyone sees: the bottom of the stair, and the door.
var kt := 14.0; var cm: Camera3D; var gap: OmniLight3D; var dl: SpotLight3D
func build() -> void:
	air({fog = Color(.10, .10, .11), dens = .05, amb = Color(.05, .06, .08), ambe = .25, wet = .8, corrupt = .12, expo = 1.2})
	room({x = 0, z = 0, w = 9, d = 16, h = 6.4, wall = "stone2", floor = "seafloor", bays = [1, 3], n = [[0, 1.5, 2.5]], ceil = "vault"})
	K.wall(Vector3(-2.4, 0, -8.2), Vector3(2.4, 0, -8.2), 5.2, .5, [{x = 2.4, w = 1.35, h = 2.3}], "blackmarble", "ashlar")
	door(Vector3(0, 0, -8.0), 0, "church", {w = 1.35, h = 2.1, manual = false})
	water(-4.5, -8, 4.5, 8, .16, "dread", {safe = true})
	gap = light(Vector3(0, .28, -7.5), Color(1, .42, .14), 1.6, 4.5, {flick = .3, fog = 3})
	dl = spot(Vector3(0, .25, -8.6), Vector3(0, .1, -3), Color(1, .5, .2), 6, 9, 24, {fog = 5, shadow = false})
	for q in [Vector3(-2.2, .2, -7.3), Vector3(2.3, .2, -7.2), Vector3(-3.6, .2, -4.0), Vector3(3.7, .2, -5.2), Vector3(3.5, .2, -1.2)]:
		candles(q, 13, .5)
	for q in [Vector3(-2.2, 0, -7.3), Vector3(2.3, 0, -7.2), Vector3(-3.6, 0, -4), Vector3(3.7, 0, -5.2), Vector3(3.5, 0, -1.2)]:
		K.box(q + Vector3(0, .06, 0), Vector3(1.4, .24, 1.0), "ashlar", .05)
	skulls(Vector3(-3.4, .1, -6.4), 10, .7, .1)
	skulls(Vector3(3.3, .1, -3.2), 7, .5, .1)
	prop("lifebuoy", Vector3(2.9, .42, -7.62), 8, 1, {rx = -12, col = false})
	prop("wooden_lantern_01", Vector3(1.35, .2, -6.5), 30, 1, {col = false})
	dust(Vector3(0, 2, -3), Vector3(8, 4, 9), 90)
	fogbox(Vector3(0, .5, -4), Vector3(9, 1.4, 12), .5)
	text("THREE KNOCKS ARE GRIEF", Vector3(0, 3.5, -7.62), 0, .30, Color(.5, .44, .36), true)
	cm = Camera3D.new()
	cm.fov = 46
	add_child(cm)
	cm.current = true
func begin(_c: String) -> void:
	S.music("menu", 0)
	S.loop("amb", "amb_deep", -12)
	S.loop("amb2", "amb_drips", -14)
	S.space(.9, .4)
func _process(d: float) -> void:
	t += d
	cm.look_at_from_position(Vector3(-1.05 + sin(t * .11) * .16, 1.25 + sin(t * .17) * .05, -1.0 + cos(t * .07) * .2), Vector3(.75 - .9 + sin(t * .09) * .06, 1.42, -8), Vector3.UP)
	cm.h_offset = -1.05
	for q in fl:
		q[0].light_energy = q[1] * (1 + sin(t * 9.1 + q[3]) * .5 * q[2] + sin(t * 14.7 + q[3] * 2) * .4 * q[2])
	kt -= d
	if kt < 0:
		kt = randf_range(22, 40)
		_knock()
func _knock() -> void:
	await knock3(Vector3(0, 1, -8), 0)
	var e := gap.light_energy
	create_tween().tween_method(func(v): dl.light_energy = v, 0.0, 6.0, 2.5)
	if G.profile.finished:
		S.say_now("hd%d" % randi_range(1, 6), {vol = -8})
