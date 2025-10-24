shader_type spatial;

uniform float texture_terrain_size;
uniform sampler2D texture_height : source_color;
uniform float texture_height_amplitude;
uniform sampler2D texture_road_markings : repeat_disable, source_color;
uniform sampler2D texture_road : source_color, repeat_disable;
uniform sampler2D texture_terrain_color : source_color, repeat_disable;
uniform bool debug;

uniform sampler2D texture_biome_grass;

varying vec2 uvv;

void vertex()
{
	float clip_mesh_size = 1024.0;

	vec2 uv = UV;
	uv += 0.5;
	uv *= (1.0 / texture_terrain_size) * clip_mesh_size * 0.5;
	uvv = uv;

	float height = texture(texture_height, uv).r;
	//float height_lod = texture(texture_height, uvv, 10.0).r;
	//height = mix(height, height_lod, distance(UV, vec2(0.5)));

	
	height *= texture_height_amplitude;

	VERTEX.y += height;

	// need to fix normals maybe
}

void fragment()
{
	vec3 terrain = texture(texture_height, uvv).rgb;


	float road_factor = terrain.g;

	vec3 color_terrain = texture(texture_biome_grass, vec2(terrain.r)).rgb;
	ALBEDO = color_terrain;

	vec4 color_road = texture(texture_road, vec2(road_factor));
	ALBEDO = mix(ALBEDO, color_road.rgb, color_road.a);

	float road_markings = texture(texture_road_markings, vec2(road_factor)).r;
	ALBEDO = mix(ALBEDO, vec3(1.0), road_markings);

	if(debug) {
		ALBEDO = terrain;
	}

}