extends Control
## 主场景：3D 赌桌 + 像素风 HUD。负责整局流程与演出调度，规则全部在 GameState 里。
## HUD 按 640×360 排版，三维视口以两倍尺寸渲染，保留暖色调和受击后期。

signal player_action(action: Dictionary)

## 玩家在游戏状态中的编号
## @keyword-en player-id, main
## @keyword-cn 玩家编号, 游戏流程
const P := GameState.PLAYER
## 庄家在游戏状态中的编号
## @keyword-en dealer-id, main
## @keyword-cn 庄家编号, 游戏流程
const D := GameState.DEALER
## 局数显示用的中文数字
## @keyword-en round-numerals, main
## @keyword-cn 局数数字, 游戏流程
const CN_NUM := ["一", "二", "三", "四", "五"]
## 实弹名称的红色富文本
## @keyword-en live-label, main
## @keyword-cn 实弹文字, 游戏流程
const LIVE := "[color=#ff5a45]实弹[/color]"
## 空包弹名称的蓝色富文本
## @keyword-en blank-label, main
## @keyword-cn 空包弹文字, 游戏流程
const BLANK := "[color=#6fb3ff]空包弹[/color]"
## 界面配色：标题和强调用暖铜色，面板是半透明的深青，按钮是灰绿，文字奶油白、描深青边
## @keyword-cn 界面配色, 主题色
## @keyword-en ui-palette, theme-colors
const ACCENT := Color("dfbe81")
## 界面面板的半透明深青底色
## @keyword-en panel-background, main
## @keyword-cn 面板背景, 游戏流程
const PANEL_BG := Color(0.095, 0.15, 0.14, 0.87)
## 界面面板的暖铜色边框色
## @keyword-en panel-border, main
## @keyword-cn 面板边框, 游戏流程
const PANEL_BORDER := Color("dfbe81")
## 界面正文的奶油白颜色
## @keyword-en text-color, main
## @keyword-cn 正文颜色, 游戏流程
const TEXT := Color("fff6e6")
## 界面文字描边的深青色
## @keyword-en text-outline, main
## @keyword-cn 文字描边, 游戏流程
const OUTLINE := Color("28342f")
## 玩家每回合的思考时间（秒），最后 10 秒每秒滴答一声，到点随机开一枪
## @keyword-cn 回合时限, 倒计时
## @keyword-en turn-seconds, countdown
const TURN_SECONDS := 30.0
## 界面使用的中文像素字体资源
## @keyword-en pixel-font, main
## @keyword-cn 像素字体, 游戏流程
const PIXEL_FONT := preload("res://fonts/fusion-pixel-12px-proportional-sc.woff2")
## 三维画面显示时使用的后期着色器资源
## @keyword-en post-shader, main
## @keyword-cn 后期着色器, 游戏流程
const POST_SHADER := preload("res://shaders/post.gdshader")
## 三维渲染相对 HUD 排版的尺寸倍率。
## @keyword-en world-render-scale, supersampled-view
## @keyword-cn 三维渲染倍率, 高清视口
const WORLD_RENDER_SCALE := 2.0
## 中文像素字体之外的系统字体回退顺序
## @keyword-en fallback-fonts, main
## @keyword-cn 回退字体, 游戏流程
const FALLBACK_FONTS := [
	"Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC", "WenQuanYi Zen Hei", "sans-serif",
]
## 刷卡后选择是否玩教学关的等待时间（秒），超时不扣费、回到待机页
## @keyword-en confirm-seconds, card-session
## @keyword-cn 教学选择时限, 刷卡会话
const CONFIRM_SECONDS := 30.0
## 结算画面停留时间（秒），之后自动回到待机页
## @keyword-en result-seconds, card-session
## @keyword-cn 结算停留时间, 刷卡会话
const RESULT_SECONDS := 15.0
## 对局心跳间隔（秒），防止长局被后台判为闲置超时
## @keyword-en heartbeat-seconds, card-session
## @keyword-cn 心跳间隔, 刷卡会话
const HEARTBEAT_SECONDS := 60.0
## 道具说明弹窗打开期间的时间流速倍率
## @keyword-en popup-time-scale, item-popup
## @keyword-cn 弹窗时间流速, 道具弹窗
const POPUP_TIME_SCALE := 0.25

var state: GameState
## 刷卡会话阶段：gate 待机、checking 预检中、confirm 选教学、starting 起局中、
## tutorial 教学、game 对局、result 结算
var phase := "gate"
var terminal: TerminalClient
var item_popup: ItemPopup
var ai_rng := RandomNumberGenerator.new()
var accepting_input := false
var _aiming := false
## 玩家回合还剩多少秒；_turn_timing 为 false 时不计时
var _turn_left := 0.0
var _turn_timing := false
var _fade := 0.0
## 顿帧进行中（不叠加，避免把放慢后的倍率当成正常倍率记下来）
var _hit_stopping := false
var _log_lines: Array[String] = []

var scene: TableScene
var post: ShaderMaterial
var stars: HitOverlay
var sfx: Sfx
var crt: CrtPanel
var subtitle: RichTextLabel
var hover_label: Label
var log_box: RichTextLabel
var log_panel: Panel
var aim_box: Control
var banner: Control
var banner_title: Label
var banner_sub: Label
var overlay: ColorRect
var menu_box: VBoxContainer
var tutorial: TableTutorial
var _card_reader: Node
var _card_gate: CardGate
var _device_id := ""
var _run_id := ""
var _test_card := false
var _heartbeat: Timer
var _phase_timer: Timer
var _gate_polls := 0
var _aim_target := D
var _aim_ready := false
var _aim_buttons := {}
var _slowed := false
var _time_scale_before_popup := 1.0
var _banner_band: ColorRect


## 启动读卡控件和终端接口，初始化场景与音效并显示待机页。
## @keyword-en main-ready, main
## @keyword-cn 主场景初始化, 游戏流程
func _ready() -> void:
	terminal = TerminalClient.new()
	add_child(terminal)
	_build_ui()
	get_viewport().size_changed.connect(_fit_to_viewport)
	_fit_to_viewport()
	overlay.hide()
	_card_gate = CardGate.new()
	_card_gate.keyboard_card_read.connect(_on_keyboard_card)
	add_child(_card_gate)
	terminal.info_changed.connect(_refresh_gate)
	_card_reader = get_node_or_null("/root/ChedunDevice")
	if _card_reader:
		_card_reader.connect("status_changed", _refresh_gate.unbind(2))
		_card_reader.connect("card_read", _on_card_read)
		_card_reader.start()
	var poll := Timer.new()
	poll.wait_time = 12.0
	poll.autostart = true
	poll.ignore_time_scale = true
	poll.timeout.connect(_poll_waiting)
	add_child(poll)
	_heartbeat = Timer.new()
	_heartbeat.wait_time = HEARTBEAT_SECONDS
	_heartbeat.ignore_time_scale = true
	_heartbeat.timeout.connect(_send_heartbeat)
	add_child(_heartbeat)
	_phase_timer = Timer.new()
	_phase_timer.one_shot = true
	_phase_timer.ignore_time_scale = true
	_phase_timer.timeout.connect(_on_phase_timeout)
	add_child(_phase_timer)
	terminal.refresh()
	_refresh_gate()
	sfx.play_music("menu")


## 回合倒计时：只在等玩家操作（点道具、点枪、选开枪对象）时走，道具演出期间暂停
## @keyword-cn 倒计时更新, 超时
## @keyword-en countdown-tick, turn-timeout
func _process(delta: float) -> void:
	if not _turn_timing:
		return
	if accepting_input:
		var before := ceili(_turn_left)
		_turn_left = maxf(0.0, _turn_left - delta)
		var now := ceili(_turn_left)
		if now != before and now < 10:
			sfx.play("tick", -2.0 if now <= 3 else -8.0)
	crt.set_turn("你的回合", _turn_left, TURN_SECONDS)
	if accepting_input and _turn_left <= 0.0:
		_on_turn_timeout()


## 时间到：枪替玩家随机选一个对象开火
## @keyword-cn 超时开枪, 随机目标
## @keyword-en timeout-shot, random-target
func _on_turn_timeout() -> void:
	_turn_timing = false
	var target := P if ai_rng.randf() < 0.5 else D
	var text := "时间到！你的手不受控制地扣下了扳机——枪口对着%s。" % ("自己" if target == P else "庄家")
	_log("[color=#ff8a5c]%s[/color]" % text)
	_say(text)
	player_action.emit({"type": "shoot", "target": target})


# ---------------------------------------------------------------- 界面搭建

## 创建高清三维视口及使用原逻辑尺寸的界面控件。
## @keyword-en build-ui, main
## @keyword-cn 构建界面, 游戏流程
func _build_ui() -> void:
	theme = _make_theme()
	sfx = Sfx.new()
	add_child(sfx)

	var view := SubViewportContainer.new()
	view.stretch = true
	view.scale = Vector2.ONE / WORLD_RENDER_SCALE
	view.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	view.mouse_filter = MOUSE_FILTER_STOP
	post = ShaderMaterial.new()
	post.shader = POST_SHADER
	view.material = post
	add_child(view)
	resized.connect(_resize_world_view.bind(view))
	_resize_world_view(view)
	var viewport := SubViewport.new()
	viewport.physics_object_picking = true
	viewport.msaa_3d = Viewport.MSAA_2X
	view.add_child(viewport)
	scene = TableScene.new()
	scene.sfx = sfx
	viewport.add_child(scene)
	scene.item_clicked.connect(_on_item_clicked)
	scene.gun_clicked.connect(_on_gun_clicked)
	scene.hover_changed.connect(func(text: String) -> void: hover_label.text = text)

	# 中弹时眼冒金星：盖在 3D 画面上、在界面文字下面
	stars = HitOverlay.new()
	stars.set_anchors_preset(PRESET_FULL_RECT)
	add_child(stars)

	crt = CrtPanel.new()
	crt.position = Vector2(8, 8)
	crt.visible = false
	add_child(crt)

	# 记录框用普通 Panel + 固定尺寸的文本：隐藏时容器不排版，量出的文字高度会不准
	log_panel = Panel.new()
	log_panel.visible = false
	log_panel.position = Vector2(472, 8)
	log_panel.size = Vector2(160, 140)
	log_panel.mouse_filter = MOUSE_FILTER_IGNORE
	log_panel.add_theme_stylebox_override("panel", _box(PANEL_BG, PANEL_BORDER))
	add_child(log_panel)
	log_box = RichTextLabel.new()
	log_box.bbcode_enabled = true
	log_box.scroll_active = false
	log_box.mouse_filter = MOUSE_FILTER_IGNORE
	log_box.position = Vector2(4, 4)
	log_box.size = log_panel.size - Vector2(8, 8)
	log_panel.add_child(log_box)

	hover_label = _label(Vector2(20, 284), 12, Color("fff1a6"), 600)
	hover_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle = RichTextLabel.new()
	subtitle.bbcode_enabled = true
	subtitle.scroll_active = false
	subtitle.mouse_filter = MOUSE_FILTER_IGNORE
	subtitle.position = Vector2(20, 304)
	subtitle.size = Vector2(600, 48)
	add_child(subtitle)

	# 开枪选项：两个大按钮等宽并排、"放下枪"居中在下面，整组水平居中，底边贴在字幕上方。
	# 左边对自己、右边对庄家，和持枪时左半边（1–4）、右半边（5–8）道具键的选目标方式一致。
	aim_box = VBoxContainer.new()
	aim_box.mouse_filter = MOUSE_FILTER_IGNORE
	aim_box.visible = false
	aim_box.add_theme_constant_override("separation", 4)
	add_child(aim_box)
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	aim_box.add_child(row)
	_aim_buttons[P] = _aim_button(row, "朝自己出拳 [1-4]", 20, Vector2(176, 0), _on_aim.bind(P))
	_aim_buttons[D] = _aim_button(row, "朝庄家出拳 [5-8]", 20, Vector2(176, 0), _on_aim.bind(D))
	_aim_button(aim_box, "放下枪 [放枪键]", 12, Vector2(96, 0), _on_aim_cancel).size_flags_horizontal = SIZE_SHRINK_CENTER
	aim_box.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM, PRESET_MODE_MINSIZE)
	aim_box.grow_horizontal = GROW_DIRECTION_BOTH
	aim_box.grow_vertical = GROW_DIRECTION_BEGIN
	aim_box.offset_top -= 80
	aim_box.offset_bottom -= 80

	banner = Control.new()
	banner.set_anchors_preset(PRESET_FULL_RECT)
	banner.mouse_filter = MOUSE_FILTER_IGNORE
	banner.visible = false
	add_child(banner)
	_banner_band = ColorRect.new()
	_banner_band.color = PANEL_BG
	_banner_band.position = Vector2(0, 140)
	_banner_band.size = Vector2(640, 72)
	_banner_band.mouse_filter = MOUSE_FILTER_IGNORE
	banner.add_child(_banner_band)
	banner_title = _label(Vector2(0, 150), 24, ACCENT, 640, banner)
	banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_sub = _label(Vector2(0, 184), 12, TEXT, 640, banner)
	banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	item_popup = ItemPopup.new()
	add_child(item_popup)
	item_popup.set_anchors_and_offsets_preset(PRESET_CENTER_TOP, PRESET_MODE_MINSIZE)
	item_popup.grow_horizontal = GROW_DIRECTION_BOTH
	# 放在计分板和记录框下方，不挡桌面两侧的道具格
	item_popup.offset_top += 100
	item_popup.offset_bottom += 100

	overlay = ColorRect.new()
	overlay.set_anchors_preset(PRESET_FULL_RECT)
	overlay.color = Color(0.10, 0.13, 0.12, 0.63)
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(PRESET_FULL_RECT)
	overlay.add_child(center)
	menu_box = VBoxContainer.new()
	menu_box.custom_minimum_size = Vector2(360, 0)
	menu_box.add_theme_constant_override("separation", 8)
	center.add_child(menu_box)
	tutorial = TableTutorial.new()
	add_child(tutorial)
	tutorial.build(self)


## 按窗口实际比例铺满屏幕：逻辑尺寸随视口扩展（不拉伸画面），贴边的记录框、教学侧栏、
## 底部字幕和局名横幅跟着重新定位，三维镜头按新比例调整视角。
## @keyword-en fit-to-viewport, fill-screen
## @keyword-cn 适配窗口, 铺满屏幕
func _fit_to_viewport() -> void:
	size = get_viewport_rect().size / scale.x
	log_panel.position.x = size.x - log_panel.size.x - 8.0
	tutorial.position.x = size.x - 222.0
	hover_label.position = Vector2((size.x - 600.0) / 2.0, size.y - 76.0)
	subtitle.position = Vector2((size.x - 600.0) / 2.0, size.y - 56.0)
	_banner_band.position.y = size.y / 2.0 - 40.0
	_banner_band.size.x = size.x
	banner_title.position = Vector2(0, _banner_band.position.y + 10.0)
	banner_title.size.x = size.x
	banner_sub.position = Vector2(0, _banner_band.position.y + 44.0)
	banner_sub.size.x = size.x
	scene.fit_aspect(size.aspect())


## 将三维视口的尺寸同步为逻辑界面的两倍，保留容器坐标转换。
## @keyword-en resize-world-view, viewport-sizing
## @keyword-cn 同步三维视口, 视口尺寸
func _resize_world_view(view: SubViewportContainer) -> void:
	view.size = size * WORLD_RENDER_SCALE


## 创建像素字体、奶油文字和灰绿按钮的界面主题
## @keyword-en make-theme, main
## @keyword-cn 创建主题, 游戏流程
func _make_theme() -> Theme:
	var t := Theme.new()
	var font: FontFile = PIXEL_FONT
	var fallback := SystemFont.new()
	fallback.font_names = PackedStringArray(FALLBACK_FONTS)
	font.fallbacks = [fallback]
	t.default_font = font
	t.default_font_size = 12
	t.set_stylebox("normal", "Button", _box(Color("385950"), Color("ac9571")))
	t.set_stylebox("hover", "Button", _box(Color("4b7164"), Color("e5d4ac")))
	t.set_stylebox("pressed", "Button", _box(Color("293f39"), Color("e5d4ac")))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", Color.WHITE)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color("fff1a6"))
	t.set_color("font_outline_color", "Button", Color("23362f"))
	t.set_constant("outline_size", "Button", 2)
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_outline_color", "Label", OUTLINE)
	t.set_constant("outline_size", "Label", 2)
	t.set_color("default_color", "RichTextLabel", TEXT)
	t.set_color("font_outline_color", "RichTextLabel", OUTLINE)
	t.set_constant("outline_size", "RichTextLabel", 2)
	t.set_constant("line_separation", "RichTextLabel", 1)
	t.set_stylebox("panel", "PanelContainer", _box(PANEL_BG, PANEL_BORDER))
	return t


## 圆角小方框：按钮和面板共用
## @keyword-cn 圆角方框, 界面底板
## @keyword-en rounded-box, ui-stylebox
func _box(bg: Color, border: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.border_color = border
	b.set_border_width_all(1)
	b.set_corner_radius_all(3)
	b.set_content_margin_all(4)
	return b


## 按位置、字号和颜色创建可选自动换行的标签
## @keyword-en create-label, main
## @keyword-cn 创建标签, 游戏流程
func _label(pos: Vector2, font_size: int, color: Color, width := 0.0, parent: Node = null) -> Label:
	var l := Label.new()
	l.position = pos
	l.mouse_filter = MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	if width > 0.0:
		l.size = Vector2(width, 0)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(parent if parent else self).add_child(l)
	return l


## 开枪选项按钮：放进容器里由容器排版，min_size 统一宽度
## @keyword-cn 开枪按钮, 选项排版
## @keyword-en aim-button, option-layout
func _aim_button(parent: Control, text: String, font_size: int, min_size: Vector2, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", font_size)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b


# ---------------------------------------------------------------- 菜单

## 重建并显示包含标题、正文和按钮的菜单
## @keyword-en show-menu, main
## @keyword-cn 显示菜单, 游戏流程
func _show_menu(title: String, body: String, buttons: Array, title_size := 48,
		body_align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	for c in menu_box.get_children():
		menu_box.remove_child(c)
		c.queue_free()
	var t := Label.new()
	t.text = title
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", title_size)
	t.add_theme_color_override("font_color", ACCENT)
	t.add_theme_constant_override("outline_size", 4)
	menu_box.add_child(t)
	if body != "":
		var b := Label.new()
		b.text = body
		b.horizontal_alignment = body_align
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(360, 0)
		menu_box.add_child(b)
	for spec in buttons:
		var btn := Button.new()
		btn.text = spec[0]
		btn.custom_minimum_size = Vector2(120, 22)
		btn.size_flags_horizontal = SIZE_SHRINK_CENTER
		btn.pressed.connect(spec[1])
		menu_box.add_child(btn)
	overlay.visible = true


## 待机页刷新：显示开局费用，并把运维端或读卡器的问题写在右下角给工作人员看。
## @keyword-en refresh-gate, admission-recovery
## @keyword-cn 刷新待机页, 入场恢复
func _refresh_gate() -> void:
	if not is_instance_valid(_card_gate):
		return
	_card_gate.set_cost(terminal.start_cost)
	var problems := PackedStringArray()
	if not terminal.error.is_empty():
		problems.append(terminal.error)
	if _card_reader == null:
		problems.append("读卡插件未启用。")
	elif _card_reader.reader_status != "ready":
		problems.append(_card_reader.reader_error if not _card_reader.reader_error.is_empty() else "读卡器准备中。")
	_card_gate.set_status("　".join(problems))


## 待机时定期重试：读卡器离线或故障时重新连接，运维端出错时立即、平时每分钟刷新开局费用。
## @keyword-en poll-waiting, admission-recovery
## @keyword-cn 待机轮询, 入场恢复
func _poll_waiting() -> void:
	if phase != "gate":
		return
	if _card_reader and _card_reader.reader_status in ["offline", "error"]:
		_card_reader.retry()
	_gate_polls += 1
	if not terminal.error.is_empty() or _gate_polls % 5 == 0:
		terminal.refresh()


## 待机页键盘打出的卡号：配置的键盘卡号和真实手环一样走预检、起局；离线测试卡不连后台。
## @keyword-en keyboard-card, card-received
## @keyword-cn 键盘卡号, 收到卡号
func _on_keyboard_card(uid: String, offline: bool) -> void:
	_on_card_read(uid, {"event": "card_read", "source": "keyboard_test" if offline else "keyboard"})


## 待机页收到手环：先做开局预检，能玩就进入教学选择，不能玩就在待机页说明原因。
## 测试构建里的离线测试卡（source 为 keyboard_test）不连接后台、不扣费。
## @keyword-en card-received, run-precheck
## @keyword-cn 收到卡号, 开局预检
func _on_card_read(uid: String, event: Dictionary) -> void:
	uid = uid.strip_edges()
	if uid.is_empty() or phase != "gate":
		return
	var test_card: bool = event.get("source") == "keyboard_test"
	if test_card and not OS.is_debug_build():
		return
	_device_id = uid
	_test_card = test_card
	if _test_card:
		_show_confirm({})
		return
	phase = "checking"
	sfx.play("item", -6.0)
	_card_gate.show_notice("正在读取手环……", false, 30.0)
	var reply := await terminal.precheck(uid)
	if phase != "checking":
		return
	if not reply["ok"]:
		sfx.play("deny")
		_card_gate.show_notice(TerminalClient.describe(reply), true, 6.0)
		_device_id = ""
		phase = "gate"
		return
	_show_confirm(reply["data"] if reply["data"] is Dictionary else {})


## 预检通过后显示玩家、余额和本局费用，询问是否先玩教学关；开枪键玩、放枪键跳过，超时回到待机页。
## @keyword-en confirm-tutorial, card-session
## @keyword-cn 教学选择, 刷卡会话
func _show_confirm(data: Dictionary) -> void:
	phase = "confirm"
	_card_gate.hide()
	var user: Variant = data.get("user")
	var nickname: Variant = user.get("nickname") if user is Dictionary else null
	var lines := PackedStringArray(["欢迎，%s" % (nickname if nickname is String and not nickname.is_empty() else "玩家")])
	if _test_card:
		lines.append("测试卡：不连接后台，不扣小丑币。")
	else:
		lines.append("余额 %s 小丑币　本局扣 %d 小丑币" % [
			TerminalClient.coins_text(data.get("balance")), TerminalClient.sum_coins(data.get("deductions"))])
	lines.append("\n要先玩教学关吗？\n按开枪键：玩教学关　　按放枪键：跳过，直接开局")
	_show_menu("熊罗斯转盘", "\n".join(lines), [
		["玩教学关（开枪键）", _confirm.bind(true)],
		["直接开局（放枪键）", _confirm.bind(false)],
	], 36)
	_phase_timer.start(CONFIRM_SECONDS)


## 玩家做出选择后起局扣费并开始心跳，再按选择进入教学关或直接开局。
## @keyword-en confirm-start, run-start
## @keyword-cn 确认开局, 起局
func _confirm(with_tutorial: bool) -> void:
	if phase != "confirm":
		return
	_phase_timer.stop()
	phase = "starting"
	if not _test_card:
		_show_menu("正在开局", "正在扣除小丑币……", [], 30)
		var reply := await terminal.start_run(_device_id)
		if not reply["ok"] or not reply["data"] is Dictionary:
			sfx.play("deny")
			_show_menu("没能开局", TerminalClient.describe(reply), [], 30)
			await get_tree().create_timer(4.0, true, false, true).timeout
			_return_to_gate()
			return
		_run_id = str(reply["data"].get("runId", ""))
		_heartbeat.start()
	overlay.hide()
	if with_tutorial:
		phase = "tutorial"
		if await _start_tutorial(1):
			await _start_tutorial(2)
	phase = "game"
	_start_game()


## 教学选择或结算画面停留超时后回到待机页。
## @keyword-en phase-timeout, card-session
## @keyword-cn 阶段超时, 刷卡会话
func _on_phase_timeout() -> void:
	if phase == "confirm" or phase == "result":
		_return_to_gate()


## 对局进行中定时向后台续期。
## @keyword-en send-heartbeat, run-heartbeat
## @keyword-cn 发送心跳, 心跳续期
func _send_heartbeat() -> void:
	if not _run_id.is_empty():
		terminal.heartbeat(_run_id)


## 结束本次刷卡会话：收起菜单和桌面，回到待机页并刷新开局费用。
## @keyword-en return-to-gate, card-session
## @keyword-cn 回到待机页, 刷卡会话
func _return_to_gate() -> void:
	_phase_timer.stop()
	_heartbeat.stop()
	phase = "gate"
	_device_id = ""
	_run_id = ""
	_test_card = false
	overlay.hide()
	crt.hide()
	log_panel.hide()
	_say("")
	scene.reset_round()
	scene.reset_game()
	_card_gate.show()
	_refresh_gate()
	terminal.refresh()
	sfx.play_music("menu")


## 进入练习桌并运行一篇教学，收尾时释放场景状态；返回 false 表示玩家跳过了教学。
## @keyword-en start-tutorial, lesson-lifecycle
## @keyword-cn 开始教学, 课堂收尾
func _start_tutorial(chapter: int) -> bool:
	_turn_timing = false
	_set_player_input(false)
	state = GameState.new()
	state.new_game()
	scene.reset_game()
	_log_lines.clear()
	log_box.text = ""
	_set_fade(0.0)
	stars.clear()
	log_panel.hide()
	crt.show()
	overlay.hide()
	sfx.stop_music()
	var finished: bool = await tutorial.run(chapter)
	_set_player_input(false)
	# 退出可能发生在刚点枪、抬枪动画还没播完的时候。
	await scene.gun_to("rest", 0.3)
	scene.reset_round()
	scene.reset_game()
	crt.hide()
	_say("")
	post.set_shader_parameter("hurt", 0.0)
	stars.clear()
	sfx.muffle_music(false, 0.2)
	return finished


## 开始一局：换成对局音乐，开始流程
## @keyword-cn 开始游戏, 对局音乐
## @keyword-en start-game, game-music
func _start_game() -> void:
	sfx.play_music("game")
	overlay.visible = false
	_run_game()


## 一盘结束：显示战绩与得分，向后台终局上报分数，展示奖励和余额后等待返回待机页
## @keyword-cn 游戏结束, 结算界面
## @keyword-en game-over, result-screen
func _game_over(win: bool) -> void:
	_set_player_input(false)
	phase = "result"
	post.set_shader_parameter("hurt", 0.0)
	crt.visible = false
	log_panel.visible = false
	hover_label.text = ""
	var s := state.stats
	var score := state.score()
	var summary := "开枪 %d 次 · 道具 %d 次 · 造成伤害 %d · 承受伤害 %d\n赢下 %d / %d 局　得分 %d / 100" % [
		s["shots"], s["items_used"], s["damage_dealt"], s["damage_taken"],
		s["rounds_won"], GameState.ROUNDS.size(), score]
	var title := "你赢了" if win else "本轮落败"
	var line := "庄家把拳套枪推到一边，向你点头。" if win else "庄家将拳套枪摆回桌面。"
	sfx.muffle_music(false, 0.3)
	sfx.play_music("menu", 2.0)
	sfx.play("win" if win else "lose")
	var settle := "测试卡不结算。"
	if not _run_id.is_empty():
		_heartbeat.stop()
		_show_menu(title, "%s\n\n%s\n\n正在结算……" % [line, summary], [], 48)
		var run_id := _run_id
		_run_id = ""
		settle = _settlement_text(await terminal.end_run(run_id, score))
		if phase != "result":
			return
	_show_menu(title, "%s\n\n%s\n\n%s" % [line, summary, settle], [["返回（开枪键）", _return_to_gate]], 48)
	_phase_timer.start(RESULT_SECONDS)


## 把终局接口的回复写成玩家能看懂的奖励与余额说明。
## @keyword-en settlement-text, run-end
## @keyword-cn 结算说明, 终局
func _settlement_text(reply: Dictionary) -> String:
	if not reply["ok"] or not reply["data"] is Dictionary:
		return "结算失败：%s\n请联系工作人员。" % TerminalClient.describe(reply)
	var data: Dictionary = reply["data"]
	var lines := PackedStringArray()
	var grants: Variant = data.get("grants")
	if grants is Array:
		for grant: Variant in grants:
			if grant is Dictionary and int(grant.get("amount", 0)) > 0:
				lines.append("%s +%d 小丑币" % [str(grant.get("title", "奖励")), int(grant["amount"])])
	if lines.is_empty():
		lines.append("这局没有获得小丑币奖励。")
	lines.append("当前余额 %s 小丑币" % TerminalClient.coins_text(data.get("balance")))
	return "\n".join(lines)


# ---------------------------------------------------------------- 游戏流程

## 依次执行三局游戏、装弹、双方回合和胜负结算
## @keyword-en run-game, main
## @keyword-cn 运行整盘, 游戏流程
func _run_game() -> void:
	state = GameState.new()
	state.new_game()
	ai_rng.randomize()
	_log_lines.clear()
	log_box.text = ""
	_set_fade(0.0)
	post.set_shader_parameter("hurt", 0.0)
	stars.clear()
	scene.reset_game()
	crt.visible = true
	log_panel.visible = true
	for r in GameState.ROUNDS.size():
		state.start_round(r)
		scene.reset_round()
		_refresh()
		_say("")
		_log("[color=#c9a227]—— 第%s局 ——[/color]" % CN_NUM[r])
		var form_name: String = TableScene.FORM_STYLE[scene.dealer_form]["name"]
		var sub := "庄家·%s · 双方生命 %d · 每次装弹发放 %d 件道具" % [
			form_name, state.max_hp, GameState.ROUNDS[r]["items"]]
		if GameState.ROUNDS[r]["items"] == 0:
			sub = "庄家·%s · 双方生命 %d · 没有道具，只有运气" % [form_name, state.max_hp]
		await _banner("第%s局" % CN_NUM[r], sub)
		if r == 0:
			await scene.dealer_gesture(1)
		while not state.round_over:
			if state.needs_reload():
				await _do_load()
			if state.current_turn == D:
				await _dealer_turn()
			else:
				await _player_turn()
			_refresh()
		await _wait(0.8)
		if state.round_winner == D:
			_game_over(false)
			return
		if not state.is_final_round():
			await _banner("你赢下第%s局" % CN_NUM[r], "庄家重新坐回桌前。")
			await _transform_dealer(mini(scene.dealer_form + 1, TableScene.FORM_STYLE.size()))
	await scene.dealer_final_death()
	_game_over(true)


## 播放浣熊恢复坐姿和下一局的桌边动作。
## @keyword-en dealer-transition, round-intro
## @keyword-cn 庄家过场, 局间提示
func _transform_dealer(form: int) -> void:
	crt.set_turn("……")
	var style: Dictionary = TableScene.FORM_STYLE[form]
	_say(style["line"])
	await scene.transform_to(form)
	_log(style["line"])


## 装弹演出：公布实弹/空包弹数、子弹立桌上再装进枪，然后两边各自摆上新发的道具
## @keyword-cn 装弹演出, 发放道具
## @keyword-en reload-sequence, deal-items
func _do_load() -> void:
	_turn_timing = false
	crt.set_turn("装弹中……")
	var info := state.load_shells()
	_refresh()
	var shells := []
	for i in info["live"]:
		shells.append(true)
	for i in info["blank"]:
		shells.append(false)
	var msg := "%d 发%s，%d 发%s。" % [info["live"], LIVE, info["blank"], BLANK]
	_say(msg)
	_log("装弹：" + msg)
	await scene.show_shells(shells)
	await _wait(1.6)
	_say("庄家把子弹装进枪里。顺序，没人知道。")
	await scene.load_shells()
	await scene.rack()
	var given: Array = info["given"]
	# 两边各自有上限：玩家道具满了拿不到新的，庄家照样可能拿到，所以两边分开摆
	if not (given[P].is_empty() and given[D].is_empty()):
		_say("新的道具。")
		await scene.add_items(P, given[P])
		await scene.add_items(D, given[D])
		if not given[P].is_empty():
			_log("你得到：" + "、".join(PackedStringArray(given[P].map(func(id): return Items.display_name(id)))))
	await _wait(0.3)


## 玩家回合：每回合 TURN_SECONDS 秒（只在等玩家操作时走），用道具不换回合，开一枪结束回合
## @keyword-cn 玩家回合, 回合计时
## @keyword-en player-turn, turn-timer
func _player_turn() -> void:
	_say("你的回合。按 1-8 号键查看道具（再按一次使用），按放枪键拿枪。")
	_turn_left = TURN_SECONDS
	_turn_timing = true
	while true:
		_set_player_input(true)
		var action: Dictionary = await player_action
		_set_player_input(false)
		if action["type"] == "item":
			var index: int = action["index"]
			var res := state.use_item(P, index)
			if not res["ok"]:
				sfx.play("deny")
				_say(res["reason"])
				continue
			await _present_item(res, index)
			if state.round_over or state.needs_reload():
				return
			_say("还是你的回合。")
		else:
			await _present_shot(state.shoot(P, action["target"]))
			return


## 让庄家使用道具并开枪，完成回合演出
## @keyword-en dealer-turn, main
## @keyword-cn 庄家回合, 游戏流程
func _dealer_turn() -> void:
	_turn_timing = false
	crt.set_turn("庄家的回合")
	_say("庄家的回合……")
	scene.set_dealer_active(true)
	await _wait(0.9)
	for _step in GameState.MAX_ITEMS + 1:
		var action := DealerAI.decide(state, D, ai_rng)
		if action["type"] == "item":
			var index: int = action["index"]
			await _present_item(state.use_item(D, index), index)
			if state.round_over or state.needs_reload():
				break
			await _wait(0.35)
		else:
			await _present_shot(state.shoot(D, action["target"]))
			break
	scene.set_dealer_active(false)


## 切换玩家操作状态并在禁用时收起瞄准选项
## @keyword-en player-input, main
## @keyword-cn 玩家输入, 游戏流程
func _set_player_input(on: bool) -> void:
	accepting_input = on
	if not on:
		_close_item_popup()
		_aiming = false
		_aim_ready = false
		aim_box.visible = false
	scene.interactive = on and not _aiming


## 在可操作且未瞄准时提交使用道具的动作
## @keyword-en item-clicked, main
## @keyword-cn 点击道具, 游戏流程
func _on_item_clicked(index: int) -> void:
	if accepting_input and not _aiming:
		_close_item_popup()
		player_action.emit({"type": "item", "index": index})


## 从桌面枪槽拿起拳套枪，枪口默认对着庄家，再显示开枪目标选项。
## @keyword-en gun-clicked, main
## @keyword-cn 点击枪械, 游戏流程
func _on_gun_clicked() -> void:
	if not accepting_input or _aiming:
		return
	if tutorial.active and not tutorial.gun_allowed:
		_say("这一步请先用桌上的道具：按它所在格子的数字键。")
		return
	_close_item_popup()
	_aiming = true
	_aim_ready = false
	scene.interactive = false
	sfx.play("rack", -8.0)
	_set_aim_target(D)
	await scene.gun_to("player_hold", 0.4)
	if _aiming:
		_aim_ready = true
		aim_box.visible = true


## 持枪时切换枪口目标并高亮对应按钮，提示开枪键出拳。
## @keyword-en set-aim-target, terminal-keys
## @keyword-cn 切换瞄准目标, 终端键位
func _set_aim_target(target: int) -> void:
	_aim_target = target
	for side: int in _aim_buttons:
		var button: Button = _aim_buttons[side]
		if side == target:
			button.add_theme_stylebox_override("normal", _box(Color("8a5a2b"), Color("fff1a6")))
		else:
			button.remove_theme_stylebox_override("normal")
	_say("枪口对准%s。按开枪键出拳；1-4 号键对准自己，5-8 号键对准庄家，放枪键放下。" % (
		"自己" if target == P else "庄家"))


## 提交向指定目标开枪的玩家动作
## @keyword-en choose-target, main
## @keyword-cn 选择目标, 游戏流程
func _on_aim(target: int) -> void:
	if accepting_input and _aiming:
		aim_box.visible = false
		player_action.emit({"type": "shoot", "target": target})


## 取消瞄准，把枪降回桌面槽内后恢复交互。
## @keyword-en cancel-aim, main
## @keyword-cn 取消瞄准, 游戏流程
func _on_aim_cancel() -> void:
	if not _aiming:
		return
	aim_box.visible = false
	_aiming = false
	_aim_ready = false
	_say("你把枪放回了槽里。")
	await scene.gun_to("rest", 0.35)
	scene.interactive = accepting_input


# ---------------------------------------------------------------- 终端按键

## 终端按键分发：道具键 1–8、开枪键、放枪键，按当前阶段转成对应操作；
## 系统保留的组合键（如 Alt+F4）不占用。
## @keyword-en terminal-input, terminal-keys
## @keyword-cn 终端输入, 终端键位
func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.is_action_pressed("terminal_shoot"):
		_on_shoot_key()
	elif event.is_action_pressed("terminal_holster"):
		_on_holster_key()
	else:
		var slot := -1
		for i in GameState.MAX_ITEMS:
			if event.is_action_pressed("terminal_item_%d" % (i + 1)):
				slot = i
		if slot == -1:
			return
		_on_item_key(slot)
	get_viewport().set_input_as_handled()


## 开枪键：教学选择时选「玩教学」，结算时返回待机页；对局中只负责出拳——持枪时朝当前目标出拳，
## 没拿枪时提示先按放枪键拿枪；教学停在结果页时继续下一步。
## @keyword-en shoot-key, terminal-keys
## @keyword-cn 开枪键, 终端键位
func _on_shoot_key() -> void:
	match phase:
		"confirm":
			_confirm(true)
		"result":
			_return_to_gate()
		"tutorial", "game":
			if tutorial.waiting_next:
				tutorial._advance()
			elif not accepting_input:
				return
			elif _aiming:
				if _aim_ready:
					_on_aim(_aim_target)
			else:
				sfx.play("deny", -8.0)
				_say("先按放枪键把枪拿起来，再按开枪键出拳。")


## 放枪键：教学选择时跳过教学直接开局；对局中先收起道具弹窗，没拿枪时拿起枪、持枪时把枪放回槽里；
## 教学停在结果页或道具练习里（没有弹窗时）跳过剩余教学。
## @keyword-en holster-key, terminal-keys
## @keyword-cn 放枪键, 终端键位
func _on_holster_key() -> void:
	match phase:
		"confirm":
			_confirm(false)
		"tutorial", "game":
			if item_popup.visible:
				_close_item_popup()
			elif tutorial.waiting_next:
				tutorial._request_exit()
			elif not accepting_input:
				return
			elif _aiming:
				if _aim_ready:
					_on_aim_cancel()
			else:
				_on_gun_clicked()


## 道具键：持枪时左半边（1–4）对准自己、右半边（5–8）对准庄家；
## 未持枪时第一次按弹出该格道具说明，再按同一个键使用，按别的格子换成那件道具。
## @keyword-en item-key, terminal-keys
## @keyword-cn 道具键, 终端键位
func _on_item_key(slot: int) -> void:
	if phase not in ["tutorial", "game"] or not accepting_input:
		return
	if _aiming:
		if _aim_ready:
			sfx.play("item", -12.0)
			_set_aim_target(P if slot < GameState.MAX_ITEMS / 2 else D)
		return
	var index := scene.item_index_at(slot)
	if index == -1:
		_close_item_popup()
		sfx.play("deny", -8.0)
		_say("第 %d 格没有道具。" % (slot + 1))
		return
	if item_popup.visible and item_popup.slot == slot:
		_on_item_clicked(index)
		return
	_open_item_popup(slot, index)


## 弹出道具说明并放大桌上的那件道具；弹窗期间时间放慢，回合倒计时也随之变慢。道具练习里同时念这件道具的讲解。
## @keyword-en open-item-popup, popup-time-scale
## @keyword-cn 打开道具弹窗, 弹窗时间流速
func _open_item_popup(slot: int, index: int) -> void:
	var id: String = state.items[P][index]
	item_popup.open(slot, id, state.item_block_reason(P, index))
	scene.set_item_focus(index)
	sfx.play("item", -10.0)
	if tutorial.active:
		tutorial.explain_item(id)
	if not _slowed:
		_slowed = true
		_time_scale_before_popup = Engine.time_scale
		Engine.time_scale = _time_scale_before_popup * POPUP_TIME_SCALE


## 收起道具说明，恢复道具大小和原来的时间流速。
## @keyword-en close-item-popup, popup-time-scale
## @keyword-cn 收起道具弹窗, 弹窗时间流速
func _close_item_popup() -> void:
	if not _slowed and not item_popup.visible:
		return
	item_popup.close()
	scene.set_item_focus(-1)
	if _slowed:
		_slowed = false
		Engine.time_scale = _time_scale_before_popup


# ---------------------------------------------------------------- 演出

## 按道具结果播放模型动画、音效、提示和特殊效果
## @keyword-en present-item, main
## @keyword-cn 道具演出, 游戏流程
func _present_item(res: Dictionary, index: int) -> void:
	var actor: int = res["actor"]
	var id: String = res["item"]
	var who := _name(actor)
	var mine := actor == P
	sfx.play("item")
	await scene.animate_use(actor, index, id)
	var hold := 0.9
	var text := ""
	match id:
		Items.MAGNIFIER:
			if mine:
				scene.peek_shell(res["live"])
				text = "放大镜下，枪膛里是……%s。" % _shell(res["live"])
				hold = 1.5
			else:
				text = "庄家凑近枪膛看了看。嗯……"
		Items.CIGARETTE:
			sfx.play("heal")
			text = "%s点了一支烟。生命 +%d。" % [who, res["heal"]]
		Items.BEER:
			text = "%s灌下啤酒，拉动枪栓——退出一发%s。" % [who, _shell(res["live"])]
			await scene.rack(1 if res["live"] else 0)
			hold = 1.2
		Items.BOOST:
			sfx.play("boost")
			scene.flash_gun(Color(1, 0.8, 0.5))
			text = "%s用了拳套升级卡。下次出拳扣两颗心。" % who
		Items.HANDCUFFS:
			sfx.play("cuff")
			text = "%s给%s戴上了手铐。" % [who, _name(GameState.other(actor))]
		Items.PHONE:
			if not mine:
				text = "庄家接起电话，听了一会儿。"
			elif res["offset"] == -1:
				text = "电话那头一片沉默……（枪里只剩最后一发）"
			else:
				text = "电话里的声音：「第 %d 发……是%s。」" % [res["offset"] + 1, _shell(res["live"])]
				hold = 1.8
		Items.INVERTER:
			scene.flash_gun(Color(0.8, 0.4, 1.0))
			text = "%s按下极性反转器。枪膛里那一发变了。" % who
		Items.MEDICINE:
			if res["heal"] >= 0:
				sfx.play("heal")
				text = "%s吞下过期药……感觉好多了。生命 +%d。" % [who, res["heal"]]
			else:
				text = "%s吞下过期药……呃！生命 -1。" % who
				_flash(Color(0.55, 0.85, 0.3, 0.4), 0.5)
				scene.shake(0.02)
	_say(text)
	_log(text)
	_refresh()
	await _wait(hold)
	if state.round_over:
		await _announce_death()


## 开枪演出：举枪、瞄准（音乐压闷）、开枪或空响（音乐放开）、拉枪栓、放下枪
## @keyword-cn 开枪流程, 紧张感
## @keyword-en shot-sequence, suspense
func _present_shot(res: Dictionary) -> void:
	var actor: int = res["actor"]
	var target: int = res["target"]
	var self_shot := actor == target
	if actor == P:
		if scene.gun_pose != "player_hold":
			await scene.gun_to("player_hold", 0.4)
		_say("你把枪口对准了%s……" % ("自己" if self_shot else "庄家"))
		await scene.gun_to("player_at_self" if self_shot else "player_at_dealer", 0.55)
	else:
		_say("庄家拿起了拳套枪。")
		await scene.gun_to("dealer_hold", 0.5)
		await _wait(0.35)
		_say("庄家把枪口对准了%s……" % ("自己" if self_shot else "你"))
		await scene.gun_to("dealer_at_self" if self_shot else "dealer_at_player", 0.6)
	# 枪口对准之后那一下：音乐压成闷声，开枪后再放开
	sfx.muffle_music(true, 0.5)
	await _wait(0.9)

	var text := ""
	if res["live"]:
		sfx.play("punch")
		await scene.fire(target, res["boosted"])
		text = "嘭！是%s。%s失去 %d 颗心。" % [LIVE, _name(target), res["damage"]]
		if target == P:
			await _player_hit_fx(res["damage"])
		else:
			sfx.muffle_music(false, 0.15)
			_dealer_hit_fx(res["damage"])
	else:
		sfx.play("click")
		sfx.muffle_music(false, 0.6)
		text = "咔哒——是%s。" % BLANK
		if res["extra_turn"]:
			text += "%s继续行动。" % _name(actor)
	_say(text)
	_log(text)
	_refresh()
	await _wait(1.0)
	await scene.rack(1 if res["live"] else 0)
	if state.round_over:
		await _announce_death()
	elif res["skipped"] != -1:
		var skip := "%s被手铐铐着，跳过这一回合。" % _name(res["skipped"])
		sfx.play("cuff", -6.0)
		_say(skip)
		_log(skip)
		await _wait(1.0)
	await scene.gun_to("rest", 0.5)
	if res["live"] and target == D and not state.round_over:
		await scene.straighten_brooch()
	elif not res["live"] and actor == D and self_shot:
		await scene.dealer_relief()


## 浣熊中拳时顿帧、闪光并播放卡通撞击声。
## @keyword-cn 庄家中弹, 受击演出
## @keyword-en dealer-hit-fx, impact-feedback
func _dealer_hit_fx(damage: int) -> void:
	_hit_stop(0.06 + 0.04 * damage)
	_flash(Color(1, 0.98, 0.9, 0.35), 0.2)
	_aberration_kick(1.5 + 0.75 * damage)
	scene.dealer_hit(damage)
	sfx.play("bonk")
	sfx.play("squeak%d" % scene.dealer_form, -11.0)


## 玩家中拳：顿帧、白光，镜头被打得一仰一歪，眼冒金星，耳边小鸟啾啾转圈；画面暗一下（音乐一直压着），
## 再带着一点暖黄的光亮回来、音乐慢慢恢复
## @keyword-cn 玩家中弹, 眼冒金星
## @keyword-en player-hit, seeing-stars
func _player_hit_fx(damage: int) -> void:
	_hit_stop(0.05)
	_flash(Color(1, 1, 1, 1), 0.12)
	scene.player_hit(damage)
	scene.dealer_laugh()
	stars.pop(damage)
	_aberration_kick(3.0)
	sfx.play("bonk", -2.0)
	sfx.play("tweet", -6.0)
	await _tween_fade(0.55, 0.15)
	await _wait(0.5)
	_flash(Color(1.0, 0.92, 0.6, 0.4), 0.8)
	sfx.muffle_music(false, 1.5)
	await _tween_fade(0.0, 0.5)


## 播放本局落败角色的晕倒或画面变暗演出
## @keyword-en announce-defeat, main
## @keyword-cn 本局落败, 游戏流程
func _announce_death() -> void:
	var loser := GameState.other(state.round_winner)
	var text := "[color=#ff5a45]%s倒下了。[/color]" % _name(loser)
	_say(text)
	_log(text)
	if loser == D:
		await scene.dealer_die()
	await _wait(1.0)


## 顿帧：中弹那一下整个世界放慢到 5%，按真实时间过 seconds 秒后恢复（恢复成原来的倍率，测试里的加速不受影响）
## @keyword-cn 顿帧, 打击停顿
## @keyword-en hit-stop, impact-freeze
func _hit_stop(seconds: float) -> void:
	if _hit_stopping:
		return
	_hit_stopping = true
	var normal := Engine.time_scale
	Engine.time_scale = normal * 0.05
	await get_tree().create_timer(seconds, true, false, true).timeout
	Engine.time_scale = normal
	_hit_stopping = false


## 色差轻轻一抖再回到平时的 0（平时画面没有色差）
## @keyword-cn 色差抖动, 冲击感
## @keyword-en aberration-kick, impact-distortion
func _aberration_kick(strength: float) -> void:
	create_tween().tween_method(func(a: float) -> void: post.set_shader_parameter("aberration", a),
		strength, 0.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## 让指定颜色的屏幕闪光逐渐淡出
## @keyword-en screen-flash, main
## @keyword-cn 屏幕闪光, 游戏流程
func _flash(color: Color, duration: float) -> void:
	var tw := create_tween()
	tw.tween_method(func(a: float) -> void: post.set_shader_parameter("flash_color", Color(color, a)),
		color.a, 0.0, duration)


## 设置画面变暗值并同步后期着色器
## @keyword-en set-fade, main
## @keyword-cn 设置暗度, 游戏流程
func _set_fade(v: float) -> void:
	_fade = v
	post.set_shader_parameter("fade", v)


## 补间画面暗度并返回可等待的完成信号
## @keyword-en tween-fade, main
## @keyword-cn 暗度补间, 游戏流程
func _tween_fade(to: float, duration: float) -> Signal:
	var tw := create_tween()
	tw.tween_method(_set_fade, _fade, to, duration)
	return tw.finished


## 淡入显示局名和说明，停留后淡出
## @keyword-en round-banner, main
## @keyword-cn 局名横幅, 游戏流程
func _banner(title: String, sub: String, hold := 1.4) -> void:
	banner_title.text = title
	banner_sub.text = sub
	banner.modulate.a = 0.0
	banner.visible = true
	var tw := create_tween()
	tw.tween_property(banner, "modulate:a", 1.0, 0.35)
	tw.tween_interval(hold)
	tw.tween_property(banner, "modulate:a", 0.0, 0.4)
	await tw.finished
	banner.visible = false


## 等待指定的游戏时间
## @keyword-en wait-seconds, main
## @keyword-cn 等待秒数, 游戏流程
func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


# ---------------------------------------------------------------- 刷新

## 按模式刷新局名、计分板、低生命色边和手铐。
## @keyword-en refresh-view, main
## @keyword-cn 刷新画面, 游戏流程
func _refresh() -> void:
	if state == null:
		return
	var round_label := "第%s局·%s" % [CN_NUM[state.round_index], TableScene.FORM_STYLE[scene.dealer_form]["name"]]
	if tutorial.active:
		round_label = "教学·" + tutorial.chapter_label
	crt.show_state(state, round_label)
	# 只剩最后一点生命：画面四周一下一下泛起淡淡的粉红
	post.set_shader_parameter("hurt", 1.0 if state.hp[P] == 1 and state.max_hp > 1 else 0.0)
	scene.set_cuffed(D, state.cuffs[D] != GameState.CUFF_NONE)
	scene.set_cuffed(P, state.cuffs[P] != GameState.CUFF_NONE)


## 设置屏幕下方居中的字幕
## @keyword-en set-subtitle, main
## @keyword-cn 设置字幕, 游戏流程
func _say(text: String) -> void:
	subtitle.text = "[center]%s[/center]" % text


## 记录框不滚动：从最旧的一条开始删，直到全部内容放得下，最新的一条总是完整可见
## @keyword-cn 记录框, 最新消息
## @keyword-en log-panel, latest-message
func _log(text: String) -> void:
	_log_lines.append(text)
	log_box.text = "\n".join(_log_lines)
	var room := log_box.size.y
	while _log_lines.size() > 1 and log_box.get_content_height() > room:
		_log_lines.pop_front()
		log_box.text = "\n".join(_log_lines)


## 返回指定角色在界面上的称呼
## @keyword-en actor-name, main
## @keyword-cn 角色称呼, 游戏流程
func _name(actor: int) -> String:
	return "你" if actor == P else "庄家"


## 返回指定子弹类型对应的彩色富文本名称
## @keyword-en shell-label, main
## @keyword-cn 子弹名称, 游戏流程
func _shell(live: bool) -> String:
	return LIVE if live else BLANK
