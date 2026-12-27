// The Dread: black, warm, slow. Refraction by depth, foam of faces at the shore, ripples from things that move.
shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec3 deep : source_color = vec3(0.004, 0.006, 0.008);
uniform vec3 shallow : source_color = vec3(0.03, 0.045, 0.045);
uniform float clarity = 1.6;
uniform float chop = 1.0;
uniform float lava = 0.0;
uniform vec4 ripples[8];   // xz, start time, strength
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap, repeat_disable;
global uniform float g_time; global uniform sampler2D g_noise : filter_linear_mipmap, repeat_enable; global uniform float g_dread;
varying vec3 wp;
float h(vec2 p) { float t = g_time * (lava > 0.5 ? 0.12 : 0.5); return texture(g_noise, p * 0.06 + vec2(t * 0.020, t * 0.013)).r * 0.65 + texture(g_noise, p * 0.17 - vec2(t * 0.03, -t * 0.021)).g * 0.35; }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float e = 0.12; float h0 = h(wp.xz); vec2 g = vec2(h(wp.xz + vec2(e, 0.0)) - h0, h(wp.xz + vec2(0.0, e)) - h0) / e * 0.55 * chop;
	for (int i = 0; i < 8; i++) { float a = g_time - ripples[i].z; if (ripples[i].w > 0.0 && a < 3.0) { vec2 d = wp.xz - ripples[i].xy; float l = length(d) + 0.001; g += d / l * sin((l - a * 2.2) * 9.0) * exp(-abs(l - a * 2.2) * 2.6) * exp(-a * 1.3) * ripples[i].w * 0.55; } }
	vec3 n = normalize(vec3(-g.x, 1.0, -g.y)); NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz) * (FRONT_FACING ? 1.0 : -1.0);
	float d = texture(depth_tex, SCREEN_UV).r; vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0); float dep = max(0.0, (-v.z / v.w) - (-VERTEX.z));
	if (lava > 0.5) {
		float cr = texture(g_noise, wp.xz * 0.11 + g_time * vec2(0.006, 0.004) + g * 0.03).r; float cr2 = texture(g_noise, wp.xz * 0.37 - g_time * 0.008).b; float hot = smoothstep(0.62, 0.35, cr * 0.7 + cr2 * 0.3) + smoothstep(0.6, 0.0, dep) * 0.6;
		ALBEDO = vec3(0.02, 0.012, 0.010); ROUGHNESS = 0.8; EMISSION = mix(vec3(0.05, 0.004, 0.0), mix(vec3(1.3, 0.13, 0.01), vec3(4.6, 1.5, 0.22), smoothstep(0.6, 1.2, hot)), clamp(hot, 0.0, 1.0)) * 1.1;
	} else {
		float a = 1.0 - exp(-dep * clarity); vec2 suv = SCREEN_UV + g * 0.035 * clamp(dep, 0.0, 1.0); vec3 bg = textureLod(screen_tex, suv, a * 2.0).rgb;
		float foam = smoothstep(0.16, 0.0, dep) * smoothstep(0.45, 0.75, texture(g_noise, wp.xz * 0.5 + g_time * 0.02).r);
		ALBEDO = mix(shallow * (1.0 - a), vec3(0.18, 0.17, 0.15), foam * 0.45) + deep * a; EMISSION = bg * exp(-dep * clarity * vec3(1.5, 1.0, 1.1)) * (1.0 - foam * 0.6) * 0.82; ROUGHNESS = 0.045 + foam * 0.5; SPECULAR = 0.65; METALLIC = 0.0;
	}
	ALPHA = 1.0;
}
