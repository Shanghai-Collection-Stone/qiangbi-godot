## 待机页：循环播放待机动画（没有动画时显示静态图），底部空白条里显示后台下发的开局费用、
## 刷卡后的提示，右下角小字报告运维端和读卡器的问题。
## @keyword-en card-gate, attract-screen
## @keyword-cn 刷卡入场, 等待画面
class_name CardGate
extends Control

## 待机动画（Ogg Theora）；换成自己做的视频时替换这个文件即可。
## @keyword-en wait-video, attract-screen
## @keyword-cn 待机动画, 等待画面
const VIDEO_PATH := "res://art/wait_screen.ogv"
## 没有待机动画时显示的静态待机图。
## @keyword-en wait-still, attract-screen
## @keyword-cn 待机静图, 等待画面
const STILL_PATH := "res://art/wait_screen.png"
## 底部费用文字的颜色
## @keyword-en caption-color, reader-caption
## @keyword-cn 费用文字颜色, 等待提示
const CAPTION_COLOR := Color("fff6e6")

## 项目设置：待机页用键盘输入就能入场的卡号（默认 1688），按真实手环走预检、起局和扣费；留空关闭。
## @keyword-en keyboard-card-setting, card-shortcut
## @keyword-cn 键盘卡号设置, 读卡快捷键
const SETTING_KEYBOARD_CARD := "terminal/keyboard_card"
## 测试构建里不连后台、不扣费的测试卡号
## @keyword-en test-card, card-shortcut
## @keyword-cn 测试卡号, 读卡快捷键
const TEST_CARD := "8888"
## 键盘输入卡号时两次按键的最长间隔（毫秒），超过就重新计
## @keyword-en digit-gap, card-shortcut
## @keyword-cn 按键间隔, 读卡快捷键
const DIGIT_GAP_MS := 3000

## 待机页用键盘打出卡号时发出；offline 为 true 表示测试构建的离线测试卡。
## @keyword-en keyboard-entry, card-shortcut
## @keyword-cn 键盘入场, 读卡快捷键
signal keyboard_card_read(uid: String, offline: bool)

var _video: VideoStreamPlayer
var _video_measured := false
var _text_root: Control
var _caption: Label
var _status: Label
var _cost_text := "开始游戏需要小丑币：--"
var _notice_until := 0
var _typed := ""
var _typed_at := 0


## 铺满画面放置待机动画或静态图，再叠上费用文字和状态小字。
## @keyword-en build-card-gate, reader-caption
## @keyword-cn 创建入场页, 等待提示
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	clip_contents = true
	var backdrop := ColorRect.new()
	backdrop.color = Color.BLACK
	backdrop.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	if ResourceLoader.exists(VIDEO_PATH):
		_video = VideoStreamPlayer.new()
		_video.stream = load(VIDEO_PATH)
		_video.loop = true
		_video.autoplay = true
		_video.expand = true
		_video.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(_video)
		resized.connect(_fit_video)
		_fit_video()
		visibility_changed.connect(func() -> void: _video.paused = not is_visible_in_tree())
	else:
		var still := TextureRect.new()
		still.texture = load(STILL_PATH)
		still.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		still.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		still.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		still.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(still)
		still.set_anchors_and_offsets_preset(PRESET_FULL_RECT)

	# 主场景按 640×360 排版后整体放大，文字若跟着放大会先小字号栅格化再拉伸而发虚。
	# 文字放进抵消父级缩放的图层，按实际渲染像素排版和栅格化。
	_text_root = Control.new()
	_text_root.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_text_root)
	resized.connect(_fit_text_root)
	_fit_text_root()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC"])
	font.font_weight = 700
	font.hinting = TextServer.HINTING_LIGHT
	_caption = _text_label(font, 36, 6)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_caption.offset_top = -72.0
	_caption.offset_bottom = -16.0
	_status = _text_label(font, 16, 4)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status.modulate = Color(1, 1, 1, 0.8)
	_status.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_status.offset_top = -24.0
	_status.offset_bottom = -2.0
	_status.offset_right = -16.0
	_show_cost()


## 待机视频按原比例铺满画面：放大到盖住整个页面并居中，超出的边由页面裁掉，不拉伸变形。
## @keyword-en cover-video, fill-screen
## @keyword-cn 视频铺满, 铺满屏幕
func _fit_video() -> void:
	var source := _video.get_video_texture()
	_video_measured = source != null and source.get_width() > 0
	var frame := Vector2(source.get_size()) if _video_measured else Vector2(16, 9)
	var cover := maxf(size.x / frame.x, size.y / frame.y)
	_video.size = frame * cover
	_video.position = (size - _video.size) / 2.0


## 让文字图层抵消父级缩放：图层尺寸放大到实际渲染像素，再按同样倍率缩回去。
## @keyword-en crisp-caption, reader-caption
## @keyword-cn 清晰文字, 等待提示
func _fit_text_root() -> void:
	var factor := get_global_transform().get_scale().x if is_inside_tree() else 1.0
	factor = maxf(factor, 0.01)
	_text_root.scale = Vector2.ONE / factor
	_text_root.size = size * factor


## 更新开局费用；cost 小于 0 表示还没取到。
## @keyword-en set-cost, start-cost
## @keyword-cn 设置开局费用, 开局费用
func set_cost(cost: int) -> void:
	_cost_text = "开始游戏需要小丑币：%s" % (str(cost) if cost >= 0 else "--")
	if Time.get_ticks_msec() >= _notice_until:
		_show_cost()


## 右下角状态小字：运维端或读卡器有问题时给工作人员看，正常时为空。
## @keyword-en set-gate-status, admission-recovery
## @keyword-cn 设置待机状态, 入场恢复
func set_status(text: String) -> void:
	_status.text = text


## 暂时把费用文字换成提示（如预检失败原因），seconds 秒后恢复；error 为 true 时用醒目颜色。
## @keyword-en show-notice, reader-caption
## @keyword-cn 显示提示, 等待提示
func show_notice(text: String, error := false, seconds := 5.0) -> void:
	_caption.text = text
	_caption.add_theme_color_override("font_color", Color("ffb44a") if error else Color("fff1a6"))
	_notice_until = Time.get_ticks_msec() + int(seconds * 1000.0)


## 提示到期后恢复费用文字，并让文字轻微呼吸。
## @keyword-en animate-caption, reader-caption
## @keyword-cn 字幕动画, 等待提示
func _process(_delta: float) -> void:
	if _video and not _video_measured:
		_fit_video()
	if _notice_until > 0 and Time.get_ticks_msec() >= _notice_until:
		_notice_until = 0
		_show_cost()
	_caption.modulate.a = 0.88 + 0.12 * cos(Time.get_ticks_msec() / 1000.0 * TAU / 3.0)


## 待机页收集键盘数字：打出项目设置里的键盘卡号（默认 1688）就按这张卡号发出读卡，
## 走正常的预检和起局；测试构建里打出 8888 发出不连后台的测试卡。两次按键间隔超过 3 秒重新计。
## @keyword-en keyboard-entry, card-shortcut
## @keyword-cn 键盘入场, 读卡快捷键
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event is InputEventKey or not event.pressed or event.echo:
		return
	var digit := _digit_of(event)
	if digit.is_empty():
		_typed = ""
		return
	get_viewport().set_input_as_handled()
	var now := Time.get_ticks_msec()
	if now - _typed_at > DIGIT_GAP_MS:
		_typed = ""
	_typed_at = now
	_typed = (_typed + digit).right(16)
	var card := str(ProjectSettings.get_setting(SETTING_KEYBOARD_CARD, "")).strip_edges()
	if not card.is_empty() and _typed.ends_with(card):
		_typed = ""
		keyboard_card_read.emit(card, false)
	elif OS.is_debug_build() and _typed.ends_with(TEST_CARD):
		_typed = ""
		keyboard_card_read.emit(TEST_CARD, true)


## 把主键盘或小键盘的数字键转成数字字符；其他键返回空串。
## @keyword-en keyboard-digit, card-shortcut
## @keyword-cn 键盘数字, 读卡快捷键
static func _digit_of(event: InputEventKey) -> String:
	var code := event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
	if code >= KEY_0 and code <= KEY_9:
		return str(code - KEY_0)
	if code >= KEY_KP_0 and code <= KEY_KP_9:
		return str(code - KEY_KP_0)
	return ""


## 恢复显示开局费用。
## @keyword-en show-cost, start-cost
## @keyword-cn 显示开局费用, 开局费用
func _show_cost() -> void:
	_caption.text = _cost_text
	_caption.add_theme_color_override("font_color", CAPTION_COLOR)


## 在文字图层里创建按实际像素绘制的标签：深色描边加投影，压在视频暗条上也清楚。
## @keyword-en caption-label, reader-caption
## @keyword-cn 字幕标签, 等待提示
func _text_label(font: Font, font_size: int, outline: int) -> Label:
	var label := Label.new()
	label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", CAPTION_COLOR)
	label.add_theme_color_override("font_outline_color", Color(0.12, 0.07, 0.03, 0.9))
	label.add_theme_constant_override("outline_size", outline)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = MOUSE_FILTER_IGNORE
	_text_root.add_child(label)
	return label
