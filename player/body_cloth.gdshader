shader_type spatial;
render_mode cull_back, specular_schlick_ggx;

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.88;
}
