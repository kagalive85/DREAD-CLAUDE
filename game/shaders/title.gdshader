// Title letters: wet, eaten, breathing.
shader_type canvas_item;
uniform float t = 0.0; uniform float eat = 0.0; uniform sampler2D nz : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 p = SCREEN_UV; float n = texture(nz, p * vec2(3.2, 1.8)).r * 0.6 + texture(nz, p * vec2(9.0, 5.0) + t * 0.004).g * 0.4; vec4 c = texture(TEXTURE, UV) * COLOR; float k = smoothstep(0.24 + eat, 0.34 + eat, n); 
	float drip = texture(nz, vec2(p.x * 9.0, p.y * 0.35 - t * 0.012)).b; vec3 col = mix(vec3(0.86, 0.82, 0.76), vec3(0.30, 0.02, 0.015), smoothstep(0.55, 0.72, drip) * 0.9); col *= 0.80 + 0.35 * n; COLOR = vec4(col, c.a * k);
}
