shader_type canvas_item;

// Noise maps
uniform sampler2D texture_continentalness;
uniform sampler2D texture_erosion;
uniform sampler2D texture_peaks_and_valleys;
uniform sampler2D texture_heat;
uniform sampler2D texture_humidity;

// Curve maps (1D textures)
uniform sampler2D texture_continentalness_curve;
uniform sampler2D texture_erosion_curve;
uniform sampler2D texture_peaks_and_valleys_curve;


uniform float erosion_factor;
uniform float peaks_and_valleys_factor;

// Interpolate continentalness and peaks
float interpolate_between_continentalness_and_mountain_peaks(float continentalness, float peaks_and_valleys)
{

    // Sample curves
    float base_height = texture(texture_continentalness_curve, vec2(continentalness)).r;
    float peak_height = texture(texture_peaks_and_valleys_curve, vec2(peaks_and_valleys)).r;

    // Blend peaks into base height
    float blend_factor = smoothstep(0.0, 1.0, continentalness); // mountains stronger at higher continentalness
    return mix(base_height, peak_height, blend_factor);
}

// Apply erosion
float apply_erosion(float terrain, float erosion)
{
    float erosion_uv = erosion * 0.5 + 0.5;
    float erosion_curve = texture(texture_erosion_curve, vec2(erosion_uv, 0.5)).r;

    // Reduce height in eroded areas
    return terrain;// * (1.0 - 0.5 * erosion_curve);
}

float get_biome(vec2 uv)
{
	float humidity = texture(texture_humidity, uv).r;
	float heat = texture(texture_heat, uv).r;
	
	return 0.0;
}

void fragment() 
{
    float biome = 0.0;
    
    // Sample noise textures
    float continentalness = texture(texture_continentalness, UV).r;
    float continentalness_curve = texture(texture_continentalness_curve, vec2(continentalness)).r;
    
    float peaks_and_valleys = texture(texture_peaks_and_valleys, UV).r;
    float peaks_and_valleys_curve = texture(texture_peaks_and_valleys_curve, vec2(peaks_and_valleys)).r;
    
    float erosion = texture(texture_erosion, UV).r;
    float erosion_curve = texture(texture_erosion_curve, vec2(erosion)).r;
    
    // Blend continentalness with peaks/valleys
    float base_height = mix(continentalness_curve, peaks_and_valleys_curve, continentalness_curve);
    
    // Apply erosion (higher erosion lowers or smooths terrain)
    float height = mix(base_height, base_height * erosion_curve, erosion_curve);
	
    COLOR = vec4(height, 0.0, 0.0, 1.0);
}
