shader_type spatial;
render_mode cull_disabled, diffuse_burley;

uniform vec3 foliage_tint : source_color = vec3(0.23, 0.39, 0.20);
uniform float cutoff = 0.36;

void fragment() {
	vec2 p = UV - vec2(0.5, 0.0);
	float needles = sin(p.y * 96.0 + abs(p.x) * 55.0) * 0.15
		+ sin(p.y * 55.0 - abs(p.x) * 36.0) * 0.08;
	float silhouette = 0.84 - abs(p.x) * (1.3 + p.y) + needles;
	ALPHA = clamp(silhouette * (1.0 - smoothstep(0.57, 1.0, p.y)), 0.0, 1.0);
	ALPHA_SCISSOR_THRESHOLD = cutoff;
	float shade = 0.84 + 0.18 * sin(p.y * 54.0 + p.x * 32.0);
	ALBEDO = foliage_tint * shade;
	ROUGHNESS = 0.88;
}
