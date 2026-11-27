# terminal 模块

## 模块名称 (Module Name)

terminal · 游戏终端接口（运维端信息、开局费用、起局、心跳、终局）

## 概述 (Overview)

从本地运维端 `GET http://127.0.0.1:9177/api/info` 取得接口地址 `base_url`、关联游戏 `game_code` 和机器码 `machine_code`，再调用后台 `{base_url}/xcx/api/v1/terminal/...` 的规则查询、开局预检、起局、心跳与终局接口，并把接口失败转成给玩家看的提示。接口约定见仓库根目录 `game-terminal-api.md`。

## 文件清单 (File List)

- `terminal_client.gd` — 终端接口客户端：运维端信息、开局费用、预检、起局、心跳、终局与错误提示。
- `sign_secret.gd` — 终端密钥常量（本机文件，已加入 `.gitignore`，导出时编译进游戏包）；新机器打包前照格式新建。

## 函数清单 (Function List)

- `terminal_client.TerminalClient()` — 游戏终端接口客户端 | keywords: terminal-client, game-terminal-api, 终端客户端, 游戏终端接口
- `signal info_changed` — 运维端信息或开局费用刷新完成（成功、失败都会发） | keywords: terminal-info-changed, start-cost, 终端信息更新, 开局费用
- `terminal_client.refresh()` — 读取运维端信息和本机位游戏规则，算出开局费用并通知界面 | keywords: refresh-terminal, start-cost, 刷新终端信息, 开局费用
- `terminal_client.is_ready()` — 运维端信息是否齐全，可以调用终端接口 | keywords: terminal-ready, ops-info, 终端就绪, 运维端信息
- `terminal_client.precheck(device_id)` — `POST /terminal/run/precheck`，不扣费的资格校验 | keywords: run-precheck, terminal-run, 开局预检, 终端对局
- `terminal_client.start_run(device_id)` — `POST /terminal/run/start`，扣费开局并返回 runId | keywords: run-start, terminal-run, 起局, 终端对局
- `terminal_client.heartbeat(run_id)` — `POST /terminal/run/heartbeat`，防止长局闲置超时 | keywords: run-heartbeat, terminal-run, 心跳续期, 终端对局
- `terminal_client.end_run(run_id, score)` — `POST /terminal/run/end` 上报分数，网络异常最多重试 3 次 | keywords: run-end, report-score, 终局, 上报分数
- `terminal_client.describe(reply)` — 把接口失败（错误码 10002/20001/30001/40002/40003/40008 等）转成玩家提示 | keywords: describe-error, terminal-reply, 错误提示, 接口回复
- `terminal_client.coins_text(value)` — 小丑币数量转文字，整数浮点去掉小数点，缺失为 `?` | keywords: coins-text, terminal-reply, 小丑币文字, 接口回复
- `terminal_client.sum_coins(entries)` — 合计规则、deductions 里小丑币的数量 | keywords: sum-coins, start-cost, 合计小丑币, 开局费用
- `terminal_client._run_call(path, device_id)` — 预检与起局共用的请求体（手环号、游戏编码、机器码） | keywords: run-request, terminal-run, 对局请求, 终端对局
- `terminal_client._api(path)` — 拼出终端接口完整地址 | keywords: api-url, api-prefix, 接口地址, 接口前缀
- `terminal_client._secret()` — 终端密钥：环境变量 `GAME_SIGN_SECRET` → 项目设置 `terminal/sign_secret` → 打包进去的 `sign_secret.gd`，取第一个非空值 | keywords: sign-secret, bundled-secret, 终端密钥, 内置密钥
- `terminal_client._setting(name, fallback)` — 读取字符串项目设置 | keywords: terminal-settings, 终端设置
- `terminal_client._request(method, url, body, signed)` — 发出 JSON 请求并统一成 `{ok, code, message, data}` | keywords: json-request, terminal-reply, 发起请求, 接口回复

## 关键词索引 (Keyword Index)

| 中文 | English |
|---|---|
| 终端客户端 | terminal-client |
| 游戏终端接口 | game-terminal-api |
| 终端信息更新 | terminal-info-changed |
| 开局费用 | start-cost |
| 终端设置 | terminal-settings |
| 运维端信息 | ops-info |
| 终端密钥 | sign-secret |
| 内置密钥 | bundled-secret |
| 游戏编码 | game-code |
| 接口前缀 | api-prefix |
| 网络异常 | network-error |
| 接口回复 | terminal-reply |
| 刷新终端信息 | refresh-terminal |
| 终端就绪 | terminal-ready |
| 开局预检 | run-precheck |
| 终端对局 | terminal-run |
| 起局 | run-start |
| 心跳续期 | run-heartbeat |
| 终局 | run-end |
| 上报分数 | report-score |
| 错误提示 | describe-error |
| 合计小丑币 | sum-coins |
| 小丑币文字 | coins-text |
| 对局请求 | run-request |
| 接口地址 | api-url |
| 发起请求 | json-request |

## 类型导出 (Type Exports)

- `terminal_client.TerminalClient`（class_name）— 游戏终端接口客户端 | keywords: terminal-client, game-terminal-api, 终端客户端, 游戏终端接口
- `terminal_client.SETTING_OPS_URL`（常量）— 项目设置 `terminal/ops_info_url`，本地运维端信息接口 | keywords: terminal-settings, ops-info, 终端设置, 运维端信息
- `terminal_client.SETTING_GAME_CODE`（常量）— 项目设置 `terminal/game_code`，本游戏在后台的游戏编码（默认 `bearwheel`），优先于运维端下发的 `game_code`，留空则跟随运维端 | keywords: terminal-settings, game-code, 终端设置, 游戏编码
- `terminal_client.SETTING_SECRET`（常量）— 项目设置 `terminal/sign_secret`（仓库里留空），终端密钥，环境变量 `GAME_SIGN_SECRET` 优先，都为空时用打包进去的密钥文件 | keywords: terminal-settings, sign-secret, 终端设置, 终端密钥
- `terminal_client.SECRET_SCRIPT`（常量）— 随游戏包编译进去的密钥文件 `res://scripts/terminal/sign_secret.gd` | keywords: sign-secret, bundled-secret, 终端密钥, 内置密钥
- `sign_secret.VALUE`（常量）— 终端密钥本身（本机文件，不进仓库） | keywords: sign-secret, terminal-settings, 终端密钥, 终端设置
- `terminal_client.API_PREFIX`（常量）— 终端接口前缀 `/xcx/api/v1` | keywords: terminal-settings, api-prefix, 终端设置, 接口前缀
- `terminal_client.CODE_NETWORK`（常量）— 网络不通、超时或无法解析时的错误码 -1 | keywords: network-error, terminal-reply, 网络异常, 接口回复

## 模块功能描述 (Module Description)

- **地址与身份**：每次 `refresh()` 重新读取运维端，运维端改了接口地址或开了测试模式（`base_url` 变为代理）都会在下一次刷新生效。游戏编码固定用项目设置 `terminal/game_code`（`bearwheel`，后台名「熊罗斯转盘」），运维端「关联游戏」选什么都不影响；把该设置清空才改为跟随运维端。预检、起局前若信息不全会先刷新一次。
- **开局费用**：`GET /terminal/game/{gameCode}?machineCode=` 返回对本机位生效的 `startRules`，合计启用中的 `coins` 数量作为 `start_cost`；取不到时为 -1，界面显示 `--`，原因在 `error`。
- **鉴权**：所有终端接口带 `X-Sign-Secret`。密钥写在本机的 `sign_secret.gd`（`.gitignore` 忽略，不进仓库），导出时随游戏包编译进去，发出去的游戏不需要额外文件。环境变量 `GAME_SIGN_SECRET` 或项目设置 `terminal/sign_secret` 非空时优先使用。在没有该文件的机器上打包，游戏会因缺密钥被后台拒绝（待机页提示「取不到开局费用：接口密钥缺失或错误」）。
- **回复约定**：以响应体 `code` 判断成败（HTTP 200 也可能是业务失败）；网络失败、超时或无法解析统一为 `code = -1`。终局遇网络异常按 1.5 秒、3 秒间隔重试，业务错误不重试。
- **对外入口**：本模块只发出请求，没有注册任何对外可调用的入口；`info_changed` 只在游戏节点树内连接。
