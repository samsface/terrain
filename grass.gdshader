shader_type spatial;
render_mode cull_disabled, unshaded;

uniform sampler2D texture_albedo;

varying float custom;

void vertex() 
{
	custom = INSTANCE_CUSTOM.x;
}

void fragment() {
    if (FRONT_FACING == false) {
         
    }

 
	ALBEDO = texture(texture_albedo, vec2(1.0 - UV.y)).rgb;
	//ALBEDO = vec3(0.0, custom, 0.0);
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
