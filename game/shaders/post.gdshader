// Lens stack: dread warping, Hush radial smear, wet glass, heat haze, chromatic aberration, halation, grade, grain, vignette.
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scr : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform float dread = 0.0; uniform float hush = 0.0; uniform float hurt = 0.0; uniform float wetglass = 0.0; uniform float heat = 0.0; uniform float under = 0.0; uniform float grain = 0.5; uniform float ca = 1.0; uniform float flash = 0.0; uniform float unreal = 0.0; uniform float caul = 0.0;
uniform vec3 lift = vec3(0.0); uniform vec3 gain = vec3(1.0); uniform float sat = 1.0; uniform float contrast = 1.0; uniform float t = 0.0; uniform float bright = 1.0; uniform float fade = 0.0; uniform vec3 fade_col : source_color = vec3(0.0); uniform float bars = 0.0;
float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
void fragment() {
	vec2 uv = SCREEN_UV; vec2 px = SCREEN_PIXEL_SIZE; float asp = px.y / px.x; vec2 c = uv - 0.5; float r = length(c * vec2(asp * 0.62, 1.0));
	vec2 off = vec2(0.0);
	if (dread > 0.01) { vec2 n = texture(noise_t, uv * 0.6 + vec2(t * 0.021, -t * 0.017)).rg - 0.5; off += n * dread * dread * 0.022 * smoothstep(0.1, 0.7, r); off += c * (sin(t * 1.9) * 0.5 + 0.5) * dread * 0.012; }
	if (under > 0.0) off += vec2(sin(uv.y * 14.0 + t * 1.4), cos(uv.x * 11.0 + t * 1.1)) * 0.0045 * under;
	if (heat > 0.0) off += (texture(noise_t, uv * vec2(1.4, 0.9) + vec2(0.0, t * 0.16)).rg - 0.5) * heat * 0.0065;
	if (unreal > 0.0) { float b = floor(uv.y * 34.0); float k = step(0.86, hash(vec2(b, floor(t * 11.0)))); off.x += k * unreal * 0.05 * (hash(vec2(b, floor(t * 7.0))) - 0.5); }
	float drop = 0.0; if (wetglass > 0.0) { vec2 q = uv * vec2(asp * 9.0, 7.0); q.y += t * 0.11 * (0.3 + hash(floor(q.xx))); vec2 id = floor(q); vec2 f = fract(q) - 0.5; float h = hash(id); vec2 o = (vec2(hash(id + 7.1), hash(id + 3.7)) - 0.5) * 0.6; float d = length((f - o) * vec2(1.0, 0.75)); float s = 0.05 + 0.14 * h; float m = smoothstep(s, s * 0.35, d) * step(1.0 - wetglass * 0.55, h); off += (f - o) * m * -0.10; drop = m; }
	uv += off; vec3 col; float am = (0.0011 * ca + 0.0045 * dread * dread + 0.0055 * hush + 0.010 * hurt + unreal * 0.006) * (0.25 + r * 1.9); vec2 dir = c * am * 2.0;
	float sm = hush * 0.045 + flash * 0.02; 
	if (sm > 0.002) { vec3 s = vec3(0.0); float w = 0.0; float j = hash(FRAGCOORD.xy + t); for (int i = 0; i < 8; i++) { float k = (float(i) + j) / 8.0; vec2 p = uv - c * sm * k * smoothstep(0.12, 0.65, r); s += vec3(textureLod(scr, p + dir, 0.0).r, textureLod(scr, p, 0.0).g, textureLod(scr, p - dir, 0.0).b); w += 1.0; } col = s / w; }
	else col = vec3(textureLod(scr, uv + dir, 0.0).r, textureLod(scr, uv, 0.0).g, textureLod(scr, uv - dir, 0.0).b);
	vec3 bl = textureLod(scr, uv, 4.2).rgb; vec3 bl2 = textureLod(scr, uv, 2.4).rgb; col += vec3(1.0, 0.32, 0.16) * max(bl - 0.42, 0.0) * 0.30;   // film halation
	if (under > 0.0) col = mix(col, bl2 * vec3(0.55, 0.85, 0.9), under * 0.65);
	float l = dot(col, vec3(0.2126, 0.7152, 0.0722)); col = mix(vec3(l), col, sat * (1.0 - hush * 0.45) * (1.0 - hurt * 0.25)); col = pow(max(col, 0.0), vec3(contrast)); col = col * gain + lift * (1.0 - l);
	col = mix(col, col * vec3(0.72, 0.90, 1.18) + vec3(0.0, 0.004, 0.012), hush * 0.75); col = mix(col, vec3(l * 1.3, l * 0.12, l * 0.08), hurt * 0.45 * smoothstep(0.1, 0.8, r)); 
	float vein = smoothstep(0.045, 0.0, abs(texture(noise_t, SCREEN_UV * vec2(asp, 1.0) * 0.55 + 0.13).b - 0.5)); float edge = smoothstep(0.42, 0.85, r + (texture(noise_t, SCREEN_UV * 0.9).r - 0.5) * 0.18);
	col *= 1.0 - vein * smoothstep(0.28, 0.8, r) * clamp(dread * 1.1 - 0.35, 0.0, 0.8); col = mix(col, vec3(0.10, 0.002, 0.004), clamp(hurt, 0.0, 1.0) * edge * 0.75); col = mix(col, col * vec3(1.2, 0.25, 0.22) + vec3(0.05, 0.0, 0.0) * vein, caul * (0.25 + edge * 0.6));
	float vg = 1.0 - smoothstep(0.30, 1.05, r * (1.0 + dread * 0.30 + hush * 0.18)) * 0.92; col *= vg; col += drop * 0.012;
	float g = hash(FRAGCOORD.xy + fract(t * 7.77) * 917.0) + hash(FRAGCOORD.yx * 0.97 + fract(t * 3.33) * 613.0) - 1.0; float lum = clamp(l, 0.0, 1.0); col += g * grain * 0.052 * (1.0 - lum * 0.7) * (0.35 + sqrt(lum));
	col = col * bright + flash * vec3(1.0, 0.92, 0.82); col = mix(col, fade_col, fade); float b = bars * 0.115; if (SCREEN_UV.y < b || SCREEN_UV.y > 1.0 - b) col = vec3(0.0);
	COLOR = vec4(col, 1.0);
}
