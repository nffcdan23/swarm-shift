shader_type canvas_item;
// Frosted glass: what is drawn behind the control, blurred and darkened a
// little, clipped to a rounded rectangle. Used behind NeonButton's GLASS kind,
// whose own translucent fill and border are drawn on top.
// Fades with the control's modulate.

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float blur = 3.2;
uniform float shade = 0.72;
uniform vec2 rect_size = vec2(100.0, 100.0);
uniform float radius = 16.0;

void fragment() {
	vec3 behind = textureLod(screen_texture, SCREEN_UV, blur).rgb * shade;
	vec2 p = UV * rect_size - rect_size * 0.5;
	vec2 q = abs(p) - (rect_size * 0.5 - vec2(radius));
	float d = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
	float inside = clamp(0.5 - d, 0.0, 1.0);
	COLOR = vec4(behind, inside * COLOR.a);
}
