// The game's own CRT/dither screen (2D art pass slice 3): drawn in code, no assets, no clock, nothing random.
// Reads what is already on screen and gives it ordered (Bayer 4x4) dither, faint scanlines and a soft vignette.
// Every parameter comes from GameSkin.CRT_* through CrtOverlay; strength 0 shows the screen unchanged.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float strength : hint_range(0.0, 1.0) = 1.0;
uniform float levels = 24.0;      // colour steps per channel before dithering
uniform float scan_dark = 0.06;   // how much every other screen row darkens
uniform float scan_px = 2.0;      // scanline period in screen pixels
uniform float vignette = 0.18;    // corner darkening
uniform float dither_px = 1.0;    // dither cell size in screen pixels

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	vec2 cell = floor(FRAGCOORD.xy / max(dither_px, 1.0));
	int i = int(mod(cell.y, 4.0)) * 4 + int(mod(cell.x, 4.0));
	float b = BAYER[i] / 16.0 - 0.5;
	vec3 q = clamp(floor(c * levels + 0.5 + b) / levels, 0.0, 1.0);
	float scan = 1.0 - scan_dark * step(scan_px * 0.5, mod(FRAGCOORD.y, max(scan_px, 1.0)));
	vec2 v = SCREEN_UV - 0.5;
	float vig = 1.0 - vignette * dot(v, v) * 2.0;
	COLOR = vec4(mix(c, q * scan * vig, strength), 1.0);
}
