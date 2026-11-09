shader_type spatial;

uniform sampler2DArray texture_array : source_color;
uniform int texture_index = 0;

void fragment() {
    ALBEDO = texture(
        texture_array,
        vec3(UV, float(texture_index))
    ).rgb;
}
