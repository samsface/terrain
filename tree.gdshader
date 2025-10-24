shader_type spatial;
render_mode unshaded, cull_disabled;

// parameters you can tune in the inspector
uniform float radius : hint_range(0.0, 100.0) = 5.0;    // sphere radius
uniform float instance_scale : hint_range(0.0, 2.0) = 0.15; // per-instance object scale
uniform float seed_jitter : hint_range(0.0, 10.0) = 1.0; // extra randomness
uniform float global_spin : hint_range(0.0, 6.2831853) = 0.0; // optional global rotation offset

// simple hash / random from a float (GPU-friendly)
float hash1(float x) {
    return fract(sin(x) * 43758.5453123);
}
float hash2(float x) {
    return fract(cos(x * 12.9898 + 78.233) * 43758.5453);
}

void fragment() {
	ALBEDO = vec3(0.0, 1.0, 0.0);
}
