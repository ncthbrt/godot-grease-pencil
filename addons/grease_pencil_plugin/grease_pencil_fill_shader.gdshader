shader_type spatial;
render_mode cull_disabled;

varying vec4 vertex_color;
uniform vec4 base_color: source_color;

void vertex() {
	// Called for every vertex the material is visible on.
	vertex_color = COLOR * base_color;	
}

void fragment() {
	EMISSION.rgb = vertex_color.rgb;
	ALPHA = 1.; //vertex_color.a;
	ALBEDO = vec3(0);
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
