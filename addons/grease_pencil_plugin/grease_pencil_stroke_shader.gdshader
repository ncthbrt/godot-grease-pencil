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

// UV
// float Signed offset
// float Factor

// UV2
varying float accumulative_length;
varying float softness;
// CUSTOM0
varying float u_scale;
varying float uv_rotation;
varying vec2 uv_translation;
// CUSTOM1
varying vec2 uv_scale;
varying float point_index;
varying float accumulative_stroke_count;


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
		accumulative_length = UV2.x;
		softness = UV2.y;
		
		u_scale = CUSTOM0.x;
		uv_rotation = CUSTOM0.y;
		uv_translation = vec2(CUSTOM0.zw);
		
		uv_scale = vec2(CUSTOM1.xy);
		point_index = CUSTOM1.z;
		accumulative_stroke_count = CUSTOM1.w;
	}
	softness = CUSTOM0.y;
}

const int MAX_STROKES = 4;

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
			// This is the index of the current stroke. 
			// But if the strokes overlap, then MORE than one stroke 
			// is possible at this point. What do?
			// Calculate overlaps			
			
		}
		else if(stroke_placement == 1)  // Radius
		{
			// For this one we need the total 
			// length of the stroke to get the indices of the 
			// stroke elements. Pack in UVs?
			// Above is wrong.It isn't quite correct. Because this is 
			// dependant upon the _radius_ of the preceeding
			// strokes. We need to compute the index in blender and pack in
			// CUSTOM1.w
		}
		else if(stroke_placement == 2) // Density
		{
			// What is density?
			// Number of strokes per unit length
			// For this one we need the total 
			// length of the stroke to get the count of 
			// stroke elements which can then be used to calculate spacing. 
			// Pack in UVs?
			float stroke_length = signed_radius_length_point_index.z;
			float stroke_index = stroke_length / stroke_density;
			// We can do this one right now
		}
	}
}
