## 组织可操作的开枪和道具练习，管理台配朗读、提示与退出。
## @keyword-en table-tutorial, interactive-lesson
## @keyword-cn 桌面教学, 实操练习
class_name TableTutorial
extends PanelContainer

## 字幕与朗读共用的文稿；每个键对应一段离线语音。
## @keyword-en tutorial-lines, voice-script
## @keyword-cn 教学文稿, 朗读字幕
const LINES := {
	"aim_self": "先看装弹数量。红色是实弹，蓝色是空包弹。这次练习，第一发是空包弹。按开枪键拿枪，再按左边的道具键对准自己，然后按开枪键出拳。",
	"last_live": "听到空响了吗？你选的是自己，所以还能继续行动。刚才用掉一发空包弹，剩下的就是实弹。这次选朝庄家出拳。",
	"odds": "现在只有数量公开，次序是打乱的。一发实弹、两发空包弹。朝自己赌空包，有机会继续；朝庄家出拳，这一发就不会扣你的心。选一个试试。",
	"odds_self_blank": "你押中了空包弹，所以还可以继续。对局里，每打一发，就用已经公开的结果重新算剩几发。",
	"odds_self_live": "这次是实弹。空包弹比较多，也可能出拳，所以你少一颗心，轮到庄家。心数少的时候，通常别冒这个险。",
	"odds_dealer_blank": "这次是空包弹，你没有扣心。不过目标是庄家，就算空响，也会把回合交给庄家。",
	"odds_dealer_live": "庄家少一颗心，现在换他行动。知道下一发是实弹时，选庄家通常比较稳。",
	"item_magnifier": "放大镜可以看目前枪膛里的这一发。看见实弹，通常就选庄家；看见空包弹，就能安心选自己，多一次行动。",
	"item_cigarette": "香烟在游戏里恢复一颗心。满心时用不了，少一颗心再用，就不会浪费。",
	"item_beer": "啤酒可以退掉目前这一发。退出来的弹型双方都看得到，也就能重新算剩下的数量。",
	"item_saw": "升级卡能把拳套变大，打中时扣两颗心。效果只维持一发，遇到空包弹也会用掉。",
	"boost_shot": "这次确认是实弹。拿起拳套枪，选朝庄家出拳，看看大拳套和两颗心的变化。",
	"item_handcuffs": "手铐会让庄家跳过下一回合。先铐住，再把回合交出去，你就能接着操作。",
	"cuffs_shot": "拿起拳套枪，选朝庄家出拳。注意结果出来后，庄家被跳过，还是你的回合。",
	"item_phone": "一次性手机会告诉你之后某一发的弹型。它说的是后面的子弹，别把它当成现在这发。",
	"item_inverter": "极性反转器把当前这发翻转，实弹换成空包弹，空包弹也能换成实弹。可以先查清楚，再决定要不要翻。",
	"item_medicine": "过期药有一半机会补两颗心，也有一半机会扣一颗心。只剩一颗心时，先把这个风险想清楚。",
	"items_done": "八件道具都练过了。先看剩弹和手上的心，再想手边道具能帮你确认、改变，还是撑过下一回合。准备好了，就去挑战浣熊庄家吧。"
}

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
	await _prepare([false, true], "", true)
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
	await _prepare(shuffled, "", true)
	result = await _shoot("odds")
	if result.is_empty() or _leaving:
		return
	var side := "self" if result["target"] == GameState.PLAYER else "dealer"
	var kind := "live" if result["live"] else "blank"
	_speak("odds_%s_%s" % [side, kind])
	await _wait_for_next("完成这一篇")


## 逐件领取并使用八件道具，补做加倍出拳与跳过回合的练习。
## @keyword-en teach-items, item-exercises
## @keyword-cn 道具教学, 逐件练习
func _teach_items() -> void:
	for i in Items.ALL.size():
		if _leaving:
			return
		var id: String = Items.ALL[i]
		_heading.text = "道具练习 · %d / %d" % [i + 1, Items.ALL.size()]
		await _prepare([true, false, true], id)
		if _leaving:
			return
		_speak("item_" + id)
		var key := int(_host.scene.items[GameState.PLAYER][0].get_meta("slot")) + 1
		_host._say("按 %d 号键查看%s，再按一次使用。" % [key, Items.display_name(id)])
		var action := await _wait_for_action("item")
		if action.is_empty():
			return
		var state: GameState = _host.state
		var result := state.use_item(GameState.PLAYER, action["index"])
		await _host._present_item(result, action["index"])
		if _leaving:
			return
		if id == Items.BOOST or id == Items.HANDCUFFS:
			await _shoot("boost_shot" if id == Items.BOOST else "cuffs_shot", GameState.DEALER)
		if _leaving:
			return
		if i < Items.ALL.size() - 1:
			await _wait_for_next("下一件道具")
	if not _leaving:
		_heading.text = "道具练习 · 已完成"
		_speak("items_done")
		await _wait_for_next("完成教学")


## 用固定或打乱的弹序搭好练习桌，必要时展示弹型数量。
## @keyword-en setup-exercise, tutorial-fixture
## @keyword-cn 准备练习, 教学弹序
func _prepare(shells: Array, item: String, show_load := false) -> void:
	if _leaving:
		return
	var state: GameState = _host.state
	var scene: TableScene = _host.scene
	state.start_round(1)
	state.shells.assign(shells)
	state.tally_live = shells.count(true)
	state.tally_blank = shells.count(false)
	scene.reset_round()
	if item == Items.CIGARETTE or item == Items.MEDICINE:
		state.hp[GameState.PLAYER] -= 2
	if item != "":
		state.items[GameState.PLAYER] = [item]
		await scene.add_items(GameState.PLAYER, [item])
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
	_host._say("按开枪键拿枪；1-4 号键对准自己，5-8 号键对准庄家；再按开枪键出拳。")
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
	while not _leaving:
		var action: Dictionary = await _host.player_action
		if action["type"] == "tutorial_next":
			break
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
	_host.player_action.emit({"type": "tutorial_next"})


## 停止朗读，释放正在等待玩家输入的教学步骤。
## @keyword-en leave-lesson, cancel-tutorial
## @keyword-cn 退出课堂, 取消教学
func _request_exit() -> void:
	_leaving = true
	_voice.stop()
	_host._set_player_input(false)
	_next.hide()
	_replay.disabled = true
	_exit.disabled = true
	_text.text = "正在收起教学。"
	_host.player_action.emit({"type": "tutorial_exit"})
