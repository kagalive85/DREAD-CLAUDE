// Architecture uber-shader: scanned PBR + macro variation, wetness, blood-tide, and living corruption (stone turns to flesh).
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D t_col : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_orm : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float scale = 0.5;
uniform float nstr = 1.0;
uniform float rmul = 1.0;
uniform float metal = 0.0;
uniform float wet = 0.0;       // extra wetness for this material
uniform float corrupt = 0.0;   // extra corruption for this material
uniform float glow = 0.0;      // embers in the cracks
uniform vec3 glow_col : source_color = vec3(1.0, 0.28, 0.05);
uniform float sway = 0.0;
global uniform float g_time; global uniform float g_corrupt; global uniform float g_wet; global uniform float g_waterline; global uniform float g_dread;
global uniform sampler2D g_flesh_col : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
global uniform sampler2D g_flesh_nor : filter_linear_mipmap_anisotropic, repeat_enable;
global uniform sampler2D g_noise : filter_linear_mipmap, repeat_enable;
varying vec3 wp; varying vec3 wn;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	float c = clamp(corrupt + COLOR.b, 0.0, 1.0);
	if (c > 0.01 || g_dread > 0.75) { float k = max(c, (g_dread - 0.75) * 2.0); float b = sin(g_time * 1.4 + wp.x * 0.7 + wp.y * 0.9 + wp.z * 0.6) * 0.5 + 0.5; VERTEX += NORMAL * b * b * 0.028 * k; }
	if (sway > 0.0) { VERTEX.xz += sin(vec2(g_time * 0.7 + wp.y * 0.6, g_time * 0.5 + wp.x)) * sway * COLOR.a; }
}
void fragment() {
	vec2 uv = UV * scale;
	vec3 n1 = texture(g_noise, wp.xz * 0.043 + wp.y * 0.061).rgb; vec3 n2 = texture(g_noise, (wp.xy + wp.zz) * vec2(0.17, 0.11)).rgb;
	vec3 c = texture(t_col, uv).rgb * tint.rgb; vec3 orm = texture(t_orm, uv).rgb; vec3 nm = texture(t_nor, uv).rgb;
	c *= mix(0.62, 1.18, n1.r); c = mix(c, c * vec3(0.72, 0.80, 0.66), smoothstep(0.5, 0.8, n2.g) * 0.5);
	float up = wn.y; float ao = orm.r * COLOR.r; float rough = clamp(orm.g * rmul, 0.04, 1.0); float ns = nstr;
	// corruption
	float cr = clamp(corrupt + COLOR.b + g_corrupt * 0.6, 0.0, 1.35); float cm = 0.0;
	if (cr > 0.01) {
		float f = n2.r * 0.55 + n1.b * 0.35 + orm.g * 0.10; cm = smoothstep(1.02 - cr, 1.12 - cr, f + 0.08);
		vec3 fc = texture(g_flesh_col, uv * 0.9).rgb; vec4 fn = texture(g_flesh_nor, uv * 0.9);
		float edge = smoothstep(0.88 - cr, 1.02 - cr, f + 0.08) * (1.0 - cm);
		c = mix(c, c * vec3(0.30, 0.08, 0.07), edge); c = mix(c, fc, cm); nm = mix(nm, fn.rgb, cm); rough = mix(rough, 0.30 + fn.a * 0.25, cm); ao = mix(ao, ao * (0.55 + fn.a * 0.45), cm); ns = mix(ns, 1.5, cm);
		float pulse = pow(0.5 + 0.5 * sin(g_time * 2.1 - wp.y * 1.7 + n1.g * 5.0), 4.0); EMISSION += vec3(0.32, 0.015, 0.008) * pulse * cm * (1.0 - fn.a) * 0.35;
	}
	// wetness: seeps down walls, pools on floors
	float w = clamp(g_wet + wet + COLOR.g, 0.0, 1.0); float seep = smoothstep(0.62 - w * 0.55, 0.85 - w * 0.35, mix(texture(g_noise, vec2((wp.x + wp.z) * 0.33, wp.y * 0.035)).r, n1.g, clamp(up * 1.4, 0.0, 1.0)));
	seep = max(seep, smoothstep(0.35, -0.05, wp.y - g_waterline)); float puddle = seep * smoothstep(0.85, 0.99, up) * smoothstep(0.35, 0.7, w + n1.r * 0.3);
	c *= mix(1.0, 0.52, seep * (1.0 - metal)); rough = mix(rough, rough * 0.34 + 0.02, seep); rough = mix(rough, 0.045, puddle); ns = mix(ns, 0.12, puddle);
	ALBEDO = c; ROUGHNESS = clamp(rough, 0.03, 1.0); METALLIC = metal * orm.b * (1.0 - cm); NORMAL_MAP = nm; NORMAL_MAP_DEPTH = ns; AO = ao; AO_LIGHT_AFFECT = 0.45; SPECULAR = mix(0.42, 0.6, max(seep, cm));
	if (glow > 0.0) { float e = smoothstep(0.55, 0.18, orm.r) + smoothstep(0.72, 0.84, n2.b) * 0.35; EMISSION += glow_col * e * glow * (0.6 + 0.4 * sin(g_time * 1.3 + wp.x + wp.z * 1.7 + n1.r * 9.0)); }
}
