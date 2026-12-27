// Hell's weather: a wheel of burning cloud turning about a black sun. mode 0 fire, 1 the black sea (cold stars, a drowned moon).
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, fog_disabled, shadows_disabled;
uniform vec3 sun = vec3(0.0, 0.42, -1.0);
uniform float mode = 0.0;
uniform float power = 1.0;
uniform float rage = 0.0;
global uniform float g_time; global uniform sampler2D g_noise : filter_linear_mipmap, repeat_enable;
varying vec3 dv;
void vertex() { dv = (MODEL_MATRIX * vec4(VERTEX, 0.0)).xyz; }
float fbm(vec2 p) { return texture(g_noise, p).r * 0.5 + texture(g_noise, p * 2.1 + 0.37).g * 0.28 + texture(g_noise, p * 4.7 - 0.21).b * 0.22; }
void fragment() {
	vec3 d = normalize(dv); vec3 s = normalize(sun); vec3 r = normalize(cross(s, vec3(0.0, 1.0, 0.01))); vec3 u = cross(r, s);
	float c = dot(d, s); float ang = acos(clamp(c, -1.0, 1.0)); vec2 p = vec2(dot(d, r), dot(d, u)); float a = atan(p.y, p.x);
	float sw = a + 1.9 * exp(-ang * 1.6) + g_time * 0.010 / (0.25 + ang);
	vec2 q = vec2(cos(sw), sin(sw)) * (ang * 0.42);
	float n = fbm(q + g_time * vec2(0.0011, 0.0007)); float n2 = fbm(q * 2.3 - g_time * 0.0016 + n * 0.12);
	vec3 col;
	if (mode < 0.5) {
		float cl = smoothstep(0.36, 0.72, n * 0.62 + n2 * 0.42);
		float glow = exp(-ang * 2.1);
		col = mix(vec3(0.012, 0.009, 0.013), vec3(0.20, 0.052, 0.034), cl) * (0.40 + 1.5 * glow);
		col += vec3(1.1, 0.24, 0.05) * pow(cl, 3.0) * glow * (0.8 + rage);
		col += vec3(0.30, 0.06, 0.015) * smoothstep(0.25, -0.05, d.y) * 0.9;
		float R = 0.115; float rays = 0.55 + 0.45 * texture(g_noise, vec2(a * 0.35, g_time * 0.006)).r + 0.3 * sin(a * 9.0 + g_time * 0.2) * 0.3;
		col += vec3(2.6, 0.95, 0.30) * exp(-max(ang - R, 0.0) * (30.0 - 15.0 * rays)) * smoothstep(R - 0.006, R + 0.004, ang) * (1.0 + rage);
		col *= mix(0.0, 1.0, smoothstep(R - 0.006, R + 0.002, ang));
	} else {
		// points of cold light, and very faintly the underside of a surface a long way up
		vec2 g = d.xz / (abs(d.y) + 0.30) * 26.0; vec2 ci = floor(g); vec3 hs = fract(sin(vec3(dot(ci, vec2(127.1, 311.7)), dot(ci, vec2(269.5, 183.3)), dot(ci, vec2(419.2, 371.9)))) * 43758.5453);
		float sd = length(fract(g) - 0.2 - hs.xy * 0.6); float st = smoothstep(0.075, 0.0, sd) * step(0.80, hs.z) * (0.35 + 0.65 * fract(hs.z * 57.0)) * smoothstep(0.03, 0.30, d.y) * (0.75 + 0.25 * sin(g_time * (1.0 + hs.x * 2.0) + hs.y * 6.0));
		float cl = smoothstep(0.40, 0.75, n * 0.6 + n2 * 0.4);
		vec2 cu = d.xz / (abs(d.y) + 0.22); float ca = 1.0 - abs(texture(g_noise, cu * 0.34 + g_time * 0.003).g + texture(g_noise, cu * 0.51 - g_time * 0.0024).r - 1.0); ca = pow(clamp(ca, 0.0, 1.0), 14.0);
		col = vec3(0.003, 0.007, 0.011) + vec3(0.016, 0.042, 0.058) * cl * exp(-ang * 1.1) + vec3(0.55, 0.70, 0.75) * st * (1.0 - cl * 0.8) + vec3(0.020, 0.050, 0.058) * ca * smoothstep(0.02, 0.45, d.y) * (0.4 + exp(-ang * 1.4));
		float R = 0.09; float f = smoothstep(R + 0.003, R - 0.003, ang); col = mix(col, vec3(0.62, 0.76, 0.74) * (0.35 + 0.9 * texture(g_noise, p * 2.2).r), f); col += vec3(0.07, 0.12, 0.13) * exp(-max(ang - R, 0.0) * 9.0) * (1.0 - f);
		col = mix(col, dot(col, vec3(0.5, 0.4, 0.5)) * vec3(2.6, 0.30, 0.12) + vec3(0.10, 0.007, 0.004) * cl * cl + vec3(0.9, 0.10, 0.03) * ca * 0.09 * smoothstep(0.02, 0.45, d.y), rage);
	}
	ALBEDO = col * power;
}
