extends Node
## CheDun 外设客户端（读卡器 + 热敏打印机），作为 AutoLoad「ChedunDevice」运行。
## 游戏只需：在项目设置 chedun_device/devices 勾选要用的设备，
## 订阅 card_read / status_changed / print_finished，需要出票时调用 print_ticket(lines)。

## 读到卡时保留字符串形式的 UID（含前导零），并转交完整事件。
## @keyword-en card-read-event
## @keyword-cn 读卡事件
signal card_read(uid: String, event: Dictionary)
## 某个设备的状态变化；device 为 "reader" 或 "printer"，status 为 offline / searching / ready / error。
## @keyword-en device-status
## @keyword-cn 设备状态
signal status_changed(device: String, status: String)
## 一张小票的打印结果；job_id 是 print_ticket 的返回值。
## @keyword-en print-result
## @keyword-cn 打印回执
signal print_finished(job_id: String, ok: bool, error: String)

## 项目设置：启用的设备（位标志，1 = 读卡器，2 = 打印机）。
## @keyword-en device-settings
## @keyword-cn 设备设置
const SETTING_DEVICES := "chedun_device/devices"
## 项目设置：游戏启动后是否自动拉起设备控件。
## @keyword-en device-settings
## @keyword-cn 设备设置
const SETTING_AUTO_START := "chedun_device/auto_start"
## 项目设置：设备控件路径，留空 = 游戏同目录的 ChedunGameLauncher.exe。
## @keyword-en device-settings
## @keyword-cn 设备设置
const SETTING_HELPER := "chedun_device/helper_path"
## 项目设置：打印机 COM 口，留空 = 按设备标识自动识别。
## @keyword-en device-settings, printer-settings
## @keyword-cn 设备设置, 打印机设置
const SETTING_PRINTER_PORT := "chedun_device/printer_port"
## 项目设置：打印机设备标识关键字，留空 = 控件默认（FT232R：VID_0403&PID_6001）。
## @keyword-en device-settings, printer-settings
## @keyword-cn 设备设置, 打印机设置
const SETTING_PRINTER_KEYWORD := "chedun_device/printer_keyword"
## 项目设置：打印机波特率。
## @keyword-en device-settings, printer-settings
## @keyword-cn 设备设置, 打印机设置
const SETTING_PRINTER_BAUD := "chedun_device/printer_baud"
## 项目设置：纸宽可容纳的半角字符数（58mm = 32，80mm = 48）。
## @keyword-en device-settings, printer-settings
## @keyword-cn 设备设置, 打印机设置
const SETTING_PRINTER_COLUMNS := "chedun_device/printer_columns"
## 项目设置：读卡口在运维端 COM 映射里的别名；留空 = 由控件逐个 COM 口自动查找。
## @keyword-en device-settings, ops-reader-port
## @keyword-cn 设备设置, 运维读卡口
const SETTING_READER_ALIAS := "chedun_device/reader_alias"
## 项目设置：本地运维端的信息接口地址。
## @keyword-en device-settings, ops-reader-port
## @keyword-cn 设备设置, 运维读卡口
const SETTING_OPS_URL := "chedun_device/ops_info_url"
## 设备位标志：读卡器。
## @keyword-en device-settings
## @keyword-cn 设备设置
const DEVICE_READER := 1
## 设备位标志：打印机。
## @keyword-en device-settings
## @keyword-cn 设备设置
const DEVICE_PRINTER := 2

const _HELPER_NAME := "ChedunGameLauncher.exe"
const _PRINT_TIMEOUT_MS := 60000  # 带图片的小票在 9600 波特率下要传十几秒
const _RETRY_MS := 1500

## 读卡器状态：offline / searching / ready / error。
var reader_status := "offline"
## 打印机状态：offline / searching / ready / error。
var printer_status := "offline"
## 读卡器的最近一条说明（错误原因等），正常时为空。
var reader_error := ""
## 打印机的最近一条说明（如"打印机缺纸"），正常时为空。
var printer_error := ""
## 本次启用的设备名，例如 ["printer"]。
var devices := PackedStringArray()
## 从运维端取得的读卡口（如 "COM4"），未使用运维端或尚未取得时为空。
var reader_port := ""

var _url := ""
var _token := ""
var _protocol := ""
var _configured := false
var _connected := false
var _peer: WebSocketPeer
var _retry_at := 0
var _deadline := 0
var _helper_path := ""
var _child_pid := -1
var _child_stdio: FileAccess
var _child_stderr: FileAccess
var _child_buffer := PackedByteArray()
var _child_deadline := 0
var _job_seq := 0
var _pending := {}  # job_id -> 超时时刻（毫秒）
var _reader_baud := 0
var _ops: HTTPRequest


## 读取项目设置；由启动件拉起时直接使用其会话，否则按设置自动启动控件。
## @keyword-en device-client, launcher-environment
## @keyword-cn 设备客户端, 启动参数
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	devices = _devices_from_settings()
	set_process(false)
	var url := OS.get_environment("CHEDUN_CARD_WS_URL")
	if not url.is_empty():
		if _configure(url, OS.get_environment("CHEDUN_CARD_WS_TOKEN"), OS.get_environment("CHEDUN_CARD_WS_PROTOCOL")):
			for device in devices:
				_set_status(device, "searching")
	elif ProjectSettings.get_setting(SETTING_AUTO_START, true):
		# 延后一帧，让游戏场景先连上信号再收到状态变化。
		start.call_deferred()


## 拉起设备控件并等待它交付会话；已在运行时直接返回 OK。
## device_list 为空时使用项目设置里勾选的设备。
## @keyword-en start-device-helper, embedded-reader
## @keyword-cn 启动设备控件, 后台设备服务
func start(device_list := PackedStringArray()) -> Error:
	if not device_list.is_empty():
		devices = device_list
	if _configured or _child_stdio != null or _ops != null:
		return OK
	if devices.is_empty():
		return ERR_UNCONFIGURED
	if _uses_ops_port():
		return _fetch_ops_port()
	return _launch_helper()


## 拉起设备控件进程并开始读取它的管道；读卡口来自运维端时一并传入。
## @keyword-en start-device-helper, ops-reader-port
## @keyword-cn 启动设备控件, 运维读卡口
func _launch_helper() -> Error:
	_helper_path = _find_helper()
	if OS.get_name() != "Windows" or _helper_path.is_empty():
		if OS.has_feature("editor"):
			_fail_all("找不到设备控件：请把 %s 放到项目根目录（和 project.godot 同一层）。" % _HELPER_NAME)
		else:
			_fail_all("找不到设备控件 %s，请确认它与游戏放在同一目录。" % _HELPER_NAME)
		return ERR_FILE_NOT_FOUND
	var process := OS.execute_with_pipe(_helper_path, _helper_args(), false)
	if process.is_empty():
		_fail_all("设备控件未能启动。")
		return ERR_CANT_FORK
	_child_pid = process["pid"]
	_child_stdio = process["stdio"]
	_child_stderr = process["stderr"]
	_child_deadline = Time.get_ticks_msec() + 10000
	for device in devices:
		_set_status(device, "searching")
	set_process(true)
	return OK


## 设备未就绪时重试：控件已退出则重新拉起；读卡口来自运维端时重新查询，口变了就换口重启控件，
## 否则让控件在原口重新确认读卡器。
## @keyword-en retry-device, rescan-reader
## @keyword-cn 重试设备, 重新查找读卡器
func retry() -> void:
	if _ops != null:
		return
	if _child_stdio == null:
		start()
	elif devices.has("reader") and reader_status != "ready":
		if _uses_ops_port():
			_fetch_ops_port()
		else:
			_rescan_reader()


## 让运行中的控件重新查找或确认读卡器。
## @keyword-en rescan-reader, retry-device
## @keyword-cn 重新查找读卡器, 重试设备
func _rescan_reader() -> void:
	if _child_stdio != null and _child_stdio.store_string("rescan\n"):
		_set_status("reader", "searching")
	else:
		_fail_child("设备控件未响应，请重试。")


## 读卡器是否按运维端的 COM 映射取口（项目设置里填了别名）。
## @keyword-en ops-reader-port, device-settings
## @keyword-cn 运维读卡口, 设备设置
func _uses_ops_port() -> bool:
	return devices.has("reader") and not _reader_alias().is_empty()


## 项目设置里的读卡口别名，默认 card_read。
## @keyword-en ops-reader-port, device-settings
## @keyword-cn 运维读卡口, 设备设置
func _reader_alias() -> String:
	return str(ProjectSettings.get_setting(SETTING_READER_ALIAS, "card_read")).strip_edges()


## 向本地运维端查询读卡口别名对应的 COM 口与波特率，结果到达后再拉起或调整控件。
## @keyword-en fetch-ops-port, ops-reader-port
## @keyword-cn 查询运维读卡口, 运维读卡口
func _fetch_ops_port() -> Error:
	_ops = HTTPRequest.new()
	_ops.timeout = 4.0
	add_child(_ops)
	_ops.request_completed.connect(_on_ops_port)
	_set_status("reader", "searching", "正在向运维端查询读卡口。")
	var url := str(ProjectSettings.get_setting(SETTING_OPS_URL, "http://127.0.0.1:9177/api/info"))
	var error := _ops.request(url)
	if error != OK:
		_on_ops_port(HTTPRequest.RESULT_CANT_CONNECT, 0, PackedStringArray(), PackedByteArray())
	return error


## 解析运维端 /api/info 的 com 映射；找到在线的读卡口后启动控件，口变化时换口重启，失败时报告原因。
## @keyword-en ops-port-result, ops-reader-port
## @keyword-cn 运维读卡口结果, 运维读卡口
func _on_ops_port(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if _ops != null:
		_ops.queue_free()
		_ops = null
	var alias := _reader_alias()
	var message := ""
	var entry := {}
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		message = "连不上本地运维端，无法取得读卡口（%s）。" % alias
	else:
		var reply: Variant = JSON.parse_string(body.get_string_from_utf8())
		var data: Variant = reply.get("data") if reply is Dictionary else null
		var mappings: Variant = data.get("com") if data is Dictionary else null
		if mappings is Array:
			for item: Variant in mappings:
				if item is Dictionary and str(item.get("alias", "")).to_lower() == alias.to_lower():
					entry = item
		if entry.is_empty():
			message = "运维端的 COM 映射里没有 %s，请先配置读卡口。" % alias
		elif str(entry.get("port", "")).strip_edges().is_empty():
			message = "运维端的 %s 没有填写 COM 口。" % alias
		elif entry.get("online", true) == false:
			message = "读卡口 %s（%s）当前未检测到，请检查读卡器连接。" % [entry.get("port"), alias]
	if not message.is_empty():
		if _child_stdio != null:
			_fail_child(message)
		else:
			_fail_all(message)
		return
	var port := str(entry["port"]).strip_edges().to_upper()
	var baud := int(entry.get("baud_rate", 0))
	if _child_stdio != null and port == reader_port and baud == _reader_baud:
		_rescan_reader()
		return
	reader_port = port
	_reader_baud = baud
	if _child_stdio != null:
		_close_peer()
		_close_child()
		_configure("", "", "")
	_launch_helper()


## 判断某个设备当前是否可用。
## @keyword-en device-status
## @keyword-cn 设备状态
func is_ready(device: String) -> bool:
	return (reader_status if device == "reader" else printer_status) == "ready"


## 提交一张小票并立即返回任务号，结果通过 print_finished 通知。
## lines 每项是一个字典：{"text": "...", "align": "center", "size": 2, "bold": true}、
## {"hr": true}、{"feed": 3}、{"qr": "..."}、{"cut": true}、{"raw": "1B40"}、
## 图片用 image_line(texture) 生成；任意一行可加 "gap": 点数，在该行之后额外留白（8 点约 1mm）。
## @keyword-en print-ticket, print-command
## @keyword-cn 打印小票, 打印指令
func print_ticket(lines: Array) -> String:
	_job_seq += 1
	var job_id := str(_job_seq)
	var error := ""
	if not devices.has("printer"):
		error = "未启用打印机，请在项目设置 chedun_device/devices 勾选 printer。"
	elif not _connected or _peer == null:
		error = printer_error if not printer_error.is_empty() else "设备控件未连接。"
	elif _peer.send_text(JSON.stringify({"event": "printer.print", "id": job_id, "lines": lines})) != OK:
		error = "打印指令发送失败。"
	if error.is_empty():
		_pending[job_id] = Time.get_ticks_msec() + _PRINT_TIMEOUT_MS
	else:
		print_finished.emit.call_deferred(job_id, false, error)
	return job_id


## 把贴图（PNG、SVG 等）转成小票图片行；width 为打印宽度（点，0 = 原宽，58mm 纸最宽 384）。
## 热敏纸只打黑白：线稿保持 dither = false 最清晰，照片类图片用 dither = true 表现灰度。
## @keyword-en print-image, print-ticket
## @keyword-cn 小票图片, 打印小票
static func image_line(texture: Texture2D, width := 0, align := "center", dither := false) -> Dictionary:
	if texture == null:
		return {}
	var img := texture.get_image()
	if img == null:
		return {}
	if img.is_compressed():
		img.decompress()
	var line := {"image": Marshalls.raw_to_base64(img.save_png_to_buffer()), "align": align}
	if width > 0:
		line["width"] = width
	if dither:
		line["dither"] = true
	return line


## 退出游戏时释放连接，并通过关闭管道让控件释放串口。
## @keyword-en stop-device-helper, device-shutdown
## @keyword-cn 停止设备控件, 设备退出
func _exit_tree() -> void:
	_close_peer()
	_close_child()


## 推进控件管道、WebSocket 握手与收包，处理断线重连和打印超时。
## @keyword-en poll-device-socket, reconnect
## @keyword-cn 轮询设备连接, 自动重连
func _process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	if _child_stdio != null:
		_poll_child(now)
	_expire_jobs(now)
	if not _configured:
		return
	if _peer == null:
		if now >= _retry_at:
			_open_peer(now)
		return
	_peer.poll()
	var state := _peer.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN:
		for _i in mini(32, _peer.get_available_packet_count()):
			var packet := _peer.get_packet()
			if _peer.was_string_packet():
				_dispatch(JSON.parse_string(packet.get_string_from_utf8()), now)
				if _peer == null:
					return
	if state == WebSocketPeer.STATE_CLOSING or state == WebSocketPeer.STATE_CLOSED or now >= _deadline:
		_close_peer()
		_retry_at = now + _RETRY_MS
		_on_disconnected("设备控件连接中断，正在重连。")


## 设置本机连接参数；参数不合法时停用连接。
## @keyword-en configure-device, loopback-websocket
## @keyword-cn 配置设备连接, 本机连接
func _configure(url: String, token: String, protocol: String) -> bool:
	_close_peer()
	_url = url
	_token = token
	_protocol = protocol
	var port := url.trim_prefix("ws://127.0.0.1:").trim_suffix("/ws")
	_configured = url.begins_with("ws://127.0.0.1:") and url.ends_with("/ws") \
		and port.is_valid_int() and port.to_int() > 0 and port.to_int() <= 65535 \
		and not token.is_empty() and not token.contains("\r") and not token.contains("\n") \
		and not protocol.is_empty() and not protocol.contains(",") \
		and not protocol.contains("\r") and not protocol.contains("\n")
	_connected = false
	_retry_at = 0
	set_process(_configured or _child_stdio != null)
	return _configured


## 按完整行读取控件管道消息，保留跨帧收到的 UTF-8 字节。
## @keyword-en poll-device-pipe, session-bootstrap
## @keyword-cn 轮询设备管道, 会话启动
func _poll_child(now: int) -> void:
	_child_buffer.append_array(_child_stdio.get_buffer(4096))
	_child_stderr.get_buffer(4096)
	var newline := _child_buffer.find(10)
	while newline >= 0:
		var line := _child_buffer.slice(0, newline).get_string_from_utf8().strip_edges()
		_child_buffer = _child_buffer.slice(newline + 1)
		if line.begins_with("CHEDUN_READER "):
			_handle_child_line(JSON.parse_string(line.trim_prefix("CHEDUN_READER ")))
			if _child_stdio == null:
				return
		newline = _child_buffer.find(10)
	if _child_buffer.size() > 16384:
		_child_buffer.clear()
	if not OS.is_process_running(_child_pid):
		_fail_child("设备控件已退出，请重试。")
	elif not _configured and now >= _child_deadline:
		_fail_child("设备控件启动超时，请重试。")


## 处理控件交付的会话凭证、读卡器状态和启动错误。
## @keyword-en device-pipe-message, session-bootstrap
## @keyword-cn 设备管道消息, 会话启动
func _handle_child_line(frame: Variant) -> void:
	if not frame is Dictionary:
		return
	match frame.get("event"):
		"session_ready":
			if not _configured and not _configure(str(frame.get("url", "")), str(frame.get("token", "")),
					str(frame.get("protocol", ""))):
				_fail_child("设备控件返回的连接参数无效。")
		"reader_status":
			match str(frame.get("status", "")):
				"ready":
					_set_status("reader", "ready")
				"searching":
					_set_status("reader", "searching")
				"unavailable":
					if reader_port.is_empty():
						_set_status("reader", "offline", "未找到读卡器，插好后可调用 retry()。")
					else:
						_set_status("reader", "offline", "读卡口 %s 上没有应答的读卡器，请检查读卡器或运维端的 %s 映射。" % [
							reader_port, _reader_alias()])
		"session_error":
			_fail_child(str(frame.get("message", "设备控件启动失败。")))


## 处理 WebSocket 帧：握手、心跳、卡号、打印机状态与打印回执。
## @keyword-en dispatch-device-event, print-result
## @keyword-cn 分发设备事件, 打印回执
func _dispatch(frame: Variant, now: int) -> void:
	if not frame is Dictionary:
		return
	match frame.get("event"):
		"ws_ready", "heartbeat":
			if frame.get("protocol") != _protocol:
				return
			if frame.get("event") == "ws_ready":
				_connected = true
				var declared: Variant = frame.get("devices")
				if declared is Dictionary:
					devices = PackedStringArray()
					for device in ["reader", "printer"]:
						if declared.get(device, false) == true:
							devices.append(device)
			if _connected:
				_deadline = now + 15000
				if devices.has("reader"):
					_set_status("reader", "ready" if frame.get("readerReady", false) == true else "searching")
		"card_read":
			var uid: Variant = frame.get("uid", frame.get("cardId"))
			if _connected and uid is String and not uid.strip_edges().is_empty():
				_deadline = now + 15000
				_set_status("reader", "ready")
				card_read.emit(uid, frame)
		"printer.statusChanged":
			_set_status("printer", str(frame.get("status", "offline")), str(frame.get("message", "")))
		"printer.result":
			var job_id := str(frame.get("id", ""))
			if _pending.erase(job_id):
				print_finished.emit(job_id, frame.get("ok", false) == true, str(frame.get("error", "")))


## 发起带会话令牌和子协议的本机握手。
## @keyword-en device-handshake, session-auth
## @keyword-cn 设备握手, 会话鉴权
func _open_peer(now: int) -> void:
	_peer = WebSocketPeer.new()
	_peer.inbound_buffer_size = 65536
	_peer.supported_protocols = PackedStringArray([_protocol])
	_peer.handshake_headers = PackedStringArray(["Authorization: Bearer " + _token])
	if _peer.connect_to_url(_url) != OK:
		_close_peer()
		_retry_at = now + _RETRY_MS
		return
	_deadline = now + 5000


## 连接中断时把设备标为离线，并让等待中的打印任务立即失败。
## @keyword-en device-disconnect, print-result
## @keyword-cn 设备断线, 打印回执
func _on_disconnected(message: String) -> void:
	var was_connected := _connected
	_connected = false
	for job_id in _pending.keys():
		print_finished.emit(job_id, false, message)
	_pending.clear()
	if was_connected:
		for device in devices:
			_set_status(device, "offline", message)


## 让超时未回执的打印任务失败。
## @keyword-en print-timeout, print-result
## @keyword-cn 打印超时, 打印回执
func _expire_jobs(now: int) -> void:
	for job_id in _pending.keys():
		if now >= _pending[job_id]:
			_pending.erase(job_id)
			print_finished.emit(job_id, false, "打印超时，请检查打印机。")


## 更新启用设备的状态与说明，只在变化时通知。
## @keyword-en emit-device-status, device-status
## @keyword-cn 通知设备状态, 设备状态
func _set_status(device: String, status: String, message := "") -> void:
	if not devices.has(device):
		return
	if device == "reader":
		if reader_status == status and reader_error == message:
			return
		reader_status = status
		reader_error = message
	elif device == "printer":
		if printer_status == status and printer_error == message:
			return
		printer_status = status
		printer_error = message
	else:
		return
	status_changed.emit(device, status)


## 报告控件故障、关闭管道并停用连接，等待游戏调用 retry()。
## @keyword-en device-pipe-error, device-recovery
## @keyword-cn 设备控件故障, 恢复设备
func _fail_child(message: String) -> void:
	_close_child()
	_close_peer()
	_on_disconnected(message)
	_configure("", "", "")
	_fail_all(message)


## 把所有启用的设备标为故障。
## @keyword-en device-pipe-error, device-status
## @keyword-cn 设备控件故障, 设备状态
func _fail_all(message: String) -> void:
	for device in devices:
		_set_status(device, "error", message)


## 关闭控件管道，通知控件释放串口并退出。
## @keyword-en close-device-pipe, close-companion
## @keyword-cn 关闭设备管道, 关闭设备控件
func _close_child() -> void:
	if _child_stdio != null:
		_child_stdio.store_string("stop\n")
		_child_stdio.close()
		_child_stdio = null
		_child_stderr.close()
		_child_stderr = null
	_child_pid = -1
	_child_buffer.clear()


## 关闭当前 WebSocket 连接。
## @keyword-en close-device-socket, release-connection
## @keyword-cn 关闭设备连接, 释放连接
func _close_peer() -> void:
	if _peer != null:
		_peer.close()
		_peer = null


## 从项目设置读取启用的设备名。
## @keyword-en device-settings
## @keyword-cn 设备设置
func _devices_from_settings() -> PackedStringArray:
	var flags := int(ProjectSettings.get_setting(SETTING_DEVICES, DEVICE_READER))
	var names := PackedStringArray()
	if flags & DEVICE_READER:
		names.append("reader")
	if flags & DEVICE_PRINTER:
		names.append("printer")
	return names


## 依次查找项目设置、环境变量、游戏同目录，以及编辑器运行时的项目根目录里的设备控件。
## @keyword-en find-device-helper
## @keyword-cn 查找设备控件
func _find_helper() -> String:
	var candidates := [
		str(ProjectSettings.get_setting(SETTING_HELPER, "")),
		OS.get_environment("CHEDUN_DEVICE_HELPER"),
		OS.get_environment("CHEDUN_CARD_HELPER"),
		OS.get_executable_path().get_base_dir().path_join(_HELPER_NAME),
	]
	if OS.has_feature("editor"):
		# 编辑器里按 F5 时"游戏 exe"是 Godot 编辑器本身，改到项目根目录找。
		candidates.append(ProjectSettings.globalize_path("res://").path_join(_HELPER_NAME))
	for path in candidates:
		if not path.is_empty() and FileAccess.file_exists(path):
			return path
	return ""


## 生成控件命令行：后台设备模式、启用设备、运维端指定的读卡口与打印机参数。
## @keyword-en start-device-helper, printer-settings
## @keyword-cn 启动设备控件, 打印机设置
func _helper_args() -> PackedStringArray:
	var args := PackedStringArray(["--game-reader", "--devices", ",".join(devices)])
	if devices.has("reader") and not reader_port.is_empty():
		args.append_array(PackedStringArray(["--reader-port", reader_port]))
		if _reader_baud > 0:
			args.append_array(PackedStringArray(["--reader-baud", str(_reader_baud)]))
	if devices.has("printer"):
		var port := str(ProjectSettings.get_setting(SETTING_PRINTER_PORT, "")).strip_edges()
		var keyword := str(ProjectSettings.get_setting(SETTING_PRINTER_KEYWORD, "")).strip_edges()
		if not port.is_empty():
			args.append_array(PackedStringArray(["--printer-port", port]))
		if not keyword.is_empty():
			args.append_array(PackedStringArray(["--printer-keyword", keyword]))
		args.append_array(PackedStringArray([
			"--printer-baud", str(ProjectSettings.get_setting(SETTING_PRINTER_BAUD, 9600)),
			"--printer-columns", str(ProjectSettings.get_setting(SETTING_PRINTER_COLUMNS, 32)),
		]))
	return args
