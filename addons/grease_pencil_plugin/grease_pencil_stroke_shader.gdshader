shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, depth_prepass_alpha;

varying vec4 vertex_color;
varying float softness;


uniform int stroke_type: hint_enum("Line", "Dots", "Squares") = 0;
uniform int stroke_style: hint_enum("Solid", "Texture") = 0;
/**
 * Defines how dots and squares are placed along strokes.
 */
uniform int stroke_placement: hint_enum("Count", "Radius", "Density") = 1;
/**
 * Spacing between dots or squares as a percentage of the diameter
 * Ignored if `stroke_placement` is not "Radius"
 */
uniform float stroke_spacing = 0.1;
/**
 * Density of dots along the stroke per meter
 * Ignored if `stroke_placement` is not "Density"
 */
uniform float stroke_density = 10;

/**
 * Number of dots or squares per stroke segment.
 * Ignored if `stroke_placement` is not "Count"
 */
uniform int stroke_count = 1;

/**
 * Base color of the stroke. Multiplied by other vertex colors and texture if used
 */
uniform vec4 base_color: source_color;
/**
 * Texture of the stroke
 */
uniform sampler2D stroke_texture: source_color, hint_default_white, repeat_enable;
uniform float stroke_blend: hint_range(0, 1) = 1.0;
uniform int stroke_alignment: hint_enum("Path", "Object", "Fixed") = 0;
uniform float stroke_rotation: hint_range(-90.0, 90.0) = 0;
uniform float stroke_uv_factor = 1.;

group_uniforms Randomize;
uniform float noise_scale = 1.0;
uniform float boil_strength = 0.0;
uniform float randomize_size = 0.0;
uniform float randomize_strength = 0.0;
uniform float randomize_rotation = 0.0;
uniform float randomize_hue = 0.0;
uniform float randomize_saturation = 0.0;
uniform float randomize_value = 0.0;

void vertex() {
	vec3 curve_tangent = normalize(MODELVIEW_MATRIX * vec4(NORMAL, 0.)).xyz;
	NORMAL = vec3(0, 0, -1);
	TANGENT = curve_tangent;
	vertex_color = COLOR * base_color;
	float radius = UV.y * 2. - 1.;	
	BINORMAL = normalize(cross(TANGENT, NORMAL));	
	BINORMAL = normalize(vec3(BINORMAL.xy, 0));
	vec3 offset = radius*(inverse(MODELVIEW_MATRIX) * vec4(BINORMAL, 0)).xyz;		
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX - offset, 1.)).xyz;
	UV = vec2(UV.x, sign(radius) > 0. ? 1. : 0.);
	softness = CUSTOM0.x;
}

void fragment() {
	ALBEDO = vec3(0);
	EMISSION = vertex_color.rgb;
	float half = abs(2. * (UV.y - 0.5));
	ALPHA = 1. - smoothstep(1. - softness, 1., half);
	ALPHA *= vertex_color.a;	
}
