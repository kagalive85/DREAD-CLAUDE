// First-person arms and guns: own field of view, never clips into walls; hellforged heat; blood on the hands.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform sampler2D t_col : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D t_nor : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D t_orm : hint_default_white, filter_linear_mipmap;
uniform sampler2D t_emi : hint_default_black, filter_linear_mipmap;
uniform vec3 emi_col : source_color = vec3(1.0, 0.30, 0.06);
uniform float emi = 1.5;
uniform float heat = 0.0;
uniform float ndepth = 1.0;
uniform float blood = 0.0;
uniform float veins = 0.0;
uniform float dissolve = 0.0;
global uniform float g_time; global uniform sampler2D g_noise : filter_linear_mipmap, repeat_enable; global uniform float g_vmfov;
void vertex() {
	float asp = PROJECTION_MATRIX[1][1] / PROJECTION_MATRIX[0][0]; float f = sign(PROJECTION_MATRIX[1][1]) / tan(g_vmfov * PI / 360.0); PROJECTION_MATRIX[0][0] = f / asp; PROJECTION_MATRIX[1][1] = f; Z_CLIP_SCALE = 0.12;
}
void fragment() {
	vec4 nz = texture(g_noise, UV * 2.2); vec3 c = texture(t_col, UV).rgb; vec3 orm = texture(t_orm, UV).rgb; float e = texture(t_emi, UV).r; float r = orm.g;
	float b = smoothstep(1.0 - blood * 0.7, 1.08 - blood * 0.7, nz.r * 0.7 + nz.g * 0.45); c = mix(c, vec3(0.055, 0.002, 0.002), b); r = mix(r, 0.18, b);
	vec3 em = emi_col * e * emi * (0.75 + 0.25 * sin(g_time * 2.4)); em += vec3(2.5, 0.35, 0.03) * heat * heat * orm.b * smoothstep(0.2, 0.8, nz.g);
	if (veins > 0.0) { float v = smoothstep(0.055, 0.0, abs(texture(g_noise, UV * 3.4).b - 0.5)); c = mix(c, vec3(0.02, 0.0, 0.012), v * veins); em += vec3(0.7, 0.02, 0.05) * v * veins * (0.4 + 0.6 * pow(0.5 + 0.5 * sin(g_time * 3.0), 3.0)) * 0.6; }
	if (dissolve > 0.0) { float k = nz.r * 0.6 + nz.b * 0.4; if (k < dissolve) discard; em += vec3(4.0, 0.9, 0.2) * (1.0 - smoothstep(0.0, 0.08, k - dissolve)); }
	ALBEDO = c; ROUGHNESS = clamp(r, 0.08, 1.0); METALLIC = orm.b * (1.0 - b); AO = orm.r; NORMAL_MAP = texture(t_nor, UV).rgb; NORMAL_MAP_DEPTH = ndepth; EMISSION = em; SPECULAR = 0.5;
}
