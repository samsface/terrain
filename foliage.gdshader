shader_type particles;

uniform sampler2D texture_terrain : source_color;
uniform float map_size;
uniform float rows = 4.0;
uniform float spacing = 1.0;
uniform vec2 offset;

vec3 get_position(uint index, vec2 emission_transform)
{
	vec3 pos = vec3(0.0);
	pos.z = float(index);
	pos.x = mod(pos.z, rows);
	pos.z = (pos.z - pos.x) / rows;

	pos.x -= rows * 0.5;
	pos.z -= rows * 0.5;

	pos *= spacing;

	pos.xz += emission_transform;// - mod(emission_transform, spacing);
	//pos.xz += 512.0;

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
    vec3 pos = get_position(INDEX, vec2(0.0));
	
	
	vec2 xx = pos.xz;
	//xx -= EMISSION_TRANSFORM[3].xz - mod(EMISSION_TRANSFORM[3].xz, spacing);
	
	
	float pixel_size = (1.0 / map_size);
	float half_pixel_size = pixel_size * 0.5;

	vec2 terrain = texture(texture_terrain, (xx / map_size) + 0.5).rg;
    float is_road = terrain.g;
    float height = terrain.r;
	
	
	CUSTOM.x = height;

	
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

	//TRANSFORM = mat4(rot * scale_mat);

	//pos.x += (rand(rand(hash)) - 0.5) * 1.0;
	//pos.z += (rand(hash) - 0.5) * 1.0;


    TRANSFORM[3].xz = pos.xz;
    TRANSFORM[3].y = height * 255.0;

	
	float d = distance(pos.xz, EMISSION_TRANSFORM[3].xz);
	//TRANSFORM[3].y -= (d / (spacing * rows * 0.5)) * scale;
		
    TRANSFORM[3].y -= -10000.0 * ceil(is_road);
	
	
}
