shader_type canvas_item;
render_mode blend_add, unshaded;

void fragment() {
	float t = UV.x;
	float edge_fade = smoothstep(0.0, 0.075, t) * smoothstep(0.0, 0.075, 1.0 - t);
	float y = UV.y;
	float cover = 1.0 - smoothstep(0.80, 1.02, abs(y));
	float spine_axis = (y + 0.17) * 4.6;
	float rim_axis = (y - 0.68) * 10.0;
	float spine = exp(-spine_axis * spine_axis);
	float rim = exp(-rim_axis * rim_axis);
	float haze = exp(-y * y * 0.56) * 0.20;
	float alpha = cover * 0.34 + spine * 0.63 + rim * 0.32 + haze;
	vec3 color = mix(COLOR.rgb, vec3(1.0, 0.97, 0.90), spine * 0.43 + rim * 0.14);
	COLOR = vec4(color, alpha * edge_fade * COLOR.a);
}
