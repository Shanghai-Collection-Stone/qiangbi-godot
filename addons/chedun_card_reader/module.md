# chedun_card_reader 模块

## 模块名称 (Module Name)

chedun_card_reader · Godot 4 读卡插件

## 概述 (Overview)

连接 Windows 游戏启动件提供的本机 RFID 转发服务，通过信号将读卡结果交给任意 Godot 游戏。

## 文件清单 (File List)

- `plugin.cfg` — Godot 插件入口。
- `editor_plugin.gd` — 管理运行期 AutoLoad。
- `card_reader.gd` — 认证、心跳、重连和卡号事件。

## 函数清单 (Function List)

- `editor_plugin._enable_plugin()` — 注册运行期客户端 | keywords: register-card-reader, godot-addon, 注册读卡器, Godot 插件
- `editor_plugin._disable_plugin()` — 注销运行期客户端 | keywords: unregister-card-reader, godot-addon, 注销读卡器, Godot 插件
- `card_reader._ready()` — 从游戏进程环境载入连接参数 | keywords: launcher-environment, reader-client, 启动参数, 读卡客户端
- `card_reader.start_local(executable)` — 游戏直接启动同目录控件并等候会话凭证 | keywords: start-local-reader, embedded-reader, 启动本机读卡, 后台读卡控件
- `card_reader.retry_local()` — 重新查找设备或启动已退出的控件 | keywords: retry-reader, rescan-reader, 重试读卡, 重新查找读卡器
- `card_reader._exit_tree()` — 退出游戏时释放客户端连接和控件 | keywords: stop-local-reader, reader-shutdown, 停止后台读卡, 读卡控件退出
- `card_reader.configure(url, token, protocol)` — 设置本机连接并释放旧会话 | keywords: configure-reader, loopback-websocket, 配置读卡器, 本机连接
- `card_reader._process(_delta)` — 接收数据并在断线后重连 | keywords: poll-card-socket, reconnect, 轮询读卡连接, 自动重连
- `card_reader._poll_child(now)` — 从控件管道读取完整行 | keywords: poll-reader-pipe, reader-bootstrap, 轮询读卡管道, 读卡启动
- `card_reader._handle_child_line(frame)` — 处理控件凭证、状态和错误 | keywords: reader-pipe-message, session-bootstrap, 读卡管道消息, 会话启动
- `card_reader._fail_child(message)` — 报告控件故障并停用失效连接 | keywords: reader-pipe-error, reader-recovery, 读卡控件故障, 恢复读卡
- `card_reader._close_child()` — 通过关闭管道让控件退出 | keywords: close-reader-pipe, close-companion, 关闭读卡管道, 关闭读卡控件
- `card_reader._open_peer(now)` — 发起带令牌和子协议的握手 | keywords: card-handshake, session-auth, 读卡握手, 会话鉴权
- `card_reader._dispatch(frame, now)` — 分发有效的连接状态和卡号 | keywords: dispatch-card-event, reader-status, 分发读卡事件, 设备状态
- `card_reader._update_status(is_connected, is_ready)` — 通知连接或设备状态变化 | keywords: emit-reader-status, connection-state, 通知设备状态, 连接状态
- `card_reader._close_peer()` — 关闭当前连接 | keywords: close-card-socket, release-connection, 关闭读卡连接, 释放连接

## 关键词索引 (Keyword Index)

| 中文 | English |
| --- | --- |
| 注册读卡器 | register-card-reader |
| 注销读卡器 | unregister-card-reader |
| Godot 插件 | godot-addon |
| 启动参数 | launcher-environment |
| 读卡客户端 | reader-client |
| 启动本机读卡 | start-local-reader |
| 后台读卡控件 | embedded-reader |
| 重试读卡 | retry-reader |
| 重新查找读卡器 | rescan-reader |
| 停止后台读卡 | stop-local-reader |
| 读卡控件退出 | reader-shutdown |
| 配置读卡器 | configure-reader |
| 本机连接 | loopback-websocket |
| 轮询读卡连接 | poll-card-socket |
| 自动重连 | reconnect |
| 轮询读卡管道 | poll-reader-pipe |
| 读卡启动 | reader-bootstrap |
| 读卡管道消息 | reader-pipe-message |
| 会话启动 | session-bootstrap |
| 读卡控件故障 | reader-pipe-error |
| 恢复读卡 | reader-recovery |
| 关闭读卡管道 | close-reader-pipe |
| 关闭读卡控件 | close-companion |
| 读卡握手 | card-handshake |
| 会话鉴权 | session-auth |
| 分发读卡事件 | dispatch-card-event |
| 设备状态 | reader-status |
| 通知设备状态 | emit-reader-status |
| 连接状态 | connection-state |
| 关闭读卡连接 | close-card-socket |
| 释放连接 | release-connection |

## 模块功能描述 (Module Description)

将此目录放进游戏的 `addons`，在 Godot 的「项目设置 → 插件」启用「CheDun 读卡器」。Windows 游戏把 `ChedunGameLauncher.exe` 放在游戏旁，启动时调用 `ChedunCardReader.start_local()`。插件会沿用启动件已传入的会话参数，或通过私有管道启动后台控件。开发时也可传入可执行文件绝对路径，或设置 `CHEDUN_CARD_HELPER`。

游戏订阅 `card_read(uid, event)` 接收卡号，监听 `status_changed` 后读 `configured`、`connected`、`reader_ready`、`local_status` 与 `local_error`。UID 保留前导零，设备缺失后可调用 `retry_local()`。控件随游戏退出。
