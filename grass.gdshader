shader_type spatial;
render_mode cull_disabled, unshaded;

uniform sampler2D texture_albedo;


void fragment() {
    if (FRONT_FACING == false) {
         
    }

 
	ALBEDO = texture(texture_albedo, vec2(1.0 - UV.y)).rgb;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
