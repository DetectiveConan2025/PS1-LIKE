// Post-processing PSX: riduzione della profondità colore (15 bit come la PS1)
// con dithering ordinato 4x4, leggera vignettatura e grana.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform bool enabled = true;
uniform float color_levels = 32.0; // 32 livelli per canale = 15 bit
uniform float dither_strength : hint_range(0.0, 2.0) = 1.0;
uniform float vignette : hint_range(0.0, 1.0) = 0.35;
uniform float grain : hint_range(0.0, 0.2) = 0.03;

const float BAYER[16] = float[16](
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
);

float rand(vec2 co) {
	return fract(sin(dot(co, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec3 col = texture(screen_tex, SCREEN_UV).rgb;
	if (enabled) {
		vec2 px = floor(FRAGCOORD.xy);
		int idx = int(mod(px.x, 4.0)) + int(mod(px.y, 4.0)) * 4;
		float threshold = (BAYER[idx] / 16.0 - 0.5) * dither_strength;
		col += threshold / color_levels;
		col += (rand(px + vec2(TIME * 13.0, TIME * 7.0)) - 0.5) * grain;
		col = floor(col * (color_levels - 1.0) + 0.5) / (color_levels - 1.0);
		vec2 d = SCREEN_UV - 0.5;
		col *= 1.0 - dot(d, d) * vignette * 2.0;
	}
	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
