shader_type canvas_item;

// Noise maps
uniform float frequency_scale;

uniform float continentalness_frequency;
uniform int continentalness_octaves;
uniform sampler2D texture_continentalness_curve;

uniform float peaks_and_valleys_frequency;
uniform int peaks_and_valleys_octaves;
uniform sampler2D texture_peaks_and_valleys_curve;

uniform float erosion_frequency;
uniform int erosion_octaves;
uniform sampler2D texture_erosion_curve;


uniform float erosion_factor;
	uniform float peaks_and_valleys_factor;
// 2D Simplex Smooth Fractal Noise (artifact-free, FastNoiseLite-style)
// Returns value in [0.0, 1.0]

float hash12(vec2 p) {
    // Integer-safe hash
    const vec3 k = vec3(0.3183099, 0.3678794, 0.5);
    p = p * k.xy + k.zx;
    return fract(16.0 * k.z * fract(p.x * p.y * (p.x + p.y)));
}

vec2 grad2(float h) {
    float a = 6.2831853 * h;
    return vec2(cos(a), sin(a));
}

float simplex_smooth_single(vec2 p) {
    const float F2 = 0.3660254037844386;  // (√3 - 1)/2
    const float G2 = 0.2113248654051871;  // (3 - √3)/6

    // Skew
    float s = (p.x + p.y) * F2;
    vec2 i = floor(p + s);
    float t = (i.x + i.y) * G2;
    vec2 X0 = i - t;
    vec2 x0 = p - X0;

    // Corner order
    vec2 i1 = (x0.x > x0.y) ? vec2(1.0, 0.0) : vec2(0.0, 1.0);

    // Corner offsets
    vec2 x1 = x0 - i1 + G2;
    vec2 x2 = x0 - 1.0 + 2.0 * G2;

    // Gradients via integer-based hash
    vec2 g0 = grad2(hash12(i));
    vec2 g1 = grad2(hash12(i + i1));
    vec2 g2 = grad2(hash12(i + 1.0));

    // Smooth falloff
    float t0 = 0.6 - dot(x0, x0);
    float t1 = 0.6 - dot(x1, x1);
    float t2 = 0.6 - dot(x2, x2);

    t0 = max(t0, 0.0); t1 = max(t1, 0.0); t2 = max(t2, 0.0);
    t0 *= t0; t0 *= t0;
    t1 *= t1; t1 *= t1;
    t2 *= t2; t2 *= t2;

    float n0 = t0 * dot(g0, x0);
    float n1 = t1 * dot(g1, x1);
    float n2 = t2 * dot(g2, x2);

    // 70 gives roughly [-1, 1] range
    return 70.0 * (n0 + n1 + n2);
}

float simplex_smooth(vec2 p, float frequency, int octaves, float lacunarity, float gain) {
    float total = 0.0;
    float amplitude = 1.0;
    float max_amp = 0.0;

    for (int i = 0; i < octaves; i++) {
        total += simplex_smooth_single(p * frequency) * amplitude;
        max_amp += amplitude;
        frequency *= lacunarity;
        amplitude *= gain;
    }

    float value = total / max_amp;
    return value * 0.5 + 0.5; // normalize to [0, 1]
}

void fragment()
{
    float biome = 0.0;

    float continentalness = simplex_smooth(UV, continentalness_frequency * frequency_scale, continentalness_octaves, 2.0, 0.5);
    float continentalness_curve = texture(texture_continentalness_curve, vec2(continentalness)).r;

    float peaks_and_valleys = simplex_smooth(UV, peaks_and_valleys_frequency * frequency_scale, peaks_and_valleys_octaves, 2.0, 0.5);
    float peaks_and_valleys_curve = texture(texture_peaks_and_valleys_curve, vec2(peaks_and_valleys)).r;

   	float erosion = simplex_smooth(UV, erosion_frequency * frequency_scale, erosion_octaves, 2.0, 0.5);	
    float erosion_curve = texture(texture_erosion_curve, vec2(erosion)).r;

    float base_height = mix(continentalness_curve, peaks_and_valleys_curve, continentalness_curve);
		
  	float height = mix(base_height, base_height * erosion_curve, erosion_curve);

    COLOR = vec4(height , 0.0, 0.0, 1.0);
}
