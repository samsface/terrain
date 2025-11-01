shader_type spatial;
render_mode world_vertex_coords;

uniform sampler2D[16] texture_terrains;
uniform float size;
uniform float test;
uniform float grid_size;
uniform float height_amplitude;
uniform sampler2D texture_palette;
uniform vec3 player_position;

uniform float[16] lod_distances;

varying vec2[16] uvv;
varying flat vec2 pos;

vec3 random_color(vec2 seed)
{
    float r = fract(sin(dot(seed, vec2(12.9898, 78.233))) * 43758.5453);
    float g = fract(sin(dot(seed + 1.0, vec2(39.425, 11.135))) * 43758.5453);
    float b = fract(sin(dot(seed + 2.0, vec2(73.156, 23.357))) * 43758.5453);

    return vec3(r, g, b);
}

float in_bounds(vec2 uv) {
    return step(0.0, uv.x) * step(0.0, uv.y) * step(uv.x, 1.0) * step(uv.y, 1.0);
}

void vertex()
{
	int lod_level = 0;
	float grid_size_ = (size / (float(lod_level + 1))) / grid_size;

	vec3 current_vertex = VERTEX;
	vec3 previous_vertex = floor(current_vertex / grid_size_) * grid_size_;

	float mix_factor = distance(CAMERA_POSITION_WORLD, current_vertex);
	mix_factor = smoothstep(lod_distances[lod_level], lod_distances[lod_level+1], mix_factor);

	vec3 mixed_vertex = mix(previous_vertex, current_vertex, 1.0);

	uvv[1] = (mixed_vertex.xz / size) + 0.5;
	
	uvv[0] = uvv[1];
	uvv[0] -= 0.5;
	uvv[0] *= size / 1024.0;
	uvv[0] += 0.5;
	uvv[0] -= player_position.xz / 1024.0;

	mixed_vertex.y = texture(texture_terrains[1], uvv[1]).r;
	
	
	
	float d = 1.0 - clamp(distance(uvv[0], vec2(0.5)), 0.0, 1.0);
	vec2 x = uvv[0] * in_bounds(uvv[0]);
	float dd = distance(x, vec2(0.5)) / sqrt(2.0);
	dd = 1.0 - dd;
	dd = smoothstep(0.7, 0.8, dd);
	
	mixed_vertex.y = mix(mixed_vertex.y, texture(texture_terrains[0], uvv[0]).r, dd);

	mixed_vertex.y *= height_amplitude;

	VERTEX = mixed_vertex;

	pos = NODE_POSITION_WORLD.xz;
}

void fragment()
{
	float d = 1.0 - clamp(distance(uvv[0], vec2(0.5)), 0.0, 1.0);
	vec2 x = uvv[0] * in_bounds(uvv[0]);
	float dd = distance(x, vec2(0.5)) / sqrt(2.0);
	dd = 1.0 - dd;
	dd = smoothstep(0.7, 0.8, dd);
	

	vec3 terrain[] = { texture(texture_terrains[0], uvv[0]).rgb, texture(texture_terrains[1], uvv[1]).rgb };

	ALBEDO = terrain[1];
	ALBEDO = mix(ALBEDO, terrain[0], dd);
	//ALBEDO = mix(ALBEDO, vec3(0.0), smoothstep(0.0, 0.2, d));
	
	ALBEDO = texture(texture_palette, vec2(terrain[1].r)).rgb;
	
	float road_factor = mix(terrain[1].g, terrain[0].g, dd);
	
	ALBEDO = mix(ALBEDO, vec3(0.0), road_factor);
}
