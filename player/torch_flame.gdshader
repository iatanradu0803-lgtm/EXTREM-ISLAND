shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;

void fragment() {
	vec2 p = UV - vec2(0.5, 0.0);
	p.x -= sin(TIME * 10.1 + p.y * 6.0) * p.y * 0.07;
	p.x -= sin(TIME * 18.2 + p.y * 12.0) * 0.025;
	float envelope = 0.39 * pow(max(1.0 - p.y, 0.0), 0.77) * smoothstep(0.0, 0.10, p.y);
	float glow = 1.0 - smoothstep(envelope * 0.35, envelope + 0.025, abs(p.x));
	glow *= smoothstep(0.0, 0.045, p.y) * (1.0 - smoothstep(0.6, 1.0, p.y));
	ALBEDO = mix(vec3(0.67, 0.075, 0.007), vec3(1.0, 0.72, 0.24), glow);
	ALPHA = glow * 0.68;
}
