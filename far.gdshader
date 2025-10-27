shader_type spatial;

uniform sampler2D texture_terrain;

void vertex() {
	VERTEX.y += texture(texture_terrain, UV).r * 1000.0 * distance(UV, vec2(0.5));
}

