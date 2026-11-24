# 游戏终端对接文档（起局 / 终局 / 预检 / 用户信息）

给游戏开发同学的对接说明。接口模型与 chedun 的 `/api/terminal` 保持一致（路径、字段、错误码同号同义），已对接过 chedun 的游戏可以直接复用对接代码，差异见文末。

## 一、对接流程

```
游戏启动 ──► GET http://127.0.0.1:9177/api/info   （本地运维端）
              拿到 base_url / machine_code / game_code
玩家刷手环 ─► POST /terminal/user/info              展示头像、昵称、小丑币余额
           ─► POST /terminal/run/precheck           展示本局费用，确认能不能玩（不扣费）
玩家确认  ──► POST /terminal/run/start              扣费、开局，拿到 runId
游戏进行中 ─► POST /terminal/run/heartbeat          每 1~2 分钟一次，防止长局被判超时
游戏结束  ──► POST /terminal/run/end                上报分数，按规则发小丑币
```

- **机器码 `machineCode`**：取 `/api/info` 的 `machine_code`，每次预检 / 起局都带上。后台按机器码区分同一个游戏的不同机位（端点），「指定机位」的起局条件和结束奖励只对带了对应机器码的请求生效；不带机器码时只按「全部机位」的规则算。带机器码调用时，服务端会自动把这台机器登记为该游戏的端点。
- **游戏编码 `gameCode`**：取 `/api/info` 的 `game_code`（运维端里选择的「关联游戏」），不区分大小写。
- **手环号 `deviceId`**：读卡器读到的手环 / 卡 ID，不区分大小写（服务端统一转大写）。

## 二、公共约定

### 地址

运维端 `/api/info` 下发的 `base_url` 是服务域名（线上 `https://py-api.superboxlink.com`），终端接口统一在它后面加 API 前缀 `/xcx/api/v1`：

```
{base_url}/xcx/api/v1/terminal/run/start
→ https://py-api.superboxlink.com/xcx/api/v1/terminal/run/start
```

下文的 `/terminal/...` 路径都省略了 `{base_url}/xcx/api/v1`。开启运维测试模式时 `base_url` 会变成本机代理 `http://127.0.0.1:9878`，拼接方式不变。

### 鉴权

所有 `/terminal/*` 接口都要带终端密钥（找后端要 `GAME_SIGN_SECRET`）：

GAME_SIGN_SECRET:5EhVmg1sWuKQrEQX2ZMvZ9uXDjK7pP
```http
X-Sign-Secret: <GAME_SIGN_SECRET>
Content-Type: application/json
```

不方便加 Header 时可以放 Query：`?secret=<GAME_SIGN_SECRET>`。

### 统一响应

```json
{ "code": 0, "message": "OK", "data": {} }
```

- **以 `code` 判断成败**：`0` 成功，其他为业务失败（HTTP 仍是 200），`data` 可能带补充信息。
- 密钥缺失或错误：HTTP 401，`code=10002`；服务端没配密钥：HTTP 503，`code=10003`；服务端异常：HTTP 500，`code=50000`。
- 时间一律 ISO 8601 UTC，如 `2026-11-09T06:30:00.000Z`。
- 字段为 camelCase。

### 错误码

| code | 常量 | 说明 |
| --- | --- | --- |
| `10001` | `PARAM_INVALID` | 参数缺失或格式错误，`message` 说明具体字段 |
| `10002` | `SIGN_SECRET_INVALID` | 终端密钥缺失或错误 |
| `10003` | `SECRET_NOT_CONFIGURED` | 服务端未配置密钥 |
| `20001` | `USER_NOT_FOUND` | 玩家不存在（绑定时的 userNo / userId 错误，或手环绑定的玩家已不存在） |
| `30001` | `DEVICE_NOT_BOUND` | 手环未绑定或绑定已过期 |
| `30002` | `DEVICE_OCCUPIED` | 手环在有效期内已绑定其他玩家 |
| `40001` | `GAME_NOT_FOUND` | 游戏编码不存在 |
| `40002` | `INSUFFICIENT_COINS` | 小丑币不足，`data` 带所需 / 余额 / 缺口 / 规则明细 |
| `40003` | `ACTIVE_RUN_EXISTS` | 这只手环已有未超时的进行中游戏，`data` 带那一局的 `runId` |
| `40005` | `RUN_NOT_FOUND` | 游戏记录不存在 / 手环没有进行中的游戏 |
| `40006` | `RUN_ALREADY_ENDED` | 游戏记录已结束（重复结算、已超时退场、已被后台中止） |
| `40008` | `GAME_NOT_AVAILABLE` | 游戏不是 `open` 状态（暂停 / 维护 / 关闭） |
| `50000` | `SERVER_ERROR` | 服务端异常 |

### 公共对象

**`user` 玩家信息**

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `userId` | string | 玩家 ID |
| `userNo` | int \| null | 玩家短号（小程序「我的」页显示的 ID） |
| `nickname` | string \| null | 昵称 |
| `avatarUrl` | string \| null | 头像地址（未授权头像的玩家给默认头像，与小程序一致） |
| `phoneTail` | string \| null | 手机号后 4 位，无手机号为 `null` |

**币种 `currency`**：目前只有 `coins`（小丑币，即玩家在小程序里的小丑币余额）。字段按多币种设计，后续加币种不改结构。

## 三、手环绑定

一只手环同一时刻只属于一个玩家，一个玩家可以绑多只手环（各自可同时开一局）。不传失效时间时**只绑当天**（北京时间次日 0 点失效）。后台「游戏管理」页面也能绑定 / 解绑。

### POST /terminal/device/bind

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `deviceId` | string | 是 | 手环号，1-128 位 |
| `userNo` | int | 二选一 | 玩家短号 |
| `userId` | string | 二选一 | 玩家 ID（与 `userNo` 同时传时以 `userId` 为准） |
| `expiresAt` | string | 否 | 失效时间，北京时间 `YYYY-MM-DD HH:MM`；只给日期 `YYYY-MM-DD` 表示该日全天有效；也接受带 `Z` 的 ISO 时间。必须晚于当前时间 |

同一玩家重复绑定 = 续期。手环在有效期内属于别人时返回 `30002`，`data.occupiedBy` 为当前持有人，需先解绑。

```json
{
  "code": 0,
  "message": "OK",
  "data": {
    "deviceId": "73F156FD",
    "user": { "userId": "u-1", "userNo": 10023, "nickname": "游客小陈", "avatarUrl": "https://...", "phoneTail": "1234" },
    "active": true,
    "boundAt": "2026-11-09T06:00:00.000Z",
    "expiresAt": "2026-11-09T16:00:00.000Z",
    "updatedAt": "2026-11-09T06:00:00.000Z"
  }
}
```

关键错误码：`10001`、`20001`、`30002`。

### POST /terminal/device/unbind

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `deviceId` | string | 是 | 手环号 |

幂等，没有绑定记录也返回成功：`{ "deviceId": "73F156FD" }`。

## 四、查看用户信息

### POST /terminal/user/info

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `deviceId` | string | 是 | 已绑定的手环号 |

```json
{
  "code": 0,
  "message": "OK",
  "data": {
    "deviceId": "73F156FD",
    "user": { "userId": "u-1", "userNo": 10023, "nickname": "游客小陈", "avatarUrl": "https://...", "phoneTail": "1234" },
    "balance": 30,
    "expiresAt": "2026-11-09T16:00:00.000Z"
  }
}
```

`balance` 为当前小丑币余额，`expiresAt` 为手环绑定失效时间。关键错误码：`30001`、`20001`。

## 五、查询游戏规则

### GET /terminal/game/{gameCode}?machineCode=

返回对该机位**生效**的起局条件与结束奖励（不带 `machineCode` 只返回「全部机位」规则），游戏可以据此在待机画面展示「每局 N 小丑币、每 M 分奖励 K 小丑币」。

```json
{
  "code": 0,
  "message": "OK",
  "data": {
    "id": "game-id",
    "code": "horse-race",
    "name": "赛马",
    "description": "",
    "status": "open",
    "machineCode": "6F2A-91C4-0B7E-55D1-A3C8",
    "runTimeoutMinutes": 0,
    "effectiveRunTimeoutMinutes": 5,
    "startRules": [
      { "ruleId": "r1", "title": "入场费", "description": "", "currency": "coins", "amount": 10,
        "enabled": true, "sortOrder": 0, "scope": "all", "machineCodes": [] }
    ],
    "settlementRules": [
      { "ruleId": "r2", "title": "得分兑币", "description": "", "currency": "coins", "amount": 1, "score": 10,
        "enabled": true, "sortOrder": 0, "scope": "all", "machineCodes": [] }
    ],
    "createdAt": "2026-11-09T06:00:00.000Z",
    "updatedAt": "2026-11-09T06:00:00.000Z"
  }
}
```

`effectiveRunTimeoutMinutes` 为实际生效的闲置超时分钟数（游戏未单独配置时取全局默认 5 分钟）。

## 六、开局预检

### POST /terminal/run/precheck

与正式起局走**同一套资格校验**，但不创建游戏记录、不扣费。

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `deviceId` | string | 是 | 手环号 |
| `gameCode` | string | 是 | 游戏编码 |
| `machineCode` | string | 建议 | 本机机器码，决定「指定机位」规则是否生效 |

校验顺序：手环有效 → 玩家存在 → 游戏存在且 `open` → 这只手环没有未超时的进行中游戏 → 余额够付本机位的起局条件。

**可以开局**

```json
{
  "code": 0,
  "message": "OK",
  "data": {
    "user": { "userId": "u-1", "userNo": 10023, "nickname": "游客小陈", "avatarUrl": "https://...", "phoneTail": "1234" },
    "game": { "id": "game-id", "code": "horse-race", "name": "赛马", "status": "open" },
    "machineCode": "6F2A-91C4-0B7E-55D1-A3C8",
    "canStart": true,
    "deductions": [ { "currency": "coins", "amount": 15, "ruleIds": ["r1", "r3"] } ],
    "balance": 30,
    "conditions": [
      { "ruleId": "r1", "title": "入场费", "description": "", "currency": "coins", "amount": 10 },
      { "ruleId": "r3", "title": "VIP 机位加价", "description": "", "currency": "coins", "amount": 5 }
    ]
  }
}
```

| 字段 | 说明 |
| --- | --- |
| `canStart` | 预检成功时固定为 `true`；不能开局时直接返回错误码，不会返回 `false` |
| `deductions` | 正式起局时预计扣费，同币种多条规则累加成一条，`ruleIds` 为参与累加的规则 |
| `balance` | 扣费前余额 |
| `conditions` | 对本机位生效的全部起局条件明细（按 `sortOrder`） |

**不能开局**：返回与正式起局相同的错误码，终端可复用同一套错误处理。余额不足示例：

```json
{
  "code": 40002,
  "message": "开局需 15 小丑币,当前 3,余额不足,充值后才能开始",
  "data": {
    "gameCode": "horse-race",
    "required": { "coins": 15 },
    "balance": { "coins": 3 },
    "shortage": { "coins": 12 },
    "conditions": [
      { "ruleId": "r1", "title": "入场费", "description": "", "currency": "coins", "amount": 10 },
      { "ruleId": "r3", "title": "VIP 机位加价", "description": "", "currency": "coins", "amount": 5 }
    ]
  }
}
```

注意：

- 预检只代表请求那一刻的状态，不锁余额、不占手环；正式起局会再校验一次，以起局结果为准。
- 已闲置超时的进行中游戏不挡预检（正式起局时才会把它退场）。
- 预检会顺手登记 / 刷新端点的最近在线时间，除此之外没有任何写入。

关键错误码：`10001`、`20001`、`30001`、`40001`、`40002`、`40003`、`40008`。

## 七、起局

### POST /terminal/run/start

参数同预检。成功后扣除 `deductions` 并创建一条进行中（`active`）的游戏记录。

```json
{
  "code": 0,
  "message": "OK",
  "data": {
    "runId": "9c1e0f6a2b5d4e7f8a9b0c1d2e3f4a5b",
    "user": { "userId": "u-1", "userNo": 10023, "nickname": "游客小陈", "avatarUrl": "https://...", "phoneTail": "1234" },
    "game": { "id": "game-id", "code": "horse-race", "name": "赛马", "status": "open" },
    "machineCode": "6F2A-91C4-0B7E-55D1-A3C8",
    "deductions": [ { "currency": "coins", "amount": 15, "ruleIds": ["r1", "r3"] } ],
    "balance": 15,
    "startedAt": "2026-11-09T06:30:00.000Z",
    "expiresAt": "2026-11-09T06:35:00.000Z"
  }
}
```

- `balance` 为扣费后的余额；扣费流水会出现在玩家小程序的「小丑币明细」里（「游戏开局：赛马」）。
- `expiresAt` 为按当前活动时间推算的超时时刻，心跳 / 结算会顺延。
- **一只手环同一时刻只能有一局**：已有未超时的进行中游戏时返回 `40003`，`data` 带那一局：`{ runId, gameCode, machineCode, startedAt }`。上一局闲置超时后，再次起局会自动把它判为超时（**不退币**）并正常开新局。
- 起局的那一刻余额被别处花掉导致扣费失败时，同样返回 `40002`，不会留下进行中的记录。

关键错误码：同预检。

## 八、心跳续期

### POST /terminal/run/heartbeat

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `runId` | string | 二选一 | 起局返回的 runId（推荐） |
| `deviceId` | string | 二选一 | 手环号，定位这只手环当前的进行中游戏 |

```json
{ "code": 0, "message": "OK",
  "data": { "runId": "...", "status": "active", "lastActivityAt": "2026-11-09T06:32:00.000Z", "expiresAt": "2026-11-09T06:37:00.000Z" } }
```

**超时规则**：进行中的游戏距最近一次活动（起局 / 心跳）超过超时分钟数（默认 5 分钟，后台可按游戏调整），在「同手环再次起局」或「查询状态」时会被判为 `timeout`，之后就**不能再结算**（返回 `40006`）。单局可能超过超时时间的游戏，请每 1~2 分钟调一次心跳。

关键错误码：`40005`、`40006`。

## 九、终局

### POST /terminal/run/end

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `deviceId` | string | 二选一 | 手环号，结算这只手环当前的进行中游戏 |
| `runId` | string | 二选一 | 指定结算某一局（同时传 `deviceId` 时两者必须对应） |
| `score` | int | 是 | 本局分数，可正可负 |

```json
{
  "code": 0,
  "message": "OK",
  "data": {
    "runId": "9c1e0f6a2b5d4e7f8a9b0c1d2e3f4a5b",
    "user": { "userId": "u-1", "userNo": 10023, "nickname": "游客小陈", "avatarUrl": "https://...", "phoneTail": "1234" },
    "gameCode": "horse-race",
    "machineCode": "6F2A-91C4-0B7E-55D1-A3C8",
    "score": 95,
    "grants": [
      { "ruleId": "r2", "title": "得分兑币", "currency": "coins", "per": 10, "units": 9, "amount": 9 }
    ],
    "balance": 24,
    "endedAt": "2026-11-09T06:34:00.000Z"
  }
}
```

**结算规则**：按**起局时那台机位**生效的结束奖励逐条计算，单条发放 = `floor(本局分数 / per) × 每档数量`，多条按币种累加；分数不足一档、0 分或负分时该条不发，全部不命中时 `grants` 为 `[]`。

| `grants[]` 字段 | 说明 |
| --- | --- |
| `ruleId` / `title` | 命中的奖励规则，`title` 可直接展示「得到了什么」 |
| `per` | 每多少分一档（规则里的 `score`） |
| `units` | 命中档数 `floor(分数 / per)` |
| `amount` | 实际发放数量 = `units × 每档数量` |

例：规则「每 10 分换 1 小丑币」，本局 95 分 → `units=9`，发 9 小丑币。

`balance` 为发奖后的余额；奖励流水在小程序显示为「游戏奖励：赛马」。同一局只能结算一次，重复调用返回 `40006`。

关键错误码：`10001`、`40005`、`40006`。

## 十、查询记录状态

### GET /terminal/run/{runId}/status

```json
{
  "code": 0,
  "message": "OK",
  "data": {
    "runId": "...", "status": "active", "gameId": "game-id", "gameCode": "horse-race", "gameName": "赛马",
    "deviceId": "73F156FD", "machineCode": "6F2A-91C4-0B7E-55D1-A3C8", "userId": "u-1",
    "score": null, "deductions": [ { "currency": "coins", "amount": 15, "ruleIds": ["r1", "r3"] } ], "grants": [],
    "refunded": false,
    "startedAt": "2026-11-09T06:30:00.000Z", "lastActivityAt": "2026-11-09T06:30:00.000Z", "endedAt": null,
    "endReason": null, "expiresAt": "2026-11-09T06:35:00.000Z",
    "expired": false, "canPlay": false
  }
}
```

查询时如果这局已闲置超时，会当场判为 `timeout` 并按新状态返回。

| 场景 | `status` | `expired` | `canPlay` |
| --- | --- | --- | --- |
| 进行中且未超时 | `active` | `false` | `false` |
| 闲置超时被退场 | `timeout` | `true` | `true` |
| 正常结算 | `finished` | `false` | `true` |
| 后台中止 / 起局扣费失败 | `aborted` | `false` | `true` |

`endReason`：`normal` 正常结算、`timeout` 超时、`admin-abort` 后台中止、`insufficient-coins` 起局扣费失败。

## 十一、运维接口规范：GET /devops/games

本地运维端选择「关联游戏」用的**公开**接口（不需要密钥）。约定：**任何要接入本地运维端的后端，都必须在 base_url 下提供 `GET {base_url}/devops/games`**，运维端用它列出可绑定的游戏，选中后把 `game_code` 随 `/api/info` 下发给游戏端。

注意这个接口**直接挂在 base_url 下**（不加 `/xcx/api/v1`）：`https://py-api.superboxlink.com/devops/games`。本服务在 API 前缀下也挂了一份（`/xcx/api/v1/devops/games`），内容相同。

```json
{
  "code": 0,
  "message": "OK",
  "data": {
    "items": [
      { "code": "horse-race", "name": "赛马", "status": "open", "description": "" }
    ],
    "total": 1,
    "serverTime": "2026-11-09T06:30:00.000Z"
  }
}
```

- 只列出没关闭（`status != closed`）的游戏，不含规则等内部配置。
- 其他后端实现时至少要返回 `data.items[].code` 与 `data.items[].name`，`code=0` 表示成功。

## 十二、与 chedun terminal 的差异

| 项 | chedun | super-party |
| --- | --- | --- |
| 路径前缀 | `/api/terminal` | `/xcx/api/v1/terminal` |
| 币种 | `coins` / `points` / `gold` | 目前只有 `coins`（小丑币），余额字段只有 `balance` |
| 绑定玩家 | `userId`（int） | `userNo`（短号）或 `userId`（字符串） |
| 机位 | 无 | 预检 / 起局带 `machineCode`，规则可按机位生效 |
| 心跳 | 无独立接口（终端加减币时刷新） | `POST /terminal/run/heartbeat` |
| 结束 | 只按 `deviceId` | `deviceId` 或 `runId` |
| 畅玩 / 连续游玩上限 / 剧本联动 | 有 | 暂无 |
| Socket 事件 | `started` / `ended` 等 | 暂无（后续做 WS 双向指令时补） |

## 十三、服务端配置（运维）

| 环境变量 | 说明 |
| --- | --- |
| `GAME_SIGN_SECRET` | 终端密钥，游戏端请求头 `X-Sign-Secret` 必须与之一致；未配置时终端接口返回 503 |
| `GAME_ADMIN_TOKEN` | 游戏管理密钥（独立于 `INTERNAL_API_TOKEN`），见 `game-admin-api.md` |
| `GAME_RUN_TIMEOUT_MINUTES` | 全局闲置超时分钟数，默认 5；游戏可单独覆盖 |

线上反向代理已经把根路径转发给本服务（2026-11-09 实测 `https://py-api.superboxlink.com/devops/games` 返回的是本服务的 404），部署后运维接口即可用，无需改 Nginx。
