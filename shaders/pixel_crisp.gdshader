shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float pixel_size : hint_range(1.0, 6.0, 1.0) = 3.0;
uniform float color_steps : hint_range(8.0, 64.0, 1.0) = 32.0;

void fragment() {
	vec2 resolution = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 pixel_position = floor(SCREEN_UV * resolution / pixel_size) * pixel_size;
	vec2 snapped_uv = (pixel_position + vec2(pixel_size * 0.5)) / resolution;
	vec4 source_color = texture(screen_texture, snapped_uv);
	vec3 limited_palette = floor(source_color.rgb * color_steps + 0.5) / color_steps;
	COLOR = vec4(limited_palette, source_color.a);
}
