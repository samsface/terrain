shader_type spatial;
render_mode world_vertex_coords;

uniform sampler2D texture_terrain;
uniform sampler2D[16] texture_terrains;
uniform float size;
uniform float test;
uniform float grid_size;
uniform float height_amplitude;
uniform sampler2D texture_palette;

instance uniform int lod_level;

uniform float[16] lod_distances;

varying vec2 uvv;
varying flat vec2 pos;

vec3 random_color(vec2 seed)
{
    float r = fract(sin(dot(seed, vec2(12.9898, 78.233))) * 43758.5453);
    float g = fract(sin(dot(seed + 1.0, vec2(39.425, 11.135))) * 43758.5453);
    float b = fract(sin(dot(seed + 2.0, vec2(73.156, 23.357))) * 43758.5453);

    return vec3(r, g, b);
}

void vertex()
{
	float grid_size_ = (size / (float(lod_level + 1))) / grid_size;

	vec3 current_vertex = VERTEX;
	vec3 previous_vertex = floor(current_vertex / grid_size_) * grid_size_;

	float mix_factor = distance(CAMERA_POSITION_WORLD, current_vertex);
	mix_factor = smoothstep(lod_distances[lod_level], lod_distances[lod_level+1], mix_factor);

	vec3 mixed_vertex = mix(previous_vertex, current_vertex, 1.0);

	uvv = (mixed_vertex.xz / size) + 0.5;

	mixed_vertex.y = texture(texture_terrain, uvv).r;
	mixed_vertex.y *= height_amplitude;

	VERTEX = mixed_vertex;

	pos = NODE_POSITION_WORLD.xz;
}

void fragment()
{
	vec3 terrain = texture(texture_terrain, uvv).rgb;
	ALBEDO = texture(texture_palette, vec2(terrain.r)).rgb;
	//ALBEDO = random_color(pos);
}
