shader_type canvas_item;
// Neon glow over one player's view, under the HUD. Reads the screen copy's own
// mip chain, which the engine has already blurred, so it costs 13 texture
// reads whatever the radius.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float glow = 0.3;

// Only bright AND saturated light spreads, so white clouds and sand stay crisp.
vec3 spill(vec2 uv, float lod) {
	vec3 c = textureLod(screen, uv, lod).rgb;
	float hi = max(c.r, max(c.g, c.b));
	float lo = min(c.r, min(c.g, c.b));
	return c * smoothstep(0.30, 0.95, hi) * (0.15 + 0.85 * smoothstep(0.15, 0.6, hi - lo));
}

// Four offset reads hide the blockiness of a low mip level.
vec3 spill_soft(vec2 uv, vec2 px, float lod) {
	vec2 o = px * exp2(lod) * 0.5;
	return 0.25 * (spill(uv + vec2(o.x, o.y * 0.4), lod) + spill(uv + vec2(-o.x * 0.4, o.y), lod)
			+ spill(uv - vec2(o.x, o.y * 0.4), lod) + spill(uv - vec2(-o.x * 0.4, o.y), lod));
}

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE;
	vec3 c = textureLod(screen, SCREEN_UV, 0.0).rgb;
	vec3 g = spill_soft(SCREEN_UV, px, 2.0) * 0.5 + spill_soft(SCREEN_UV, px, 3.0) * 0.4
			+ spill_soft(SCREEN_UV, px, 4.0) * 0.45;
	// Fades out over already-bright pixels so nothing clips to white.
	c += g * glow * (1.0 - 0.92 * max(c.r, max(c.g, c.b)));
	COLOR = vec4(c, 1.0);
}
