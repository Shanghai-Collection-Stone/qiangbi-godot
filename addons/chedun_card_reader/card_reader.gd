extends Node

## 读到卡时保留字符串形式的 UID，并转交完整事件。
signal card_read(uid: String, event: Dictionary)
## 启动件连接状态或读卡器就绪状态发生变化。
signal status_changed()

var configured := false
var connected := false
var reader_ready := false
var local_status := ""
var local_error := ""

var _url := ""
var _token := ""
var _protocol := ""
var _peer: WebSocketPeer
var _retry_at := 0
var _deadline := 0
var _helper_path := ""
var _child_pid := -1
var _child_stdio: FileAccess
var _child_stderr: FileAccess
var _child_buffer := PackedByteArray()
var _child_deadline := 0


## 读取由启动件传给游戏进程的连接参数。
## @keyword-en launcher-environment, reader-client
## @keyword-cn 启动参数, 读卡客户端
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	configure(
		OS.get_environment("CHEDUN_CARD_WS_URL"),
		OS.get_environment("CHEDUN_CARD_WS_TOKEN"),
		OS.get_environment("CHEDUN_CARD_WS_PROTOCOL")
	)


## 如未从启动件取得连接，启动同目录控件并等待它通过管道交付凭证。
## @keyword-en start-local-reader, embedded-reader
## @keyword-cn 启动本机读卡, 后台读卡控件
func start_local(executable := "") -> Error:
	if configured or _child_stdio != null:
		return OK
	_helper_path = executable if not executable.is_empty() else OS.get_environment("CHEDUN_CARD_HELPER")
	if _helper_path.is_empty():
		_helper_path = OS.get_executable_path().get_base_dir().path_join("ChedunGameLauncher.exe")
	if OS.get_name() != "Windows" or not FileAccess.file_exists(_helper_path):
		local_error = "找不到读卡控件，请确认它与游戏放在同一目录。"
		status_changed.emit()
		return ERR_FILE_NOT_FOUND
	var process := OS.execute_with_pipe(_helper_path, ["--game-reader"], false)
	if process.is_empty():
		local_error = "读卡控件未能启动。"
		status_changed.emit()
		return ERR_CANT_FORK
	_child_pid = process["pid"]
	_child_stdio = process["stdio"]
	_child_stderr = process["stderr"]
	_child_deadline = Time.get_ticks_msec() + 10000
	local_status = "starting"
	local_error = ""
	set_process(true)
	status_changed.emit()
	return OK


## 让正在运行的控件重新查找设备；控件已退出时重新启动它。
## @keyword-en retry-reader, rescan-reader
## @keyword-cn 重试读卡, 重新查找读卡器
func retry_local() -> void:
	if _child_stdio != null:
		if _child_stdio.store_string("rescan\n"):
			local_status = "searching"
			status_changed.emit()
		else:
			_fail_child("读卡控件未响应，请重试。")
	else:
		start_local(_helper_path)


## 退出游戏时释放 WebSocket 和控件管道。
## @keyword-en stop-local-reader, reader-shutdown
## @keyword-cn 停止后台读卡, 读卡控件退出
func _exit_tree() -> void:
	_close_peer()
	_close_child()


## 配置本机读卡连接，并在换配置时释放旧会话。
## @keyword-en configure-reader, loopback-websocket
## @keyword-cn 配置读卡器, 本机连接
func configure(url: String, token: String, protocol: String) -> Error:
	_close_peer()
	_url = url
	_token = token
	_protocol = protocol
	var port := url.trim_prefix("ws://127.0.0.1:").trim_suffix("/ws")
	var port_number := port.to_int()
	configured = url.begins_with("ws://127.0.0.1:") and url.ends_with("/ws") \
		and port.is_valid_int() and port_number > 0 and port_number <= 65535 \
		and not token.is_empty() and not token.contains("\r") and not token.contains("\n") \
		and not protocol.is_empty() and not protocol.contains(",") \
		and not protocol.contains("\r") and not protocol.contains("\n")
	connected = false
	reader_ready = false
	_retry_at = 0
	set_process(configured or _child_stdio != null)
	status_changed.emit()
	return OK if configured else ERR_INVALID_PARAMETER


## 推进 WebSocket 握手、接收数据并为故障连接安排重连。
## @keyword-en poll-card-socket, reconnect
## @keyword-cn 轮询读卡连接, 自动重连
func _process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	if _child_stdio != null:
		_poll_child(now)
	if not configured:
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
		_retry_at = now + 1500
		_update_status(false, false)


## 按完整行读取管道消息，保留跨帧收到的 UTF-8 字节。
## @keyword-en poll-reader-pipe, reader-bootstrap
## @keyword-cn 轮询读卡管道, 读卡启动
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
		_fail_child("读卡控件已退出，请重试。")
	elif not configured and now >= _child_deadline:
		_fail_child("读卡控件启动超时，请重试。")


## 从专属管道接收会话凭证、设备状态或启动错误。
## @keyword-en reader-pipe-message, session-bootstrap
## @keyword-cn 读卡管道消息, 会话启动
func _handle_child_line(frame: Variant) -> void:
	if not frame is Dictionary:
		return
	match frame.get("event"):
		"session_ready":
			if not configured:
				var result := configure(str(frame.get("url", "")), str(frame.get("token", "")),
					str(frame.get("protocol", "")))
				if result != OK:
					_fail_child("读卡控件返回的连接参数无效。")
		"reader_status":
			local_status = str(frame.get("status", ""))
			status_changed.emit()
		"session_error":
			_fail_child(str(frame.get("message", "读卡控件启动失败。")))


## 发布控件故障并停用失效连接，允许用户重新启动。
## @keyword-en reader-pipe-error, reader-recovery
## @keyword-cn 读卡控件故障, 恢复读卡
func _fail_child(message: String) -> void:
	_close_child()
	local_status = ""
	local_error = message
	configure("", "", "")


## 关闭子进程管道，通知控件释放串口并退出。
## @keyword-en close-reader-pipe, close-companion
## @keyword-cn 关闭读卡管道, 关闭读卡控件
func _close_child() -> void:
	if _child_stdio != null:
		_child_stdio.store_string("stop\n")
		_child_stdio.close()
		_child_stdio = null
		_child_stderr.close()
		_child_stderr = null
	_child_pid = -1
	_child_buffer.clear()


## 以会话令牌和子协议建立认证连接。
## @keyword-en card-handshake, session-auth
## @keyword-cn 读卡握手, 会话鉴权
func _open_peer(now: int) -> void:
	_peer = WebSocketPeer.new()
	_peer.inbound_buffer_size = 16384
	_peer.supported_protocols = PackedStringArray([_protocol])
	_peer.handshake_headers = PackedStringArray(["Authorization: Bearer " + _token])
	if _peer.connect_to_url(_url) != OK:
		_close_peer()
		_retry_at = now + 1500
		return
	_deadline = now + 5000


## 处理握手、设备状态和卡号帧，将卡号交给游戏逻辑。
## @keyword-en dispatch-card-event, reader-status
## @keyword-cn 分发读卡事件, 设备状态
func _dispatch(frame: Variant, now: int) -> void:
	if not frame is Dictionary:
		return
	match frame.get("event"):
		"ws_ready", "heartbeat":
			if frame.get("protocol") != _protocol:
				return
			if frame.get("event") == "ws_ready" or connected:
				_deadline = now + 15000
				_update_status(true, frame.get("readerReady", false) == true)
		"card_read":
			var uid: Variant = frame.get("uid", frame.get("cardId"))
			if connected and uid is String and not uid.strip_edges().is_empty():
				_deadline = now + 15000
				_update_status(true, true)
				card_read.emit(uid, frame)


## 只在连接或硬件状态变化时通知订阅方。
## @keyword-en emit-reader-status, connection-state
## @keyword-cn 通知设备状态, 连接状态
func _update_status(is_connected: bool, is_ready: bool) -> void:
	if connected == is_connected and reader_ready == is_ready:
		return
	connected = is_connected
	reader_ready = is_ready
	status_changed.emit()


## 关闭当前客户端连接，准备重连或停用。
## @keyword-en close-card-socket, release-connection
## @keyword-cn 关闭读卡连接, 释放连接
func _close_peer() -> void:
	if _peer != null:
		_peer.close()
		_peer = null
