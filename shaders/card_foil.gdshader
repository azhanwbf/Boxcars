shader_type canvas_item;

// ==============================================================================
// BOXCARS 1.0.0b2 — Pixel-Stepped Card Tilt, Rarity Glow, Super-Shiny Metallic
// Foil Exotics, Tablet Evo & 8 Editions
// rarity_tier: 0 = Common (clean), 1 = Rare (Cyan rim glow),
//              2 = Mythic (Gold aura glow), 3 = EXOTIC (Super Shiny Metallic Foil!)
// evolution_tier: 0 = Matte, 1 = Lv 10-19 Foil, 2 = Lv 20+ Polychrome / Exotic
// edition_mode: 0=None, 1=Bronze, 2=Silver, 3=Prismatic, 4=Rune, 5=Reverse,
//               6=Gold, 7=Astral, 8=Shadow
// ==============================================================================

uniform vec2 rect_size = vec2(204.0, 82.0);
uniform int rarity_tier = 0;
uniform int evolution_tier = 0;
uniform int edition_mode = 0;
uniform vec2 hover_tilt = vec2(0.0, 0.0);
uniform float hover_amount : hint_range(0.0, 1.0) = 0.0;
uniform float trigger_flash : hint_range(0.0, 1.0) = 0.0;

varying vec2 v_uv;

vec3 hsv2rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void vertex() {
	vec2 safe_size = max(rect_size, vec2(1.0));
	v_uv = VERTEX / safe_size;
	vec2 c = v_uv - 0.5;
	VERTEX.x += c.y * hover_tilt.x * 6.5;
	VERTEX.y += c.x * hover_tilt.y * 6.5;
}

void fragment() {
	vec4 col = COLOR;
	vec2 px_grid = max(vec2(16.0), floor(rect_size / 3.0));
	vec2 uv = floor(clamp(v_uv, vec2(0.0), vec2(1.0)) * px_grid) / px_grid;

	float diag = uv.x * 0.75 + uv.y * 0.55;
	float diag_alt = uv.x * 0.55 - uv.y * 0.75;
	float sweep = fract(TIME * 0.30 + hover_tilt.x * 0.45);
	float bar = step(abs(diag - sweep * 1.35), 0.08);
	col.rgb += vec3(1.0, 0.97, 0.88) * bar * hover_amount * 0.14 * col.a;

	// Crisp Pixel-Stepped Rarity Edge Glow & SUPER SHINY METALLIC FOIL EXOTICS!
	if (rarity_tier > 0) {
		float edge_dist = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
		float rim = 1.0 - step(0.095, edge_dist);
		float pulse = 0.65 + 0.35 * sin(TIME * 2.6 + diag * 3.0);
		if (rarity_tier == 1) {
			// RARE: Cool Sapphire / Cyan rim shimmer
			col.rgb = mix(col.rgb, vec3(0.31, 0.89, 1.0), rim * 0.32 * pulse * col.a);
		} else if (rarity_tier == 2) {
			// MYTHIC: Warm Radiant Gold aura glow
			float band = step(0.72, fract(diag * 2.2 - TIME * 0.25));
			col.rgb = mix(col.rgb, vec3(0.98, 0.76, 0.26), (rim * 0.48 * pulse + band * 0.08) * col.a);
		} else {
			// EXOTIC: SUPER SHINY LIQUID-CHROME & IRIDESCENT METALLIC FOIL!
			float brush = 0.5 + 0.5 * sin(uv.x * 38.0 + uv.y * 24.0 + TIME * 1.6);
			float foil_wave = 0.5 + 0.5 * sin(diag * 10.5 - TIME * 2.6 + hover_tilt.x * 4.5);
			float beam1_p = fract(TIME * 0.38 + hover_tilt.x * 0.45);
			float beam1 = pow(clamp(1.0 - abs(diag - beam1_p * 1.45) * 6.5, 0.0, 1.0), 2.5);
			float beam2_p = fract(TIME * 0.27 + 0.5 + hover_tilt.y * 0.40);
			float beam2 = pow(clamp(1.0 - abs(fract(diag_alt + 1.0) - beam2_p) * 7.5, 0.0, 1.0), 3.0);

			// Iridescent metallic chrome tint (platinum-silver -> champagne gold -> rose-cyan chrome)
			float hue = fract(diag * 1.15 - TIME * 0.22 + hover_tilt.x * 0.35);
			vec3 prism_metal = mix(vec3(0.92, 0.95, 1.0), hsv2rgb(vec3(hue, 0.42, 1.0)), 0.55);
			vec3 gold_chrome = mix(vec3(0.96, 0.97, 1.0), vec3(1.0, 0.90, 0.56), foil_wave);

			// Crisp twinkling metallic foil sparkles across the card
			float sp_hash = fract(sin(dot(floor(uv * 28.0), vec2(12.9898, 78.233))) * 43758.5453);
			float sp_twinkle = 0.5 + 0.5 * sin(TIME * 5.2 + sp_hash * 31.4);
			float glint = step(0.93, sp_hash) * step(0.76, sp_twinkle);

			// Anisotropic metallic sheen + dazzling double-beam specular flash + bright liquid-chrome rim
			float metallic_amt = (0.18 + brush * 0.07 + foil_wave * 0.14) * col.a;
			col.rgb = mix(col.rgb, mix(prism_metal, gold_chrome, 0.50), metallic_amt);
			col.rgb += vec3(1.0, 0.98, 0.90) * (beam1 * 0.46 + beam2 * 0.26) * col.a;
			col.rgb += vec3(1.0, 0.99, 0.94) * glint * 0.72 * col.a;
			col.rgb = mix(col.rgb, mix(vec3(1.0, 0.98, 0.92), prism_metal, 0.35), rim * (0.62 + 0.28 * pulse) * col.a);
		}
	}

	// Tablet Evolution Tiers (kept cleanly separate from Exotic super-shiny metallic foil)
	if (rarity_tier < 3) {
		if (evolution_tier == 1) {
			float stripe = floor(fract(diag * 2.5 - TIME * 0.25 + hover_tilt.x * 0.35) * 4.0) / 4.0;
			vec3 foil = mix(vec3(0.98, 0.75, 0.25), vec3(0.25, 0.88, 0.98), step(0.5, stripe));
			float mask = step(0.62, fract(diag * 3.0 + TIME * 0.22 + hover_tilt.y * 0.3));
			col.rgb = mix(col.rgb, foil, (0.16 + mask * 0.22) * col.a);
		} else if (evolution_tier >= 2) {
			float hue = floor(fract(diag * 1.45 + TIME * 0.28 + hover_tilt.x * 0.35) * 7.0) / 7.0;
			vec3 poly = hsv2rgb(vec3(hue, 0.78, 1.0));
			float shimmer = step(0.5, fract(diag * 5.0 - TIME * 0.45));
			col.rgb = mix(col.rgb, poly, (0.24 + shimmer * 0.14) * col.a);
		}
	}

	// 8 Zodiac Editions
	if (edition_mode == 1) {
		float b_bar = step(0.78, fract(diag * 2.0 - TIME * 0.22));
		col.rgb = mix(col.rgb, vec3(0.86, 0.54, 0.24), (0.10 + b_bar * 0.18) * col.a);
	} else if (edition_mode == 2) {
		float s_bar = step(0.74, fract(diag * 2.6 - TIME * 0.32 + hover_tilt.x * 0.3));
		col.rgb = mix(col.rgb, vec3(0.88, 0.93, 0.99), (0.12 + s_bar * 0.22) * col.a);
	} else if (edition_mode == 3) {
		float hue = floor(fract(diag * 1.6 + TIME * 0.35 + hover_tilt.x * 0.4) * 7.0) / 7.0;
		col.rgb = mix(col.rgb, hsv2rgb(vec3(hue, 0.80, 1.0)), 0.22 * col.a);
	} else if (edition_mode == 4) {
		float pulse = 0.5 + 0.5 * sin(TIME * 2.8 + uv.x * 6.0);
		float r_line = step(0.82, fract(uv.y * 8.0 + TIME * 0.4));
		col.rgb = mix(col.rgb, vec3(0.24, 0.85, 1.0), (0.08 + r_line * 0.16 * pulse) * col.a);
	} else if (edition_mode == 5) {
		float rv = step(0.75, fract(diag * 3.0 + TIME * 0.25));
		col.rgb = mix(col.rgb, vec3(0.95, 0.45, 0.72), (0.10 + rv * 0.14) * col.a);
	} else if (edition_mode == 6) {
		float g_bar = step(0.68, fract(diag * 2.8 - TIME * 0.38 + hover_tilt.x * 0.35));
		col.rgb = mix(col.rgb, vec3(1.0, 0.87, 0.28), (0.16 + g_bar * 0.26) * col.a);
	} else if (edition_mode == 7) {
		float e_pulse = 0.5 + 0.5 * sin(TIME * 2.2);
		col.rgb = mix(col.rgb, vec3(0.64, 0.32, 0.96), (0.12 + 0.08 * e_pulse) * col.a);
	} else if (edition_mode == 8) {
		float sh = step(0.65, fract(uv.x * 5.0 - uv.y * 3.0 + TIME * 0.3));
		col.rgb = mix(col.rgb, vec3(0.45, 0.42, 0.95), (0.18 + sh * 0.16) * col.a);
		col.a *= 0.86;
	}

	if (trigger_flash > 0.001) {
		col.rgb = mix(col.rgb, vec3(1.0, 0.96, 0.82), trigger_flash * 0.65);
	}

	COLOR = col;
}
