shader_type canvas_item;
// Smooths road and ground edges (FXAA), since gl_compatibility has no 2D MSAA.
// Runs BEFORE the billboards: sprites are already filtered through mipmaps,
// and this would chew small bright details like lit windows into crosses.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE;
	vec2 uv = SCREEN_UV;
	vec3 mid = texture(screen, uv).rgb;
	float nw = luma(texture(screen, uv + vec2(-1.0, -1.0) * px).rgb);
	float ne = luma(texture(screen, uv + vec2(1.0, -1.0) * px).rgb);
	float sw = luma(texture(screen, uv + vec2(-1.0, 1.0) * px).rgb);
	float se = luma(texture(screen, uv + vec2(1.0, 1.0) * px).rgb);
	float m = luma(mid);
	float lo = min(m, min(min(nw, ne), min(sw, se)));
	float hi = max(m, max(max(nw, ne), max(sw, se)));
	vec3 c = mid;
	if (hi - lo > 0.05) {
		vec2 dir = vec2((sw + se) - (nw + ne), (nw + sw) - (ne + se));
		float k = 1.0 / (min(abs(dir.x), abs(dir.y)) + max((nw + ne + sw + se) * 0.03125, 0.0078));
		dir = clamp(dir * k, vec2(-8.0), vec2(8.0)) * px;
		vec3 a = 0.5 * (texture(screen, uv - dir / 6.0).rgb
				+ texture(screen, uv + dir / 6.0).rgb);
		vec3 b = a * 0.5 + 0.25 * (texture(screen, uv - dir * 0.5).rgb
				+ texture(screen, uv + dir * 0.5).rgb);
		float lb = luma(b);
		c = (lb < lo || lb > hi) ? a : b;
	}
	COLOR = vec4(c, 1.0);
}
