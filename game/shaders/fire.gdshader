// Candle, torch, hellfire and soul-fire billboards.
shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 hot : source_color = vec3(1.0, 0.72, 0.34);
uniform vec3 cool : source_color = vec3(1.0, 0.16, 0.02);
uniform float power = 2.4;
uniform float speed = 1.0;
uniform float shape = 0.0; // 0 candle, 1 bonfire
global uniform float g_time; global uniform sampler2D g_noise : filter_linear_mipmap, repeat_enable;
uniform float vm = 0.0; global uniform float g_vmfov;
varying float seed;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; seed = fract(sin(dot(o.xz, vec2(12.98, 78.2)) + o.y * 3.1) * 437.5); vec3 up = vec3(0.0, 1.0, 0.0); vec3 z = normalize(vec3(CAMERA_POSITION_WORLD.x - o.x, 0.0, CAMERA_POSITION_WORLD.z - o.z)); vec3 x = cross(up, z);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(x * length(MODEL_MATRIX[0].xyz), 0.0), vec4(up * length(MODEL_MATRIX[1].xyz), 0.0), vec4(z, 0.0), vec4(o, 1.0));
	if (vm > 0.5) { float asp = PROJECTION_MATRIX[1][1] / PROJECTION_MATRIX[0][0]; float f = sign(PROJECTION_MATRIX[1][1]) / tan(g_vmfov * PI / 360.0); PROJECTION_MATRIX[0][0] = f / asp; PROJECTION_MATRIX[1][1] = f; }
}
void fragment() {
	vec2 u = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y); float t = g_time * speed + seed * 40.0; float n; float f;
	if (shape < 0.5) { u.x += sin(t * 3.1 + u.y * 3.0) * 0.10 * u.y + (texture(g_noise, vec2(seed, t * 0.11)).r - 0.5) * 0.5 * u.y * u.y; float w = 0.34 * sqrt(max(u.y * 1.6, 0.0)) * (1.0 - smoothstep(0.15, 1.0, u.y)) + 0.02; f = smoothstep(w, w * 0.25, abs(u.x)) * smoothstep(0.0, 0.09, u.y) * smoothstep(0.98, 0.6, u.y); n = f; }
	else { n = texture(g_noise, vec2(u.x * 0.22 + seed, u.y * 0.30 - t * 0.42)).r * 0.6 + texture(g_noise, vec2(u.x * 0.6 - seed, u.y * 0.55 - t * 0.75)).g * 0.4; float b = 1.0 - abs(u.x) * (1.05 + u.y * 0.7); f = smoothstep(0.22, 0.85, n * 1.15 + b * 0.75 - u.y * 1.10 - 0.12) * smoothstep(0.0, 0.05, u.y) * smoothstep(1.0, 0.75, abs(u.x)); }
	ALBEDO = mix(cool, hot, smoothstep(0.25, 0.9, f)) * f * power; ALPHA = f;
}
