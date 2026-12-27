extends Node
## Material library. Everything is built once and cached.
var c := {}
var noise: NoiseTexture2D
const A := "res://assets/"
func _enter_tree() -> void:
	RenderingServer.global_shader_parameter_set("g_noise", load(A + "tex/noise.png"))
	RenderingServer.global_shader_parameter_set("g_flesh_col", load(A + "tex/flesh_col.png"))
	RenderingServer.global_shader_parameter_set("g_flesh_nor", load(A + "tex/flesh_nor.png"))
func tex(p: String) -> Texture2D:
	return load(p) if ResourceLoader.exists(p) else null
func sh(n: String) -> Shader:
	return load("res://shaders/%s.gdshader" % n)
## named architecture surfaces: file, scale, params
const P := {
	stone = ["medieval_wall_02", .42, {}], stone2 = ["medieval_blocks_02", .4, {}], brick = ["stone_brick_wall_001", .45, {}], ashlar = ["large_sandstone_blocks", .36, {tint = Color(.62, .60, .58)}], moss = ["mossy_stone_wall", .4, {}],
	flag = ["monastery_stone_floor", .42, {}], seafloor = ["seaworn_stone_tiles", .4, {wet = .35}], mosaic = ["old_mosaic_floor", .4, {}], dirt = ["dirt_floor", .4, {}], rock = ["rock_wall_10", .32, {}], rock2 = ["rock_wall_16", .3, {}], coast = ["coast_land_rocks_01", .28, {}], darkrock = ["dark_rock_02", .3, {}], slate = ["slate_floor", .42, {}],
	wallpaper = ["decrepit_wallpaper", .45, {}], plaster = ["worn_plaster_wall", .42, {}], plaster2 = ["damaged_plaster", .42, {}], panel = ["dark_paneled_wood", .5, {}], boards = ["wood_floor_worn", .5, {}], carpet = ["dirty_carpet", .5, {}], tiles = ["dirty_tiles", .6, {}], lino = ["old_linoleum_flooring_01", .5, {}], longtile = ["long_white_tiles", .6, {}],
	basalt = ["volcanic_herringbone_01", .4, {}], volcanic = ["volcanic_rock_tiles", .4, {}], burnt = ["burned_ground_01", .35, {}], ember = ["burned_ground_01", .35, {glow = 1.5}], marble = ["marble_cliff_05", .3, {tint = Color(.42, .39, .38)}], blackmarble = ["slab_tiles", .4, {rmul = .5}], cinder = ["dark_rock", .3, {glow = .55}],
	rust = ["rusty_metal_04", .6, {metal = 1.0}], plate = ["metal_plate_02", .6, {metal = 1.0}], rust2 = ["rusty_metal_05", .6, {metal = 1.0}], plate2 = ["metal_plate", .6, {metal = 1.0}], shutter = ["rusted_shutter", .6, {metal = 1.0}],
	oak = ["medieval_wood", .6, {}], planks = ["dark_wooden_planks", .55, {}], leather = ["brown_leather", .8, {}], velvet = ["velour_velvet", .9, {tint = Color(.42, .06, .05)}], hessian = ["hessian_230", .9, {}],
	bonewall = ["bonewall", .5, {}], flesh = ["stone_brick_wall_001", .45, {corrupt = 1.25}], biomech = ["biomech", .45, {metal = 1.0}], ash = ["burned_ground_01", .22, {tint = Color(.9, .86, .82), rmul = 1.1}], iron = ["metal_plate", .8, {metal = 1.0, tint = Color(.28, .27, .27)}], gold = ["rusty_metal_05", .7, {metal = 1.0, tint = Color(1.5, 1.05, .5), rmul = .55}],
}
func arch(n: String) -> ShaderMaterial:
	if c.has(n):
		return c[n]
	var p: Array = P[n]
	var m := ShaderMaterial.new()
	m.shader = sh("arch")
	var f: String = A + "tex/" + p[0]
	m.set_shader_parameter("t_col", tex(f + "_diff.jpg"))
	m.set_shader_parameter("t_nor", tex(f + "_nor.jpg"))
	m.set_shader_parameter("t_orm", tex(f + "_arm.jpg"))
	m.set_shader_parameter("scale", p[1])
	for k in p[2]:
		m.set_shader_parameter(k, p[2][k])
	c[n] = m
	return m
func variant(n: String, params: Dictionary) -> ShaderMaterial:
	var k := n + str(params)
	if c.has(k):
		return c[k]
	var m: ShaderMaterial = arch(n).duplicate()
	for q in params:
		m.set_shader_parameter(q, params[q])
	c[k] = m
	return m
func creature(n: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = sh("creature")
	var f := A + "creatures/" + n
	m.set_shader_parameter("t_col", tex(f + "_col.jpg"))
	m.set_shader_parameter("t_nor", tex(f + "_nor.jpg"))
	m.set_shader_parameter("t_orm", tex(f + "_orm.jpg"))
	var e := tex(f + "_emi.jpg")
	if e:
		m.set_shader_parameter("t_emi", e)
	var w := []
	w.resize(6)
	w.fill(Vector4.ZERO)
	m.set_shader_parameter("wounds", w)
	return m
func view(n: String) -> ShaderMaterial:
	var k := "v_" + n
	if c.has(k):
		return c[k]
	var m := ShaderMaterial.new()
	m.shader = sh("view")
	var f := A + ("creatures/" if n == "arms" else "weapons/") + n
	m.set_shader_parameter("t_col", tex(f + "_col.jpg"))
	m.set_shader_parameter("t_nor", tex(f + "_nor.jpg"))
	m.set_shader_parameter("t_orm", tex(f + "_orm.jpg"))
	var e := tex(f + "_emi.jpg")
	if e:
		m.set_shader_parameter("t_emi", e)
	if n == "arms":
		m.set_shader_parameter("ndepth", .45)
	c[k] = m
	return m
func prop(n: String, info: Dictionary) -> Material:
	var k := "p_" + n
	if c.has(k):
		return c[k]
	var f := A + "ptex/" + n
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex(f + "_col.jpg") if ResourceLoader.exists(f + "_col.jpg") else tex(f + "_col.png")
	var nt := tex(f + "_nor.jpg")
	if nt:
		m.normal_enabled = true
		m.normal_texture = nt
	var o := tex(f + "_orm.jpg")
	if o:
		m.roughness_texture = o
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		m.metallic = 1.0
		m.metallic_texture = o
		m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
		m.ao_enabled = true
		m.ao_texture = o
		m.ao_light_affect = .4
	else:
		m.roughness = .7
	m.metallic_specular = .4
	if info.get("glass", false):
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(.6, .65, .6, .16)
		m.roughness = .06
		m.metallic = 0.0
		m.albedo_texture = null
	elif info.get("alpha", "OPAQUE") != "OPAQUE":
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = .4
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	c[k] = m
	return m
func glow(col: Color, e := 4.0) -> StandardMaterial3D:
	var k := "g_%s_%s" % [col, e]
	if c.has(k):
		return c[k]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(col.r * e, col.g * e, col.b * e, 1)
	c[k] = m
	return m
func plain(col: Color, rough := .8, metal := 0.0) -> StandardMaterial3D:
	var k := "s_%s_%s_%s" % [col, rough, metal]
	if c.has(k):
		return c[k]
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	c[k] = m
	return m
func fire(kind := "candle") -> ShaderMaterial:
	var k := "f_" + kind
	if c.has(k):
		return c[k]
	var m := ShaderMaterial.new()
	m.shader = sh("fire")
	match kind:
		"torch":
			m.set_shader_parameter("shape", 1.0)
			m.set_shader_parameter("power", 3.2)
		"soul":
			m.set_shader_parameter("shape", 1.0)
			m.set_shader_parameter("hot", Color(.62, .86, 1))
			m.set_shader_parameter("cool", Color(.05, .22, .7))
			m.set_shader_parameter("power", 2.6)
			m.set_shader_parameter("speed", .6)
		"soulcandle":
			m.set_shader_parameter("hot", Color(.62, .86, 1))
			m.set_shader_parameter("cool", Color(.05, .22, .7))
		"hell":
			m.set_shader_parameter("shape", 1.0)
			m.set_shader_parameter("hot", Color(1, .6, .22))
			m.set_shader_parameter("cool", Color(1, .05, .01))
			m.set_shader_parameter("power", 4.2)
			m.set_shader_parameter("speed", 1.3)
	c[k] = m
	return m
func water(kind := "dread") -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = sh("water")
	var r := []
	r.resize(8)
	r.fill(Vector4.ZERO)
	m.set_shader_parameter("ripples", r)
	if kind == "lava":
		m.set_shader_parameter("lava", 1.0)
	if kind == "sea":
		m.set_shader_parameter("clarity", .7)
		m.set_shader_parameter("shallow", Color(.02, .06, .06))
		m.set_shader_parameter("chop", 1.6)
	return m
