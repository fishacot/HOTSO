shader_type spatial;

uniform sampler2D masks : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 enamel : source_color = vec4(0.78, 0.36, 0.24, 1.0);
uniform vec4 exposed_primer : source_color = vec4(0.315, 0.265, 0.225, 1.0);
// Authored local mesh half-height; visual geometry team can override this.
uniform float beam_half_height = .18;
varying vec3 meters;
varying vec3 beam_normal;

void vertex() {
	meters = VERTEX;
	beam_normal = NORMAL;
}

void fragment() {
	// The beam is narrow and long. Sample in physical local metres so the
	// same coating wraps along the rail without stretching into stripes.
	vec3 normal_axis = abs(normalize(beam_normal));
	vec2 p = normal_axis.y > 0.6 ? meters.xz : (normal_axis.x > normal_axis.z ? meters.zy : meters.xy);
	vec4 detail = texture(masks, p * 0.43 + vec2(0.17, 0.32));
	float panels = texture(masks, p * 0.18 + vec2(0.37, 0.61)).r - 0.5;
	// Wide primer marks remain readable; tiny chips vanish before becoming specks.
	float footprint = max(length(dFdx(p)), length(dFdy(p)));
	float local_detail = 1.0 - smoothstep(.035, .14, footprint);
	float height_local = abs(meters.y) * (.18 / max(beam_half_height, .001));
	float edges = smoothstep(0.147, 0.185, height_local);
	float chips = edges * smoothstep(0.57, 0.84, detail.r + 0.19 * (1.0 - detail.a));
	ALBEDO = mix(enamel.rgb, exposed_primer.rgb, 0.42 * chips * local_detail) * (0.98 + 0.17 * panels + 0.09 * (detail.g - 0.5) * local_detail);
	ROUGHNESS = clamp(0.67 + 0.12 * panels + 0.09 * chips * local_detail, 0.58, 0.85);
	METALLIC = 0.09 + 0.16 * chips * local_detail;
	SPECULAR = 0.25;
}
