// HUD heart: a mandorla. Its burning rim is health, black water inside is Dread, the inner thread is the Hush.
shader_type canvas_item;
uniform float hp = 1.0; uniform float dread = 0.0; uniform float hush = 1.0; uniform float hushing = 0.0; uniform float hurt = 0.0; uniform float t = 0.0; uniform float vis = 1.0; uniform float air = 1.0; uniform bool has_hush = true;
uniform sampler2D nz : repeat_enable, filter_linear_mipmap;
float ves(vec2 p, float r, float d) { p = abs(p); float b = sqrt(r * r - d * d); return ((p.y - b) * d > p.x * b) ? length(p - vec2(0.0, b)) : length(p + vec2(d, 0.0)) - r; }
void fragment() {
	vec2 p = (UV - 0.5) * vec2(2.0, 2.0); float n = texture(nz, UV * 0.8 + vec2(0.0, -t * 0.10)).r; float n2 = texture(nz, UV * 1.7 + vec2(t * 0.05, -t * 0.22)).g;
	float d = ves(p, 1.02, 0.52); vec4 c = vec4(0.0); float inside = smoothstep(0.012, -0.012, d); c = vec4(vec3(0.010, 0.008, 0.008), inside * 0.42);
	float y = 0.86 - dread * 1.72 + sin(p.x * 9.0 + t * 1.7) * 0.018 + sin(p.x * 17.0 - t * 2.3) * 0.010; float w = smoothstep(-0.01, 0.01, p.y - y) * inside; c = mix(c, vec4(0.0, 0.0, 0.0, 0.92), w); float line = smoothstep(0.028, 0.0, abs(p.y - y)) * inside * step(0.02, dread); c.rgb += vec3(0.42, 0.50, 0.56) * line * 0.8; c.a = max(c.a, line * 0.8);
	c.rgb += vec3(0.20, 0.27, 0.31) * w * smoothstep(0.62, 0.86, n) * 0.35;
	float top = (0.88 - p.y) / 1.76; float lit = smoothstep(-0.012, 0.012, hp - top); float rim = smoothstep(0.022, 0.006, abs(d + 0.004)); float gl = exp(-abs(d) * (16.0 - 7.0 * n2)) * (0.55 + 0.45 * n);
	vec3 hc = mix(vec3(1.0, 0.09, 0.03), vec3(1.0, 0.70, 0.36), smoothstep(0.15, 0.6, hp)); float beat = hp < 0.3 ? 0.55 + 0.45 * pow(abs(sin(t * 3.4)), 6.0) : 1.0; c.rgb = mix(c.rgb, hc * 1.25, rim * lit * beat); c.a = max(c.a, rim * mix(0.25, 1.0, lit)); c.rgb += vec3(0.35) * rim * (1.0 - lit) * 0.4; c.rgb += hc * gl * lit * 0.55 * beat; c.a = max(c.a, gl * lit * 0.6 * beat);
	if (has_hush) { float d2 = ves(p * 1.32, 1.02, 0.52); float r2 = smoothstep(0.022, 0.008, abs(d2)); float l2 = smoothstep(-0.01, 0.01, hush - top * 1.0); vec3 bc = mix(vec3(0.45, 0.66, 0.85), vec3(0.8, 0.95, 1.0), hushing); c.rgb = mix(c.rgb, bc * (1.0 + hushing), r2 * l2 * 0.85); c.a = max(c.a, r2 * l2 * 0.8); }
	if (air < 0.995) { float d3 = ves(p * 0.90, 1.02, 0.52); float r3 = smoothstep(0.025, 0.010, abs(d3)); float l3 = smoothstep(-0.01, 0.01, air - top); c.rgb = mix(c.rgb, vec3(0.75, 0.95, 1.0), r3 * l3); c.a = max(c.a, r3 * l3); }
	c.rgb += vec3(0.9, 0.05, 0.02) * hurt * inside * 0.5; COLOR = vec4(c.rgb, c.a * vis);
}
