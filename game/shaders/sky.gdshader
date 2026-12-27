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
		float st = pow(texture(g_noise, d.xz / (abs(d.y) + 0.35) * 1.7).b, 26.0) * 60.0 * step(0.02, d.y);
		float cl = smoothstep(0.40, 0.75, n * 0.6 + n2 * 0.4);
		col = vec3(0.004, 0.009, 0.014) + vec3(0.02, 0.05, 0.07) * cl * exp(-ang * 1.1) + vec3(0.5, 0.65, 0.7) * st * (1.0 - cl) * 0.5;
		float R = 0.09; float f = smoothstep(R + 0.003, R - 0.003, ang); col = mix(col, vec3(1.3, 1.55, 1.5) * (0.55 + 0.6 * texture(g_noise, p * 2.2).r), f); col += vec3(0.22, 0.34, 0.36) * exp(-max(ang - R, 0.0) * 9.0);
		col = mix(col, vec3(0.5, 0.02, 0.01) * (0.3 + cl) , rage * 0.7);
	}
	ALBEDO = col * power;
}
