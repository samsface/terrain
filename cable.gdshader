shader_type spatial;
render_mode cull_disabled;

void vertex() {
	VERTEX.y -= pow(1.0 - (abs(UV.x - 0.5) * 2.0), 0.5) * 4.0;
}

void fragment() {
	ALBEDO = vec3(0.0);
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
