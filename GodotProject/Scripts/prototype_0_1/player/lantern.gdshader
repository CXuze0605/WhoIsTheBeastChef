shader_type canvas_item;

// Use local texel offsets so the rim follows the silhouette on every frame,
// including mirrored frames of the old 4x3 heavy walk sheet.
uniform bool chef = false;
uniform bool coat = false;
uniform bool raised_arm = false;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 source = texture(TEXTURE, UV);
	vec3 col = source.rgb;
	vec2 tap = TEXTURE_PIXEL_SIZE;
	float west = texture(TEXTURE, UV - vec2(tap.x, 0.0)).a;
	float north = texture(TEXTURE, UV - vec2(0.0, tap.y)).a;
	float east = texture(TEXTURE, UV + vec2(tap.x, 0.0)).a;
	float south = texture(TEXTURE, UV + vec2(0.0, tap.y)).a;
	if (coat) {
		// Give the heavyweight's grey tunic a blue-green lacquer ramp. Isolate
		// the original matte flecks that used to flash white between steps.
		vec2 frame_uv = fract(UV * vec2(4., 3.));
		if (min(col.r, min(col.g, col.b)) > 0.82) {
			source.a = 0.0;
		}
		if (abs(col.r - col.g) + abs(col.b - col.g) < 0.10) {
			vec3 ink = vec3(.088, .066, .125);
			vec3 dye = mix(ink, vec3(.18, .37, .42), smoothstep(.31, .54, col.g));
			col = frame_uv.y < .54 ? dye : mix(ink, vec3(.35, .19, .23), col.g);
		}
		if (col.r > 0.52 && col.g < 0.28) {
			col *= vec3(1.4, 1.32, .88);
		}
		// Stitched cap badge and brass piping, locked to the original 64px
		// cell so a change of horizontal facing mirrors the details too.
		vec2 p = floor(frame_uv * 64.);
		// Attack arm is articulated separately. Paint the shirt and pants
		// beneath the old arm on the stationary pose of this sheet only.
		if (raised_arm && p.y > 19. && p.y <= 46. && p.x >= (p.y < 37. ? 42. : 38.)) {
			col = p.y < 37. ? vec3(.10, .235, .30) : vec3(.16, .115, .16);
			if (p.x > 48. && p.y < 37.) {
				source.a = 0.;
			}
			if (p.x == 48. || p.y == 37.) {
				col = vec3(.10, .066, .11);
			}
		}
		float badge = dot(abs(p - vec2(33., 3.)), vec2(1.));
		if (badge <= 2.) {
			col = badge < 1. ? vec3(1., .97, .69) : vec3(1., .64, .15);
		}
		if (p.y >= 20. && p.y < 32. && p.x < 41. && col.b > col.r && col.b > .12) {
			float hem = abs(p.x - 24.) + p.y;
			if (hem > 29. && hem < 32.) {
				col = vec3(.84, .49, .19);
			}
		}
		if (min(min(west, north), min(east, south)) < 0.5) {
			col = vec3(.10, .066, .11);
		}
	}
	float light = 1.0 - min(west, north);
	float shadow = 1.0 - min(east, south);
	col = mix(vec3(.058, .031, .085), col * vec3(1.12, 1.06, .98), .94);
	col += light * vec3(.36, .19, .075);
	col += shadow * vec3(.016, .054, .065);
	if (chef && source.a < .01 && max(max(north, west), max(east, south)) > .5) {
		col = mix(vec3(.52, .23, .10), vec3(1., .81, .42), max(south, east));
		source.a = 0.94;
	}
	COLOR = vec4(col, source.a) * tint;
}
