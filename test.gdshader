shader_type spatial;

#include "terrain.gdshaderinc"

uniform float texture_terrain_size;
uniform float texture_height_amplitude;
uniform sampler2D texture_road_markings : repeat_disable, source_color;
uniform sampler2D texture_road : source_color, repeat_disable;
uniform sampler2D texture_terrain_color : source_color, repeat_disable;
uniform bool debug;

uniform sampler2D texture_biome_grass;

varying vec2 uvv;

float in_bounds(vec2 uv) {
    return step(0.0, uv.x) * step(0.0, uv.y) * step(uv.x, 1.0) * step(uv.y, 1.0);
}

void vertex()
{
	uvv = UV;
	uvv -= 0.5;
	uvv *= 4.0;
	uvv += 0.5;

	float height = texture(texture_terrain, uvv).r;
	float height_low_detail = texture(texture_terrain_low_detail, UV).r;

	VERTEX.y += mix(height_low_detail, height, in_bounds(uvv)) * texture_height_amplitude;

	// need to fix normals maybe
}

void fragment()
{
	vec3 terrain = texture(texture_terrain_low_detail, UV).rgb;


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