shader_type canvas_item;

// ==============================================================================
// HOUSE ODDS — Fluid 2.5D Spring-Tilt Shader for Crisp Pixel-Art Dice
// Smooth 120fps perspective tilt + pixel-stepped directional catchlight
// ==============================================================================

uniform vec2 rect_size = vec2(116.0, 116.0);
uniform vec2 tilt = vec2(0.0, 0.0);
uniform float crit_glow : hint_range(0.0, 1.0) = 0.0;
uniform vec4 crit_color : source_color = vec4(0.98, 0.75, 0.22, 1.0);
uniform float flash : hint_range(0.0, 1.0) = 0.0;

varying vec2 v_uv;

void vertex() {
	vec2 safe_size = max(rect_size, vec2(1.0));
	v_uv = VERTEX / safe_size;
	vec2 centered = v_uv - 0.5;
	float persp_x = centered.x * tilt.y * 13.0;
	float persp_y = centered.y * tilt.x * 13.0;
	VERTEX.x += centered.y * tilt.x * 10.0 + persp_x * centered.y;
	VERTEX.y += centered.x * tilt.y * 10.0 + persp_y * centered.x;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec4 col = tex * COLOR;

	// Quantize lighting onto the die's 32x32 pixel grid!
	vec2 puv = floor(clamp(v_uv, vec2(0.0), vec2(1.0)) * 32.0) / 32.0;

	// Crisp stepped diagonal highlight band gliding as the die tilts
	float band_pos = 0.65 - tilt.x * 0.7 - tilt.y * 0.7;
	float gloss = step(abs((puv.x + puv.y) - band_pos), 0.11);
	col.rgb += vec3(1.0, 0.98, 0.90) * gloss * 0.14 * col.a;

	// Grounded directional tilt shading (quantized to 4 levels)
	float shade = floor(dot(puv - 0.5, tilt) * 4.0) * 0.08;
	col.rgb *= (1.0 - shade);

	// Crit energy shimmer (Snake Eyes / Boxcars / Dragon / Orion)
	if (crit_glow > 0.001) {
		float edge = step(0.36, max(abs(puv.x - 0.5), abs(puv.y - 0.5)));
		float pulse = 0.6 + 0.4 * step(0.0, sin(TIME * 12.0));
		col.rgb = mix(col.rgb, crit_color.rgb, edge * crit_glow * pulse * 0.75 * col.a);
	}

	col.rgb = mix(col.rgb, vec3(1.0, 0.97, 0.85), flash * 0.75 * col.a);
	COLOR = col;
}
