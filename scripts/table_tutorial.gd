## 组织可操作的开枪和道具练习，管理台配朗读、提示与退出。
## @keyword-en table-tutorial, interactive-lesson
## @keyword-cn 桌面教学, 实操练习
class_name TableTutorial
extends PanelContainer

## 字幕与朗读共用的文稿；每个键对应一段离线语音。
## @keyword-en tutorial-lines, voice-script
## @keyword-cn 教学文稿, 朗读字幕
const LINES := {
	"aim_self": "先看装弹数量。红色是实弹，蓝色是空包弹。这次练习，第一发是空包弹。按放枪键拿枪，再按左边的道具键对准自己，然后按开枪键出拳。",
	"last_live": "听到空响了吗？你选的是自己，所以还能继续行动。刚才用掉一发空包弹，剩下的就是实弹。这次选朝庄家出拳。",
	"odds": "现在只有数量公开，次序是打乱的。一发实弹、两发空包弹。朝自己赌空包，有机会继续；朝庄家出拳，这一发就不会扣你的心。选一个试试。",
	"odds_self_blank": "你押中了空包弹，所以还可以继续。对局里，每打一发，就用已经公开的结果重新算剩几发。",
	"odds_self_live": "这次是实弹。空包弹比较多，也可能出拳，所以你少一颗心，轮到庄家。心数少的时候，通常别冒这个险。",
	"odds_dealer_blank": "这次是空包弹，你没有扣心。不过目标是庄家，就算空响，也会把回合交给庄家。",
	"odds_dealer_live": "庄家少一颗心，现在换他行动。知道下一发是实弹时，选庄家通常比较稳。",
	"items_overview": "八件道具都摆在你面前了，限时三十秒。按数字键看说明，再按一次就能用，顺序随你。想直接开局，按开枪键。",
	"item_magnifier": "放大镜：看枪膛里现在这一发是实弹还是空包弹。",
	"item_cigarette": "香烟：恢复一颗心，满心时不能用。",
	"item_beer": "啤酒：退掉现在这一发，双方都看得到它是什么。",
	"item_saw": "升级卡：下一次出拳变成大拳套，打中扣两颗心，空包弹也会用掉。",
	"item_handcuffs": "手铐：让庄家跳过下一回合。",
	"item_phone": "一次性手机：告诉你后面某一发是什么，不是现在这发。",
	"item_inverter": "极性反转器：把现在这一发的实弹和空包弹互换。",
	"item_medicine": "过期药：一半机会补两颗心，一半机会扣一颗心。",
	"items_done": "八件道具都试过了。去挑战浣熊庄家吧。"
}

## 道具练习的限时（秒）。按真实时间算：看道具说明时整个画面放慢到 1/4，这里不跟着变慢
## @keyword-en item-lesson-seconds, practice-time-limit
## @keyword-cn 道具练习限时, 练习时长
const ITEM_SECONDS := 30.0

## 课堂编号对应计分板的短标题。
## @keyword-en lesson-titles, tutorial-chapters
## @keyword-cn 课堂标题, 教学章节
const TITLES := {1: "开枪", 2: "道具"}

var active := false
var gun_allowed := false
## 停在结果页等玩家继续时为 true：开枪键继续，放枪键跳过剩余教学
var waiting_next := false
var chapter_label := ""
var _host: Control
var _heading: Label
var _text: Label
var _next: Button
var _replay: Button
var _exit: Button
var _voice: AudioStreamPlayer
var _voice_key := ""
var _leaving := false
## 道具练习的截止时刻（Time.get_ticks_msec，0 = 不在计时）、是否已经到时、上一次显示的整秒数
var _item_deadline := 0
var _item_time_up := false
var _shown_seconds := -1
## 道具练习正在等玩家按道具键（到时就直接发一个超时动作把等待放开）
var _waiting_item := false
## 玩家按了继续（开枪键）还没被处理：道具演出播放时按下的也记着，演出一结束就生效
var _next_pending := false
## 正在道具练习的「看说明、用道具」阶段（到时在这个阶段要显示「时间到」，而不是当作按了继续）
var _item_loop := false


## 搭建不挡桌面道具的侧栏及独立语音播放器。
## @keyword-en tutorial-sidebar, lesson-controls
## @keyword-cn 教学侧栏, 课堂控件
func build(host: Control) -> void:
	_host = host
	position = Vector2(418, 8)
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("243b34")
	frame.border_color = Color("c1a273")
	frame.set_border_width_all(1)
	frame.set_corner_radius_all(4)
	frame.set_content_margin_all(8)
	add_theme_stylebox_override("panel", frame)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 198
	column.add_theme_constant_override("separation", 7)
	add_child(column)
	_heading = Label.new()
	_heading.add_theme_color_override("font_color", Color("eed1a2"))
	column.add_child(_heading)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_text)
	_next = Button.new()
	_next.pressed.connect(_advance)
	column.add_child(_next)
	var controls := HBoxContainer.new()
	column.add_child(controls)
	_replay = Button.new()
	_replay.text = "重听"
	_replay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_replay.pressed.connect(_replay_voice)
	controls.add_child(_replay)
	_exit = Button.new()
	_exit.text = "跳过教学"
	_exit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_exit.pressed.connect(_request_exit)
	controls.add_child(_exit)
	_voice = AudioStreamPlayer.new()
	add_child(_voice)
	hide()


## 运行选定章节，并返回玩家是否完成教学。
## @keyword-en run-lesson, tutorial-result
## @keyword-cn 运行教学, 课堂结果
func run(chapter: int) -> bool:
	active = true
	gun_allowed = false
	_leaving = false
	_next_pending = false
	chapter_label = TITLES[chapter]
	_heading.text = "开枪与博弈" if chapter == 1 else "道具练习"
	_text.text = "正在准备练习桌。"
	_next.hide()
	_exit.disabled = false
	_replay.disabled = true
	show()
	if chapter == 1:
		await _teach_shooting()
	else:
		await _teach_items()
	_voice.stop()
	_voice.stream = null
	_voice_key = ""
	active = false
	gun_allowed = false
	hide()
	return not _leaving


## 用空包连动、末发推断和可自由选择的概率题练习射击。
## @keyword-en teach-shooting, roulette-odds
## @keyword-cn 射击教学, 轮盘概率
func _teach_shooting() -> void:
	_heading.text = "开枪与博弈 · 1 / 3"
	await _prepare([false, true], [], true)
	var result := await _shoot("aim_self", GameState.PLAYER)
	if result.is_empty() or _leaving:
		return
	_heading.text = "开枪与博弈 · 2 / 3"
	result = await _shoot("last_live", GameState.DEALER)
	if result.is_empty() or _leaving:
		return
	_heading.text = "开枪与博弈 · 3 / 3"
	var shuffled := [true, false, false]
	shuffled.shuffle()
	await _prepare(shuffled, [], true)
	result = await _shoot("odds")
	if result.is_empty() or _leaving:
		return
	var side := "self" if result["target"] == GameState.PLAYER else "dealer"
	var kind := "live" if result["live"] else "blank"
	_speak("odds_%s_%s" % [side, kind])
	await _wait_for_next("完成这一篇")


## 道具练习：八件道具一次摆上桌，限时 ITEM_SECONDS 秒。玩家按数字键看说明（同时念这件道具的一句讲解），再按一次使用，
## 顺序随意；每用一件就把桌面补回还能接着试的状态。八件都试过、时间到，或者随时按开枪键，就结束教学进入对局。
## @keyword-en teach-items, item-exercises
## @keyword-cn 道具教学, 自由试用
func _teach_items() -> void:
	await _prepare([true, false, true, false, true], Items.ALL)
	if _leaving:
		return
	_speak("items_overview")
	var state: GameState = _host.state
	var total := Items.ALL.size()
	var tried := 0
	_heading.text = "道具练习 · 已试 0 / %d" % total
	_next.text = "直接开局（开枪键）"
	_next.show()
	_exit.text = "跳过教学（放枪键）"
	waiting_next = true
	_host._set_player_input(true)
	_host._say("限时 %d 秒：按 1-8 号键看道具说明，再按一次使用；按开枪键直接开局。" % int(ITEM_SECONDS))
	_item_time_up = false
	_next_pending = false
	_shown_seconds = -1
	_item_deadline = Time.get_ticks_msec() + int(ITEM_SECONDS * 1000.0)
	_item_loop = true
	while not _leaving and tried < total and not _item_time_up and not _next_pending:
		_waiting_item = true
		var action: Dictionary = await _host.player_action
		_waiting_item = false
		if _leaving or _next_pending or action["type"] == "tutorial_timeout":
			break
		if action["type"] != "item":
			continue
		var reason := state.item_block_reason(GameState.PLAYER, action["index"])
		if reason != "":
			_host.sfx.play("deny", -8.0)
			_host._say(reason)
			continue
		_host._set_player_input(false)
		var result := state.use_item(GameState.PLAYER, action["index"])
		await _host._present_item(result, action["index"])
		if _leaving:
			break
		tried += 1
		_heading.text = "道具练习 · 已试 %d / %d" % [tried, total]
		_restock()
		if tried < total:
			_host._set_player_input(true)
	_item_loop = false
	waiting_next = false
	_host._set_player_input(false)
	_next.hide()
	_exit.text = "跳过教学"
	if _next_pending:
		# 玩家按了直接开局（可能是在最后一件道具的演出里按的），不再停收尾页
		_next_pending = false
	elif not _leaving and _item_time_up:
		_item_deadline = 0
		_heading.text = "道具练习 · 时间到"
		_host._say("时间到，开始对局。")
		await _host._wait(1.2)
	elif not _leaving and tried == total:
		_heading.text = "道具练习 · 已完成"
		_speak("items_done")
		# 收尾这一页也算在限时里：时间到就自动开局
		await _wait_for_next("开始对局")
	_item_deadline = 0


## 道具练习计时：在计分板上显示剩余秒数和进度条，最后 10 秒每秒滴答一声；
## 到时如果正在等玩家按道具键，就发一个超时动作放开等待（道具演出播放时到时，演出完再收），停在收尾页就直接开局
## @keyword-en item-countdown, practice-timeout
## @keyword-cn 道具练习倒计时, 练习超时
func _process(_delta: float) -> void:
	if _item_deadline == 0:
		return
	var left := maxf(0.0, (_item_deadline - Time.get_ticks_msec()) / 1000.0)
	var seconds := ceili(left)
	if seconds != _shown_seconds:
		if _shown_seconds != -1 and seconds < 10:
			_host.sfx.play("tick", -2.0 if seconds <= 3 else -8.0)
		_shown_seconds = seconds
	_host.crt.set_turn("道具练习", left, ITEM_SECONDS)
	if left > 0.0 or _item_time_up:
		return
	_item_time_up = true
	if _waiting_item:
		_host.player_action.emit({"type": "tutorial_timeout"})
	elif not _item_loop and waiting_next:
		_advance()


## 道具练习里玩家打开某件道具的说明时，念这件道具的一句讲解；同一件正在念就不重来。
## @keyword-en explain-item, item-narration
## @keyword-cn 讲解道具, 道具朗读
func explain_item(id: String) -> void:
	var key := "item_" + id
	if LINES.has(key) and _voice_key != key:
		_speak(key)


## 道具练习里每用掉一件，把桌面补回剩下的道具都能用的状态：香烟还在桌上时心数不能是满的，
## 枪里少于两发就照开头的弹序重新装上（一次性手机要有「后面那一发」可看）。
## 心数从满心少两颗开始，过期药只有一瓶，扣一颗也不会扣光。
## @keyword-en restock-practice, keep-usable
## @keyword-cn 补回桌面, 保持可用
func _restock() -> void:
	var state: GameState = _host.state
	if Items.CIGARETTE in state.items[GameState.PLAYER] and state.hp[GameState.PLAYER] >= state.max_hp:
		state.hp[GameState.PLAYER] = state.max_hp - 1
	if state.remaining() < 2:
		var shells := [true, false, true, false, true]
		state.shells.assign(shells)
		state.pos = 0
		state.tally_live = shells.count(true)
		state.tally_blank = shells.count(false)
		state.known = [{}, {}]
		state.inverted = {}
	_host._refresh()


## 用固定或打乱的弹序搭好练习桌，必要时展示弹型数量。
## @keyword-en setup-exercise, tutorial-fixture
## @keyword-cn 准备练习, 教学弹序
func _prepare(shells: Array, item_ids: Array, show_load := false) -> void:
	if _leaving:
		return
	var state: GameState = _host.state
	var scene: TableScene = _host.scene
	state.start_round(1)
	state.shells.assign(shells)
	state.tally_live = shells.count(true)
	state.tally_blank = shells.count(false)
	scene.reset_round()
	if Items.CIGARETTE in item_ids or Items.MEDICINE in item_ids:
		state.hp[GameState.PLAYER] -= 2
	if not item_ids.is_empty():
		state.items[GameState.PLAYER] = item_ids.duplicate()
		await scene.add_items(GameState.PLAYER, item_ids)
	_host._refresh()
	_host.crt.set_turn("教学练习")
	if not show_load or _leaving:
		return
	var display := []
	for _i in state.tally_live:
		display.append(true)
	for _i in state.tally_blank:
		display.append(false)
	_host._say("公开数量：%d 发实弹，%d 发空包弹。" % [state.tally_live, state.tally_blank])
	await scene.show_shells(display)
	if not _leaving:
		await _host._wait(0.8)
	if not _leaving:
		await scene.load_shells()


## 朗读指定射击提示，收到有效选择后沿用真实规则和出枪演出。
## @keyword-en practice-shot, guided-aim
## @keyword-cn 练习射击, 引导瞄准
func _shoot(line: String, target := -1) -> Dictionary:
	if _leaving:
		return {}
	_speak(line)
	_host._say("按放枪键拿枪；1-4 号键对准自己，5-8 号键对准庄家；再按开枪键出拳。")
	var action := await _wait_for_action("shoot", target)
	if action.is_empty():
		return {}
	var state: GameState = _host.state
	var result := state.shoot(GameState.PLAYER, action["target"])
	await _host._present_shot(result)
	return result


## 只接收当前练习允许的操作，错误选项留在原步骤并提示。
## @keyword-en tutorial-input, action-validation
## @keyword-cn 教学输入, 操作校验
func _wait_for_action(kind: String, target := -1) -> Dictionary:
	gun_allowed = kind == "shoot"
	_host._set_player_input(true)
	while not _leaving:
		var action: Dictionary = await _host.player_action
		if _leaving:
			break
		if action["type"] != kind:
			continue
		if target != -1 and action.get("target") != target:
			_host.sfx.play("deny", -6.0)
			_host._say("这一步请对准%s：按 %s 号键，再按开枪键出拳。" % (
				["自己", "1-4"] if target == GameState.PLAYER else ["庄家", "5-8"]))
			_host.aim_box.show()
			continue
		_host._set_player_input(false)
		gun_allowed = false
		return action
	_host._set_player_input(false)
	gun_allowed = false
	return {}


## 在结果展示阶段等待玩家继续或退出。
## @keyword-en lesson-advance, result-pacing
## @keyword-cn 教学继续, 结果停留
func _wait_for_next(label: String) -> void:
	_next.text = "%s（开枪键）" % label
	_next.show()
	_exit.text = "跳过教学（放枪键）"
	waiting_next = true
	while not _leaving and not _next_pending:
		await _host.player_action
	_next_pending = false
	waiting_next = false
	_exit.text = "跳过教学"
	_next.hide()


## 同步切换提示文字与对应语音片段。
## @keyword-en speak-lesson, synced-subtitle
## @keyword-cn 朗读课堂, 字幕同步
func _speak(key: String) -> void:
	_voice_key = key
	_text.text = LINES[key]
	_replay.disabled = false
	_replay_voice()


## 重新播放当前字幕的台配音频。
## @keyword-en replay-narration, offline-voice
## @keyword-cn 重听语音, 离线朗读
func _replay_voice() -> void:
	if _leaving or _voice_key.is_empty():
		return
	_voice.stop()
	var path := "res://art/tutorial_voice/%s.mp3" % _voice_key
	if ResourceLoader.exists(path):
		_voice.stream = load(path)
		_voice.play()


## 发送继续信号，接着展示下一步。
## @keyword-en continue-lesson, tutorial-button
## @keyword-cn 继续课堂, 教学按钮
func _advance() -> void:
	_next_pending = true
	_host.player_action.emit({"type": "tutorial_next"})


## 停止朗读，释放正在等待玩家输入的教学步骤。
## @keyword-en leave-lesson, cancel-tutorial
## @keyword-cn 退出课堂, 取消教学
func _request_exit() -> void:
	_leaving = true
	_item_deadline = 0
	_voice.stop()
	_host._set_player_input(false)
	_next.hide()
	_replay.disabled = true
	_exit.disabled = true
	_text.text = "正在收起教学。"
	_host.player_action.emit({"type": "tutorial_exit"})
