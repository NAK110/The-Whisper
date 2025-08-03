shader_type canvas_item;

uniform float erase_progress : hint_range(0.0, 1.0);

void fragment() {
    vec4 tex_color = texture(TEXTURE, UV);
    if (UV.y < erase_progress) {
        tex_color.a = 0.0;  // Make part of the paper invisible
    }
    COLOR = tex_color;
}
