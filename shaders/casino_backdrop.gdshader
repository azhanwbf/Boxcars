shader_type canvas_item;

// ==============================================================================
// BOXCARS 0.1 — Optimized 320x200 Pixel-Art Woven Baize Felt & Atmosphere Shader
// Rendered inside a 320x200 SubViewport (64x fewer GPU fragments!) and scaled
// nearest-neighbor. Computes woven felt ONCE even when crossfading modes.
// ==============================================================================

uniform int mode_a = 0;
uniform int mode_b = 0;
uniform float mode_mix : hint_range(0.0, 1.0) = 0.0;
uniform vec4 base_color : source_color = vec4(0.11, 0.34, 0.24, 1.0);
uniform vec4 dark_color : source_color = vec4(0.055, 0.16, 0.12, 1.0);
uniform vec4 accent_color : source_color = vec4(0.867, 0.635, 0.235, 1.0);
uniform vec4 neon_color : source_color = vec4(0.28, 0.80, 0.86, 1.0);
uniform float impact_pulse : hint_range(0.0, 1.0) = 0.0;
uniform float time_scale = 1.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

vec3 woven_table_felt(vec2 puv, vec2 px, vec2 c, float d) {
	float lamp = floor(clamp(1.0 - d * 1.05, 0.0, 1.0) * 7.0 + 0.5) * (1.0 / 7.0);
	float weave = mod(px.x + px.y, 2.0) * 0.032 - 0.016;
	float diag_grain = step(0.5, mod(floor(px.x * 0.5) - floor(px.y * 0.5), 4.0)) * 0.014;
	vec3 col = mix(dark_color.rgb, base_color.rgb * 1.18, lamp) + weave + diag_grain;

	vec2 ap = abs(puv - 0.5);
	float outer_frame = step(abs(max(ap.x * 1.02, ap.y * 1.04) - 0.44), 0.0045);
	float inner_oval = step(abs(length(c * vec2(0.86, 1.18)) - 0.42), 0.0045);
	vec2 tile = abs(mod(px, 24.0) - 12.0);
	float diamond = step(abs((tile.x + tile.y) - 12.0), 0.7) * 0.055 * smoothstep(0.28, 0.58, d);
	return mix(col, accent_color.rgb, outer_frame * 0.24 + inner_oval * 0.20 + diamond);
}

vec3 eval_singularity(vec2 px, vec2 c, float r, float t) {
	float ang = atan(c.y, c.x);
	float neb = floor((0.5 + 0.5 * sin(r * 14.0 - t * 0.8 + sin(ang * 3.0))) * 5.0) * 0.2;
	vec3 col = mix(vec3(0.05, 0.04, 0.08), vec3(0.16, 0.09, 0.22), neb * smoothstep(0.75, 0.22, r));

	float r1 = step(abs(r - 0.44), 0.008);
	float ticks1 = step(abs(r - 0.44), 0.022) * step(0.84, cos((ang + t * 0.18) * 24.0));
	float r2 = step(abs(r - 0.32), 0.009);
	float ticks2 = step(abs(r - 0.32), 0.020) * step(0.80, cos((ang - t * 0.28) * 16.0));
	float cross_axis = step(abs(sin((ang + t * 0.08) * 4.0)), 0.018) * step(0.22, r) * step(r, 0.46);
	col = mix(col, accent_color.rgb, clamp(r1 * 0.65 + ticks1 * 0.55 + r2 * 0.55 + ticks2 * 0.45 + cross_axis * 0.28, 0.0, 0.9));

	float photon = step(abs(r - 0.215), 0.012);
	float corona = step(abs(r - 0.235), 0.015) * (0.5 + 0.5 * sin(ang * 8.0 - t * 2.5));
	col = mix(col, vec3(0.84, 0.26, 0.26), corona * 0.65);
	col = mix(col, vec3(0.98, 0.93, 0.78), photon * 0.85);
	col = mix(col, vec3(0.03, 0.025, 0.05), step(r, 0.205));

	vec2 shifted = px + vec2(floor(t * 2.0), 0.0);
	vec2 cell = floor(shifted * (1.0 / 14.0));
	vec2 loc = mod(shifted, 14.0);
	float sr = hash21(cell);
	if (r > 0.23 && sr > 0.76) {
		vec2 sp = floor(vec2(hash21(cell + 1.3), hash21(cell + 4.7)) * 10.0) + 2.0;
		float star = step(abs(loc.x - sp.x) + abs(loc.y - sp.y), 1.1);
		col = mix(col, mix(vec3(0.96, 0.92, 0.82), neon_color.rgb, step(0.88, sr)), star * 0.8);
	}
	return col;
}

vec3 apply_atmosphere(int mode, vec3 col, vec2 px, float t) {
	if (mode == 0) {
		col *= (mod(px.y, 2.0) < 1.0) ? 0.93 : 1.0;
		vec2 spx = px + vec2(0.0, floor(t * 6.0));
		vec2 cell = floor(spx * (1.0 / 26.0));
		float r = hash21(cell);
		if (r > 0.82) {
			vec2 loc = mod(spx, 26.0);
			vec2 mp = floor(vec2(hash21(cell + 2.1), hash21(cell + 5.3)) * 18.0) + 4.0;
			vec2 dm = loc - mp;
			float ember = step(dot(dm, dm), 1.44);
			col = mix(col, accent_color.rgb, ember * 0.35);
		}
	} else if (mode == 1) {
		float diag_x = px.x + px.y * 0.35;
		float cid = floor(diag_x * (1.0 / 6.0));
		float in_c = step(mod(diag_x, 6.0), 1.0);
		float spd = 28.0 + hash21(vec2(cid, 3.1)) * 30.0;
		float ry = mod(px.y - floor(t * spd) + floor(hash21(vec2(cid, 9.7)) * 110.0), 44.0);
		float drop = in_c * step(ry, 6.0) * step(0.45, hash21(vec2(cid, 5.1)));
		col = mix(col, neon_color.rgb, drop * 0.36);
	} else if (mode == 2) {
		vec2 spx = px + vec2(0.0, floor(t * 8.0));
		vec2 cell = floor(spx * (1.0 / 22.0));
		float r = hash21(cell);
		if (r > 0.78) {
			vec2 loc = mod(spx, 22.0) - 11.0;
			float glint = step(abs(loc.x) + abs(loc.y), 2.1) * step(0.4, sin(t * 3.5 + r * 20.0));
			col = mix(col, accent_color.rgb, glint * 0.45);
		}
	} else if (mode == 3) {
		float band = floor(px.y * 0.2);
		if (hash21(vec2(band, floor(t * 5.0))) >= 0.93) {
			col = mix(col, vec3(col.b + 0.2, col.g * 0.8, col.r + 0.25), 0.52);
		}
		col *= (mod(px.y, 2.0) < 1.0) ? 0.92 : 1.0;
	} else if (mode == 4) {
		vec2 spx = px + vec2(floor(sin(t + px.y * 0.04) * 3.0), -floor(t * 12.0));
		vec2 cell = floor(spx * 0.0625);
		if (hash21(cell) > 0.68) {
			vec2 loc = mod(spx, 16.0);
			vec2 fp = floor(vec2(hash21(cell + 1.5), hash21(cell + 6.2)) * 12.0) + 2.0;
			vec2 df = loc - fp;
			col = mix(col, vec3(0.92, 0.96, 1.0), step(dot(df, df), 1.44) * 0.55);
		}
	} else if (mode == 5) {
		float cid = floor(px.x * (1.0 / 7.0));
		float in_x = step(mod(px.x, 7.0), 2.2);
		float spd = 16.0 + hash21(vec2(cid, 3.1)) * 22.0;
		float head = mod(px.y - floor(t * spd) + floor(hash21(vec2(cid, 7.7)) * 90.0), 50.0);
		float trail = step(head, 15.0) * (1.0 - head * (1.0 / 15.0)) * step(mod(px.y, 3.0), 1.5);
		col = mix(col, neon_color.rgb, in_x * trail * 0.34);
	} else if (mode == 6) {
		vec2 spx = px + vec2(floor(t * 4.0), 0.0);
		vec2 cell = floor(spx * 0.0625);
		if (hash21(cell) > 0.72) {
			vec2 loc = mod(spx, 16.0);
			vec2 fp = floor(vec2(hash21(cell + 2.1), hash21(cell + 6.3)) * 12.0) + 2.0;
			col = mix(col, vec3(0.96, 0.93, 0.84), step(abs(loc.x - fp.x) + abs(loc.y - fp.y), 1.1) * 0.72);
		}
	}
	return col;
}

void fragment() {
	float t = TIME * time_scale;
	vec2 grid = vec2(320.0, 200.0);
	vec2 px = floor(UV * grid);
	vec2 puv = (px + 0.5) / grid;
	vec2 c = (puv - 0.5) * vec2(1.6, 1.0);
	float d = length(c);

	bool blend = (mode_mix > 0.001 && mode_a != mode_b);
	bool need_felt = (mode_a != 7) || (blend && mode_b != 7);
	vec3 felt = need_felt ? woven_table_felt(puv, px, c, d) : vec3(0.0);

	vec3 col = (mode_a == 7) ? eval_singularity(px, c, d, t) : apply_atmosphere(mode_a, felt, px, t);
	if (blend) {
		vec3 col_b = (mode_b == 7) ? eval_singularity(px, c, d, t) : apply_atmosphere(mode_b, felt, px, t);
		col = mix(col, col_b, smoothstep(0.0, 1.0, mode_mix));
	}

	if (impact_pulse > 0.001) {
		float wave_r = (1.0 - impact_pulse) * 0.95;
		float ring = step(abs(d - wave_r), 0.025) * impact_pulse;
		col = mix(col, accent_color.rgb, ring * 0.45);
	}

	vec2 vc = (puv - 0.5) * vec2(1.10, 1.05);
	float vig = 1.0 - smoothstep(0.48, 0.95, length(vc)) * 0.38;
	COLOR = vec4(col * vig, 1.0);
}
