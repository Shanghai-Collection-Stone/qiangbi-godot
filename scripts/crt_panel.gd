## 绘制米白色桌游计分板、像素生命和回合倒计时
## @keyword-en table-scoreboard, crt-panel
## @keyword-cn 桌游计分板, 计分板
class_name CrtPanel
extends Control
## 左上角的计分板（奶油色的桌游计分板，亚麻色细边）：局数、剩余子弹、双方的爱心（生命）、手铐和大号拳套状态，
## 最下面一行是回合倒计时。

## 计分板正文的深青色
## @keyword-en panel-ink, crt-panel
## @keyword-cn 面板文字, 计分板
const INK := Color("304139")
## 计分板分隔线和空心爱心的浅色
## @keyword-en panel-dim, crt-panel
## @keyword-cn 面板弱色, 计分板
const DIM := Color("cdbfae")
## 生命爱心和倒计时警示的红色
## @keyword-en panel-red, crt-panel
## @keyword-cn 面板红色, 计分板
const RED := Color("a74345")
## 回合进度条的绿色
## @keyword-en panel-green, crt-panel
## @keyword-cn 面板绿色, 计分板
const GREEN := Color("507666")
## 一颗 9×8 的像素爱心：# 是心，o 是左上角的白色高光
## @keyword-cn 像素爱心, 生命图标
## @keyword-en pixel-heart, life-icon
const HEART := [
	".##...##.",
	"#o##.####",
	"#########",
	"#########",
	".#######.",
	"..#####..",
	"...###...",
	"....#....",
]

var round_text := ""
var shells_left := 0
var max_hp := 0
var hp := [0, 0]
var cuffed := [false, false]
var boosted := false
## 倒计时行：文字（谁的回合）、剩余秒数（小于 0 时不显示秒数和进度条）、总秒数
var turn_text := ""
var turn_left := -1.0
var turn_total := 1.0
var _blink := 0.0
var _frame: StyleBoxFlat


## 固定尺寸 156×84、不接鼠标；准备好暖铜细边的米白色底板
## @keyword-cn 计分板初始化, 底板
## @keyword-en panel-init, panel-frame
func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(156, 84)
	size = custom_minimum_size
	_frame = StyleBoxFlat.new()
	_frame.bg_color = Color(1.0, 0.97, 0.88, 0.94)
	_frame.border_color = Color("ad9570")
	_frame.set_border_width_all(1)
	_frame.set_corner_radius_all(4)


## 大号拳套的提示和最后 10 秒的倒计时要闪烁，这两种时候每帧重画
## @keyword-cn 闪烁重画, 每帧更新
## @keyword-en blink-redraw, panel-tick
func _process(delta: float) -> void:
	_blink += delta
	if boosted or (turn_left >= 0.0 and turn_left <= 10.0):
		queue_redraw()


## 更新倒计时行；seconds_left 小于 0 表示这一行只显示文字（比如庄家的回合）
## @keyword-cn 回合倒计时, 计时显示
## @keyword-en turn-countdown, timer-display
func set_turn(text: String, seconds_left := -1.0, total := 1.0) -> void:
	if text == turn_text and ceili(seconds_left) == ceili(turn_left) and (seconds_left < 0.0) == (turn_left < 0.0):
		turn_left = seconds_left
		return
	turn_text = text
	turn_left = seconds_left
	turn_total = total
	queue_redraw()


## 按规则状态刷新：局名、剩余子弹、双方生命、手铐、大号拳套
## @keyword-cn 刷新计分板, 显示状态
## @keyword-en show-state, refresh-panel
func show_state(state: GameState, round_name: String) -> void:
	round_text = round_name
	shells_left = state.remaining()
	max_hp = state.max_hp
	hp = state.hp.duplicate()
	cuffed = [state.cuffs[0] != GameState.CUFF_NONE, state.cuffs[1] != GameState.CUFF_NONE]
	boosted = state.boost_active
	queue_redraw()


## 绘制局名、弹数、升级卡提示、双方生命和倒计时。
## @keyword-cn 画计分板, 绘制
## @keyword-en draw-panel, scoreboard
func _draw() -> void:
	var font := get_theme_default_font()
	draw_style_box(_frame, Rect2(Vector2.ZERO, size))
	draw_string(font, Vector2(6, 15), round_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, INK)
	var right := "剩余 %d 发" % shells_left
	if boosted and fmod(_blink, 0.8) < 0.5:
		right = "×2 / %d发" % shells_left
	draw_string(font, Vector2(6, 15), right, HORIZONTAL_ALIGNMENT_RIGHT, size.x - 12, 12, RED if boosted else INK)
	_row(font, 22, "庄家", GameState.DEALER)
	_row(font, 42, "你", GameState.PLAYER)
	_turn_row(font, 62)


## 一行生命：名字 + 一排像素爱心（还剩的是红心，扣掉的只剩浅色轮廓），被铐着时后面写「[铐]」
## @keyword-cn 生命行, 爱心排
## @keyword-en life-row, heart-row
func _row(font: Font, y: float, label: String, actor: int) -> void:
	draw_string(font, Vector2(6, y + 13), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, INK)
	for i in max_hp:
		_heart(Vector2(48 + i * 11, y + 4), i < hp[actor])
	if cuffed[actor]:
		draw_string(font, Vector2(118, y + 13), "[铐]", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, RED)


## 在 at（左上角）画一颗像素爱心：full 为真时是带高光的红心，否则只画浅色轮廓
## @keyword-cn 画爱心, 像素图标
## @keyword-en draw-heart, pixel-icon
func _heart(at: Vector2, full: bool) -> void:
	for y in HEART.size():
		var row: String = HEART[y]
		for x in row.length():
			var ch := row[x]
			if ch == ".":
				continue
			var color := Color.WHITE if ch == "o" else RED
			if not full:
				# 空心：只画在边上的格子
				var edge := x == 0 or y == 0 or x == row.length() - 1 or y == HEART.size() - 1 \
					or row[x - 1] == "." or row[x + 1] == "." or (HEART[y - 1] as String)[x] == "." \
					or (HEART[y + 1] as String)[x] == "."
				if not edge:
					continue
				color = DIM
			draw_rect(Rect2(at + Vector2(x, y), Vector2.ONE), color)


## 倒计时行：左边是谁的回合，右边是剩余秒数，下面一条随时间缩短的进度条；最后 10 秒变红闪烁
## @keyword-cn 倒计时行, 进度条
## @keyword-en countdown-row, progress-bar
func _turn_row(font: Font, y: float) -> void:
	draw_line(Vector2(5, y - 1), Vector2(size.x - 5, y - 1), DIM)
	if turn_left < 0.0:
		draw_string(font, Vector2(6, y + 13), turn_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, INK)
		return
	var urgent := turn_left <= 10.0
	var color := RED if urgent else INK
	if urgent and fmod(_blink, 1.0) > 0.6:
		color = DIM
	draw_string(font, Vector2(6, y + 13), turn_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, color)
	draw_string(font, Vector2(6, y + 13), "%d 秒" % ceili(turn_left), HORIZONTAL_ALIGNMENT_RIGHT, size.x - 12, 12, color)
	var bar := Rect2(Vector2(6, y + 16), Vector2(size.x - 12, 3))
	draw_rect(bar, DIM)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(turn_left / turn_total, 0.0, 1.0), bar.size.y)),
		RED if urgent else GREEN)
