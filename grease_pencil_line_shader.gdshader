shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, depth_prepass_alpha;
uniform vec4 color: source_color;
varying vec4 vertex_color;
varying float softness;

void vertex() {
	vec3 curve_tangent = normalize(MODELVIEW_MATRIX * vec4(NORMAL, 0.)).xyz;
	NORMAL = vec3(0, 0, -1);
	TANGENT = curve_tangent;
	vertex_color = COLOR * color;
	float radius = (UV.y * 2. - 1.);	
	BINORMAL = normalize(cross(TANGENT, NORMAL));	
	BINORMAL = normalize(vec3(BINORMAL.xy, 0));
	vec3 model_binormal = (INV_VIEW_MATRIX * inverse(MODEL_MATRIX) * vec4(BINORMAL, 0)).xyz;
	vec3 offset = model_binormal * radius;
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX + offset, 1.)).xyz;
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
