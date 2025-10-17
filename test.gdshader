shader_type spatial;


uniform sampler2D texture_height : repeat_enable, source_color;
uniform float texture_height_amplitude;
uniform sampler2D texture_road_markings : repeat_disable, source_color;
uniform sampler2D texture_road : source_color, repeat_disable;
uniform sampler2D texture_terrain_color : source_color, repeat_disable;

varying vec2 uvv;

void vertex()
{

	float m = 1024.0;
	vec2 uv = UV;
	uv -= 0.5;

	uv += NODE_POSITION_WORLD.xz * (1.0 / m);


	uv -= 0.5;

	uv *= (m / 1024.0);

	uv += 0.5;

	uvv = uv;

	float height = texture(texture_height, uv).r;
	height *= texture_height_amplitude;
	//height *= pow(distance_to_road, 6.0);

	VERTEX.y += height;
}

void fragment()
{
	vec3 terrain = texture(texture_height, uvv).rgb;

	float road_factor = terrain.g;

	vec3 color_terrain = texture(texture_terrain_color, vec2(terrain.r)).rgb;
	ALBEDO = color_terrain;

	vec4 color_road = texture(texture_road, vec2(road_factor));
	ALBEDO = mix(ALBEDO, color_road.rgb, color_road.a);

	float road_markings = texture(texture_road_markings, vec2(road_factor)).r;
	ALBEDO = mix(ALBEDO, vec3(1.0), road_markings);

	//ALBEDO = terrain;

}