// A rim glow around an enemy under a spell's effect (StatusAura): bright where the sphere's surface turns away from
// the camera, nearly clear in the middle, added onto what is behind it.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled;

uniform vec4 colour : source_color = vec4(1.0, 0.82, 0.15, 1.0);
uniform float strength = 1.2;
// 0 to 1: the fade in and out.
uniform float opacity = 1.0;

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - facing, 2.5);
	ALBEDO = colour.rgb;
	ALPHA = clamp((rim * strength + 0.06) * opacity * colour.a, 0.0, 1.0);
}
