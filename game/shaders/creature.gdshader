// Demons: baked PBR, fake subsurface, wounds painted by bullets, umbral dissolve, hit flash, burning.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform sampler2D t_col : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D t_nor : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D t_orm : hint_default_white, filter_linear_mipmap;
uniform sampler2D t_emi : hint_default_black, filter_linear_mipmap;
uniform vec3 emi_col : source_color = vec3(1.0, 0.30, 0.06);
uniform float emi = 3.0;
uniform float sss = 0.35;
uniform float wet = 0.25;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec4 wounds[6];          // object-space position, radius
instance uniform float hurt = 0.0;
instance uniform float burn = 0.0;
instance uniform float dissolve = 0.0;
instance uniform float umbral = 0.0;   // 1 = only the lantern can see it
instance uniform float mark = 0.0;
global uniform float g_time; global uniform sampler2D g_noise : filter_linear_mipmap, repeat_enable; global uniform sampler2D g_flesh_col : source_color, filter_linear_mipmap, repeat_enable;
global uniform vec3 g_lamp_pos; global uniform vec3 g_lamp_dir; global uniform float g_lamp;
varying vec3 op; varying vec3 wp;
void vertex() { op = CUSTOM0.xyz; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 c = texture(t_col, UV).rgb * tint; vec3 orm = texture(t_orm, UV).rgb; vec4 nz = texture(g_noise, UV * 3.0); float e = texture(t_emi, UV).r; float rough = orm.g; float w = 0.0;
	for (int i = 0; i < 6; i++) { if (wounds[i].w > 0.0) { float d = distance(op, wounds[i].xyz) / wounds[i].w; w = max(w, 1.0 - smoothstep(0.55, 1.0, d + (nz.r - 0.5) * 0.9)); } }
	c = mix(c, texture(g_flesh_col, UV * 6.0).rgb * vec3(0.55, 0.10, 0.09), w); rough = mix(rough, 0.16, w); rough = mix(rough, rough * 0.5, wet * smoothstep(0.35, 0.7, nz.g));
	vec3 em = emi_col * e * emi;
	float b = burn * smoothstep(0.75 - burn * 0.6, 0.95 - burn * 0.5, texture(g_noise, UV * 2.0 + vec2(0.0, g_time * 0.03)).r); c = mix(c, vec3(0.012), clamp(burn * 1.2, 0.0, 0.9)); em += vec3(3.4, 0.85, 0.12) * b;
	if (dissolve > 0.0) { float k = texture(g_noise, UV * 2.5).r * 0.8 + nz.b * 0.2; if (k < dissolve) discard; em += vec3(4.0, 0.9, 0.2) * (1.0 - smoothstep(0.0, 0.07, k - dissolve)); }
	if (umbral > 0.0) {
		vec3 L = wp - g_lamp_pos; float d = length(L); float s = g_lamp * smoothstep(0.80, 0.93, dot(L / d, g_lamp_dir)) * smoothstep(17.0, 9.0, d); float vis = mix(1.0, max(s, 0.035), umbral);
		float dz = texture(g_noise, SCREEN_UV * 7.0 + g_time * 0.4).r; if (vis < dz * 0.85 + 0.05) discard; em += vec3(0.32, 0.42, 0.85) * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * s * umbral * 1.8;
	}
	em += vec3(0.8, 0.05, 0.03) * hurt * 0.55 + vec3(1.0, 0.55, 0.08) * mark * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0) * 2.0;
	ALBEDO = c; ROUGHNESS = clamp(rough, 0.06, 1.0); METALLIC = orm.b * (1.0 - w); AO = orm.r; AO_LIGHT_AFFECT = 0.55; NORMAL_MAP = texture(t_nor, UV).rgb; NORMAL_MAP_DEPTH = 1.15; EMISSION = em; SPECULAR = 0.5;
	SSS_STRENGTH = 0.0; BACKLIGHT = vec3(0.22, 0.035, 0.02) * sss * (1.0 - orm.b); RIM = 0.0;
}
