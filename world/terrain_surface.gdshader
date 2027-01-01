shader_type spatial;
render_mode cull_back, specular_schlick_ggx;

uniform sampler2D forest : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D beach : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D forest_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D beach_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D rock_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D beach_roughness : repeat_enable, filter_linear_mipmap;
uniform sampler2D rock_roughness : repeat_enable, filter_linear_mipmap;
uniform sampler2D forest_roughness : repeat_enable, filter_linear_mipmap;
varying vec3 terrain_point;
varying vec3 terrain_normal;

float patch(vec2 p) {
	return sin(p.x * 0.19 + sin(p.y * 0.13) * 1.8) * sin(p.y * 0.17) * 0.5 + 0.5;
}
void vertex() {
	terrain_point = VERTEX;
	terrain_normal = NORMAL;
}
void fragment() {
	vec2 xz = terrain_point.xz;
	float moisture = patch(xz);
	vec2 uv = UV + vec2(moisture * 0.21, patch(xz + 32.0) * 0.18);
	vec3 soil = texture(forest, uv).rgb;
	vec3 sand = texture(beach, uv * 1.2).rgb * vec3(0.58, 0.57, 0.52);
	vec3 cliff = texture(rock, uv * 0.72).rgb;
	float beach_weight = 1.0 - smoothstep(0.65, 3.75, terrain_point.y + (moisture - 0.5) * 1.2);
	float rock_weight = max(smoothstep(0.15, 0.43, 1.0 - terrain_normal.y), smoothstep(18.5, 28.5, terrain_point.y)) * (1.0 - beach_weight);
	vec3 forest_floor = soil * mix(vec3(0.88, 0.97, 0.69), vec3(0.71, 0.86, 0.65), moisture);
	ALBEDO = mix(mix(forest_floor, sand, beach_weight), cliff, rock_weight);
	vec3 n = texture(forest_normal, uv).rgb;
	float rough = texture(forest_roughness, uv).r;
	if (beach_weight > 0.02) {
		n = mix(n, texture(beach_normal, uv * 1.2).rgb, beach_weight);
		rough = mix(rough, texture(beach_roughness, uv * 1.2).r, beach_weight);
	}
	if (rock_weight > 0.02) {
		n = mix(n, texture(rock_normal, uv * 0.72).rgb, rock_weight);
		rough = mix(rough, texture(rock_roughness, uv * 0.72).r, rock_weight);
	}
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 0.55;
	ROUGHNESS = rough;
}
