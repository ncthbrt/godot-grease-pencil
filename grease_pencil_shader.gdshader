shader_type spatial;

uniform vec4 color: source_color;

varying vec3 custom_uv;

void vertex() {
	vec3 delta = vec3(CUSTOM0.xy, CUSTOM0.z);
	vec3 pivot = (MODEL_MATRIX * vec4(VERTEX + delta, 1.0)).xyz;
    //// Get the model position in world space
    //// For VR, we'll use the eye position directly
    vec3 camera_pos = CAMERA_POSITION_WORLD;
    vec3 to_camera = normalize(camera_pos - pivot);
//
    //// Calculate the right vector
    vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to_camera));
    //// Keep up vector strictly vertical
    vec3 up = vec3(0.0, 1.0, 0.0);
    //// Recalculate forward vector to ensure orthogonality
    vec3 forward = normalize(cross(right, up));
//
    //// Build the billboard matrix
    mat4 billboard_matrix = mat4(
        vec4(right, 0.0),
        vec4(up, 0.0),
        vec4(forward, 0.0),
        vec4(pivot, 1.0)
    );
	MODELVIEW_MATRIX = VIEW_MATRIX * billboard_matrix;	
}

void fragment() {
	ALBEDO = color.xyz;	
	NORMAL = vec3(0.5, 0.5, 0.75);
}

void light() {
	SPECULAR_LIGHT = vec3(1);	
}
