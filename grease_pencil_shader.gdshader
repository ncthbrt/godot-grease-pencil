shader_type spatial;

uniform vec4 color: source_color;


void vertex() {
	vec3 curve_tangent = normalize(MODELVIEW_MATRIX * vec4(NORMAL, 0.)).xyz;
	NORMAL = vec3(0, 0, -1);	
	TANGENT = curve_tangent;
	float offset = (UV.y * 2. - 1.);
	offset = sign(offset) * length((MODELVIEW_MATRIX * vec4(offset, offset, offset, 0.)).xyz);
	BINORMAL = sign(offset) * normalize(cross(curve_tangent, NORMAL));
	vec3 delta = BINORMAL * abs(offset);
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.)).xyz;
	VERTEX = VERTEX + delta;
}

void fragment() {
	ALBEDO = vec3(0);
	EMISSION = color.rgb;
}
