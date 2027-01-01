shader_type sky;

uniform bool rainy = false;

uniform float solar_elevation = 0.6;
uniform vec3 sun_way = vec3(0.52, 0.65, -0.55);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float noise(vec2 p) {
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec2 i = floor(p);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

void sky() {
	float day = smoothstep(-0.15, 0.35, solar_elevation);
	float altitude = max(0.0, EYEDIR.y);
	float twilight = (1.0 - smoothstep(0.02, 0.36, abs(solar_elevation))) * (1.0 - sqrt(altitude));
	vec3 horizon = mix(vec3(0.037, 0.057, 0.095), vec3(0.60, 0.72, 0.78), day);
	vec3 zenith = mix(vec3(0.008, 0.018, 0.050), vec3(0.13, 0.34, 0.55), day);
	vec3 col = mix(horizon, zenith, sqrt(altitude));
	col += vec3(0.29, 0.12, 0.038) * twilight * smoothstep(-0.28, 0.82, dot(EYEDIR, sun_way));
	if (EYEDIR.y > 0.0) {
		vec2 layer = EYEDIR.xz / (0.32 + altitude * 0.65) * 4.7 + vec2(TIME * 0.008, -TIME * 0.003);
		float fog = noise(layer) * 0.59 + noise(layer * 2.27) * 0.28 + noise(layer * 4.2) * 0.13;
		float cloud = smoothstep(rainy ? 0.25 : 0.41, rainy ? 0.46 : 0.70, fog) * smoothstep(0.02, 0.18, altitude);
		col = mix(col, mix(vec3(0.065, 0.083, 0.12), vec3(0.79, 0.82, 0.81), day), cloud * 0.8);
		float solar = dot(EYEDIR, sun_way);
		col += vec3(1.0, 0.75, 0.43) * (smoothstep(0.9991, 0.9997, solar) * 2.0 + pow(max(solar, 0.0), 55.0) * 0.20) * day;
		vec3 moon_dir = normalize(vec3(-0.58, 0.49, 0.37));
		float lunar = smoothstep(0.9988, 0.99935, dot(EYEDIR, moon_dir));
		float cut = smoothstep(0.9987, 0.9994, dot(EYEDIR, normalize(moon_dir + vec3(0.024, 0.012, 0.0))));
		col += vec3(0.61, 0.72, 0.84) * lunar * (1.0 - cut) * (1.0 - day) * (1.0 - cloud);
	}
	COLOR = col;
}
