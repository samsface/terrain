shader_type particles;

uniform sampler2D texture_terrain : source_color;
uniform sampler2D tree_map : repeat_disable, filter_linear_mipmap;
uniform vec2 map_size;

uniform float rows = 4.0;
uniform float spacing = 1.0;
uniform vec2 offset;


vec3 get_position(uint index, mat4 emission_transform)
{
	vec3 pos = vec3(0.0);
	pos.z = float(index);
	pos.x = mod(pos.z, rows);
	pos.z = (pos.z - pos.x) / rows;

	pos.x -= rows * 0.5;
	pos.z -= rows * 0.5;

	pos *= spacing;

	pos.x += emission_transform[3].x - mod(emission_transform[3].x, spacing);
	pos.z += emission_transform[3].z - mod(emission_transform[3].z, spacing);

	return pos;
}



float rand(float seed)
{
    return fract(sin(seed * 12.9898) * 43758.5453);
}


float rand2(vec2 co)
{
    return fract(sin(dot(co, vec2(12.9898, 78.233))) * 43758.5453);
}

float isOutOfBounds(vec2 uv) {
    return float(any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0))));
}

float hash13(vec3 p) {
    p = fract(p * 0.1031);
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}

void start()
{
    vec3 pos = get_position(INDEX, EMISSION_TRANSFORM);
	
    float is_road = texture(texture_terrain, pos.xz / map_size).g;
    float height = texture(texture_terrain, pos.xz / map_size).r;
	
    float hash = rand2(pos.xz);
	
  	float angle = rand(hash) * 6.28318;
    float s = sin(angle);
    float c = cos(angle);
 	mat3 rot = mat3(
        vec3(c, 0.0, -s),
        vec3(0.0, 1.0, 0.0),
        vec3(s, 0.0,  c)
    );
	
	float scale = mix(1.0, 2.0, rand(hash));
    mat3 scale_mat = mat3(
        vec3(scale, 0.0,   0.0),
        vec3(0.0,   scale, 0.0),
        vec3(0.0,   0.0,   scale)
    );

	TRANSFORM = mat4(rot * scale_mat);

	pos.x += (rand(hash) - 0.5) * 2.0;
	pos.z += (rand(hash) - 0.5) * 2.0;


    TRANSFORM[3].xz = pos.xz;
    TRANSFORM[3].y = height * 255.0;
	
	float d = distance(pos.xz, EMISSION_TRANSFORM[3].xz);
	TRANSFORM[3].y -= (d / (spacing * rows * 0.5)) * scale;
		
    TRANSFORM[3].y -= -10000.0 * ceil(is_road);
}
