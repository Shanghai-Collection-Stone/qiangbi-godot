# scripts 模块

## 模块名称 (Module Name)

scripts · 游戏逻辑与 3D 场景

## 概述 (Overview)

暖色书房里的三局拳套轮盘。规则、庄家决策、玩家界面、模型动画以及声音各自独立，模型和贴图来自 art 模块。

## 文件清单 (File List)

- `game_state.gd` — 子弹、回合、生命和道具纯规则，包括升级卡加倍与空响消耗。
- `dealer_ai.gd` — 根据公开子弹信息和自身所知道具结果选择行动。
- `items.gd` — 道具标识、名称与说明。
- `main.gd` — 刷卡会话（预检、教学选择、起局、心跳、终局）、终端按键、三局流程、桌游界面、选目标、装弹、出拳或空响的演出调度。
- `card_gate.gd` — 待机动画或静图、后台开局费用、刷卡提示和测试卡入场。
- `item_popup.gd` — 道具说明弹窗：旋转的道具模型、名称说明和按键提示。
- `table_tutorial.gd` — 开枪与博弈、八件道具一次摆上桌的自由试用练习、台配语音和字幕。
- `table_scene.gd` — 书房灯光、桌面枪槽、内嵌拳套枪、浣熊布置与动作（含偷笑）、道具摆放、点击拾取和镜头效果。
- `props.gd` — 模型、环境像素材质、平滑道具材质、浣熊庄家的贴图材质、贴图和星星资源。
- `crt_panel.gd` — 米白计分板，显示生命、剩余子弹、升级卡和回合时间。
- `sfx.gd` — 弹簧、空响、拳套、升级卡等合成音效与背景音乐播放。
- `hit_overlay.gd` — 玩家中拳时的屏幕金星遮罩。

## 函数清单 (Function List)

- `card_gate.CardGate()` — 待机页：循环播放待机动画（没有时显示静图），底部显示后台开局费用与刷卡提示。 | keywords: card-gate, attract-screen, 刷卡入场, 等待画面
- `card_gate.keyboard_card_read(uid, offline)`（信号）— 待机页用键盘打出卡号时发出；offline 为 true 表示测试构建的离线测试卡。 | keywords: keyboard-entry, card-shortcut, 键盘入场, 读卡快捷键
- `card_gate._ready()` — 铺满画面放置待机动画或静态图，再叠上费用文字和状态小字。 | keywords: build-card-gate, reader-caption, 创建入场页, 等待提示
- `card_gate.set_cost(cost)` — 更新开局费用，小于 0 显示 `--`。 | keywords: set-cost, start-cost, 设置开局费用, 开局费用
- `card_gate.set_status(text)` — 右下角给工作人员看的运维端、读卡器问题。 | keywords: set-gate-status, admission-recovery, 设置待机状态, 入场恢复
- `card_gate.show_notice(text, error, seconds)` — 暂时把费用文字换成提示（如预检失败原因）。 | keywords: show-notice, reader-caption, 显示提示, 等待提示
- `card_gate._process(_delta)` — 提示到期后恢复费用文字，并让文字轻微呼吸。 | keywords: animate-caption, reader-caption, 字幕动画, 等待提示
- `card_gate._input(event)` — 收集待机页键盘数字：打出键盘卡号（默认 1688）按真实手环发出读卡，测试构建里打出 8888 发出离线测试卡；按键间隔超 3 秒重新计。 | keywords: keyboard-entry, card-shortcut, 键盘入场, 读卡快捷键
- `card_gate._digit_of(event)` — 把主键盘或小键盘数字键转成数字字符，其他键返回空串。 | keywords: keyboard-digit, card-shortcut, 键盘数字, 读卡快捷键
- `card_gate._show_cost()` — 恢复显示开局费用。 | keywords: show-cost, start-cost, 显示开局费用, 开局费用
- `card_gate._fit_video()` — 待机视频按原比例放大到盖住整个页面并居中，超出的边裁掉，不拉伸变形 | keywords: cover-video, fill-screen, 视频铺满, 铺满屏幕
- `card_gate._fit_text_root()` — 文字图层抵消父级缩放，按实际渲染像素排版和栅格化，避免文字被放大发虚。 | keywords: crisp-caption, reader-caption, 清晰文字, 等待提示
- `card_gate._text_label(font, font_size, outline)` — 在文字图层里创建带深色描边和投影的标签。 | keywords: caption-label, reader-caption, 字幕标签, 等待提示
- `crt_panel.CrtPanel()` — 绘制米白色桌游计分板、像素生命和回合倒计时 | keywords: table-scoreboard, crt-panel, 桌游计分板, 计分板
- `crt_panel._init()` — 固定尺寸 156×84、不接鼠标；准备好暖铜细边的米白色底板 | keywords: panel-init, panel-frame, 计分板初始化, 底板
- `crt_panel._process(delta)` — 大号拳套的提示和最后 10 秒的倒计时要闪烁，这两种时候每帧重画 | keywords: blink-redraw, panel-tick, 闪烁重画, 每帧更新
- `crt_panel.set_turn(text, seconds_left, total)` — 更新倒计时行；seconds_left 小于 0 表示这一行只显示文字（比如行刑人的回合） | keywords: turn-countdown, timer-display, 回合倒计时, 计时显示
- `crt_panel.show_state(state, round_name)` — 按规则状态刷新：局名、剩余子弹、双方生命、手铐、大号拳套 | keywords: show-state, refresh-panel, 刷新计分板, 显示状态
- `crt_panel._draw()` — 绘制局名、弹数、升级卡提示、双方生命和倒计时。 | keywords: draw-panel, scoreboard, 画计分板, 绘制
- `crt_panel._row(font, y, label, actor)` — 一行生命：名字 + 一排像素爱心，被铐着时后面写「[铐]」 | keywords: life-row, heart-row, 生命行, 爱心排
- `crt_panel._heart(at, full)` — 画一颗像素爱心：full 时是带高光的红心，否则只画浅色轮廓 | keywords: draw-heart, pixel-icon, 画爱心, 像素图标
- `crt_panel._turn_row(font, y)` — 倒计时行：左边是谁的回合，右边是剩余秒数，下面一条随时间缩短的进度条；最后 10 秒变红闪烁 | keywords: countdown-row, progress-bar, 倒计时行, 进度条
- `dealer_ai.DealerAI()` — 仅根据公开信息和已知子弹选择道具或开枪目标 | keywords: dealer-ai, decision-policy, 庄家智能, 庄家决策
- `dealer_ai.decide(state, me, _rng)` — 决定下一个动作。只用公开信息（公布的数量、亮出来的子弹、谁用过反转器）和自己看到的子弹 | keywords: dealer-decision, odds-based-shot, 庄家决策, 概率开枪
- `dealer_ai._aggressive(state, me, opp, confident)` — 有攻击机会时优先上手铐、换大号拳套，再向对手开枪 | keywords: aggressive-action, dealer-ai, 攻击决策, 庄家决策
- `dealer_ai._usable(state, me, id)` — 找到一件当前可以使用的道具，返回下标；没有则 -1 | keywords: usable-item, dealer-ai, 可用道具, 庄家决策
- `dealer_ai._item(index)` — 构造使用指定下标道具的动作 | keywords: item-action, dealer-ai, 道具动作, 庄家决策
- `dealer_ai._shoot(target)` — 构造向指定目标开枪的动作 | keywords: shoot-action, dealer-ai, 开枪动作, 庄家决策
- `game_state.GameState()` — 维护子弹、生命、道具和回合的纯规则状态 | keywords: game-state, rule-state, 游戏状态, 游戏规则
- `game_state.new_game(seed_value)` — 设置随机种子并清空整盘统计 | keywords: new-game, game-state, 新开游戏, 游戏规则
- `game_state.start_round(index)` — 按局数重置生命、道具、枪膛和回合状态 | keywords: start-round, game-state, 开始一局, 游戏规则
- `game_state.is_final_round()` — 判断当前是否已到最后一局 | keywords: final-round, game-state, 最后一局, 游戏规则
- `game_state.other(actor)` — 返回指定角色的对手编号 | keywords: other-actor, game-state, 对手编号, 游戏规则
- `game_state.remaining()` — 返回枪膛中尚未消耗的子弹数 | keywords: remaining-shells, game-state, 剩余子弹, 游戏规则
- `game_state.needs_reload()` — 判断尚未结束的本局是否需要重新装弹 | keywords: needs-reload, game-state, 需要装弹, 游戏规则
- `game_state.load_shells()` — 装弹并发放道具。每次装弹后都由玩家先手。 | keywords: load-shells, game-state, 装填子弹, 游戏规则
- `game_state.known_current(actor)` — 当前这一发对 actor 来说：-1 未知，0 空包弹，1 实弹 | keywords: known-shell, game-state, 已知子弹, 游戏规则
- `game_state.live_probability(actor)` — 站在 actor 的角度，当前这一发是实弹的概率。先按公开计数（装弹时的原样）和自己知道的子弹算， | keywords: live-probability, inverter-aware, 实弹概率, 反转器
- `game_state.item_block_reason(actor, index)` — 返回不能使用该道具的原因；可以使用时返回空字符串 | keywords: item-block, game-state, 道具限制, 游戏规则
- `game_state.use_item(actor, index)` — 执行道具效果、消耗道具并返回演出所需结果 | keywords: use-item, game-state, 使用道具, 游戏规则
- `game_state.shoot(actor, target)` — 消耗当前子弹、结算伤害并处理回合交接 | keywords: resolve-shot, game-state, 开枪结算, 游戏规则
- `game_state._pass_turn(from_actor)` — 把回合交给对手；如果对手被铐住则跳过他，返回被跳过的角色（没有则 -1） | keywords: pass-turn, game-state, 交出回合, 游戏规则
- `game_state._heal(actor, amount)` — 恢复生命且不超过本局上限 | keywords: heal-actor, game-state, 恢复生命, 游戏规则
- `game_state._damage(actor, amount)` — 扣除生命、记录统计并在归零时结束本局，玩家赢下时记下剩余心数 | keywords: damage-actor, game-state, 结算伤害, 游戏规则
- `game_state.score()` — 本盘得分（满分 100）：三局赢下时剩余心数之和占三局心数上限之和的比例，输掉或没打到的局记 0 | keywords: game-score, hp-kept, 本盘得分, 保留心数
- `game_state._reveal(live, index)` — 一发子弹被亮出来（开枪或退膛），更新公开计数。被反转过的子弹亮出来的是翻过之后的样子， | keywords: public-tally, reveal-shell, 公开计数, 亮弹
- `hit_overlay.HitOverlay()` — 在玩家受击时绘制并渐隐屏幕边缘的像素金星 | keywords: hit-overlay, screen-effect, 受击覆盖层, 屏幕金星
- `hit_overlay._init()` — 铺满画面、不接鼠标、最近邻放大，挂上金星着色器；平时隐藏 | keywords: overlay-init, star-overlay, 金星初始化, 覆盖层
- `hit_overlay.pop(damage)` — 眼冒金星：damage 越大星星越多越大；0.5 秒里一颗颗冒出来，0.9 秒后开始淡出 | keywords: pop-stars, hit-stars, 眼冒金星, 中弹星星
- `hit_overlay.clear()` — 立刻收起（新开一盘时） | keywords: clear-stars, wipe, 收起星星, 清屏
- `hit_overlay._set_param(v, param)` — 设置着色器参数（补间回调用） | keywords: shader-param, tween-callback, 着色器参数, 补间回调
- `hit_overlay._paint(damage)` — 画遮罩：R = 有星星，G = 冒出来的时刻，B = 白色星心 | keywords: paint-mask, star-layout, 画星星, 遮罩
- `hit_overlay._edge_point()` — 画面四周随机一点：上下各 40 像素、左右各 70 像素的边带 | keywords: edge-point, border-band, 边缘取点, 四周
- `hit_overlay._sparkle(img, center, r, appear)` — 一颗四角闪光星：上下左右四道越往外越细的光芒、四道短的斜光，中间白色星心 | keywords: sparkle-star, twinkle, 四角星, 闪光
- `hit_overlay._dot(img, p, appear, core)` — 在遮罩上点一个星星像素（出界不画） | keywords: star-pixel, plot-pixel, 星星像素, 点像素
- `item_popup.ItemPopup()` — 道具说明弹窗：左侧转动的道具模型，右侧名称、说明、不能用的原因和按键提示 | keywords: item-popup, item-preview, 道具弹窗, 道具预览
- `item_popup._ready()` — 搭建左图右文布局和带灯光的独立预览场景 | keywords: build-item-popup, item-preview, 搭建道具弹窗, 道具预览
- `item_popup.open(slot_index, id, block_reason)` — 展示指定格子的道具与当前不能使用的原因 | keywords: open-item-popup, item-preview, 打开道具弹窗, 道具预览
- `item_popup.close()` — 收起弹窗并停止渲染预览场景 | keywords: close-item-popup, item-preview, 收起道具弹窗, 道具预览
- `item_popup._process(_delta)` — 按真实时间转动预览模型，不受慢动作影响 | keywords: spin-preview, item-preview, 转动预览, 道具预览
- `item_popup._centered_model(id)` — 按包围盒把道具缩放到统一大小并居中 | keywords: center-preview-model, item-preview, 居中预览模型, 道具预览
- `items.Items()` — 定义全部道具标识、中文名称和效果说明 | keywords: item-catalog, items, 道具目录, 道具定义
- `items.display_name(id)` — 按道具标识返回中文名称 | keywords: item-name, items, 道具名称, 道具定义
- `items.description(id)` — 按道具标识返回效果说明 | keywords: item-description, items, 道具说明, 道具定义
- `main._ready()` — 启动读卡控件和终端接口，初始化场景与音效并显示待机页 | keywords: main-ready, main, 主场景初始化, 游戏流程
- `main._process(delta)` — 回合倒计时：只在等玩家操作（点道具、点枪、选开枪对象）时走，道具演出期间暂停 | keywords: countdown-tick, turn-timeout, 倒计时更新, 超时
- `main._on_turn_timeout()` — 时间到：枪替玩家随机选一个对象开火 | keywords: timeout-shot, random-target, 超时开枪, 随机目标
- `main._build_ui()` — 创建高清三维视口及使用原逻辑尺寸的界面控件。 | keywords: build-ui, main, 构建界面, 游戏流程
- `main._fit_to_viewport()` — 按窗口实际比例铺满屏幕：逻辑尺寸随视口扩展，贴边的记录框、教学侧栏、底部字幕和局名横幅重新定位，镜头调整视角 | keywords: fit-to-viewport, fill-screen, 适配窗口, 铺满屏幕
- `main._resize_world_view(view)` — 将三维视口的尺寸同步为逻辑界面的两倍，保留容器坐标转换。 | keywords: resize-world-view, viewport-sizing, 同步三维视口, 视口尺寸
- `main._make_theme()` — 创建像素字体、奶油文字和灰绿按钮的界面主题 | keywords: make-theme, main, 创建主题, 游戏流程
- `main._box(bg, border)` — 圆角小方框：按钮和面板共用 | keywords: rounded-box, ui-stylebox, 圆角方框, 界面底板
- `main._label(pos, font_size, color, width, parent)` — 按位置、字号和颜色创建可选自动换行的标签 | keywords: create-label, main, 创建标签, 游戏流程
- `main._aim_button(parent, text, font_size, min_size, callback)` — 开枪选项按钮：放进容器里由容器排版，min_size 统一宽度 | keywords: aim-button, option-layout, 开枪按钮, 选项排版
- `main._show_menu(title, body, buttons, title_size, body_align)` — 重建并显示包含标题、正文和按钮的菜单 | keywords: show-menu, main, 显示菜单, 游戏流程
- `main._refresh_gate()` — 待机页显示开局费用，并在右下角写出运维端或读卡器的问题 | keywords: refresh-gate, admission-recovery, 刷新待机页, 入场恢复
- `main._poll_waiting()` — 待机时重试离线的读卡器，运维端出错时立即、平时每分钟刷新开局费用 | keywords: poll-waiting, admission-recovery, 待机轮询, 入场恢复
- `main._on_keyboard_card(uid, offline)` — 待机页键盘卡号：键盘卡号与真实手环一样走预检和起局，离线测试卡不连后台 | keywords: keyboard-card, card-received, 键盘卡号, 收到卡号
- `main._on_card_read(uid, event)` — 待机页收到手环先做开局预检，能玩进入教学选择，不能玩在待机页说明原因；测试构建的离线测试卡（source 为 keyboard_test）不连后台 | keywords: card-received, run-precheck, 收到卡号, 开局预检
- `main._show_confirm(data)` — 显示玩家、余额和本局费用，询问是否先玩教学关（开枪键玩、放枪键跳过），超时回待机页 | keywords: confirm-tutorial, card-session, 教学选择, 刷卡会话
- `main._confirm(with_tutorial)` — 起局扣费并开始心跳，再进入教学关或直接开局 | keywords: confirm-start, run-start, 确认开局, 起局
- `main._on_phase_timeout()` — 教学选择或结算画面停留超时后回到待机页 | keywords: phase-timeout, card-session, 阶段超时, 刷卡会话
- `main._send_heartbeat()` — 对局进行中定时向后台续期 | keywords: send-heartbeat, run-heartbeat, 发送心跳, 心跳续期
- `main._return_to_gate()` — 结束本次刷卡会话，收起桌面回到待机页并刷新开局费用 | keywords: return-to-gate, card-session, 回到待机页, 刷卡会话
- `main._start_tutorial(chapter)` — 进入练习桌运行一篇教学，收尾时释放场景状态；返回 false 表示玩家跳过了教学 | keywords: start-tutorial, lesson-lifecycle, 开始教学, 课堂收尾
- `main._start_game()` — 开始一局：换成对局音乐，开始流程 | keywords: start-game, game-music, 开始游戏, 对局音乐
- `main._game_over(win)` — 一盘结束：显示战绩与得分，向后台终局上报分数，展示奖励和余额后等待返回待机页 | keywords: game-over, result-screen, 游戏结束, 结算界面
- `main._settlement_text(reply)` — 把终局回复写成奖励与余额说明，失败时提示联系工作人员 | keywords: settlement-text, run-end, 结算说明, 终局
- `main._run_game()` — 依次执行三局游戏、装弹、双方回合和胜负结算 | keywords: run-game, main, 运行整盘, 游戏流程
- `main._transform_dealer(form)` — 播放浣熊恢复坐姿和下一局的桌边动作。 | keywords: dealer-transition, round-intro, 庄家过场, 局间提示
- `main._do_load()` — 装弹演出：公布实弹/空包弹数、子弹立桌上再装进枪，然后两边各自摆上新发的道具 | keywords: reload-sequence, deal-items, 装弹演出, 发放道具
- `main._player_turn()` — 玩家回合：每回合 TURN_SECONDS 秒（只在等玩家操作时走），用道具不换回合，开一枪结束回合 | keywords: player-turn, turn-timer, 玩家回合, 回合计时
- `main._dealer_turn()` — 让行刑人使用道具并开枪，完成回合演出 | keywords: dealer-turn, main, 庄家回合, 游戏流程
- `main._set_player_input(on)` — 切换玩家操作状态并在禁用时收起瞄准选项 | keywords: player-input, main, 玩家输入, 游戏流程
- `main._on_item_clicked(index)` — 在可操作且未瞄准时提交使用道具的动作 | keywords: item-clicked, main, 点击道具, 游戏流程
- `main._on_gun_clicked()` — 从桌面枪槽拿起拳套枪，枪口默认对着庄家，再显示开枪目标选项。 | keywords: gun-clicked, main, 点击枪械, 游戏流程
- `main._set_aim_target(target)` — 持枪时切换枪口目标并高亮对应按钮 | keywords: set-aim-target, terminal-keys, 切换瞄准目标, 终端键位
- `main._on_aim(target)` — 提交向指定目标开枪的玩家动作 | keywords: choose-target, main, 选择目标, 游戏流程
- `main._on_aim_cancel()` — 取消瞄准，把枪降回桌面槽内后恢复交互。 | keywords: cancel-aim, main, 取消瞄准, 游戏流程
- `main._unhandled_input(event)` — 终端按键分发：道具键 1–8、开枪键、放枪键按当前阶段转成操作，不占用系统组合键 | keywords: terminal-input, terminal-keys, 终端输入, 终端键位
- `main._on_shoot_key()` — 开枪键：教学选择时玩教学，结算时返回；对局中只负责出拳（没拿枪时提示先按放枪键）；教学结果页继续 | keywords: shoot-key, terminal-keys, 开枪键, 终端键位
- `main._on_holster_key()` — 放枪键：教学选择时跳过教学；先收起道具弹窗，没拿枪时拿枪、持枪时放下枪；教学结果页和道具练习里跳过剩余教学 | keywords: holster-key, terminal-keys, 放枪键, 终端键位
- `main._on_item_key(slot)` — 道具键：持枪时 1–4 对准自己、5–8 对准庄家；未持枪时第一次弹出说明，再按同一键使用 | keywords: item-key, terminal-keys, 道具键, 终端键位
- `main._open_item_popup(slot, index)` — 弹出道具说明并放大桌上道具，弹窗期间时间放慢；道具练习里同时念这件道具的讲解 | keywords: open-item-popup, popup-time-scale, 打开道具弹窗, 弹窗时间流速
- `main._close_item_popup()` — 收起道具说明，恢复道具大小和时间流速 | keywords: close-item-popup, popup-time-scale, 收起道具弹窗, 弹窗时间流速
- `main._present_item(res, index)` — 按道具结果播放模型动画、音效、提示和特殊效果 | keywords: present-item, main, 道具演出, 游戏流程
- `main._present_shot(res)` — 开枪演出：举枪、瞄准（音乐压闷）、开枪或空响（音乐放开）、拉枪栓、放下枪 | keywords: shot-sequence, suspense, 开枪流程, 紧张感
- `main._dealer_hit_fx(damage)` — 浣熊中拳时顿帧、闪光并播放卡通撞击声。 | keywords: dealer-hit-fx, impact-feedback, 庄家中弹, 受击演出
- `main._player_hit_fx(damage)` — 玩家中拳：顿帧、白光，镜头被打得一仰一歪，眼冒金星，耳边小鸟啾啾转圈，浣熊在对面偷笑；画面暗一下（音乐一直压着）， | keywords: player-hit, seeing-stars, 玩家中弹, 眼冒金星
- `main._announce_death()` — 播放本局落败角色的晕倒或画面变暗演出 | keywords: announce-defeat, main, 本局落败, 游戏流程
- `main._hit_stop(seconds)` — 顿帧：中弹那一下整个世界放慢到 5%，按真实时间过 seconds 秒后恢复（恢复成原来的倍率，测试里的加速不受影响） | keywords: hit-stop, impact-freeze, 顿帧, 打击停顿
- `main._aberration_kick(strength)` — 色差轻轻一抖再回到平时的 0 | keywords: aberration-kick, impact-distortion, 色差抖动, 冲击感
- `main._flash(color, duration)` — 让指定颜色的屏幕闪光逐渐淡出 | keywords: screen-flash, main, 屏幕闪光, 游戏流程
- `main._set_fade(v)` — 设置画面变暗值并同步后期着色器 | keywords: set-fade, main, 设置暗度, 游戏流程
- `main._tween_fade(to, duration)` — 补间画面暗度并返回可等待的完成信号 | keywords: tween-fade, main, 暗度补间, 游戏流程
- `main._banner(title, sub, hold)` — 淡入显示局名和说明，停留后淡出 | keywords: round-banner, main, 局名横幅, 游戏流程
- `main._wait(seconds)` — 等待指定的游戏时间 | keywords: wait-seconds, main, 等待秒数, 游戏流程
- `main._refresh()` — 刷新计分板、教学章节、低生命提示和手铐 | keywords: refresh-view, main, 刷新画面, 游戏流程
- `main._say(text)` — 设置屏幕下方居中的字幕 | keywords: set-subtitle, main, 设置字幕, 游戏流程
- `main._log(text)` — 记录框不滚动：从最旧的一条开始删，直到全部内容放得下，最新的一条总是完整可见 | keywords: log-panel, latest-message, 记录框, 最新消息
- `main._name(actor)` — 返回指定角色在界面上的称呼 | keywords: actor-name, main, 角色称呼, 游戏流程
- `main._shell(live)` — 返回指定子弹类型对应的彩色富文本名称 | keywords: shell-label, main, 子弹名称, 游戏流程
- `props.Props()` — 加载模型并提供像素材质、道具和卡通贴图 | keywords: game-props, props, 游戏模型, 模型材质
- `props.part(parent, mesh, material, pos, rot, scl, node_name)` — 生成一个网格节点挂到 parent 下 | keywords: mesh-part, add-mesh, 网格节点, 拼装部件
- `props.mat(color, roughness, metallic, texture)` — 新建一个最近邻采样的标准材质 | keywords: new-material, pixel-material, 新建材质, 像素材质
- `props.glow(color, energy)` — 不受光照影响的发光材质 | keywords: glow-material, emissive, 发光材质, 自发光
- `props.material(key, smooth_textures)` — 按名称与采样方式缓存材质；道具贴图使用线性及各向异性采样。 | keywords: material-table, material-cache, 材质表, 材质缓存
- `props.hull_material(live, glowing)` — 弹壳塑料壳材质：同一张灰色贴图染成实弹红或空包弹蓝；glowing 时自发光（放大镜亮弹） | keywords: shell-hull-material, live-blank-color, 弹壳材质, 实弹颜色
- `props.star_texture()` — 星星贴图（白色，用粒子颜色染色，16×16）：挨打迸出的彩色星星、换装彩纸、晕倒时头顶转圈的星星都用它 | keywords: star-sprite, sparkle-texture, 星星贴图, 彩色星星
- `props.bandaid_texture()` — 创可贴贴图（24×8）：两头圆的粉色胶布、白色纱布垫、深粉色透气孔 | keywords: bandaid-texture, plaster, 创可贴, 胶布贴图
- `props.pixel_texture(tex_name)` — 加载 art/textures/ 下的像素贴图 | keywords: load-texture, pixel-texture, 加载贴图, 像素贴图
- `props._slot_texture()` — 道具格：窄的暖灰边线与半透明底纹。 | keywords: item-slot, slot-texture, 道具格, 格子贴图
- `props.model(path, overrides, smooth_textures)` — 实例化模型，并按名称与指定的贴图采样方式替换材质。 | keywords: load-model, material-override, 加载模型, 替换材质
- `props._apply_materials(node, overrides, smooth_textures)` — 递归替换各网格表面材质，传递贴图采样方式。 | keywords: apply-materials, surface-override, 递归换材质, 面材质
- `props.punch_gun()` — 加载带独立拳套、弹簧和护木的虚构轮盘枪。 | keywords: punch-gun, gun-model, 拳套枪, 枪模型
- `props.shell(live, glowing)` — 一发霰弹：实弹红、空包弹蓝；glowing 时自发光 | keywords: shotgun-shell, shell-model, 霰弹, 子弹模型
- `props.item(id)` — 加载指定道具，使用适合斜视桌面的平滑贴图材质。 | keywords: item-model, table-item, 道具模型, 桌面道具
- `props.set_dealer_tint(color, amount)` — 让浣熊全身泛出 color，amount 是混合比例（0 = 恢复本来的颜色）。 | keywords: dealer-tint, hit-tint, 庄家泛色, 受击变色
- `props.dealer(pupil)` — 浣熊庄家：红皮椅、身体、头、眼睛高光、持枪手臂、五角星的定位点和独立怀表。 | keywords: dealer, dealer-model, 行刑人, 庄家模型
- `sfx.Sfx()` — 合成游戏音效并管理背景音乐和低通滤波 | keywords: game-audio, sfx, 游戏音频, 游戏音效
- `sfx._ready()` — 合成全部音效并创建音乐总线和音效播放器池 | keywords: audio-ready, sfx, 音频初始化, 游戏音效
- `sfx.play(sound, volume_db)` — 选择空闲播放器播放指定音效并设置音量 | keywords: play-sound, sfx, 播放音效, 游戏音效
- `sfx._exit_tree()` — 退出时停掉音乐、放掉曲子，否则正在播放的 OGG 会在退出时报资源未释放 | keywords: stop-music, exit-cleanup, 停止音乐, 退出清理
- `sfx._build_music_bus()` — Music 总线（带低通滤波器）和音乐播放器 | keywords: music-bus, lowpass-filter, 音乐总线, 低通滤波器
- `sfx.play_music(track, fade)` — 换背景音乐：旧的淡出、新的从头淡入，循环播放；已经在放同一首就不动 | keywords: play-music, crossfade, 播放音乐, 交叉淡入淡出
- `sfx.stop_music()` — 停止背景曲和待执行的切歌，给教学语音留出空间。 | keywords: stop-background-music, narration-space, 停止背景音乐, 教学语音
- `sfx.muffle_music(on, duration)` — 把音乐压低成闷声（低通 + 降音量），用在扣扳机前那一下的紧张感；on 为 false 时恢复 | keywords: muffle-music, lowpass-duck, 音乐压低, 低通滤波
- `sfx._set_cutoff(t, from_hz, to_hz)` — 低通截止频率按对数插值，听起来扫得均匀 | keywords: cutoff-sweep, log-interpolation, 截止频率, 对数插值
- `sfx._to_stream(samples)` — 归一化浮点采样并编码成单声道十六位音频 | keywords: samples-to-stream, sfx, 采样转音频, 游戏音效
- `sfx._buffer(seconds)` — 按采样率创建指定时长的浮点采样缓冲区 | keywords: sample-buffer, sfx, 采样缓冲, 游戏音效
- `sfx._noise()` — 生成一个正负一之间的随机噪声采样 | keywords: noise-sample, sfx, 噪声采样, 游戏音效
- `sfx._clack(t, freq)` — 金属撞击声：一小段噪声加一个快速衰减的音调 | keywords: metal-clack, sfx, 金属撞击, 游戏音效
- `sfx._punch()` — 合成拳套弹簧弹出时滑动的音高和短促机械声。 | keywords: spring-sound, punch-sound, 弹簧音效, 出拳音效
- `sfx._click()` — 合成空包弹击发时的机械咔嗒声 | keywords: blank-click, sfx, 空弹咔嗒, 游戏音效
- `sfx._rack()` — 合成泵动护木往返拉动的机械声 | keywords: rack-sound, sfx, 拉栓音效, 游戏音效
- `sfx._insert()` — 合成一发子弹装入枪中的短促声 | keywords: insert-sound, sfx, 装弹音效, 游戏音效
- `sfx._item()` — 合成拿起道具时的提示音 | keywords: item-sound, sfx, 道具音效, 游戏音效
- `sfx._heal()` — 合成恢复生命时的上行提示音 | keywords: heal-sound, sfx, 回血音效, 游戏音效
- `sfx._deny()` — 合成道具无法使用时的提示音 | keywords: deny-sound, sfx, 拒绝音效, 游戏音效
- `sfx._boost()` — 合成装上大号拳套时的两声扣合。 | keywords: glove-swap-sound, double-click, 换拳套音效, 双重扣合
- `sfx._cuff()` — 合成手铐合拢的金属声 | keywords: cuff-sound, sfx, 手铐音效, 游戏音效
- `sfx._win()` — 合成胜利时的上行旋律 | keywords: win-sound, sfx, 胜利音效, 游戏音效
- `sfx._lose()` — 输了：四个往下走的音，最后一个拖长带颤音（伤心长号） | keywords: sad-trombone, lose-sound, 伤心长号, 失败音效
- `sfx._thud()` — 合成道具落桌时的低沉碰撞声 | keywords: thud-sound, sfx, 落桌音效, 游戏音效
- `sfx._tick()` — 倒计时最后 10 秒的滴答：很短的高频咔嗒 + 一点木头共鸣 | keywords: tick-sound, clock-sound, 倒计时滴答, 钟表声
- `sfx._bonk()` — 卡通的「咚」：从高往低急滑的音调加一下很短的木头敲击 | keywords: cartoon-bonk, hit-sound, 卡通撞击, 中弹声
- `sfx._squeak(seconds, pitch)` — 泰迪熊的「哎哟」：像捏了一下发声玩具，音调先往上挑再往下落 | keywords: squeak-ouch, toy-squeak, 哎哟声, 玩具吱声
- `sfx._tada()` — 换装完成的「当当当——当！」：C 大调分解和弦往上走 | keywords: tada-fanfare, costume-done, 当当当, 换装完成
- `sfx._whoosh()` — 换装开始的魔法「咻——」：噪声的音调从低扫到高再落下，叠一点闪烁的高音 | keywords: magic-whoosh, costume-start, 魔法咻声, 换装开始
- `sfx._sparkle()` — 新装扮弹出来时的「叮叮叮」：几下错开的高音铃声 | keywords: sparkle-chime, twinkle-sound, 叮叮铃声, 闪亮
- `sfx._tweet()` — 晕乎乎的「啾啾」：小鸟叫似的高音往上滑，重复三次 | keywords: dizzy-tweet, bird-chirp, 小鸟啾啾, 晕眩声
- `table_scene.TableScene()` — 构建儿童房赌桌并执行模型交互、持枪和卡通演出 | keywords: table-scene, scene-animation, 赌桌场景, 场景演出
- `table_scene._ready()` — 依次创建相机、儿童房、赌桌、灯光、行刑人和特效 | keywords: scene-ready, table-scene, 场景初始化, 场景演出
- `table_scene._process(delta)` — 每帧同步吊灯、椅子、浣熊头部和手臂、头顶金星与镜头。 | keywords: frame-update, lamp-swing, 每帧更新, 吊灯摆动
- `table_scene._build_environment()` — 暖棕色背景、琥珀色的环境光、不加雾，灯罩、灯泡和枪口火光带一点柔光 | keywords: world-environment, glow-bloom, 环境设置, 柔光
- `table_scene._build_room()` — 暖色书房：窗口的午后阳光和一道斜照进来的光柱、两盏蒂凡尼吊灯的琥珀光、暖色补光，加上房间模型。 | keywords: room-model, fill-light, 房间模型, 补光
- `table_scene._build_sunbeam()` — 从窗户斜照进来的一道光柱：一根两头开口的长圆台，用吊灯光锥同一个加色着色器，只留很淡的金色 | keywords: window-sunbeam, light-shaft, 窗口光柱, 阳光光束
- `table_scene._build_table()` — 加载桌面枪槽的定位点、槽边和两侧道具格。 | keywords: table-model, item-slots, 赌桌模型, 道具格
- `table_scene._build_lamp()` — 吊灯挂在天花板的挂点上，灯、光锥和主光源一起摆动 | keywords: pendant-lamp, light-cone, 吊灯, 光锥
- `table_scene._build_dust()` — 吊灯光里慢慢飘的金色小亮点 | keywords: dust-particles, floating-dust, 灰尘粒子, 浮尘
- `table_scene._build_dealer()` — 加载浣熊庄家，缓存手臂、胸针定位点、怀表和红皮椅。 | keywords: build-dealer, table-scene, 创建庄家, 场景演出
- `table_scene._lean_transform()` — 躯干前后仰的变换：绕髋部支点 HIP_PIVOT 转 _lean | keywords: lean-transform, torso-pivot, 躯干变换, 后仰变换
- `table_scene._place_dealer_parts(lean)` — 同步马甲躯干与胸针的位置，带上胸针回正动画的角度。 | keywords: place-torso-parts, brooch-pose, 摆放躯干部件, 胸针姿势
- `table_scene._star_material()` — 星星粒子共用的材质：朝镜头的星星贴图，颜色来自粒子颜色 | keywords: star-material, particle-material, 星星材质, 粒子材质
- `table_scene._build_hit_fx()` — 行刑人挨打时迸出来的一把五颜六色、打着转的星星，和一团白色的卡通烟（换装时也用） | keywords: star-burst, cartoon-puff, 星星粒子, 卡通烟
- `table_scene._build_dizzy()` — 晕倒时头顶上转圈的五颗小黄星 | keywords: dizzy-stars, orbit-ring, 晕眩星星, 头顶转圈
- `table_scene._build_gun()` — 加载拳套枪，以桌面槽口作为固定的点击与悬停区域。 | keywords: build-gun, table-scene, 创建枪械, 场景演出
- `table_scene.fit_aspect(aspect)` — 按画面宽高比设定垂直视角：比 16:9 更高的屏幕加大视角保住左右范围，更宽的屏幕沿用 68° | keywords: fit-camera-aspect, fill-screen, 镜头适配比例, 铺满屏幕
- `table_scene._add_slot_key_label(slot)` — 在玩家道具格近角印上对应的道具键编号（1–8） | keywords: slot-key-label, terminal-keys, 道具格键号, 终端键位
- `table_scene.item_index_at(slot)` — 玩家第 slot 格上道具在道具列表里的下标，空格返回 -1 | keywords: slot-item-index, terminal-keys, 格子道具下标, 终端键位
- `table_scene.set_item_focus(index)` — 放大正在查看说明的玩家道具，-1 时恢复 | keywords: focus-item, item-popup, 聚焦道具, 道具弹窗
- `table_scene.slot_position(side, slot)` — 把双方编号与道具格编号转换成桌面位置 | keywords: slot-position, table-scene, 道具格位置, 场景演出
- `table_scene._solve_arm(i, wrist)` — 两段手臂 IK：肩固定，手腕到 wrist，肘按 ELBOW_POLES 往下往外弯；够不着时整条手臂沿直线拉长 | keywords: arm-ik, elbow-solve, 手臂IK, 肘部求解
- `table_scene._place_segment(segment, from, to)` — 把沿本地 Y 轴长 1 米、原点居中的手臂段拉伸摆到两点之间 | keywords: arm-segment, place-between, 手臂段, 两点摆放
- `table_scene._grip_transform(i, where)` — 握拳手在枪上某个握持点的变换：杆的轴向 = 本地 X，手腕（本地 -Y）尽量朝向肩膀 | keywords: gun-grip-pose, grip-anchor, 握枪手势, 握持点
- `table_scene._show_fists(on)` — 握枪时显示握拳手、隐藏张开的手（反之亦然） | keywords: toggle-fist, hand-swap, 切换手型, 握拳手
- `table_scene._grab_gun()` — 行刑人伸手去拿桌上的枪：张开的手先伸到握把和护木上方，再换成握拳 | keywords: grab-gun, reach, 拿起枪, 伸手
- `table_scene._release_gun()` — 枪放回桌上后松手，两只手收回桌边（被铐着就收到一起） | keywords: release-gun, let-go, 放下枪, 松手
- `table_scene._physics_process(_delta)` — 从玩家指针投射到槽口，保持悬停高亮与实际点击区域一致。 | keywords: dock-hover, pointer-ray, 枪槽高亮, 指针射线
- `table_scene._on_gun_input(_camera, event, _pos, _normal, _shape)` — 枪已就位且允许操作时，处理槽口的左键拿枪。 | keywords: gun-input, table-scene, 枪械输入, 场景演出
- `table_scene._on_item_input(_camera, event, _pos, _normal, _shape, model)` — 在允许交互时把玩家道具点击转为道具下标信号 | keywords: item-input, table-scene, 道具输入, 场景演出
- `table_scene._is_click(event)` — 判断输入事件是否为鼠标左键按下 | keywords: left-click, table-scene, 鼠标左键, 场景演出
- `table_scene._set_hover(target)` — 悬停时点亮枪槽边缘或放大道具，并更新说明。 | keywords: set-hover, table-scene, 设置悬停, 场景演出
- `table_scene._clear_hover(target)` — 目标移出鼠标后清除其悬停状态 | keywords: clear-hover, table-scene, 清除悬停, 场景演出
- `table_scene.reset_round()` — 清空旧局道具、手铐、展示弹和退壳特效，让拳套枪回到槽内。 | keywords: reset-round, table-scene, 重置本局, 场景演出
- `table_scene.add_items(side, ids)` — 将新发道具依次弹跳摆放到指定一侧的空格 | keywords: add-items, table-scene, 摆放道具, 场景演出
- `table_scene._free_slot(side)` — 按填格顺序查找指定一侧可用的道具格 | keywords: free-slot, table-scene, 空道具格, 场景演出
- `table_scene._make_pickable(model)` — 道具的点击范围：贴着模型网格的包围盒（四周留 1 厘米） | keywords: pick-shape, item-picking, 点击范围, 道具拾取
- `table_scene.animate_use(side, index, id)` — 道具被使用：拿起来送到目标位置然后消失。行刑人会伸手去拿。 | keywords: animate-item, table-scene, 道具动画, 场景演出
- `table_scene._use_target(side, id)` — 按使用者和道具类型计算使用动画目标位置 | keywords: item-target, table-scene, 道具目标, 场景演出
- `table_scene.set_cuffed(side, on)` — 显示或移除手铐并调整行刑人双手位置 | keywords: set-cuffed, table-scene, 显示手铐, 场景演出
- `table_scene.show_shells(shells)` — 将公开的实弹和空包弹立在桌上展示 | keywords: show-shells, table-scene, 展示子弹, 场景演出
- `table_scene.load_shells()` — 把桌上展示的子弹逐发移动到枪中 | keywords: animate-loading, table-scene, 装弹动画, 场景演出
- `table_scene.clear_shells()` — 移除桌上全部展示用子弹模型 | keywords: clear-shells, table-scene, 清空展示弹, 场景演出
- `table_scene.peek_shell(live)` — 放大镜：在槽口上方亮出当前子弹，使结果高于桌面。 | keywords: peek-shell, table-scene, 查看子弹, 场景演出
- `table_scene.rack(eject)` — 拉动泵动护木；eject 为 -1 时不退壳，0/1 表示退出空包弹/实弹 | keywords: rack-gun, table-scene, 拉动枪栓, 场景演出
- `table_scene._eject_shell(live)` — 生成指定颜色的弹壳并执行抛出动画 | keywords: eject-shell, table-scene, 抛出弹壳, 场景演出
- `table_scene._shell_arc(t, s, start, end, spin)` — 按动画进度更新弹壳抛物线和翻转姿态 | keywords: shell-arc, table-scene, 弹壳弧线, 场景演出
- `table_scene.pose_transform(pose)` — 枪的收纳、离槽、持枪与瞄准姿势，收纳位置读取桌面模型定位点。 | keywords: gun-pose, aim-pose, 持枪姿势, 瞄准姿势
- `table_scene._aim(from, target)` — 构造枪口朝向目标并应用统一缩放的变换 | keywords: aim-transform, table-scene, 瞄准变换, 场景演出
- `table_scene._tucked(butt, target)` — 托底板放在 butt、枪口朝 target 的枪变换 | keywords: butt-placement, shouldered-aim, 枪托定位, 持枪瞄准
- `table_scene._scaled(t)` — 为给定枪械变换应用统一模型缩放 | keywords: scaled-transform, table-scene, 缩放变换, 场景演出
- `table_scene.gun_to(pose, duration)` — 顺序执行取放和持枪动画；枪在槽边只做竖直升降，庄家的双爪随枪移动。 | keywords: move-gun, hold-animation, 移动枪, 握枪动画
- `table_scene._lerp_gun(w, from, to)` — 在两种枪械变换之间插值更新枪的位置与姿态 | keywords: lerp-gun, table-scene, 枪械插值, 场景演出
- `table_scene.fire(target, boosted)` — 确定出拳后翻开仓盖，弹簧带着拳套伸向目标，随后收回并关盖。 | keywords: punch-shot, spring-extension, 出拳演出, 弹簧伸缩
- `table_scene._set_punch_position(at)` — 按拳套在枪身局部的位置同步弹簧的旋转和长度。 | keywords: position-glove, stretch-spring, 拳套位置, 拉伸弹簧
- `table_scene._reset_punch()` — 取消进行中的出拳，隐藏拳套并把仓盖恢复到统一闭合状态。 | keywords: reset-punch, closed-hatch, 重置拳套, 关闭仓盖
- `table_scene.flash_gun(color)` — 道具作用在枪上时的一下彩色闪光 | keywords: flash-gun, table-scene, 枪械闪光, 场景演出
- `table_scene.set_dealer_active(on)` — 轮到行刑人时眼睛里的高光闪成金色，平时是白色；晕倒时高光熄灭 | keywords: turn-indicator, eye-sparkle, 回合提示, 眼睛高光
- `table_scene.set_dealer_form(form)` — 同步当前局数与桌上怀表的显示。 | keywords: set-form, round-props, 设置阶段, 局间配饰
- `table_scene.reset_game()` — 开新盘时恢复浣熊姿态、椅子、配饰和灯光。 | keywords: reset-game, reset-dealer, 新开一盘, 重置庄家
- `table_scene.dealer_hit(damage)` — 浣熊中拳时后仰并迸出星星；重拳把椅子向后推出，再滑回桌边。 | keywords: dealer-hit, hit-reaction, 庄家受击, 受击反应
- `table_scene._set_dealer_flush(amount)` — 浣熊全身泛红的程度（0 = 本来的颜色），受击时由补间从 0.6 退回 0 | keywords: hit-flush, dealer-flush, 受击泛红, 庄家变色
- `table_scene._burst_stars(at, count, puffs)` — 在 at 处迸出 count 颗彩色星星和 puffs 朵白色的卡通烟（数量在重新发射之前设好） | keywords: burst-stars, puff-burst, 迸星星, 卡通烟
- `table_scene.player_hit(damage)` — 玩家中弹：镜头被打得往上一仰、歪向一边，然后晕乎乎地慢慢晃回来 | keywords: player-hit-camera, camera-knock, 玩家受击镜头, 镜头歪斜
- `table_scene.dealer_die()` — 这条命没了：浣熊晕倒了——上身往前一趴、头垂下来、眼睛里的高光熄灭，头顶冒出一圈转着的小星星 | keywords: dealer-die, life-lost, 庄家倒下, 一条命结束
- `table_scene.transform_to(form)` — 庄家重新坐直，再进入对应开局动作。 | keywords: dealer-transition, next-round-gesture, 庄家过场, 下一局动作
- `table_scene.dealer_gesture(form)` — 在三局开始时依次点头、搓爪子或把怀表扣在桌面。 | keywords: dealer-gesture, round-tell, 庄家动作, 局间演出
- `table_scene._rub_paws()` — 第二局开场：两只爪子从身体两边绕到胸前凑在一起，来回搓三下，再放回桌上。 | keywords: rub-paws, round-two-gesture, 搓爪子, 第二局动作
- `table_scene.dealer_laugh()` — 玩家中拳之后浣熊咧嘴一笑：嘴角和两腮往上提、眼睛眯起来，头一点一点地憋笑、肩膀跟着颤，一秒多以后慢慢收回。不阻塞流程 | keywords: dealer-laugh, gloat, 庄家偷笑, 得意
- `table_scene.straighten_brooch()` — 浣熊放下枪后伸手扶正被打歪的胸针。 | keywords: straighten-brooch, dealer-composure, 扶正胸针, 庄家镇定
- `table_scene.dealer_relief()` — 庄家对自己空响后放下枪，两爪短促地收紧又松开。 | keywords: dealer-relief, blank-reaction, 庄家松口气, 空响反应
- `table_scene.dealer_final_death()` — 最后一条命也没了：浣熊彻底趴下，头顶的星星一直转 | keywords: final-death, flop-down, 最终死亡, 彻底趴下
- `table_scene.shake(amount)` — 增大当前镜头震动强度 | keywords: camera-shake, table-scene, 镜头震动, 场景演出
- `table_scene._tween_position(node, to, duration)` — 补间节点的位置并返回可等待的完成信号 | keywords: tween-position, table-scene, 位置补间, 场景演出
- `table_tutorial.TableTutorial()` — 组织可操作的开枪和道具练习，管理台配朗读、提示与退出。 | keywords: table-tutorial, interactive-lesson, 桌面教学, 实操练习
- `table_tutorial.build(host)` — 搭建不挡桌面道具的侧栏及独立语音播放器。 | keywords: tutorial-sidebar, lesson-controls, 教学侧栏, 课堂控件
- `table_tutorial.run(chapter)` — 运行选定章节，并返回玩家是否完成教学。 | keywords: run-lesson, tutorial-result, 运行教学, 课堂结果
- `table_tutorial._teach_shooting()` — 用空包连动、末发推断和可自由选择的概率题练习射击。 | keywords: teach-shooting, roulette-odds, 射击教学, 轮盘概率
- `table_tutorial._teach_items()` — 道具练习：八件道具一次摆上桌，限时 ITEM_SECONDS 秒。玩家按数字键看说明（同时念这件道具的一句讲解），再按一次使用，顺序随意；每用一件就把桌面补回还能接着试的状态。八件都试过、时间到，或者随时按开枪键，就结束教学进入对局。 | keywords: teach-items, item-exercises, 道具教学, 自由试用
- `table_tutorial._process(_delta)` — 道具练习计时：在计分板上显示剩余秒数和进度条，最后 10 秒每秒滴答一声；到时如果正在等玩家按道具键，就发一个超时动作放开等待（道具演出播放时到时，演出完再收），停在收尾页就直接开局 | keywords: item-countdown, practice-timeout, 道具练习倒计时, 练习超时
- `table_tutorial.explain_item(id)` — 道具练习里玩家打开某件道具的说明时，念这件道具的一句讲解；同一件正在念就不重来。 | keywords: explain-item, item-narration, 讲解道具, 道具朗读
- `table_tutorial._restock()` — 道具练习里每用掉一件，把桌面补回剩下的道具都能用的状态：香烟还在桌上时心数不能是满的，枪里少于两发就照开头的弹序重新装上。 | keywords: restock-practice, keep-usable, 补回桌面, 保持可用
- `table_tutorial._prepare(shells, item_ids, show_load)` — 用固定或打乱的弹序搭好练习桌，必要时展示弹型数量。 | keywords: setup-exercise, tutorial-fixture, 准备练习, 教学弹序
- `table_tutorial._shoot(line, target)` — 朗读指定射击提示，收到有效选择后沿用真实规则和出枪演出。 | keywords: practice-shot, guided-aim, 练习射击, 引导瞄准
- `table_tutorial._wait_for_action(kind, target)` — 只接收当前练习允许的操作，错误选项留在原步骤并提示。 | keywords: tutorial-input, action-validation, 教学输入, 操作校验
- `table_tutorial._wait_for_next(label)` — 在结果展示阶段等待玩家继续（开枪键）或跳过剩余教学（放枪键）。 | keywords: lesson-advance, result-pacing, 教学继续, 结果停留
- `table_tutorial._speak(key)` — 同步切换提示文字与对应语音片段。 | keywords: speak-lesson, synced-subtitle, 朗读课堂, 字幕同步
- `table_tutorial._replay_voice()` — 重新播放当前字幕的台配音频。 | keywords: replay-narration, offline-voice, 重听语音, 离线朗读
- `table_tutorial._advance()` — 发送继续信号，接着展示下一步。 | keywords: continue-lesson, tutorial-button, 继续课堂, 教学按钮
- `table_tutorial._request_exit()` — 停止朗读，释放正在等待玩家输入的教学步骤。 | keywords: leave-lesson, cancel-tutorial, 退出课堂, 取消教学

## 关键词索引 (Keyword Index)

| 中文 | English |
|---|---|
| 刷卡入场 | card-gate |
| 等待画面 | attract-screen |
| 待机动画 | wait-video |
| 待机静图 | wait-still |
| 费用文字颜色 | caption-color |
| 创建入场页 | build-card-gate |
| 等待提示 | reader-caption |
| 设置开局费用 | set-cost |
| 开局费用 | start-cost |
| 设置待机状态 | set-gate-status |
| 显示提示 | show-notice |
| 字幕动画 | animate-caption |
| 显示开局费用 | show-cost |
| 字幕标签 | caption-label |
| 清晰文字 | crisp-caption |
| 铺满屏幕 | fill-screen |
| 适配窗口 | fit-to-viewport |
| 视频铺满 | cover-video |
| 镜头适配比例 | fit-camera-aspect |
| 键盘入场 | keyboard-entry |
| 读卡快捷键 | card-shortcut |
| 键盘数字 | keyboard-digit |
| 键盘卡号设置 | keyboard-card-setting |
| 测试卡号 | test-card |
| 按键间隔 | digit-gap |
| 键盘卡号 | keyboard-card |
| 本盘得分 | game-score |
| 保留心数 | hp-kept |
| 道具弹窗 | item-popup |
| 道具预览 | item-preview |
| 预览尺寸 | preview-size |
| 搭建道具弹窗 | build-item-popup |
| 打开道具弹窗 | open-item-popup |
| 收起道具弹窗 | close-item-popup |
| 转动预览 | spin-preview |
| 居中预览模型 | center-preview-model |
| 弹窗时间流速 | popup-time-scale |
| 刷卡会话 | card-session |
| 教学选择时限 | confirm-seconds |
| 结算停留时间 | result-seconds |
| 心跳间隔 | heartbeat-seconds |
| 刷新待机页 | refresh-gate |
| 待机轮询 | poll-waiting |
| 开局预检 | run-precheck |
| 教学选择 | confirm-tutorial |
| 确认开局 | confirm-start |
| 起局 | run-start |
| 阶段超时 | phase-timeout |
| 发送心跳 | send-heartbeat |
| 心跳续期 | run-heartbeat |
| 回到待机页 | return-to-gate |
| 结算说明 | settlement-text |
| 终局 | run-end |
| 终端键位 | terminal-keys |
| 终端输入 | terminal-input |
| 开枪键 | shoot-key |
| 放枪键 | holster-key |
| 道具键 | item-key |
| 切换瞄准目标 | set-aim-target |
| 道具格键号 | slot-key-label |
| 格子道具下标 | slot-item-index |
| 聚焦道具 | focus-item |
| 键号字体 | slot-key-font |
| 桌游计分板 | table-scoreboard |
| 计分板 | crt-panel |
| 面板文字 | panel-ink |
| 面板弱色 | panel-dim |
| 面板红色 | panel-red |
| 面板绿色 | panel-green |
| 像素爱心 | pixel-heart |
| 生命图标 | life-icon |
| 计分板初始化 | panel-init |
| 底板 | panel-frame |
| 闪烁重画 | blink-redraw |
| 每帧更新 | panel-tick |
| 回合倒计时 | turn-countdown |
| 计时显示 | timer-display |
| 刷新计分板 | show-state |
| 显示状态 | refresh-panel |
| 画计分板 | draw-panel |
| 绘制 | scoreboard |
| 生命行 | life-row |
| 爱心排 | heart-row |
| 画爱心 | draw-heart |
| 像素图标 | pixel-icon |
| 倒计时行 | countdown-row |
| 进度条 | progress-bar |
| 庄家智能 | dealer-ai |
| 庄家决策 | decision-policy |
| 自残阈值 | self-shot-threshold |
| 风险控制 | risk-control |
| 残血风险 | last-hp-risk |
| 庄家决策 | dealer-ai |
| 退弹下界 | beer-min-odds |
| 退弹上界 | beer-max-odds |
| 庄家决策 | dealer-decision |
| 概率开枪 | odds-based-shot |
| 攻击决策 | aggressive-action |
| 可用道具 | usable-item |
| 道具动作 | item-action |
| 开枪动作 | shoot-action |
| 游戏状态 | game-state |
| 游戏规则 | rule-state |
| 玩家编号 | player-id |
| 游戏规则 | game-state |
| 庄家编号 | dealer-id |
| 道具上限 | item-limit |
| 局数配置 | round-config |
| 未上铐 | cuff-none |
| 已上铐 | cuff-locked |
| 挣脱手铐 | cuff-breaking |
| 新开游戏 | new-game |
| 开始一局 | start-round |
| 最后一局 | final-round |
| 对手编号 | other-actor |
| 剩余子弹 | remaining-shells |
| 需要装弹 | needs-reload |
| 装填子弹 | load-shells |
| 已知子弹 | known-shell |
| 实弹概率 | live-probability |
| 反转器 | inverter-aware |
| 道具限制 | item-block |
| 使用道具 | use-item |
| 开枪结算 | resolve-shot |
| 交出回合 | pass-turn |
| 恢复生命 | heal-actor |
| 结算伤害 | damage-actor |
| 公开计数 | public-tally |
| 亮弹 | reveal-shell |
| 受击覆盖层 | hit-overlay |
| 屏幕金星 | screen-effect |
| 金星遮罩 | star-mask |
| 遮罩尺寸 | mask-size |
| 金星着色器 | star-shader |
| 屏幕金星 | hit-overlay |
| 金星初始化 | overlay-init |
| 覆盖层 | star-overlay |
| 眼冒金星 | pop-stars |
| 中弹星星 | hit-stars |
| 收起星星 | clear-stars |
| 清屏 | wipe |
| 着色器参数 | shader-param |
| 补间回调 | tween-callback |
| 画星星 | paint-mask |
| 遮罩 | star-layout |
| 边缘取点 | edge-point |
| 四周 | border-band |
| 四角星 | sparkle-star |
| 闪光 | twinkle |
| 星星像素 | star-pixel |
| 点像素 | plot-pixel |
| 道具目录 | item-catalog |
| 道具定义 | items |
| 放大镜标识 | magnifier-id |
| 香烟标识 | cigarette-id |
| 啤酒标识 | beer-id |
| 拳套升级卡标识 | boost-id |
| 手铐标识 | handcuffs-id |
| 手机标识 | phone-id |
| 反转器标识 | inverter-id |
| 过期药标识 | medicine-id |
| 全部道具 | all-items |
| 道具说明表 | item-info |
| 道具名称 | item-name |
| 道具说明 | item-description |
| 游戏流程 | main |
| 局数数字 | round-numerals |
| 实弹文字 | live-label |
| 空包弹文字 | blank-label |
| 界面配色 | ui-palette |
| 主题色 | theme-colors |
| 面板背景 | panel-background |
| 面板边框 | panel-border |
| 正文颜色 | text-color |
| 文字描边 | text-outline |
| 回合时限 | turn-seconds |
| 倒计时 | countdown |
| 像素字体 | pixel-font |
| 后期着色器 | post-shader |
| 三维渲染倍率 | world-render-scale |
| 高清视口 | supersampled-view |
| 回退字体 | fallback-fonts |
| 主场景初始化 | main-ready |
| 倒计时更新 | countdown-tick |
| 超时 | turn-timeout |
| 超时开枪 | timeout-shot |
| 随机目标 | random-target |
| 构建界面 | build-ui |
| 同步三维视口 | resize-world-view |
| 视口尺寸 | viewport-sizing |
| 创建主题 | make-theme |
| 圆角方框 | rounded-box |
| 界面底板 | ui-stylebox |
| 创建标签 | create-label |
| 开枪按钮 | aim-button |
| 选项排版 | option-layout |
| 显示菜单 | show-menu |
| 入场恢复 | admission-recovery |
| 收到卡号 | card-received |
| 开始教学 | start-tutorial |
| 课堂收尾 | lesson-lifecycle |
| 开始游戏 | start-game |
| 对局音乐 | game-music |
| 游戏结束 | game-over |
| 结算界面 | result-screen |
| 运行整盘 | run-game |
| 庄家过场 | dealer-transition |
| 局间提示 | round-intro |
| 装弹演出 | reload-sequence |
| 发放道具 | deal-items |
| 玩家回合 | player-turn |
| 回合计时 | turn-timer |
| 庄家回合 | dealer-turn |
| 玩家输入 | player-input |
| 点击道具 | item-clicked |
| 点击枪械 | gun-clicked |
| 选择目标 | choose-target |
| 取消瞄准 | cancel-aim |
| 道具演出 | present-item |
| 开枪流程 | shot-sequence |
| 紧张感 | suspense |
| 庄家中弹 | dealer-hit-fx |
| 受击演出 | impact-feedback |
| 玩家中弹 | player-hit |
| 眼冒金星 | seeing-stars |
| 本局落败 | announce-defeat |
| 顿帧 | hit-stop |
| 打击停顿 | impact-freeze |
| 色差抖动 | aberration-kick |
| 冲击感 | impact-distortion |
| 屏幕闪光 | screen-flash |
| 设置暗度 | set-fade |
| 暗度补间 | tween-fade |
| 局名横幅 | round-banner |
| 等待秒数 | wait-seconds |
| 刷新画面 | refresh-view |
| 设置字幕 | set-subtitle |
| 记录框 | log-panel |
| 最新消息 | latest-message |
| 角色称呼 | actor-name |
| 子弹名称 | shell-label |
| 游戏模型 | game-props |
| 模型材质 | props |
| 资源目录 | asset-dir |
| 模型目录 | model-dir |
| 贴图目录 | texture-dir |
| 材质规格 | material-spec |
| 材质键 | material-key |
| 网格节点 | mesh-part |
| 拼装部件 | add-mesh |
| 新建材质 | new-material |
| 像素材质 | pixel-material |
| 发光材质 | glow-material |
| 自发光 | emissive |
| 材质表 | material-table |
| 材质缓存 | material-cache |
| 弹壳材质 | shell-hull-material |
| 实弹颜色 | live-blank-color |
| 星星贴图 | star-sprite |
| 彩色星星 | sparkle-texture |
| 创可贴 | bandaid-texture |
| 胶布贴图 | plaster |
| 加载贴图 | load-texture |
| 像素贴图 | pixel-texture |
| 道具格 | item-slot |
| 格子贴图 | slot-texture |
| 加载模型 | load-model |
| 替换材质 | material-override |
| 递归换材质 | apply-materials |
| 面材质 | surface-override |
| 拳套枪 | punch-gun |
| 枪模型 | gun-model |
| 霰弹 | shotgun-shell |
| 子弹模型 | shell-model |
| 道具模型 | item-model |
| 桌面道具 | table-item |
| 庄家皮肤材质 | dealer-skin-keys |
| 受击变色 | hit-tint |
| 庄家泛色 | dealer-tint |
| 行刑人 | dealer |
| 庄家模型 | dealer-model |
| 游戏音频 | game-audio |
| 游戏音效 | sfx |
| 采样率 | sample-rate |
| 背景音乐 | background-music |
| 曲目表 | track-list |
| 音乐音量 | music-volume |
| 音乐总线名 | music-bus-name |
| 正常截止频率 | open-cutoff |
| 压闷截止频率 | muffled-cutoff |
| 静音音量 | silent-volume |
| 音频初始化 | audio-ready |
| 播放音效 | play-sound |
| 停止音乐 | stop-music |
| 退出清理 | exit-cleanup |
| 音乐总线 | music-bus |
| 低通滤波器 | lowpass-filter |
| 播放音乐 | play-music |
| 交叉淡入淡出 | crossfade |
| 停止背景音乐 | stop-background-music |
| 教学语音 | narration-space |
| 音乐压低 | muffle-music |
| 低通滤波 | lowpass-duck |
| 截止频率 | cutoff-sweep |
| 对数插值 | log-interpolation |
| 采样转音频 | samples-to-stream |
| 采样缓冲 | sample-buffer |
| 噪声采样 | noise-sample |
| 金属撞击 | metal-clack |
| 弹簧音效 | spring-sound |
| 出拳音效 | punch-sound |
| 空弹咔嗒 | blank-click |
| 拉栓音效 | rack-sound |
| 装弹音效 | insert-sound |
| 道具音效 | item-sound |
| 回血音效 | heal-sound |
| 拒绝音效 | deny-sound |
| 换拳套音效 | glove-swap-sound |
| 双重扣合 | double-click |
| 手铐音效 | cuff-sound |
| 胜利音效 | win-sound |
| 伤心长号 | sad-trombone |
| 失败音效 | lose-sound |
| 落桌音效 | thud-sound |
| 倒计时滴答 | tick-sound |
| 钟表声 | clock-sound |
| 卡通撞击 | cartoon-bonk |
| 中弹声 | hit-sound |
| 哎哟声 | squeak-ouch |
| 玩具吱声 | toy-squeak |
| 当当当 | tada-fanfare |
| 换装完成 | costume-done |
| 魔法咻声 | magic-whoosh |
| 换装开始 | costume-start |
| 叮叮铃声 | sparkle-chime |
| 闪亮 | twinkle-sound |
| 小鸟啾啾 | dizzy-tweet |
| 晕眩声 | bird-chirp |
| 赌桌场景 | table-scene |
| 场景演出 | scene-animation |
| 场景演出 | table-scene |
| 相机位置 | camera-position |
| 相机目标 | camera-target |
| 头部位置 | head-position |
| 肩部锚点 | shoulder-anchors |
| 平放双手 | hand-rest |
| 被铐双手 | hand-cuffed |
| 道具列坐标 | slot-columns |
| 道具行坐标 | slot-rows |
| 道具填格顺序 | slot-fill-order |
| 道具缩放 | item-scale |
| 子弹展示排 | shell-row |
| 枪械缩放 | gun-scale |
| 离槽高度 | dock-lift |
| 取放净空 | gun-clearance |
| 手臂长度 | arm-length |
| 肘部方向 | elbow-pole |
| 前臂长度 | forearm-length |
| 肘部方向 | elbow-poles |
| 张手腕点 | open-wrist |
| 握拳腕点 | fist-wrist |
| 枪托位置 | gun-butt |
| 握把位置 | grip-point |
| 手枪握把 | pistol-grip |
| 握把轴向 | grip-axis |
| 枪管握点 | barrel-grip |
| 庄家握点 | dealer-grips |
| 最小缩放 | minimum-scale |
| 吊灯位置 | lamp-position |
| 挂点 | lamp-pivot |
| 吊灯挂点 | lamp-anchor |
| 光锥着色器 | light-cone-shader |
| 体积光 | fake-volumetric |
| 窗户日光 | window-light |
| 日光 | daylight |
| 蒂凡尼灯光 | tiffany-lights |
| 吊灯暖光 | amber-lamps |
| 窗口光柱 | window-sunbeam |
| 阳光光束 | light-shaft |
| 搓爪子 | rub-paws |
| 第二局动作 | round-two-gesture |
| 庄家偷笑 | dealer-laugh |
| 得意 | gloat |
| 手势肘部方向 | gesture-poles |
| 搓爪位置 | rub-points |
| 怀表口袋 | watch-pocket |
| 庄家局名 | dealer-round-style |
| 回合动作 | round-gesture |
| 躯干节点 | torso-nodes |
| 胸针节点 | brooch-node |
| 怀表落点 | watch-position |
| 庄家怀表 | dealer-watch |
| 躯干支点 | hip-pivot |
| 后仰 | torso-lean |
| 场景初始化 | scene-ready |
| 每帧更新 | frame-update |
| 吊灯摆动 | lamp-swing |
| 环境设置 | world-environment |
| 柔光 | glow-bloom |
| 房间模型 | room-model |
| 补光 | fill-light |
| 赌桌模型 | table-model |
| 道具格 | item-slots |
| 吊灯 | pendant-lamp |
| 光锥 | light-cone |
| 灰尘粒子 | dust-particles |
| 浮尘 | floating-dust |
| 创建庄家 | build-dealer |
| 躯干变换 | lean-transform |
| 后仰变换 | torso-pivot |
| 摆放躯干部件 | place-torso-parts |
| 胸针姿势 | brooch-pose |
| 星星材质 | star-material |
| 粒子材质 | particle-material |
| 星星粒子 | star-burst |
| 卡通烟 | cartoon-puff |
| 晕眩星星 | dizzy-stars |
| 头顶转圈 | orbit-ring |
| 创建枪械 | build-gun |
| 道具格位置 | slot-position |
| 手臂IK | arm-ik |
| 肘部求解 | elbow-solve |
| 手臂段 | arm-segment |
| 两点摆放 | place-between |
| 握枪手势 | gun-grip-pose |
| 握持点 | grip-anchor |
| 切换手型 | toggle-fist |
| 握拳手 | hand-swap |
| 拿起枪 | grab-gun |
| 伸手 | reach |
| 放下枪 | release-gun |
| 松手 | let-go |
| 枪槽高亮 | dock-hover |
| 指针射线 | pointer-ray |
| 枪械输入 | gun-input |
| 道具输入 | item-input |
| 鼠标左键 | left-click |
| 设置悬停 | set-hover |
| 清除悬停 | clear-hover |
| 重置本局 | reset-round |
| 摆放道具 | add-items |
| 空道具格 | free-slot |
| 点击范围 | pick-shape |
| 道具拾取 | item-picking |
| 道具动画 | animate-item |
| 道具目标 | item-target |
| 显示手铐 | set-cuffed |
| 展示子弹 | show-shells |
| 装弹动画 | animate-loading |
| 清空展示弹 | clear-shells |
| 查看子弹 | peek-shell |
| 拉动枪栓 | rack-gun |
| 抛出弹壳 | eject-shell |
| 弹壳弧线 | shell-arc |
| 持枪姿势 | gun-pose |
| 瞄准姿势 | aim-pose |
| 瞄准变换 | aim-transform |
| 枪托定位 | butt-placement |
| 持枪瞄准 | shouldered-aim |
| 缩放变换 | scaled-transform |
| 移动枪 | move-gun |
| 握枪动画 | hold-animation |
| 枪械插值 | lerp-gun |
| 出拳演出 | punch-shot |
| 弹簧伸缩 | spring-extension |
| 拳套位置 | position-glove |
| 拉伸弹簧 | stretch-spring |
| 重置拳套 | reset-punch |
| 关闭仓盖 | closed-hatch |
| 枪械闪光 | flash-gun |
| 回合提示 | turn-indicator |
| 眼睛高光 | eye-sparkle |
| 设置阶段 | set-form |
| 局间配饰 | round-props |
| 新开一盘 | reset-game |
| 重置庄家 | reset-dealer |
| 庄家受击 | dealer-hit |
| 受击反应 | hit-reaction |
| 受击泛红 | hit-flush |
| 庄家变色 | dealer-flush |
| 迸星星 | burst-stars |
| 卡通烟 | puff-burst |
| 玩家受击镜头 | player-hit-camera |
| 镜头歪斜 | camera-knock |
| 庄家倒下 | dealer-die |
| 一条命结束 | life-lost |
| 下一局动作 | next-round-gesture |
| 庄家动作 | dealer-gesture |
| 局间演出 | round-tell |
| 扶正胸针 | straighten-brooch |
| 庄家镇定 | dealer-composure |
| 庄家松口气 | dealer-relief |
| 空响反应 | blank-reaction |
| 最终死亡 | final-death |
| 彻底趴下 | flop-down |
| 镜头震动 | camera-shake |
| 位置补间 | tween-position |
| 桌面教学 | table-tutorial |
| 实操练习 | interactive-lesson |
| 教学文稿 | tutorial-lines |
| 朗读字幕 | voice-script |
| 课堂标题 | lesson-titles |
| 教学章节 | tutorial-chapters |
| 教学侧栏 | tutorial-sidebar |
| 课堂控件 | lesson-controls |
| 运行教学 | run-lesson |
| 课堂结果 | tutorial-result |
| 射击教学 | teach-shooting |
| 轮盘概率 | roulette-odds |
| 道具教学 | teach-items |
| 自由试用 | item-exercises |
| 讲解道具 | explain-item |
| 道具练习倒计时 | item-countdown |
| 练习超时 | practice-timeout |
| 道具练习限时 | item-lesson-seconds |
| 练习时长 | practice-time-limit |
| 道具朗读 | item-narration |
| 补回桌面 | restock-practice |
| 保持可用 | keep-usable |
| 准备练习 | setup-exercise |
| 教学弹序 | tutorial-fixture |
| 练习射击 | practice-shot |
| 引导瞄准 | guided-aim |
| 教学输入 | tutorial-input |
| 操作校验 | action-validation |
| 教学继续 | lesson-advance |
| 结果停留 | result-pacing |
| 朗读课堂 | speak-lesson |
| 字幕同步 | synced-subtitle |
| 重听语音 | replay-narration |
| 离线朗读 | offline-voice |
| 继续课堂 | continue-lesson |
| 教学按钮 | tutorial-button |
| 退出课堂 | leave-lesson |
| 取消教学 | cancel-tutorial |

## 类型导出 (Type Exports)

- `card_gate.CardGate`（class_name）— 待机页：循环播放待机动画（没有时显示静图），底部显示后台开局费用与刷卡提示。 | keywords: card-gate, attract-screen, 刷卡入场, 等待画面
- `card_gate.VIDEO_PATH`（常量）— 待机动画 `res://art/wait_screen.ogv`，换成自己的视频时替换该文件。 | keywords: wait-video, attract-screen, 待机动画, 等待画面
- `card_gate.STILL_PATH`（常量）— 没有待机动画时显示的静态待机图。 | keywords: wait-still, attract-screen, 待机静图, 等待画面
- `card_gate.CAPTION_COLOR`（常量）— 底部费用文字的颜色 | keywords: caption-color, reader-caption, 费用文字颜色, 等待提示
- `card_gate.SETTING_KEYBOARD_CARD`（常量）— 项目设置 `terminal/keyboard_card`，待机页键盘输入就能入场的卡号（默认 1688），按真实手环走预检、起局和扣费；留空关闭 | keywords: keyboard-card-setting, card-shortcut, 键盘卡号设置, 读卡快捷键
- `card_gate.TEST_CARD`（常量）— 测试构建里不连后台、不扣费的测试卡号 8888 | keywords: test-card, card-shortcut, 测试卡号, 读卡快捷键
- `card_gate.DIGIT_GAP_MS`（常量）— 键盘输入卡号时两次按键的最长间隔（毫秒） | keywords: digit-gap, card-shortcut, 按键间隔, 读卡快捷键
- `crt_panel.CrtPanel`（class_name）— 绘制米白色桌游计分板、像素生命和回合倒计时 | keywords: table-scoreboard, crt-panel, 桌游计分板, 计分板
- `crt_panel.INK`（常量）— 计分板正文的深青色 | keywords: panel-ink, crt-panel, 面板文字, 计分板
- `crt_panel.DIM`（常量）— 计分板分隔线和空心爱心的浅色 | keywords: panel-dim, crt-panel, 面板弱色, 计分板
- `crt_panel.RED`（常量）— 生命爱心和倒计时警示的红色 | keywords: panel-red, crt-panel, 面板红色, 计分板
- `crt_panel.GREEN`（常量）— 回合进度条的绿色 | keywords: panel-green, crt-panel, 面板绿色, 计分板
- `crt_panel.HEART`（常量）— 一颗 9×8 的像素爱心：# 是心，o 是左上角的白色高光 | keywords: pixel-heart, life-icon, 像素爱心, 生命图标
- `dealer_ai.DealerAI`（class_name）— 仅根据公开信息和已知子弹选择道具或开枪目标 | keywords: dealer-ai, decision-policy, 庄家智能, 庄家决策
- `dealer_ai.SELF_SHOT_MAX_P`（常量）— 赌概率时，只有实弹概率不超过这个值才打自己（赌中空包弹能多行动一次）；再高就打对手 | keywords: self-shot-threshold, risk-control, 自残阈值, 风险控制
- `dealer_ai.SELF_SHOT_MAX_P_LAST_HP`（常量）— 自己只剩 1 点生命时更保守：几乎可以确定是空包弹才打自己，否则一枪就死 | keywords: last-hp-risk, dealer-ai, 残血风险, 庄家决策
- `dealer_ai.BEER_MIN_P`（常量）— 实弹概率落在这个区间（最拿不准）时，手里有啤酒就先退一发，看清再说 | keywords: beer-min-odds, dealer-ai, 退弹下界, 庄家决策
- `dealer_ai.BEER_MAX_P`（常量）— 优先退弹的实弹概率区间上界 | keywords: beer-max-odds, dealer-ai, 退弹上界, 庄家决策
- `game_state.GameState`（class_name）— 维护子弹、生命、道具和回合的纯规则状态 | keywords: game-state, rule-state, 游戏状态, 游戏规则
- `game_state.PLAYER`（常量）— 玩家在双方状态数组中的下标 | keywords: player-id, game-state, 玩家编号, 游戏规则
- `game_state.DEALER`（常量）— 庄家在双方状态数组中的下标 | keywords: dealer-id, game-state, 庄家编号, 游戏规则
- `game_state.MAX_ITEMS`（常量）— 每名角色能够同时持有的道具上限 | keywords: item-limit, game-state, 道具上限, 游戏规则
- `game_state.ROUNDS`（常量）— 每一局的配置：生命上限、每次装弹给双方各发几件道具 | keywords: round-config, game-state, 局数配置, 游戏规则
- `game_state.CUFF_NONE`（常量）— 手铐状态 | keywords: cuff-none, game-state, 未上铐, 游戏规则
- `game_state.CUFF_LOCKED`（常量）— 下一回合将被手铐跳过的状态 | keywords: cuff-locked, game-state, 已上铐, 游戏规则
- `game_state.CUFF_BREAKING`（常量）— 已跳过回合但暂时不能再次上铐的状态 | keywords: cuff-breaking, game-state, 挣脱手铐, 游戏规则
- `hit_overlay.HitOverlay`（class_name）— 在玩家受击时绘制并渐隐屏幕边缘的像素金星 | keywords: hit-overlay, screen-effect, 受击覆盖层, 屏幕金星
- `hit_overlay.SIZE`（常量）— 遮罩分辨率：画面 640×360 的一半 | keywords: star-mask, mask-size, 金星遮罩, 遮罩尺寸
- `hit_overlay.SHADER`（常量）— 屏幕金星的像素着色器资源 | keywords: star-shader, hit-overlay, 金星着色器, 屏幕金星
- `item_popup.ItemPopup`（class_name）— 道具说明弹窗：转动的道具模型、名称、说明和按键提示 | keywords: item-popup, item-preview, 道具弹窗, 道具预览
- `item_popup.PREVIEW_SIZE`（常量）— 预览模型最长边缩放到的尺寸（米） | keywords: preview-size, item-preview, 预览尺寸, 道具预览
- `items.Items`（class_name）— 定义全部道具标识、中文名称和效果说明 | keywords: item-catalog, items, 道具目录, 道具定义
- `items.MAGNIFIER`（常量）— 查看当前子弹的放大镜道具标识 | keywords: magnifier-id, items, 放大镜标识, 道具定义
- `items.CIGARETTE`（常量）— 恢复一点生命的香烟道具标识 | keywords: cigarette-id, items, 香烟标识, 道具定义
- `items.BEER`（常量）— 退出当前子弹的啤酒道具标识 | keywords: beer-id, items, 啤酒标识, 道具定义
- `items.BOOST`（常量）— 使下一次击发伤害加倍的拳套升级卡标识 | keywords: boost-id, items, 拳套升级卡标识, 道具定义
- `items.HANDCUFFS`（常量）— 让对手跳过回合的手铐道具标识 | keywords: handcuffs-id, items, 手铐标识, 道具定义
- `items.PHONE`（常量）— 查看未来子弹的一次性手机道具标识 | keywords: phone-id, items, 手机标识, 道具定义
- `items.INVERTER`（常量）— 翻转当前子弹类型的反转器道具标识 | keywords: inverter-id, items, 反转器标识, 道具定义
- `items.MEDICINE`（常量）— 随机恢复或扣除生命的过期药道具标识 | keywords: medicine-id, items, 过期药标识, 道具定义
- `items.ALL`（常量）— 可随机发放的全部道具标识 | keywords: all-items, items, 全部道具, 道具定义
- `items.INFO`（常量）— 按道具标识索引的中文名称与效果说明 | keywords: item-info, items, 道具说明表, 道具定义
- `main.P`（常量）— 玩家在游戏状态中的编号 | keywords: player-id, main, 玩家编号, 游戏流程
- `main.D`（常量）— 庄家在游戏状态中的编号 | keywords: dealer-id, main, 庄家编号, 游戏流程
- `main.CN_NUM`（常量）— 局数显示用的中文数字 | keywords: round-numerals, main, 局数数字, 游戏流程
- `main.LIVE`（常量）— 实弹名称的红色富文本 | keywords: live-label, main, 实弹文字, 游戏流程
- `main.BLANK`（常量）— 空包弹名称的蓝色富文本 | keywords: blank-label, main, 空包弹文字, 游戏流程
- `main.ACCENT`（常量）— 界面配色：标题和强调用暖铜色，面板是半透明的深青，按钮是灰绿，文字奶油白、描深青边 | keywords: ui-palette, theme-colors, 界面配色, 主题色
- `main.PANEL_BG`（常量）— 界面面板的半透明深青底色 | keywords: panel-background, main, 面板背景, 游戏流程
- `main.PANEL_BORDER`（常量）— 界面面板的暖铜色边框色 | keywords: panel-border, main, 面板边框, 游戏流程
- `main.TEXT`（常量）— 界面正文的奶油白颜色 | keywords: text-color, main, 正文颜色, 游戏流程
- `main.OUTLINE`（常量）— 界面文字描边的深青色 | keywords: text-outline, main, 文字描边, 游戏流程
- `main.TURN_SECONDS`（常量）— 玩家每回合的思考时间（秒），最后 10 秒每秒滴答一声，到点随机开一枪 | keywords: turn-seconds, countdown, 回合时限, 倒计时
- `main.PIXEL_FONT`（常量）— 界面使用的中文像素字体资源 | keywords: pixel-font, main, 像素字体, 游戏流程
- `main.POST_SHADER`（常量）— 三维画面显示时使用的后期着色器资源 | keywords: post-shader, main, 后期着色器, 游戏流程
- `main.WORLD_RENDER_SCALE`（常量）— 三维渲染相对 HUD 排版的尺寸倍率。 | keywords: world-render-scale, supersampled-view, 三维渲染倍率, 高清视口
- `main.FALLBACK_FONTS`（常量）— 中文像素字体之外的系统字体回退顺序 | keywords: fallback-fonts, main, 回退字体, 游戏流程
- `main.CONFIRM_SECONDS`（常量）— 刷卡后选择是否玩教学关的等待时间（秒），超时不扣费回待机页 | keywords: confirm-seconds, card-session, 教学选择时限, 刷卡会话
- `main.RESULT_SECONDS`（常量）— 结算画面停留时间（秒），之后自动回待机页 | keywords: result-seconds, card-session, 结算停留时间, 刷卡会话
- `main.HEARTBEAT_SECONDS`（常量）— 对局心跳间隔（秒） | keywords: heartbeat-seconds, card-session, 心跳间隔, 刷卡会话
- `main.POPUP_TIME_SCALE`（常量）— 道具说明弹窗打开期间的时间流速倍率 | keywords: popup-time-scale, item-popup, 弹窗时间流速, 道具弹窗
- `props.Props`（class_name）— 加载模型并提供像素材质、道具和卡通贴图 | keywords: game-props, props, 游戏模型, 模型材质
- `props.MODEL_DIR`（常量）— 模型和贴图目录（由 art 模块生成） | keywords: asset-dir, model-dir, 资源目录, 模型目录
- `props.TEXTURE_DIR`（常量）— 环境贴图与道具标签的资源根目录 | keywords: texture-dir, props, 贴图目录, 模型材质
- `props.DEALER_SKIN`（常量）— 浣熊身上受击时一起泛红的材质 | keywords: dealer-skin-keys, hit-tint, 庄家皮肤材质, 受击变色
- `props.MATERIALS`（常量）— 材质表：key → [颜色, 粗糙度, 金属度, 贴图名（空 = 无贴图）, 自发光强度（0 = 不发光）] | keywords: material-spec, material-key, 材质规格, 材质键
- `sfx.Sfx`（class_name）— 合成游戏音效并管理背景音乐和低通滤波 | keywords: game-audio, sfx, 游戏音频, 游戏音效
- `sfx.RATE`（常量）— 程序合成音效的采样率 | keywords: sample-rate, sfx, 采样率, 游戏音效
- `sfx.MUSIC`（常量）— 背景音乐：标题/结算用阴冷的氛围曲，对局中用工业节拍 | keywords: background-music, track-list, 背景音乐, 曲目表
- `sfx.MUSIC_DB`（常量）— 两首曲子的响度不一样（omen 很响），各自的播放音量让它们听起来差不多大，并且压在音效下面 | keywords: music-volume, sfx, 音乐音量, 游戏音效
- `sfx.MUSIC_BUS`（常量）— 背景音乐独立使用的音频总线名称 | keywords: music-bus-name, sfx, 音乐总线名, 游戏音效
- `sfx.OPEN_HZ`（常量）— 音乐正常播放时的低通截止频率 | keywords: open-cutoff, sfx, 正常截止频率, 游戏音效
- `sfx.MUFFLED_HZ`（常量）— 音乐压闷时的低通截止频率 | keywords: muffled-cutoff, sfx, 压闷截止频率, 游戏音效
- `sfx.SILENT_DB`（常量）— 音乐交叉淡入淡出的静音基准音量 | keywords: silent-volume, sfx, 静音音量, 游戏音效
- `table_scene.TableScene`（class_name）— 构建儿童房赌桌并执行模型交互、持枪和卡通演出 | keywords: table-scene, scene-animation, 赌桌场景, 场景演出
- `table_scene.P`（常量）— 玩家在场景双方数组中的下标 | keywords: player-id, table-scene, 玩家编号, 场景演出
- `table_scene.D`（常量）— 庄家在场景双方数组中的下标 | keywords: dealer-id, table-scene, 庄家编号, 场景演出
- `table_scene.CAMERA_POS`（常量）— 玩家视角相机的默认位置 | keywords: camera-position, table-scene, 相机位置, 场景演出
- `table_scene.CAMERA_TARGET`（常量）— 玩家视角相机默认注视的位置 | keywords: camera-target, table-scene, 相机目标, 场景演出
- `table_scene.HEAD_POS`（常量）— 庄家头部的基准位置 | keywords: head-position, table-scene, 头部位置, 场景演出
- `table_scene.SHOULDERS`（常量）— 庄家两侧肩关节的基准位置 | keywords: shoulder-anchors, table-scene, 肩部锚点, 场景演出
- `table_scene.HAND_REST`（常量）— 庄家双手平放桌面的默认位置 | keywords: hand-rest, table-scene, 平放双手, 场景演出
- `table_scene.HAND_CUFFED`（常量）— 庄家被铐时双手靠拢的位置 | keywords: hand-cuffed, table-scene, 被铐双手, 场景演出
- `table_scene.SLOT_COLS`（常量）— 道具格：每边 8 格，左右各 2×2 | keywords: slot-columns, table-scene, 道具列坐标, 场景演出
- `table_scene.SLOT_ROWS`（常量）— 玩家和庄家道具格的纵向坐标 | keywords: slot-rows, table-scene, 道具行坐标, 场景演出
- `table_scene.SLOT_FILL_ORDER`（常量）— 优先放置道具的格子顺序 | keywords: slot-fill-order, table-scene, 道具填格顺序, 场景演出
- `table_scene.ITEM_SCALE`（常量）— 桌面道具模型的统一缩放倍率 | keywords: item-scale, table-scene, 道具缩放, 场景演出
- `table_scene.SHELL_ROW_Z`（常量）— 装弹展示时子弹排列的纵向坐标 | keywords: shell-row, table-scene, 子弹展示排, 场景演出
- `table_scene.GUN_SCALE`（常量）— 拳套枪模型的统一缩放倍率 | keywords: gun-scale, table-scene, 枪械缩放, 场景演出
- `table_scene.SLOT_KEY_FONT`（常量）— 道具格键号使用的像素字体 | keywords: slot-key-font, terminal-keys, 键号字体, 终端键位
- `table_scene.GUN_DOCK_LIFT`（常量）— 枪在槽位正上方的抬升距离，供拿起和放回的竖直段使用。 | keywords: dock-lift, gun-clearance, 离槽高度, 取放净空
- `table_scene.UPPER_ARM`（常量）— 庄家的手臂：上臂、前臂长度和肘部弯曲方向（和 art/blender/build_dealer.py 一致） | keywords: arm-length, elbow-pole, 手臂长度, 肘部方向
- `table_scene.FOREARM`（常量）— 庄家前臂在解析手臂求解中的长度 | keywords: forearm-length, table-scene, 前臂长度, 场景演出
- `table_scene.ELBOW_POLES`（常量）— 控制两侧肘部向下向外弯曲的方向 | keywords: elbow-poles, table-scene, 肘部方向, 场景演出
- `table_scene.OPEN_WRIST`（常量）— 前臂接到手上的位置：张开的手、握拳的手（各自本地坐标） | keywords: open-wrist, table-scene, 张手腕点, 场景演出
- `table_scene.GESTURE_POLES`（常量）— 做手势时两边手肘往外、往前抬的方向：双爪凑到胸前时手臂从身体外侧绕过来，不从马甲里穿过去 | keywords: gesture-poles, table-scene, 手势肘部方向, 场景演出
- `table_scene.RUB_POINTS`（常量）— 第二局搓爪子时两只爪子在胸前凑到一起的位置（在肚子前面、桌沿上方） | keywords: rub-points, table-scene, 搓爪位置, 场景演出
- `table_scene.WATCH_POCKET`（常量）— 第三局掏怀表时右爪停在马甲口袋前面的位置 | keywords: watch-pocket, table-scene, 怀表口袋, 场景演出
- `table_scene.FIST_WRIST`（常量）— 握拳爪子时前臂末端的局部坐标 | keywords: fist-wrist, table-scene, 握拳腕点, 场景演出
- `table_scene.BUTT`（常量）— 拳套枪上的关键点（枪本地坐标）：托底板中心、手枪握把中心和轴向、前段枪管握持点 | keywords: gun-butt, grip-point, 枪托位置, 握把位置
- `table_scene.PISTOL_GRIP`（常量）— 拳套枪手枪握把的局部握持点 | keywords: pistol-grip, table-scene, 手枪握把, 场景演出
- `table_scene.PISTOL_GRIP_AXIS`（常量）— 拳套枪手枪握把的局部轴向 | keywords: grip-axis, table-scene, 握把轴向, 场景演出
- `table_scene.BARREL_GRIP`（常量）— 拳套枪前段枪管的局部握持点 | keywords: barrel-grip, table-scene, 枪管握点, 场景演出
- `table_scene.DEALER_GRIPS`（常量）— 庄家每个持枪姿势下两只手握哪里：[hands[0]（画面左边，庄家的右手）, hands[1]] | keywords: dealer-grips, table-scene, 庄家握点, 场景演出
- `table_scene.TINY`（常量）— 缩放动画的终点；不能是 0，否则带碰撞体或灯光的节点求逆矩阵会报错 | keywords: minimum-scale, table-scene, 最小缩放, 场景演出
- `table_scene.LAMP_POS`（常量）— 吊灯：灯罩中心和天花板上的挂点（吊灯绕挂点摆动） | keywords: lamp-position, lamp-pivot, 吊灯位置, 挂点
- `table_scene.LAMP_PIVOT`（常量）— 吊灯摆动使用的天花板挂点 | keywords: lamp-anchor, table-scene, 吊灯挂点, 场景演出
- `table_scene.LIGHT_CONE_SHADER`（常量）— 吊灯光锥着色器 | keywords: light-cone-shader, fake-volumetric, 光锥着色器, 体积光
- `table_scene.WINDOW_LIGHT_POS`（常量）— 窗外照进来的日光（窗户在 art/blender/build_room.py 的 WINDOW_CENTER） | keywords: window-light, daylight, 窗户日光, 日光
- `table_scene.TIFFANY_LIGHTS`（常量）— 书房两盏蒂凡尼吊灯灯罩的位置（和 art/blender/build_room.py 的 TIFFANY 一致），各放一盏琥珀色的暖光 | keywords: tiffany-lights, amber-lamps, 蒂凡尼灯光, 吊灯暖光
- `table_scene.FORM_STYLE`（常量）— 每局的庄家状态与开局动作说明。 | keywords: dealer-round-style, round-gesture, 庄家局名, 回合动作
- `table_scene.TORSO_NODES`（常量）— 肩膀后仰时一起移动的身体和胸针节点。 | keywords: torso-nodes, brooch-node, 躯干节点, 胸针节点
- `table_scene.WATCH_REST`（常量）— 第三局怀表在桌上的落点。 | keywords: watch-position, dealer-watch, 怀表落点, 庄家怀表
- `table_scene.HIP_PIVOT`（常量）— 躯干前后仰的支点（髋部）：受击后仰、倒下前栽都绕它转，头、肩膀、身上的装扮跟着动 | keywords: hip-pivot, torso-lean, 躯干支点, 后仰
- `table_tutorial.TableTutorial`（class_name）— 组织可操作的开枪和道具练习，管理台配朗读、提示与退出。 | keywords: table-tutorial, interactive-lesson, 桌面教学, 实操练习
- `table_tutorial.ITEM_SECONDS`（常量）— 道具练习的限时（秒）。按真实时间算：看道具说明时整个画面放慢到 1/4，这里不跟着变慢 | keywords: item-lesson-seconds, practice-time-limit, 道具练习限时, 练习时长
- `table_tutorial.LINES`（常量）— 字幕与朗读共用的文稿；每个键对应一段离线语音。 | keywords: tutorial-lines, voice-script, 教学文稿, 朗读字幕
- `table_tutorial.TITLES`（常量）— 课堂编号对应计分板的短标题。 | keywords: lesson-titles, tutorial-chapters, 课堂标题, 教学章节

## 模块功能描述 (Module Description)

- **轮盘规则**：装弹时公开实弹与空包弹的数量，顺序由规则层保存。实弹会触发出拳，空包弹只播放机械声，玩家对自己空响可继续操作。
- **出拳**：`Props.punch_gun()` 加载独立的 `Body`、`Pump`、`Hatch`、`Glove` 和 `Spring`。拿枪、瞄准、空响和退弹时仓盖闭合，拳套与弹簧隐藏。实际出拳时盖先翻开，弹簧带拳套伸向目标，随后收回关盖。
- **枪槽取放**：`GunDock` 按导入模型定位枪的静止姿势，鼠标悬停时独立槽边 `GunSlotRim` 发出暖色高亮。枪先直上离槽再进入手持姿势，回槽时从正上方降下；同时到来的取放请求依次执行。
- **拳套升级卡**：`Items.BOOST` 沿用模型标识 `saw`。使用后计分板提示 `伤害×2`，枪的外观维持闭合。下一次扣扳机即消耗，实际出拳时拳套放大到 1.4 倍、扣两颗心，空响扣零。
- **浣熊庄家**：本体是图生 3D 模型转换来的，`boss_*` 材质带烘焙的贴图和法线贴图（`Props.material` 发现同名加 `_n` 的贴图就当法线用）；受击时 `_set_dealer_flush` 通过 `Props.set_dealer_tint` 让全身泛红再退回。躯干随上身后仰，前臂与握枪的爪子由两段 IK 摆放。三局开场依次点头、搓爪子与放下怀表。原来的「挽袖」要一只手横过身体去够另一只手臂，这个模型手臂短、肚子圆，怎么摆都会从马甲里穿出来，所以第二局改成双爪在胸前搓三下（`_gesture_pole` 让手肘往外往前抬，手臂从身体外侧绕过来）。五角星烘在躯干上，扶正胸针只有手的动作。玩家中拳时 `dealer_laugh` 推动头部的 `Smile` 形变：眯眼咧嘴、头一点一点憋笑、肩膀跟着颤。中普通拳后放回枪并扶正胸针，中重拳时椅子后滑再回到桌边，同时头顶冒星。
- **画面**：以 1280×720 为基准渲染，`window/stretch/aspect="expand"` 让非 16:9 屏幕也铺满不留黑边、不拉伸（如 16:10 为 1280×800）：HUD 逻辑尺寸随之扩展（短边 360），`main._fit_to_viewport` 重新摆放贴边元素，镜头在更高的屏幕上加大垂直视角，待机视频按比例铺满裁边。三维开启 2 倍 MSAA。道具用高清贴图与线性各向异性采样，环境继续使用原有的贴图与采样。窗光、暖色吊灯和灰绿地毯构成桌游室。受击时以星星、镜头晃动和击打声提示结果。
- **音频**：标题与结算播放 Bleak Terminal，对局播放 Omen；瞄准停顿期间通过 Music 总线压低音乐，出拳或空响后恢复。
- **教学关**：刷卡后选择玩教学时依次进行开枪与博弈、道具练习。道具练习把八件道具一次摆上桌，限时 30 秒（按真实时间算，看说明时的慢动作不延长它），倒计时显示在计分板上、最后 10 秒滴答；按数字键看说明时念一句讲解，再按一次使用，八件都试过、时间到或随时按开枪键就开局。演出播放时按开枪键会记着，演出一完就开局。教学使用正式对局的规则和动画，等待玩家完成操作并关闭回合计时。字幕随台配语音切换，可重听；每步结果页按开枪键继续、放枪键跳过剩余教学直接开局。
- **触发方式**：桌面交互由节点树内的 Godot 信号连接，无外部注册入口。
- **刷卡会话**：待机页循环播放 `art/wait_screen.ogv`（缺失时显示 `art/wait_screen.png`），底部显示「开始游戏需要小丑币：N」，N 由 `scripts/terminal` 从后台本机位规则取得。刷手环 → 开局预检（失败在待机页说明原因）→ 显示余额与本局费用并询问教学（开枪键玩、放枪键跳过，30 秒无操作回待机页且不扣费）→ 起局扣费并每 60 秒心跳 → 教学/对局 → 终局上报得分并展示奖励与余额 → 15 秒或按开枪键回待机页。待机页用键盘打出 `terminal/keyboard_card` 的卡号（默认 `1688`，主键盘、小键盘数字都行，间隔不超过 3 秒）等同刷了这张卡号的手环，正式包同样生效；测试构建里打出 `8888` 是不连后台的测试卡，正式包不响应。读卡器离线时每 12 秒重试。
- **得分**：满分 100，按三局赢下时剩余心数之和占三局心数上限之和（2+4+6）的比例四舍五入，输掉或没打到的局记 0。
- **终端按键**：项目设置的输入映射 `terminal_item_1`–`terminal_item_8`（默认数字键 1–8 与小键盘 1–8）、`terminal_shoot`（默认 J）、`terminal_holster`（默认 K），不使用 Alt、Ctrl、Win、F 键、Esc、Tab 等系统组合。道具键对应玩家一侧 8 个格子：左 2×2 为 1–4、右 2×2 为 5–8，格子近角印有编号。第一次按弹出道具说明（时间放慢到 1/4，倒计时同样变慢），再按同一键使用，放枪键收起。放枪键负责拿枪和放枪：没拿枪时按一下拿起（枪口默认对庄家），持枪时再按放回槽里；持枪时 1–4 对准自己、5–8 对准庄家；开枪键只负责出拳，没拿枪时按它只提示先拿枪。鼠标点击仍可直接操作。

- **索引覆盖**：函数清单覆盖全部命名函数和类，类型导出覆盖全部类与公开常量；关键词与源码文档逐字一致。Godot 场景信号只在本地节点树中连接，不注册到外部事件总线。
