// Stained glass drawn from nothing: leaded panes, saints that are only suggestions, and whatever light is behind them.
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec3 a : source_color = vec3(0.10, 0.22, 0.75);
uniform vec3 b : source_color = vec3(0.75, 0.08, 0.05);
uniform vec3 c : source_color = vec3(0.95, 0.62, 0.15);
uniform float e = 1.0;
uniform float rose = 0.0;
uniform vec2 size = vec2(2.0, 5.0);
global uniform float g_time;
vec2 h2(vec2 p) { p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3))); return fract(sin(p) * 43758.5453); }
vec3 voro(vec2 x) { vec2 n = floor(x); vec2 f = fract(x); vec2 mg; vec2 mr; float md = 8.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) { vec2 g = vec2(float(i), float(j)); vec2 r = g + h2(n + g) * 0.86 - f; float d = dot(r, r); if (d < md) { md = d; mr = r; mg = g; } }
	float m2 = 8.0;
	for (int j = -2; j <= 2; j++) for (int i = -2; i <= 2; i++) { vec2 g = mg + vec2(float(i), float(j)); vec2 r = g + h2(n + g) * 0.86 - f; if (dot(mr - r, mr - r) > 0.0001) m2 = min(m2, dot(0.5 * (mr + r), normalize(r - mr))); }
	return vec3(m2, h2(n + mg)); }
void fragment() {
	vec2 p = (UV - 0.5) * size; float lead; vec3 id; float ring;
	if (rose > 0.5) { float r = length(p) / (size.x * 0.5); float t = atan(p.y, p.x) / 6.28318; float k = r < 0.22 ? 6.0 : (r < 0.55 ? 12.0 : 24.0); float s = fract(t * k); float rb = r < 0.22 ? r / 0.22 : (r < 0.55 ? (r - 0.22) / 0.33 : (r - 0.55) / 0.45);
		float bar = min(min(s, 1.0 - s) / k * r * 6.28 * size.x * 0.5, min(rb, 1.0 - rb) * size.x * 0.12); vec3 v = voro(vec2(t * k * 2.0, r * 9.0)); lead = min(v.x * 0.12, bar); id = vec3(h2(vec2(floor(t * k), floor(r * 4.0))), v.y); ring = r; }
	else { vec3 v = voro(p * vec2(4.2, 3.4)); vec2 q = p; float fig = 1.0 - smoothstep(0.0, 0.03, length((q - vec2(0.0, size.y * 0.16)) / vec2(1.0, 1.2)) - size.x * 0.13); float robe = step(abs(q.x), size.x * (0.13 + (size.y * 0.12 - q.y) * 0.05)) * step(q.y, size.y * 0.13) * step(-size.y * 0.36, q.y); float halo = 1.0 - smoothstep(0.0, 0.02, abs(length(q - vec2(0.0, size.y * 0.165)) - size.x * 0.24) - 0.02);
		lead = min(v.x * 0.24, min(abs(fract(p.x / size.x * 1.0 + 0.5) - 0.0), 1.0) * size.x); lead = min(lead, abs(abs(p.x) - size.x * 0.42)); id = vec3(v.yz, robe * 0.6 + halo); ring = 0.5 + fig * 0.3; if (robe > 0.5) id.x = 0.75 + v.y * 0.1; if (halo > 0.5) id.x = 0.5; if (fig > 0.5) id = vec3(0.5, 0.1, 0.0); }
	vec3 col = mix(a, b, smoothstep(0.52, 0.62, id.x)); col = mix(col, c, step(0.44, id.x) * step(id.x, 0.56)); col *= 0.35 + id.y * 0.95;
	float g = smoothstep(0.008, 0.022, lead); float dirt = 0.55 + 0.45 * sin(p.x * 3.1 + sin(p.y * 2.3) * 2.0) * sin(p.y * 1.7 + 1.0); float ed = smoothstep(0.62, 0.35, abs(UV.x - 0.5)) * smoothstep(0.62, 0.3, abs(UV.y - 0.5));
	ALBEDO = mix(vec3(0.015), col * 0.05, g); ROUGHNESS = mix(0.6, 0.12, g); METALLIC = 0.0; SPECULAR = 0.6; NORMAL_MAP = vec3(0.5 + (id.y - 0.5) * 0.10, 0.5 + (id.x - 0.5) * 0.10, 1.0);
	EMISSION = col * g * e * dirt * (0.4 + ed * 0.9) * (0.94 + 0.06 * sin(g_time * 0.8 + p.y));
}
