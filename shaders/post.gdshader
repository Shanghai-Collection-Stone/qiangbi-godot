// 三维画面后期：受击色差、暖色调、暗部、暗角与受击闪光。
shader_type canvas_item;

uniform float vignette = 0.12;
uniform float aberration = 0.0;
uniform vec3 tint = vec3(1.015, 1.0, 0.985);
// 暗部不压成黑色，略微提亮以保留深色材质细节
uniform vec3 shadow_lift = vec3(0.045, 0.044, 0.039);
uniform float saturation = 0.98;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform float fade = 0.0;
// 玩家只剩最后一点生命：画面四周一下一下泛起淡淡的粉红色
uniform float hurt = 0.0;

// 连续色调下混合暖色、暗角、低生命提示和受击闪光。
// @keyword-cn 后期处理, 连续色调
// @keyword-en post-process, continuous-tones
void fragment() {
	vec2 size = vec2(textureSize(TEXTURE, 0));
	vec2 from_center = UV - 0.5;
	vec2 offset = from_center * aberration * 4.0 / size;
	vec3 col = vec3(
		texture(TEXTURE, UV + offset).r,
		texture(TEXTURE, UV).g,
		texture(TEXTURE, UV - offset).b);

	col *= tint;
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(lum), col, saturation);
	col = col + shadow_lift * (1.0 - smoothstep(0.0, 0.5, lum));
	col *= clamp(1.0 - dot(from_center, from_center) * vignette * 2.0, 0.0, 1.0);
	if (hurt > 0.0) {
		float beat = pow(0.5 + 0.5 * sin(TIME * 5.0), 4.0);
		float edge = smoothstep(0.1, 0.5, dot(from_center, from_center) * 2.2);
		col = mix(col, vec3(1.0, 0.55, 0.65), hurt * edge * (0.2 + 0.3 * beat));
	}
	col = mix(col, flash_color.rgb, flash_color.a);
	col *= 1.0 - fade;

	COLOR = vec4(col, 1.0);
}
