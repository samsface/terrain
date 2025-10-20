shader_type canvas_item;

uniform float edge_fade : hint_range(0.0, 0.5) = 0.1;

void fragment() {
    // Get UV coordinates (0–1)
    vec2 uv = UV;

    // Distance from the nearest edge of the square
    float dist_x = min(uv.x, 1.0 - uv.x);
    float dist_y = min(uv.y, 1.0 - uv.y);
    float dist = min(dist_x, dist_y);

    // Compute fade factor — 1.0 in center, fades to 0 near edges
    float alpha_factor = smoothstep(0.0, edge_fade, dist);

    // Use the base texture if present
    vec4 color = texture(TEXTURE, uv);
    color.a *= alpha_factor;

    COLOR = color;
}
//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
