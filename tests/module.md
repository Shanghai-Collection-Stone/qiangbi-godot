# tests 模块

## 模块名称 (Module Name)

tests · 规则与真实场景验证

## 概述 (Overview)

验证轮盘规则及完整对局流程。

## 文件清单 (File List)

- `run_tests.gd` — 无头规则与 AI 测试，包括空响消耗拳套升级卡。
- `ui_autoplay.gd` — 自动推进真实游戏场景，覆盖多局和道具使用。

## 函数清单 (Function List)

- `run_tests._init()` — 运行规则用例并报告结果 | keywords: init, run-tests, 运行规则用例并报告结果, 自动测试
- `run_tests.check(cond, msg)` — 记录断言结果和失败消息 | keywords: check, run-tests, 记录断言结果和失败消息, 自动测试
- `run_tests.make_state(shells, round_index)` — 构造一局，枪里装好指定的子弹 | keywords: make-state, run-tests, 创建固定弹序的规则状态, 自动测试
- `run_tests.test_load_shells()` — 覆盖装弹范围、公开计数、道具数和先手 | keywords: test-load-shells, run-tests, 覆盖装弹范围、公开计数、道具数和先手, 自动测试
- `run_tests.test_blank_on_self_keeps_turn()` — 验证玩家对自己空响时继续操作 | keywords: test-blank-on-self-keeps-turn, run-tests, 验证玩家对自己空响时继续操作, 自动测试
- `run_tests.test_live_on_opponent_passes_turn()` — 验证出拳后交出回合并结算扣心 | keywords: test-live-on-opponent-passes-turn, run-tests, 验证出拳后交出回合并结算扣心, 自动测试
- `run_tests.test_boost_doubles_damage_once()` — 验证升级卡加倍一次且空响也会消耗 | keywords: test-boost-doubles-damage-once, run-tests, 验证升级卡加倍一次且空响也会消耗, 自动测试
- `run_tests.test_handcuffs_skip_one_turn()` — 验证手铐跳过一次回合 | keywords: test-handcuffs-skip-one-turn, run-tests, 验证手铐跳过一次回合, 自动测试
- `run_tests.test_beer_ejects_and_updates_tally()` — 验证退弹更新公开计数 | keywords: test-beer-ejects-and-updates-tally, run-tests, 验证退弹更新公开计数, 自动测试
- `run_tests.test_magnifier_and_probability()` — 验证放大镜与已知弹型概率 | keywords: test-magnifier-and-probability, run-tests, 验证放大镜与已知弹型概率, 自动测试
- `run_tests.test_phone_reveals_future_shell()` — 验证电话揭示未来的弹型 | keywords: test-phone-reveals-future-shell, run-tests, 验证电话揭示未来的弹型, 自动测试
- `run_tests.test_inverter_flips_current()` — 验证反转器作用于当前弹型 | keywords: test-inverter-flips-current, run-tests, 验证反转器作用于当前弹型, 自动测试
- `run_tests.test_inverter_flips_probability()` — 对手用了反转器（结果看不到），当前这一发的实弹概率要翻成 1 - p | keywords: test-inverter-flips-probability, run-tests, 验证反转器更新公开信息下的概率, 自动测试
- `run_tests.test_ai_avoids_bad_self_shots()` — 庄家不会在不划算的时候打自己 | keywords: test-ai-avoids-bad-self-shots, run-tests, 验证庄家只在适合的概率下对自己开枪, 自动测试
- `run_tests.test_round_ends_at_zero_hp()` — 验证生命归零结束本局 | keywords: test-round-ends-at-zero-hp, run-tests, 验证生命归零结束本局, 自动测试
- `run_tests.test_score_from_hp_kept()` — 验证得分按每局赢下时剩余心数占三局心数上限的比例计算，没打到的局记 0 | keywords: test-score-from-hp-kept, run-tests, 验证按剩余心数计分, 自动测试
- `run_tests.test_item_block_reasons()` — 验证阻止道具使用的提示 | keywords: test-item-block-reasons, run-tests, 验证阻止道具使用的提示, 自动测试
- `run_tests.test_ai_self_play()` — 双方都用 AI 打完整局，确保不会卡死、不会出错 | keywords: test-ai-self-play, run-tests, 让 AI 多轮对战以检查规则能够收束, 自动测试
- `ui_autoplay._initialize()` — 加载真实场景并设置自动测试倍率 | keywords: initialize, ui-autoplay, 加载真实场景并设置自动测试倍率, 自动测试
- `ui_autoplay._process(delta)` — 按刷卡会话阶段推进：待机页刷测试卡、跳过教学、对局交给 AI、结算后回待机页并检查结束条件 | keywords: process, ui-autoplay, 自动提交动作并检查对局达到结束条件, 自动测试
- `ui_autoplay._screenshot()` — 按用户指定目录保存可选的对局画面 | keywords: screenshot, ui-autoplay, 按用户指定目录保存可选的对局画面, 自动测试

## 关键词索引 (Keyword Index)

| 中文 | English |
|---|---|
| 规则中玩家的角色编号 | p |
| 自动测试 | run-tests |
| 规则中庄家的角色编号 | d |
| 运行规则用例并报告结果 | init |
| 记录断言结果和失败消息 | check |
| 创建固定弹序的规则状态 | make-state |
| 覆盖装弹范围、公开计数、道具数和先手 | test-load-shells |
| 验证玩家对自己空响时继续操作 | test-blank-on-self-keeps-turn |
| 验证出拳后交出回合并结算扣心 | test-live-on-opponent-passes-turn |
| 验证升级卡加倍一次且空响也会消耗 | test-boost-doubles-damage-once |
| 验证手铐跳过一次回合 | test-handcuffs-skip-one-turn |
| 验证退弹更新公开计数 | test-beer-ejects-and-updates-tally |
| 验证放大镜与已知弹型概率 | test-magnifier-and-probability |
| 验证电话揭示未来的弹型 | test-phone-reveals-future-shell |
| 验证反转器作用于当前弹型 | test-inverter-flips-current |
| 验证反转器更新公开信息下的概率 | test-inverter-flips-probability |
| 验证庄家只在适合的概率下对自己开枪 | test-ai-avoids-bad-self-shots |
| 验证生命归零结束本局 | test-round-ends-at-zero-hp |
| 验证按剩余心数计分 | test-score-from-hp-kept |
| 验证阻止道具使用的提示 | test-item-block-reasons |
| 让 AI 多轮对战以检查规则能够收束 | test-ai-self-play |
| 完整自动对局的最低盘数 | min-games |
| 自动测试 | ui-autoplay |
| 等待道具出现时的最高盘数 | max-games |
| 自动对局的总超时时间 | timeout-msec |
| 加载真实场景并设置自动测试倍率 | initialize |
| 自动提交动作并检查对局达到结束条件 | process |
| 按用户指定目录保存可选的对局画面 | screenshot |

## 类型导出 (Type Exports)

- `run_tests.P`（常量）— 规则中玩家的角色编号 | keywords: p, run-tests, 规则中玩家的角色编号, 自动测试
- `run_tests.D`（常量）— 规则中庄家的角色编号 | keywords: d, run-tests, 规则中庄家的角色编号, 自动测试
- `ui_autoplay.MIN_GAMES`（常量）— 完整自动对局的最低盘数 | keywords: min-games, ui-autoplay, 完整自动对局的最低盘数, 自动测试
- `ui_autoplay.MAX_GAMES`（常量）— 等待道具出现时的最高盘数 | keywords: max-games, ui-autoplay, 等待道具出现时的最高盘数, 自动测试
- `ui_autoplay.TIMEOUT_MSEC`（常量）— 自动对局的总超时时间 | keywords: timeout-msec, ui-autoplay, 自动对局的总超时时间, 自动测试

## 模块功能描述 (Module Description)

规则使用 `godot --headless --path . -s tests/run_tests.gd`。场景使用 `godot --path . -s tests/ui_autoplay.gd`，每盘用测试构建的键盘测试卡入场（不连后台、不扣费）并跳过教学。
