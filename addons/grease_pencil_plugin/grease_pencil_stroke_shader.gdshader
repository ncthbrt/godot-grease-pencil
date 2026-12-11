shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, depth_prepass_alpha;



uniform int stroke_type: hint_enum("Line", "Dots", "Squares") = 0;
uniform int stroke_style: hint_enum("Solid", "Texture") = 0;

uniform int stroke_placement: hint_enum("Count", "Radius", "Density") = 1;
uniform float stroke_spacing = 0.1;
uniform float stroke_density = 10;
uniform int stroke_count = 1;

uniform vec4 base_color: source_color;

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

varying vec4 vertex_color;
varying float softness;
varying vec3 radius_factor_length;
varying float uscale;
varying float uv_rotation;
varying vec2 uv_translation;
varying vec2 uv_scale;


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
	if(stroke_type == 0) // Line
	{
		UV = vec2(stroke_uv_factor, 1) * UV;
	}
	else 
	{
		
	}
	softness = CUSTOM0.y;
	//radius_factor_length = vec2(CUSTOM0.x;
}

void fragment() {
	
	ALBEDO = vec3(0);
	EMISSION = vertex_color.rgb;
	float half = abs(2. * (UV.y - 0.5));
	ALPHA = 1. - smoothstep(1. - softness, 1., half);
	ALPHA *= vertex_color.a;
	if(stroke_type == 0) // Line 
	{		
		if(stroke_style == 1) // Texture 
		{
			vec4 color = texture(stroke_texture, UV);	
			EMISSION.rgb *= color.rgb;
			ALPHA *= color.a;
		}
	}
	else // Squares or dots
	{
		if(stroke_placement == 0) // Count 
		{
			// This will require special UV support I think
			// Each segment will need a unique number per vertex 
			// to interpolate stroke correctly
			// Can we calculate by using distance? No....
		}
		else if(stroke_placement == 1)  // Radius
		{
			// For this one we need the total 
			// length of the stroke to get the indices of the 
			// stroke elements. Pack in UVs?
		}
		else if(stroke_placement == 2) // Density
		{
			// What is density?
			// Number of strokes per unit length
			// For this one we need the total 
			// length of the stroke to get the count of 
			// stroke elements which can then be used to calculate spacing. 
			// Pack in UVs?
		}		
	}
}
