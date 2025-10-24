shader_type spatial;
render_mode cull_disabled;

uniform sampler2D texture_curve;
uniform float len;
uniform float instance_count;

void vertex() 
{
	float factor = float(INSTANCE_ID) / instance_count;
	
	VERTEX.z += factor * 1000.0;
	VERTEX.x += texture(texture_curve, vec2(factor)).r * 33.0;
	
	//VERTEX.y -= 999999.0;
}

void fragment() {
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
