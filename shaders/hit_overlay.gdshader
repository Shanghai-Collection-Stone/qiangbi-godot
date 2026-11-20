// 玩家中弹时「眼冒金星」：一张 320×180 的遮罩贴图（最近邻放大，和画面的像素一样大）。
// R = 有星星，G = 这颗星冒出来的时刻（0..1），B = 白色星心（0 = 金黄的光芒）。
// 脚本把 reveal 从 0 补间到 1 让星星一颗颗冒出来，再把 amount 补间到 0 让它们淡掉。挂在 main.gd 的 HitOverlay 上。
shader_type canvas_item;

uniform float amount = 0.0;
uniform float reveal = 0.0;
uniform vec4 star_color : source_color = vec4(1.0, 0.84, 0.25, 1.0);

// 已经冒出来的星星不透明，按冒出时刻错开一闪一闪；星心是白色，光芒是金黄色
// @keyword-cn 屏幕金星, 星星闪烁
// @keyword-en screen-stars, twinkle-reveal
void fragment() {
	vec4 m = texture(TEXTURE, UV);
	float shown = (m.r > 0.0 && m.g <= reveal) ? 1.0 : 0.0;
	float twinkle = 0.7 + 0.3 * sin(TIME * 14.0 + m.g * 40.0);
	vec3 c = mix(star_color.rgb, vec3(1.0), m.b);
	COLOR = vec4(c, shown * amount * twinkle);
}
