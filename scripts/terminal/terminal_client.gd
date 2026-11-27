## 游戏终端接口客户端：从本地运维端取接口地址、游戏编码和机器码，
## 再调用后台的规则查询、开局预检、起局、心跳和终局接口（见 game-terminal-api.md）。
## @keyword-en terminal-client, game-terminal-api
## @keyword-cn 终端客户端, 游戏终端接口
class_name TerminalClient
extends Node

## 运维端信息或开局费用更新时发出（成功、失败都会发）。
## @keyword-en terminal-info-changed, start-cost
## @keyword-cn 终端信息更新, 开局费用
signal info_changed

## 项目设置：本地运维端信息接口。
## @keyword-en terminal-settings, ops-info
## @keyword-cn 终端设置, 运维端信息
const SETTING_OPS_URL := "terminal/ops_info_url"
## 项目设置：终端密钥（请求头 X-Sign-Secret），环境变量 GAME_SIGN_SECRET 优先，都为空时用打包进去的密钥文件。
## @keyword-en terminal-settings, sign-secret
## @keyword-cn 终端设置, 终端密钥
const SETTING_SECRET := "terminal/sign_secret"
## 随游戏包编译进去的密钥文件（本机文件，不进仓库）。
## @keyword-en sign-secret, bundled-secret
## @keyword-cn 终端密钥, 内置密钥
const SECRET_SCRIPT := "res://scripts/terminal/sign_secret.gd"
## 项目设置：本游戏在后台的游戏编码（默认 bearwheel），优先于运维端「关联游戏」下发的 game_code；留空则跟随运维端。
## @keyword-en terminal-settings, game-code
## @keyword-cn 终端设置, 游戏编码
const SETTING_GAME_CODE := "terminal/game_code"
## 终端接口统一前缀，拼在运维端下发的 base_url 后面。
## @keyword-en terminal-settings, api-prefix
## @keyword-cn 终端设置, 接口前缀
const API_PREFIX := "/xcx/api/v1"
## 网络不通、超时或返回内容无法解析时使用的错误码。
## @keyword-en network-error, terminal-reply
## @keyword-cn 网络异常, 接口回复
const CODE_NETWORK := -1

## 运维端下发的接口地址（不含 API 前缀），未取得时为空。
var base_url := ""
## 本游戏在后台的游戏编码：项目设置 terminal/game_code 优先，留空时取运维端关联的游戏。
var game_code := ""
## 本机机器码。
var machine_code := ""
## 本机位开一局需要的小丑币；未取得时为 -1。
var start_cost := -1
## 最近一次刷新失败的原因，正常时为空。
var error := ""

var _refreshing := false


## 依次读取运维端信息和本机位的游戏规则，算出开局费用并通知界面。
## @keyword-en refresh-terminal, start-cost
## @keyword-cn 刷新终端信息, 开局费用
func refresh() -> void:
	if _refreshing:
		return
	_refreshing = true
	var ops := await _request(HTTPClient.METHOD_GET, _setting(SETTING_OPS_URL, "http://127.0.0.1:9177/api/info"), {}, false)
	if ops["ok"] and ops["data"] is Dictionary:
		var data: Dictionary = ops["data"]
		base_url = str(data.get("base_url", "")).strip_edges().trim_suffix("/")
		game_code = _setting(SETTING_GAME_CODE, "")
		if game_code.is_empty():
			game_code = str(data.get("game_code", "")).strip_edges()
		machine_code = str(data.get("machine_code", "")).strip_edges()
		error = ""
		if base_url.is_empty():
			error = "运维端没有填写接口地址。"
		elif game_code.is_empty():
			error = "运维端还没有关联游戏。"
	else:
		error = "连不上本地运维端。"
	if error.is_empty():
		var path := "/terminal/game/%s?machineCode=%s" % [game_code.uri_encode(), machine_code.uri_encode()]
		var rules := await _request(HTTPClient.METHOD_GET, _api(path), {})
		if rules["ok"] and rules["data"] is Dictionary:
			start_cost = sum_coins(rules["data"].get("startRules", []))
		else:
			error = "取不到开局费用：%s" % rules["message"]
	_refreshing = false
	info_changed.emit()


## 运维端信息是否齐全，可以调用终端接口。
## @keyword-en terminal-ready, ops-info
## @keyword-cn 终端就绪, 运维端信息
func is_ready() -> bool:
	return not base_url.is_empty() and not game_code.is_empty()


## 开局预检：与起局同一套资格校验，但不扣费、不建记录。
## @keyword-en run-precheck, terminal-run
## @keyword-cn 开局预检, 终端对局
func precheck(device_id: String) -> Dictionary:
	return await _run_call("/terminal/run/precheck", device_id)


## 起局：扣除开局费用并返回 runId。
## @keyword-en run-start, terminal-run
## @keyword-cn 起局, 终端对局
func start_run(device_id: String) -> Dictionary:
	return await _run_call("/terminal/run/start", device_id)


## 心跳续期，防止长局被判闲置超时。
## @keyword-en run-heartbeat, terminal-run
## @keyword-cn 心跳续期, 终端对局
func heartbeat(run_id: String) -> Dictionary:
	return await _request(HTTPClient.METHOD_POST, _api("/terminal/run/heartbeat"), {"runId": run_id})


## 终局：上报本局分数并按规则发放奖励；网络异常时最多重试 3 次。
## @keyword-en run-end, report-score
## @keyword-cn 终局, 上报分数
func end_run(run_id: String, score: int) -> Dictionary:
	var reply := {}
	for attempt in 3:
		reply = await _request(HTTPClient.METHOD_POST, _api("/terminal/run/end"), {"runId": run_id, "score": score})
		if reply["code"] != CODE_NETWORK:
			break
		await get_tree().create_timer(1.5 * (attempt + 1), true, false, true).timeout
	return reply


## 把接口失败转成给玩家看的提示。
## @keyword-en describe-error, terminal-reply
## @keyword-cn 错误提示, 接口回复
static func describe(reply: Dictionary) -> String:
	var data: Variant = reply.get("data")
	match int(reply.get("code", CODE_NETWORK)):
		CODE_NETWORK:
			return "网络连接失败，请稍后再刷一次。"
		10002, 10003:
			return "终端密钥无效，请联系工作人员。"
		20001:
			return "这只手环绑定的玩家不存在，请联系工作人员。"
		30001:
			return "这只手环还没有绑定或已过期，请先到前台绑定。"
		40001:
			return "后台找不到这款游戏，请联系工作人员。"
		40002:
			if data is Dictionary and data.get("required") is Dictionary and data.get("balance") is Dictionary:
				return "小丑币不足：开局需要 %s，当前 %s，请充值后再来。" % [
					coins_text(data["required"].get("coins")), coins_text(data["balance"].get("coins"))]
			return "小丑币不足，请充值后再来。"
		40003:
			return "这只手环还有一局没有结束，请稍后再试。"
		40005, 40006:
			return "这一局已经结束或超时，无法结算。"
		40008:
			return "游戏维护中，暂时不能开局。"
	return str(reply.get("message", "接口返回错误。"))


## 把接口里的小丑币数量格式化成文字：JSON 数字会解析成浮点，整数值去掉小数点；缺失时为 "?"。
## @keyword-en coins-text, terminal-reply
## @keyword-cn 小丑币文字, 接口回复
static func coins_text(value: Variant) -> String:
	if value is float and value == floorf(value):
		return str(int(value))
	return "?" if value == null else str(value)


## 合计同币种（小丑币）规则的数量；预检、起局的 deductions 与规则列表都可用。
## @keyword-en sum-coins, start-cost
## @keyword-cn 合计小丑币, 开局费用
static func sum_coins(entries: Variant) -> int:
	var total := 0
	if entries is Array:
		for entry: Variant in entries:
			if entry is Dictionary and entry.get("enabled", true) != false and str(entry.get("currency", "coins")) == "coins":
				total += int(entry.get("amount", 0))
	return total


## 预检与起局共用的请求体：手环号、游戏编码与机器码。
## @keyword-en run-request, terminal-run
## @keyword-cn 对局请求, 终端对局
func _run_call(path: String, device_id: String) -> Dictionary:
	if not is_ready():
		await refresh()
	if not is_ready():
		return {"ok": false, "code": CODE_NETWORK, "message": error, "data": null}
	return await _request(HTTPClient.METHOD_POST, _api(path), {
		"deviceId": device_id, "gameCode": game_code, "machineCode": machine_code,
	})


## 拼出终端接口的完整地址。
## @keyword-en api-url, api-prefix
## @keyword-cn 接口地址, 接口前缀
func _api(path: String) -> String:
	return base_url + API_PREFIX + path


## 终端密钥：环境变量 GAME_SIGN_SECRET → 项目设置 terminal/sign_secret → 打包进去的密钥文件，取第一个非空值。
## @keyword-en sign-secret, bundled-secret
## @keyword-cn 终端密钥, 内置密钥
func _secret() -> String:
	var secret := OS.get_environment("GAME_SIGN_SECRET").strip_edges()
	if secret.is_empty():
		secret = _setting(SETTING_SECRET, "")
	if secret.is_empty() and ResourceLoader.exists(SECRET_SCRIPT):
		var bundled: Variant = load(SECRET_SCRIPT)
		if bundled is Script:
			secret = str((bundled as Script).get_script_constant_map().get("VALUE", "")).strip_edges()
	return secret


## 读取字符串项目设置。
## @keyword-en terminal-settings
## @keyword-cn 终端设置
func _setting(name: String, fallback: String) -> String:
	return str(ProjectSettings.get_setting(name, fallback)).strip_edges()


## 发出一次 JSON 请求，统一成 {ok, code, message, data}；以响应里的 code 判断成败。
## @keyword-en json-request, terminal-reply
## @keyword-cn 发起请求, 接口回复
func _request(method: int, url: String, body: Dictionary, signed := true) -> Dictionary:
	var http := HTTPRequest.new()
	http.timeout = 8.0
	add_child(http)
	var headers := PackedStringArray(["Content-Type: application/json"])
	if signed:
		headers.append("X-Sign-Secret: " + _secret())
	var payload := "" if method == HTTPClient.METHOD_GET else JSON.stringify(body)
	var reply := {"ok": false, "code": CODE_NETWORK, "message": "网络连接失败。", "data": null}
	if http.request(url, headers, method, payload) == OK:
		var result: Array = await http.request_completed
		if result[0] == HTTPRequest.RESULT_SUCCESS:
			var parsed: Variant = JSON.parse_string((result[3] as PackedByteArray).get_string_from_utf8())
			if parsed is Dictionary and parsed.has("code"):
				reply = {
					"ok": int(parsed["code"]) == 0, "code": int(parsed["code"]),
					"message": str(parsed.get("message", "")), "data": parsed.get("data"),
				}
			else:
				reply["message"] = "接口返回内容无法解析（HTTP %d）。" % result[1]
	http.queue_free()
	return reply
