shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;
// Faceted water: the atlas's swatch for its depth, the triangles waving, each facet its own normal,
// so it glitters. Vertex alpha: 0 still; else a heading (0.1 to 1) that flecks ride along.

uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform float wave = 0.045;
uniform float speed = 1.15;
varying vec3 world;
varying float heading;

float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5453);
	float b = fract(sin(dot(i + vec2(1.0, 0.0), vec2(127.1, 311.7))) * 43758.5453);
	float c = fract(sin(dot(i + vec2(0.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	float d = fract(sin(dot(i + vec2(1.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	heading = COLOR.a;
	float t = TIME * speed;
	VERTEX.y += wave * (sin(world.x * 1.3 + t) + sin(world.z * 1.7 - t * 0.8) + 0.6 * sin((world.x + world.z) * 2.9 + t * 1.6));
}

void fragment() {
	vec3 n = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
	NORMAL = n;
	vec3 base = texture(atlas, UV).rgb;
	float facing = 1.0 - clamp(dot(n, VIEW), 0.0, 1.0);
	base = mix(base, vec3(0.6, 0.7, 0.74), pow(facing, 3.0) * 0.45);
	float fleck = 0.0;
	if (heading > 0.05) {
		float a = (heading - 0.1) / 0.9 * 6.28318;
		vec2 d = vec2(cos(a), -sin(a));
		vec2 p = vec2(dot(world.xz, d), dot(world.xz, vec2(-d.y, d.x)));
		float streak = noise(vec2(p.x * 0.6 - TIME * 1.7, p.y * 6.0));
		fleck = smoothstep(0.8, 0.88, streak);
	} else {
		fleck = smoothstep(0.86, 0.93, noise(world.xz * 1.1 + vec2(TIME * 0.12, -TIME * 0.09))) * 0.25;
	}
	ALBEDO = mix(base, vec3(0.86, 0.9, 0.88), fleck * 0.5);
	ROUGHNESS = 0.22;
	SPECULAR = 0.6;
	ALPHA = 0.9;
}
