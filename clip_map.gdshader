shader_type spatial;
render_mode world_vertex_coords;

uniform float size;
uniform sampler2D texture_height;
uniform vec2 position;

varying vec2 uvv;

void vertex() 
{
	uvv = ((vec2(VERTEX.x, VERTEX.z)) / size) + 0.5;
	
	float h = texture(texture_height, uvv).r;
	
	
	VERTEX.y += h * 255.0;
}

void fragment() 
{
	ALBEDO = texture(texture_height, uvv).rgb;
}

