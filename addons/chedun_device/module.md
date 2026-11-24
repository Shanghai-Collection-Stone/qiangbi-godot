# 模块名称 (Module Name)

chedun_device · Godot 4 外设插件（读卡器 + 热敏打印机）

# 概述 (Overview)

任意 Godot 4 游戏复制本目录到 `addons/chedun_device` 并启用插件，即可通过 AutoLoad「ChedunDevice」接收读卡事件、查看设备状态、打印小票。串口、设备识别与 ESC/POS 排版全部由同目录的 `ChedunGameLauncher.exe` 完成，游戏只收发 JSON。本目录是标准版本，各游戏里的副本以此为准同步。

# 文件清单 (File List)

- `plugin.cfg` — Godot 插件入口。
- `editor_plugin.gd` — 注册 AutoLoad 与项目设置项。
- `device.gd` — 拉起设备控件、本机会话鉴权、断线重连、读卡事件、设备状态和小票打印。

# 函数清单 (Function List)

signal card_read(uid, event) — 读到卡时转交保留前导零的 UID 与完整事件 | keywords: card-read-event, 读卡事件
signal status_changed(device, status) — 读卡器或打印机状态变化 | keywords: device-status, 设备状态
signal print_finished(job_id, ok, error) — 一张小票的打印结果 | keywords: print-result, 打印回执
SETTING_DEVICES — 项目设置 `chedun_device/devices`，位标志 1 读卡器、2 打印机 | keywords: device-settings, 设备设置
SETTING_AUTO_START — 项目设置 `chedun_device/auto_start`，启动后自动拉起控件 | keywords: device-settings, 设备设置
SETTING_HELPER — 项目设置 `chedun_device/helper_path`，设备控件路径 | keywords: device-settings, 设备设置
SETTING_READER_ALIAS — 项目设置 `chedun_device/reader_alias`，读卡口在运维端 COM 映射里的别名，默认 `card_read`，留空改为自动查找 | keywords: device-settings, ops-reader-port, 设备设置, 运维读卡口
SETTING_OPS_URL — 项目设置 `chedun_device/ops_info_url`，本地运维端信息接口，默认 `http://127.0.0.1:9177/api/info` | keywords: device-settings, ops-reader-port, 设备设置, 运维读卡口
SETTING_PRINTER_PORT — 项目设置 `chedun_device/printer_port`，打印机 COM 口 | keywords: device-settings, printer-settings, 设备设置, 打印机设置
SETTING_PRINTER_KEYWORD — 项目设置 `chedun_device/printer_keyword`，打印机设备标识关键字 | keywords: device-settings, printer-settings, 设备设置, 打印机设置
SETTING_PRINTER_BAUD — 项目设置 `chedun_device/printer_baud`，打印机波特率 | keywords: device-settings, printer-settings, 设备设置, 打印机设置
SETTING_PRINTER_COLUMNS — 项目设置 `chedun_device/printer_columns`，纸宽字符数 | keywords: device-settings, printer-settings, 设备设置, 打印机设置
DEVICE_READER — 读卡器设备位标志 | keywords: device-settings, 设备设置
DEVICE_PRINTER — 打印机设备位标志 | keywords: device-settings, 设备设置
device._ready() — 读取项目设置，沿用启动件会话或延后一帧自动启动控件 | keywords: device-client, launcher-environment, 设备客户端, 启动参数
device.start(device_list) — 拉起设备控件并等待会话凭证 | keywords: start-device-helper, embedded-reader, 启动设备控件, 后台设备服务
device._launch_helper() — 拉起设备控件进程并读取管道，读卡口来自运维端时一并传入 | keywords: start-device-helper, ops-reader-port, 启动设备控件, 运维读卡口
device.retry() — 控件已退出时重新拉起；读卡口来自运维端时重新查询，口变了换口重启，否则在原口重新确认 | keywords: retry-device, rescan-reader, 重试设备, 重新查找读卡器
device._rescan_reader() — 让运行中的控件重新查找或确认读卡器 | keywords: rescan-reader, retry-device, 重新查找读卡器, 重试设备
device._uses_ops_port() — 读卡器是否按运维端 COM 映射取口 | keywords: ops-reader-port, device-settings, 运维读卡口, 设备设置
device._reader_alias() — 项目设置里的读卡口别名 | keywords: ops-reader-port, device-settings, 运维读卡口, 设备设置
device._fetch_ops_port() — 向本地运维端查询读卡口别名对应的 COM 口与波特率 | keywords: fetch-ops-port, ops-reader-port, 查询运维读卡口, 运维读卡口
device._on_ops_port(result, code, _headers, body) — 解析 `/api/info` 的 com 映射，启动或换口重启控件，失败时报告原因 | keywords: ops-port-result, ops-reader-port, 运维读卡口结果, 运维读卡口
device.is_ready(device) — 判断设备当前是否可用 | keywords: device-status, 设备状态
device.print_ticket(lines) — 提交一张小票并返回任务号 | keywords: print-ticket, print-command, 打印小票, 打印指令
device.image_line(texture, width, align, dither) — 把贴图转成小票图片行（PNG base64） | keywords: print-image, print-ticket, 小票图片, 打印小票
device._exit_tree() — 退出时释放连接并关闭控件管道 | keywords: stop-device-helper, device-shutdown, 停止设备控件, 设备退出
device._process(_delta) — 推进管道、握手与收包，处理重连和打印超时 | keywords: poll-device-socket, reconnect, 轮询设备连接, 自动重连
device._configure(url, token, protocol) — 校验并设置本机连接参数 | keywords: configure-device, loopback-websocket, 配置设备连接, 本机连接
device._poll_child(now) — 按完整行读取控件管道消息 | keywords: poll-device-pipe, session-bootstrap, 轮询设备管道, 会话启动
device._handle_child_line(frame) — 处理会话凭证、读卡器状态和启动错误 | keywords: device-pipe-message, session-bootstrap, 设备管道消息, 会话启动
device._dispatch(frame, now) — 处理握手、心跳、卡号、打印机状态与打印回执 | keywords: dispatch-device-event, print-result, 分发设备事件, 打印回执
device._open_peer(now) — 发起带会话令牌和子协议的本机握手 | keywords: device-handshake, session-auth, 设备握手, 会话鉴权
device._on_disconnected(message) — 断线时标记离线并让等待中的打印任务失败 | keywords: device-disconnect, print-result, 设备断线, 打印回执
device._expire_jobs(now) — 让超时未回执的打印任务失败 | keywords: print-timeout, print-result, 打印超时, 打印回执
device._set_status(device, status, message) — 更新启用设备的状态并在变化时通知 | keywords: emit-device-status, device-status, 通知设备状态, 设备状态
device._fail_child(message) — 报告控件故障并停用连接 | keywords: device-pipe-error, device-recovery, 设备控件故障, 恢复设备
device._fail_all(message) — 把所有启用的设备标为故障 | keywords: device-pipe-error, device-status, 设备控件故障, 设备状态
device._close_child() — 关闭控件管道让控件释放串口 | keywords: close-device-pipe, close-companion, 关闭设备管道, 关闭设备控件
device._close_peer() — 关闭当前 WebSocket 连接 | keywords: close-device-socket, release-connection, 关闭设备连接, 释放连接
device._devices_from_settings() — 从项目设置读取启用的设备名 | keywords: device-settings, 设备设置
device._find_helper() — 按项目设置、环境变量、游戏目录及编辑器运行时的项目根目录查找设备控件 | keywords: find-device-helper, 查找设备控件
device._helper_args() — 生成控件命令行、运维端指定的读卡口与打印机参数 | keywords: start-device-helper, printer-settings, 启动设备控件, 打印机设置
editor_plugin._enter_tree() — 在项目设置里登记设备选项 | keywords: device-settings, godot-addon, 设备设置, Godot 插件
editor_plugin._enable_plugin() — 注册 AutoLoad「ChedunDevice」 | keywords: register-device-client, godot-addon, 注册设备客户端, Godot 插件
editor_plugin._disable_plugin() — 注销 AutoLoad | keywords: unregister-device-client, godot-addon, 注销设备客户端, Godot 插件
editor_plugin._add_setting(name, default, type, hint, hint_string) — 登记一项项目设置及其编辑器提示 | keywords: device-settings, 设备设置

# 关键词索引 (Keyword Index)

| 中文 | English |
| --- | --- |
| 读卡事件 | card-read-event |
| 设备状态 | device-status |
| 打印回执 | print-result |
| 设备设置 | device-settings |
| 打印机设置 | printer-settings |
| 设备客户端 | device-client |
| 启动参数 | launcher-environment |
| 启动设备控件 | start-device-helper |
| 后台设备服务 | embedded-reader |
| 重试设备 | retry-device |
| 重新查找读卡器 | rescan-reader |
| 打印小票 | print-ticket |
| 打印指令 | print-command |
| 小票图片 | print-image |
| 停止设备控件 | stop-device-helper |
| 设备退出 | device-shutdown |
| 轮询设备连接 | poll-device-socket |
| 自动重连 | reconnect |
| 配置设备连接 | configure-device |
| 本机连接 | loopback-websocket |
| 轮询设备管道 | poll-device-pipe |
| 会话启动 | session-bootstrap |
| 设备管道消息 | device-pipe-message |
| 分发设备事件 | dispatch-device-event |
| 设备握手 | device-handshake |
| 会话鉴权 | session-auth |
| 设备断线 | device-disconnect |
| 打印超时 | print-timeout |
| 通知设备状态 | emit-device-status |
| 设备控件故障 | device-pipe-error |
| 恢复设备 | device-recovery |
| 关闭设备管道 | close-device-pipe |
| 关闭设备控件 | close-companion |
| 关闭设备连接 | close-device-socket |
| 释放连接 | release-connection |
| 查找设备控件 | find-device-helper |
| Godot 插件 | godot-addon |
| 注册设备客户端 | register-device-client |
| 注销设备客户端 | unregister-device-client |
| 运维读卡口 | ops-reader-port |
| 查询运维读卡口 | fetch-ops-port |
| 运维读卡口结果 | ops-port-result |

# 模块功能描述 (Module Function Description)

接入三步：复制本目录到游戏的 `addons/chedun_device`；在「项目设置 → 插件」启用「CheDun 外设」；在「项目设置 → Chedun Device」勾选 `devices`（读卡器、打印机，可多选）。发布时把 `chedun-device-server.exe` 改名为 `ChedunGameLauncher.exe` 放在游戏 exe 旁。游戏启动后插件延后一帧自动拉起控件（`auto_start` 可关闭后自行调用 `start()`），控件随游戏退出释放串口。在 Godot 编辑器里按 F5 运行时，"游戏 exe"是编辑器本身，插件改到项目根目录（与 project.godot 同层）找 `ChedunGameLauncher.exe`，记得把它加进 .gitignore；也可用 `helper_path` 或环境变量 `CHEDUN_DEVICE_HELPER` 指定绝对路径；找不到控件时设备状态为 `error` 并在 `reader_error` / `printer_error` 说明原因，游戏照常运行。

读卡口默认从本地运维端取：插件先请求 `chedun_device/ops_info_url`（默认 `http://127.0.0.1:9177/api/info`），在 `data.com` 里按别名 `chedun_device/reader_alias`（默认 `card_read`，不区分大小写）找到 `port` 与 `baud_rate`，再以 `--reader-port`/`--reader-baud` 拉起控件，控件只在这个口上确认读卡器、不逐口探测；取得的口在 `reader_port`。运维端连不上、没有该别名、没填 COM 口或该口 `online=false` 时，读卡器状态为 `error` 并在 `reader_error` 说明原因，控件不启动；`retry()` 会重新查询，口变了就换口重启。别名留空则回到控件逐个 COM 口自动查找的旧行为。

状态统一为 `offline`、`searching`、`ready`、`error` 四种，读 `reader_status`、`printer_status`，或用 `is_ready("printer")`；变化时发 `status_changed(device, status)`，说明文字在 `reader_error`、`printer_error`（如"打印机缺纸"）。读卡器未就绪可调用 `retry()`。刷卡发 `card_read(uid, event)`。

打印调用 `var id := ChedunDevice.print_ticket(lines)`，`lines` 每项一个字典：`{"text": "恭喜中奖", "align": "center", "size": 2, "bold": true}`（`align` 为 left/center/right，`size` 1~8，另有 `underline`）、`{"hr": true}` 或 `{"hr": "="}` 分隔线、`{"feed": 3}` 走纸、`{"qr": "内容", "qr_size": 6}` 二维码、`{"cut": true}` 切纸、`{"raw": "1B40"}` 原始指令；图片用 `ChedunDevice.image_line(texture, 宽度点数)` 生成（PNG、SVG 贴图均可，热敏纸只打黑白，线稿最清晰，照片传 `dither = true`）。任意一行可加 `"gap": 点数` 在其后额外留白（8 点约 1mm），两行倍高大字之间建议留 12~16 点。中文由控件按 GBK 编码，游戏无需处理。结果总是通过 `print_finished(id, ok, error)` 回来：未启用打印机、未连接、格式错误、队列满、缺纸、写入失败、断线或 60 秒无回执都会以 `ok = false` 带原因返回，不会静默丢失。小票末尾建议加 `{"feed": 4}` 方便撕纸。图片数据量远大于文字：9600 波特率下 200×190 点的图约 7KB、需 7 秒左右，打印机支持的话把波特率调到 115200 可快十余倍。

由 `ChedunGameLauncher.exe`（`chedun-launcher.json` 配置 `devices` 与 `printer`）启动的游戏会从环境变量取得会话，此时以启动件声明的设备为准（`ws_ready` 帧携带 `devices`）。控件与游戏只经本机随机端口和一次性令牌通信，协议名与令牌不符的连接会被拒绝。打印协议帧为 `printer.print`、`printer.result`、`printer.statusChanged`；Godot 信号名受 GDScript 标识符限制不能含点号，沿用 `card_read` 等下划线命名。
