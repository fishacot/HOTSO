shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// A short soft streak, not six translucent box faces. Fade before subpixel
// sparkle dominates. Starts a little beyond the camera to avoid a near-plane flash.
varying float foot_coverage;
void vertex() {
	MODELVIEW_MATRIX = mat4(
		vec4(1., 0., 0., 0.),
		vec4(0., 1., 0., 0.),
		vec4(0., 0., 1., 0.),
		MODELVIEW_MATRIX[3]
	);
	// A distant .021 m streak becomes narrower than one raster sample.
	// Broaden only its projected horizontal footprint and conserve opacity.
	// This reduces disappearing/reappearing subpixel streaks without adding rain.
	float view_depth = max(.1, -MODELVIEW_MATRIX[3].z);
	float half_px_per_m = VIEWPORT_SIZE.x * abs(PROJECTION_MATRIX[0][0]) * .5 / view_depth;
	float pixel_width = .021 * half_px_per_m;
	float widening = max(1., 1.75 / max(.1, pixel_width));
	foot_coverage = 1. / widening;
	VERTEX.x *= widening;
	VERTEX.x += VERTEX.y * .055;
}
void fragment() {
	float x = abs(UV.x * 2. - 1.);
	float lateral = 1. - smoothstep(.06, .95, x);
	float vertical = smoothstep(.0, .17, UV.y) * (1. - smoothstep(.44, 1., UV.y));
	float dist = length(VERTEX);
	float depth = smoothstep(.42, 1.15, dist) * (1. - smoothstep(8.5, 17.5, dist));
	ALBEDO = vec3(.57, .655, .70);
	ALPHA = .43 * lateral * vertical * depth * foot_coverage;
}
