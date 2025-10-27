shader_type spatial;

#include "terrain.gdshaderinc"

uniform float rows;
uniform float spacing;
uniform sampler2D texture_albedo : source_color, repeat_disable;

varying float r;


float rand1(float seed)
{
    return fract(sin(seed * 12.9898) * 43758.5453);
}

float rand2(vec2 co)
{
    return fract(sin(dot(co, vec2(12.9898, 78.233))) * 43758.5453);
}

vec3 get_position(int index)
{
	vec3 pos = vec3(0.0);
	pos.z = float(index);
	pos.x = mod(pos.z, rows);
	pos.z = (pos.z - pos.x) / rows;

	pos.x -= rows * 0.5;
	pos.z -= rows * 0.5;

	pos *= spacing;

	return pos;
}

mat3 get_rand_transform(float rand)
{
	float angle = rand * 6.28318;
    float s = sin(angle);
    float c = cos(angle);
 	mat3 rot = mat3(
        vec3(c, 0.0, -s),
        vec3(0.0, 1.0, 0.0),
        vec3(s, 0.0,  c)
    );

	float scale = mix(0.5, 1.5, rand);
    mat3 scale_mat = mat3(
        vec3(scale, 0.0,   0.0),
        vec3(0.0,   scale, 0.0),
        vec3(0.0,   0.0,   scale)
    );

	return scale_mat * rot;
}

void vertex()
{
	vec3 pos = get_position(INSTANCE_ID);
	pos -= mod(player_position, spacing);

	vec2 terrain = texture(texture_terrain, pos.xz * (1.0 / 1024.0) + 0.5).rg;
	pos.y = terrain.r * 255.0;
	
	float is_water =  1.0 - step(water_level, terrain.r);

	vec3 world_pos = pos + vec3(player_position.x, 0.0, player_position.z);

	float rand = rand2(world_pos.xz);

	VERTEX *= 15.0;

	mat3 transform = get_rand_transform(rand);
	VERTEX = transform * VERTEX;
	NORMAL = transform * NORMAL; // For correct lighting

	VERTEX.xz += pos.xz;
	VERTEX.x += (rand * 2.0 - 1.0) * spacing * 0.5;
	VERTEX.z += (rand1(rand) * 2.0 - 1.0) * spacing * 0.5;
	VERTEX.y += pos.y;
	VERTEX.y -= 99999999.0 * (ceil(terrain.g) + is_water) - hide;
}

void fragment()
{

	vec4 color = texture(texture_albedo, UV);
	ALBEDO = color.rgb;
	ALPHA = round(color.a);
	ALPHA_SCISSOR_THRESHOLD = 0.5;

}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
