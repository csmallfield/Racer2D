shader_type canvas_item;
// Every billboard. The draw call's modulate is not a tint, it carries per-draw
// weights: r = palette grade, g = edge light, b = edge light width, a = fog.
//
// Fog mixes toward the haze colour here because the old multiply could only
// ever darken: a green tree times pale blue is still dark green, so distant
// scenery stood out against the haze instead of sinking into it.
uniform vec3 fog_color = vec3(0.5);
uniform vec3 grade_shadow = vec3(0.0);
uniform vec3 grade_light = vec3(1.0);
uniform float grade_amount = 0.0;
uniform vec3 rim_color = vec3(1.0);
uniform float rim_amount = 0.0;

varying flat vec4 weight;

void vertex() {
	weight = COLOR;
}

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	float hi = max(t.r, max(t.g, t.b));
	float lo = min(t.r, min(t.g, t.b));
	// Neon, lamps and lit windows are bright AND saturated: leave them alone.
	float emissive = smoothstep(0.86, 0.97, hi) * smoothstep(0.35, 0.6, hi - lo);
	vec3 ramp = mix(grade_shadow, grade_light,
			smoothstep(0.02, 0.85, dot(t.rgb, vec3(0.3, 0.55, 0.15))));
	vec3 c = mix(t.rgb, ramp * 0.65 + ramp * t.rgb * 0.7, grade_amount * weight.r);
	c = mix(c, t.rgb, emissive);

	// Edge light: opaque here, empty a little way toward the upper right.
	vec2 q = UV + vec2(0.018, -0.018 * TEXTURE_PIXEL_SIZE.y / TEXTURE_PIXEL_SIZE.x) * weight.b;
	float covered = (q.x > 1.0 || q.y < 0.0) ? 0.0 : texture(TEXTURE, q).a;
	c = mix(c, rim_color, (1.0 - covered) * rim_amount * weight.g * step(UV.y, 0.94));

	COLOR = vec4(mix(c, fog_color, weight.a), t.a);
}
