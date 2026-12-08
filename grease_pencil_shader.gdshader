shader_type spatial;

uniform vec4 color: source_color;


void vertex() {
	vec3 curve_tangent = normalize(MODELVIEW_MATRIX * vec4(TANGENT, 0.)).xyz;
	NORMAL = vec3(0, 0, -1);	
	BINORMAL = normalize(cross(NORMAL, BINORMAL));	
	TANGENT = normalize(MODELVIEW_MATRIX * vec4(TANGENT, 0.)).xyz;
	float offset = UV.y * 2. - 1.;
	vec3 delta = 2.*CUSTOM0.xyz - 1.;
	vec3 pivot = (MODELVIEW_MATRIX * vec4(delta + VERTEX, 1.)).xyz;
	VERTEX = pivot + curve_tangent * offset;
}

void fragment() {
	ALBEDO = vec3(0);
	EMISSION = color.rgb;
}
