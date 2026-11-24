## 维护子弹、生命、道具和回合的纯规则状态
## @keyword-en game-state, rule-state
## @keyword-cn 游戏状态, 游戏规则
class_name GameState
extends RefCounted
## 纯游戏逻辑：子弹、生命、道具、回合。不依赖任何节点，可以在无头模式下测试。

## 玩家在双方状态数组中的下标
## @keyword-en player-id, game-state
## @keyword-cn 玩家编号, 游戏规则
const PLAYER := 0
## 庄家在双方状态数组中的下标
## @keyword-en dealer-id, game-state
## @keyword-cn 庄家编号, 游戏规则
const DEALER := 1
## 每名角色能够同时持有的道具上限
## @keyword-en item-limit, game-state
## @keyword-cn 道具上限, 游戏规则
const MAX_ITEMS := 8

## 每一局的配置：生命上限、每次装弹给双方各发几件道具
## @keyword-en round-config, game-state
## @keyword-cn 局数配置, 游戏规则
const ROUNDS := [
	{"hp": 2, "items": 0},
	{"hp": 4, "items": 2},
	{"hp": 6, "items": 4},
]

## 手铐状态
## @keyword-en cuff-none, game-state
## @keyword-cn 未上铐, 游戏规则
const CUFF_NONE := 0
## 下一回合将被手铐跳过的状态
## @keyword-en cuff-locked, game-state
## @keyword-cn 已上铐, 游戏规则
const CUFF_LOCKED := 1    # 下一次轮到时跳过
## 已跳过回合但暂时不能再次上铐的状态
## @keyword-en cuff-breaking, game-state
## @keyword-cn 挣脱手铐, 游戏规则
const CUFF_BREAKING := 2  # 刚跳过一回合，还没挣脱，暂时不能再被铐

var rng := RandomNumberGenerator.new()
var round_index := 0
var max_hp := 2
var hp := [2, 2]
var items := [[], []]
## true = 实弹，false = 空包弹；pos 指向枪膛里的当前这一发
var shells: Array[bool] = []
var pos := 0
var current_turn := PLAYER
var cuffs := [CUFF_NONE, CUFF_NONE]
var boost_active := false
## 每个角色已知的子弹：shells 下标 -> 是否实弹
var known := [{}, {}]
## 公开计数：还没亮出来的子弹按「装弹时的原样」算有几发实弹、几发空包弹。反转器不会改变它。
var tally_live := 0
var tally_blank := 0
## 被极性反转器翻过（奇数次）的子弹下标。用反转器是公开的，只是谁也看不到翻成了什么
var inverted := {}
var round_over := false
var round_winner := -1
var stats := {}
## 每局结束时玩家剩余的心数（输掉或没打到的局为 0），用于计算得分
var hp_kept: Array[int] = []


## 设置随机种子并清空整盘统计
## @keyword-en new-game, game-state
## @keyword-cn 新开游戏, 游戏规则
func new_game(seed_value: int = -1) -> void:
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	round_index = 0
	stats = {"shots": 0, "items_used": 0, "damage_taken": 0, "damage_dealt": 0, "rounds_won": 0}
	hp_kept.assign(ROUNDS.map(func(_config: Dictionary) -> int: return 0))


## 按局数重置生命、道具、枪膛和回合状态
## @keyword-en start-round, game-state
## @keyword-cn 开始一局, 游戏规则
func start_round(index: int) -> void:
	round_index = index
	max_hp = ROUNDS[index]["hp"]
	hp = [max_hp, max_hp]
	items = [[], []]
	shells = []
	pos = 0
	cuffs = [CUFF_NONE, CUFF_NONE]
	boost_active = false
	known = [{}, {}]
	inverted = {}
	tally_live = 0
	tally_blank = 0
	round_over = false
	round_winner = -1
	current_turn = PLAYER


## 判断当前是否已到最后一局
## @keyword-en final-round, game-state
## @keyword-cn 最后一局, 游戏规则
func is_final_round() -> bool:
	return round_index == ROUNDS.size() - 1


## 返回指定角色的对手编号
## @keyword-en other-actor, game-state
## @keyword-cn 对手编号, 游戏规则
static func other(actor: int) -> int:
	return 1 - actor


## 返回枪膛中尚未消耗的子弹数
## @keyword-en remaining-shells, game-state
## @keyword-cn 剩余子弹, 游戏规则
func remaining() -> int:
	return shells.size() - pos


## 判断尚未结束的本局是否需要重新装弹
## @keyword-en needs-reload, game-state
## @keyword-cn 需要装弹, 游戏规则
func needs_reload() -> bool:
	return not round_over and remaining() == 0


## 装弹并发放道具。每次装弹后都由玩家先手。
## @keyword-en load-shells, game-state
## @keyword-cn 装填子弹, 游戏规则
func load_shells() -> Dictionary:
	var total := rng.randi_range(2, 8)
	var live := clampi(roundi(total * rng.randf_range(0.35, 0.65)), 1, total - 1)
	shells = []
	for i in total:
		shells.append(i < live)
	for i in range(total - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t := shells[i]
		shells[i] = shells[j]
		shells[j] = t
	pos = 0
	tally_live = live
	tally_blank = total - live
	inverted = {}
	known = [{}, {}]
	boost_active = false
	cuffs = [CUFF_NONE, CUFF_NONE]
	current_turn = PLAYER

	var given := [[], []]
	var count: int = ROUNDS[round_index]["items"]
	for actor in [PLAYER, DEALER]:
		for k in count:
			if items[actor].size() >= MAX_ITEMS:
				break
			var id: String = Items.ALL[rng.randi_range(0, Items.ALL.size() - 1)]
			items[actor].append(id)
			given[actor].append(id)
	return {"live": live, "blank": total - live, "total": total, "given": given}


## 当前这一发对 actor 来说：-1 未知，0 空包弹，1 实弹
## @keyword-en known-shell, game-state
## @keyword-cn 已知子弹, 游戏规则
func known_current(actor: int) -> int:
	if remaining() == 0 or not known[actor].has(pos):
		return -1
	return 1 if known[actor][pos] else 0


## 站在 actor 的角度，当前这一发是实弹的概率。先按公开计数（装弹时的原样）和自己知道的子弹算，
## 当前这一发如果被反转器翻过，实弹概率就是 1 - p
## @keyword-cn 实弹概率, 反转器
## @keyword-en live-probability, inverter-aware
func live_probability(actor: int) -> float:
	if remaining() <= 0:
		return 0.0
	var k := known_current(actor)
	if k != -1:
		return float(k)
	var unknown_live := tally_live
	var unknown_count := remaining()
	for idx in known[actor]:
		if idx > pos:
			unknown_count -= 1
			if known[actor][idx]:
				unknown_live -= 1
	if unknown_count <= 0:
		return 0.5
	var p := clampf(float(unknown_live) / unknown_count, 0.0, 1.0)
	return 1.0 - p if inverted.has(pos) else p


## 返回不能使用该道具的原因；可以使用时返回空字符串
## @keyword-en item-block, game-state
## @keyword-cn 道具限制, 游戏规则
func item_block_reason(actor: int, index: int) -> String:
	if round_over or remaining() == 0:
		return "现在不能使用道具"
	if index < 0 or index >= items[actor].size():
		return "没有这个道具"
	match items[actor][index]:
		Items.BOOST:
			if boost_active:
				return "已经使用过升级卡"
		Items.HANDCUFFS:
			if cuffs[other(actor)] != CUFF_NONE:
				return "对手手上已经有手铐了"
		Items.CIGARETTE:
			if hp[actor] >= max_hp:
				return "生命已满"
	return ""


## 执行道具效果、消耗道具并返回演出所需结果
## @keyword-en use-item, game-state
## @keyword-cn 使用道具, 游戏规则
func use_item(actor: int, index: int) -> Dictionary:
	var reason := item_block_reason(actor, index)
	if reason != "":
		return {"ok": false, "reason": reason}
	var id: String = items[actor][index]
	items[actor].remove_at(index)
	if actor == PLAYER:
		stats["items_used"] += 1
	var res := {"ok": true, "actor": actor, "item": id}
	match id:
		Items.MAGNIFIER:
			known[actor][pos] = shells[pos]
			res["live"] = shells[pos]
		Items.CIGARETTE:
			res["heal"] = _heal(actor, 1)
		Items.BEER:
			var ejected := shells[pos]
			_reveal(ejected, pos)
			pos += 1
			res["live"] = ejected
		Items.BOOST:
			boost_active = true
		Items.HANDCUFFS:
			cuffs[other(actor)] = CUFF_LOCKED
		Items.PHONE:
			if remaining() <= 1:
				res["offset"] = -1
			else:
				var idx := rng.randi_range(pos + 1, shells.size() - 1)
				known[actor][idx] = shells[idx]
				res["offset"] = idx - pos
				res["live"] = shells[idx]
		Items.INVERTER:
			shells[pos] = not shells[pos]
			if inverted.has(pos):
				inverted.erase(pos)
			else:
				inverted[pos] = true
			for a in [PLAYER, DEALER]:
				if known[a].has(pos):
					known[a][pos] = shells[pos]
		Items.MEDICINE:
			if rng.randf() < 0.5:
				res["heal"] = _heal(actor, 2)
			else:
				res["heal"] = -1
				_damage(actor, 1)
	return res


## 消耗当前子弹、结算伤害并处理回合交接
## @keyword-en resolve-shot, game-state
## @keyword-cn 开枪结算, 游戏规则
func shoot(actor: int, target: int) -> Dictionary:
	assert(remaining() > 0 and not round_over)
	var live := shells[pos]
	_reveal(live, pos)
	pos += 1
	var damage := (2 if boost_active else 1) if live else 0
	var res := {
		"actor": actor, "target": target, "live": live, "damage": damage,
		"boosted": boost_active, "extra_turn": false, "skipped": -1,
	}
	boost_active = false
	if actor == PLAYER:
		stats["shots"] += 1
	if damage > 0:
		_damage(target, damage)
	if round_over:
		return res
	if target == actor and not live:
		res["extra_turn"] = true
	else:
		res["skipped"] = _pass_turn(actor)
	return res


## 把回合交给对手；如果对手被铐住则跳过他，返回被跳过的角色（没有则 -1）
## @keyword-en pass-turn, game-state
## @keyword-cn 交出回合, 游戏规则
func _pass_turn(from_actor: int) -> int:
	var nxt := other(from_actor)
	if cuffs[nxt] == CUFF_LOCKED:
		cuffs[nxt] = CUFF_BREAKING
		current_turn = from_actor
		return nxt
	if cuffs[nxt] == CUFF_BREAKING:
		cuffs[nxt] = CUFF_NONE
	current_turn = nxt
	return -1


## 恢复生命且不超过本局上限
## @keyword-en heal-actor, game-state
## @keyword-cn 恢复生命, 游戏规则
func _heal(actor: int, amount: int) -> int:
	var before: int = hp[actor]
	hp[actor] = mini(max_hp, before + amount)
	return hp[actor] - before


## 扣除生命、记录统计并在归零时结束本局
## @keyword-en damage-actor, game-state
## @keyword-cn 结算伤害, 游戏规则
func _damage(actor: int, amount: int) -> void:
	hp[actor] = maxi(0, hp[actor] - amount)
	if actor == PLAYER:
		stats["damage_taken"] += amount
	else:
		stats["damage_dealt"] += amount
	if hp[actor] == 0:
		round_over = true
		round_winner = other(actor)
		if round_winner == PLAYER:
			stats["rounds_won"] += 1
			if round_index < hp_kept.size():
				hp_kept[round_index] = hp[PLAYER]


## 本盘得分（满分 100）：三局里玩家赢下时还剩的心数之和占三局心数上限之和的比例；
## 输掉或没打到的局按 0 颗心算。
## @keyword-en game-score, hp-kept
## @keyword-cn 本盘得分, 保留心数
func score() -> int:
	var total := 0
	for config: Dictionary in ROUNDS:
		total += int(config["hp"])
	var kept := 0
	for value: int in hp_kept:
		kept += value
	return roundi(100.0 * kept / total) if total > 0 else 0


## 一发子弹被亮出来（开枪或退膛），更新公开计数。被反转过的子弹亮出来的是翻过之后的样子，
## 但公开计数记的是装弹时的原样，所以要按「翻之前」那一类减
## @keyword-cn 公开计数, 亮弹
## @keyword-en public-tally, reveal-shell
func _reveal(live: bool, index: int) -> void:
	var original := live != inverted.has(index)
	if (original and tally_live > 0) or tally_blank == 0:
		tally_live = maxi(0, tally_live - 1)
	else:
		tally_blank -= 1
