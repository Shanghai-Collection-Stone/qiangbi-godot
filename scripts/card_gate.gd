## 用带有轻微运镜的游戏封面等待刷卡或键盘入场。
## @keyword-en card-gate, cover-animation
## @keyword-cn 刷卡入场, 封面动效
class_name CardGate
extends Control

## 入场页使用的全屏桌游室封面。
## @keyword-en roulette-cover, attract-screen
## @keyword-cn 拳套轮盘封面, 等待画面
const COVER := preload("res://art/roulette_cover.png")

signal keyboard_card_read(uid: String)

var _cover: TextureRect
var _prompt: Label
var _elapsed := 0.0
var _digits := 0


## 加载全屏封面，在底部用平滑字体显示费用与刷卡提示。
## @keyword-en build-card-gate, reader-caption
## @keyword-cn 创建入场页, 等待提示
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	clip_contents = true
	_cover = TextureRect.new()
	_cover.texture = COVER
	_cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_cover.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_cover.mouse_filter = MOUSE_FILTER_IGNORE
	_cover.show_behind_parent = true
	add_child(_cover)

	var caption_font := SystemFont.new()
	caption_font.font_names = PackedStringArray([
		"Microsoft YaHei UI", "Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC",
	])
	caption_font.font_weight = 500
	_prompt = Label.new()
	var coin_cost := str(ProjectSettings.get_setting("application/config/joker_coin_cost", "n"))
	_prompt.text = "该游戏需要 %s 小丑币，开始游戏请先刷卡" % coin_cost
	_prompt.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_prompt.add_theme_font_override("font", caption_font)
	_prompt.add_theme_font_size_override("font_size", 14)
	_prompt.add_theme_color_override("font_color", Color("f5ede1"))
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prompt.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_prompt)
	_prompt.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_prompt.offset_top = -39.0
	_prompt.offset_bottom = -17.0
	_process(0.0)


## 推进缓慢的封面运镜、底部提示亮度和窗光微尘。
## @keyword-en animate-cover, camera-drift
## @keyword-cn 封面动画, 缓慢运镜
func _process(delta: float) -> void:
	_elapsed += delta
	var cycle := _elapsed * TAU / 18.0
	var zoom := 1.04 + 0.016 * sin(cycle)
	_cover.size = size * zoom
	_cover.position = (size - _cover.size) * 0.5 + Vector2(4.0 * cos(cycle), 2.4 * sin(cycle))
	_prompt.modulate.a = 0.9 + 0.1 * cos(_elapsed * TAU / 4.0)
	queue_redraw()


## 绘制窗光微尘和衬托底部字幕的渐暗背景。
## @keyword-en draw-cover-dust, window-light
## @keyword-cn 绘制封面微尘, 窗光
func _draw() -> void:
	var shade_top := size.y * 0.81
	var clear := Color(0.045, 0.07, 0.06, 0.0)
	var shade := Color(0.045, 0.07, 0.06, 0.59)
	draw_polygon(PackedVector2Array([
		Vector2(0.0, shade_top), Vector2(size.x, shade_top), size, Vector2(0.0, size.y),
	]), PackedColorArray([clear, clear, shade, shade]))
	for i in 22:
		var phase := fposmod(i * 0.377 + _elapsed * (0.035 + (i % 4) * 0.003), 1.0)
		var x := lerpf(0.13, 0.43, phase)
		var y := 0.15 + 0.35 * phase + 0.026 * (i % 5) + 0.012 * sin(_elapsed * 0.7 + i)
		var alpha := sin(phase * PI) * (0.23 + 0.06 * (i % 3))
		draw_circle(size * Vector2(x, y), 0.35 + 0.18 * (i % 3), Color(0.93, 0.76, 0.49, alpha),
			true, -1.0, true)


## 仅在等待页将连续四次数字 8 转为一笔键盘读卡事件。
## @keyword-en keyboard-entry, card-shortcut
## @keyword-cn 键盘入场, 读卡快捷键
func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed or event.shift_pressed:
		_digits = 0
		return
	if event.keycode != KEY_8 and event.keycode != KEY_KP_8:
		_digits = 0
		return
	get_viewport().set_input_as_handled()
	_digits += 1
	if _digits == 4:
		_digits = 0
		keyboard_card_read.emit("8888")
