shader_type spatial;
render_mode depth_draw_opaque, cull_disabled, specular_schlick_ggx;

uniform sampler2D scene_depth : hint_depth_texture, filter_nearest;
varying vec2 world_xz;

void vertex() {
	world_xz = VERTEX.xz;
}
void fragment() {
	vec2 p = world_xz;
	float a = dot(p, vec2(0.29, 0.12)) + TIME * 1.6;
	float b = dot(p, vec2(-0.15, 0.37)) - TIME * 1.05;
	NORMAL_MAP = vec3(0.5 + cos(a) * 0.14 + cos(b) * 0.09, 0.5 + sin(b) * 0.13, 1.0);
	NORMAL_MAP_DEPTH = mix(0.57, 0.11, smoothstep(18.0, 130.0, -VERTEX.z));
	float depth = texture(scene_depth, SCREEN_UV).r;
	vec4 floor_view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
	float gap = max(0.0, -floor_view.z / floor_view.w + VERTEX.z);
	float shallow = 1.0 - smoothstep(0.1, 7.0, gap);
	float foam = (1.0 - smoothstep(0.16, 0.72, gap)) * smoothstep(0.2, 0.78, sin(a + sin(b) * 0.5) * 0.5 + 0.5);
	ALBEDO = mix(vec3(0.025, 0.115, 0.165), vec3(0.08, 0.29, 0.29), shallow);
	ALBEDO = mix(ALBEDO, vec3(0.34, 0.49, 0.45), foam * 0.58);
	ROUGHNESS = 0.43;
	ALPHA = mix(0.94, 0.79, shallow);
}
