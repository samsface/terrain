shader_type canvas_item;

uniform sampler2D texture_height;
uniform sampler2D flatten_curve;

void fragment() 
{
	COLOR.r = texture(texture_height, UV).r;
	COLOR.g = 0.0;
	COLOR.b = 0.0;
	COLOR.a = 1.0 - texture(flatten_curve, vec2(UV.y)).r;
}
