# 拳套轮盘

在日光桌游室里与浣熊庄家对战。双方轮流拿起同一把拳套枪，决定朝自己还是对方扣扳机。每次装弹会公布两类子弹的数量，下一发的结果由隐藏顺序决定。

![日光桌游室、浣熊庄家与闭合的拳套枪](docs/screenshot.png)

![拿起拳套枪选择目标](docs/screenshot-aim.png)

枪身采用木握把和黄铜仓盖。桌面中央的开放枪槽让枪平放在绒布下方，悬停槽边亮起，点击后枪先直上抬出。空响只有一声咔哒，出拳时才打开仓盖，藏在里面的弹簧拳套伸出去再收回。桌上的**拳套升级卡**画着拳头和升级箭头，使用后下一次出拳扣两颗心，空响也会消耗。

标题菜单的「教学关」分为「开枪与博弈」和「道具练习」。前者上手拿枪、选择目标，练习根据公开弹数判断风险；后者逐件实操八种道具。两篇都有台湾华语语音和字幕，可以重听或分开进入。

直接双击 `拳套轮盘.exe`，游戏会自动启动同目录的 `ChedunGameLauncher.exe` 读卡控件。待机封面下方显示费用和刷卡提示，币数在 `project.godot` 的 `config/joker_coin_cost` 中设置，默认显示 `n`。刷卡或连续输入 `8888` 进入标题菜单。菜单中的「读卡测试」只显示卡号末四位。通用 Godot 插件与接入说明见 [chedun_card_reader](addons/chedun_card_reader/module.md)。

浣熊庄家三局依次点头、挽袖和把怀表扣在桌上。普通受击后扶正胸针，重拳会把它和椅子一起滑向后方，回神后再回到桌前。

![浣熊庄家、拳套出击和第三局怀表](docs/dealer_forms.png)

项目使用 Godot 4.7，已在 4.7.1 验证。桌游室、枪和角色由 Blender 脚本生成，计分板使用 Fusion Pixel 中文字体，三维画面以 1280×720 渲染，道具使用高清标签与平滑采样。背景音乐仍是 Ruskerdax 在 OpenGameArt 发布的 CC0 曲目 Bleak Terminal 与 Omen。

---

## Steam 上的同类游戏（调研）

| 游戏 | Steam 上线 | 核心玩法 | 对本作的参考 |
|---|---|---|---|
| [**Buckshot Roulette**（恶魔轮盘）](https://store.steampowered.com/app/2835570/Buckshot_Roulette/) | 2024-04-04，作者 Mike Klubnika | 地下夜店里和「庄家」用 12 号霰弹枪玩俄罗斯轮盘。实弹/空包弹数量公开、顺序随机；道具（放大镜、香烟、啤酒、手锯、手铐等）可以看弹、回血、退弹、加伤害、让对手跳过回合 | **核心规则的主要参考**：回合制、打自己空包弹可以连续行动、道具体系、三局递进 |
| **Liar's Bar**（骗子酒馆） | 2024 抢先体验 | 2–4 人联机吹牛：出牌（Liar's Deck）或叫骰（Liar's Dice）。撒谎被抓或者质疑错了，就要拿左轮对自己扣一次扳机（6 个弹巢 1 发子弹） | 「赌桌 + 惩罚开枪」的氛围；以后可以加一个吹牛模式 |
| [**Headshot Roulette**](https://store.steampowered.com/app/3445070/) | 2025-06-28 | 最多 4 人联网的霰弹枪轮盘，带语音 | 多人联机方向 |
| [**Russian Roulette: Online**](https://store.steampowered.com/app/2747720/Russian_Roulette_Online/) | 2024-09-27 | 最多 15 人一桌的俄罗斯轮盘大厅 | 大厅、多人淘汰 |
| [**The Russian Roulette Game : PR**](https://store.steampowered.com/app/2874860/The_Russian_Roulette_Game__PR/) | 2024-04-01（抢先体验） | 4 人大厅 + 少量道具 | — |
| [**99 Lives - Russian Roulette**](https://store.steampowered.com/app/4297590/99_Lives__Russian_Roulette/) | 2026-01-26 | 单人，6 个弹巢、3 个对手 | 多对手的单机模式 |

> 说明：开发环境无法直接访问 Steam 商店，上表来自网页搜索结果（IGN/PCGamesN/GamingOnLinux/Wikipedia 等报道和 Steam 链接）。价格和评价请以商店页面为准。

**结论**：最接近「枪毙游戏」的是 *Buckshot Roulette*：一对一、回合制、靠计数和道具博弈，单人就能玩，用 Godot 2D 实现起来也最合适。本作采用这一套核心玩法，题材、美术、数值和部分道具效果是自己做的。

---

## 规则

- 每次装弹会公布 **实弹** 和 **空包弹** 的数量（2–8 发），然后随机排列装进枪里。
- 轮到你时，可以先使用任意数量的道具，再选择：
  - **向自己开枪**：空包弹 → 你继续行动；实弹 → 你受伤，回合结束。
  - **向庄家开枪**：不管结果如何，回合都交给对方。
- 子弹打完会重新装弹并发放道具，每次装弹后由你先手。
- 你每回合有 **30 秒**（用道具的演出时间不算）。最后 10 秒计分板变红、开始滴答；时间到，枪会随机对着你或庄家走火。
- 一共三局，生命和道具逐局增加：

  | 局 | 生命 | 每次装弹发放道具 |
  |---|---|---|
  | 第一局 | 2 | 0（只有运气） |
  | 第二局 | 4 | 2 |
  | 第三局 | 6 | 4 |

- 生命归零就输掉本局。连赢三局完成挑战。每人最多同时持有 8 件道具。

### 道具

| 道具 | 效果 |
|---|---|
| 放大镜 | 查看枪膛里当前这一发 |
| 香烟 | 生命 +1（满血时不能用） |
| 啤酒 | 退出当前这一发，双方都能看到是什么 |
| 拳套升级卡 | 下次出拳扣两颗心，空响也会消耗 |
| 手铐 | 对手跳过下一回合（挣脱之前不能再铐） |
| 一次性手机 | 告诉你之后某一发是什么 |
| 极性反转器 | 当前这一发实弹 ↔ 空包弹 |
| 过期药 | 50% 生命 +2，50% 生命 −1 |

### 庄家 AI

庄家只能用公开信息做决定：装弹时公布的数量、已经亮出来的子弹、谁用过极性反转器（看不到翻成了什么），以及自己用放大镜或手机看到的子弹。它不会偷看枪膛。大致策略：能回血先回血 → 不知道当前这一发就用放大镜或手机 → 确定是实弹就上手铐、用升级卡、打你 → 确定是空包弹就反转或者打自己 → 什么都不知道就按概率赌：最拿不准时先喝啤酒退一发；空包弹更可能就先反转再打你；实弹概率过半就打你；只有空包弹把握很大时（实弹概率 ≤ 1/3，它自己只剩 1 滴血时 ≤ 15%）才会打自己换一次额外行动，五五开不会赌。

和改进前的 AI 对打 6000 局：新 AI 胜率 61%，并且一次都没有把自己打死（旧 AI 每 3000 局约 380 次）。

---

## 运行

1. 安装 [Godot 4.7.1](https://godotengine.org/download)（标准版，不需要 .NET）。
2. 用 Godot 打开本目录的 `project.godot`，按 **F5** 运行。游戏以 1280×720 渲染，并按窗口大小等比例显示。

操作：**点击桌上自己这边的道具**来使用；**点击霰弹枪**把枪拿起来，再选「向庄家开枪」或「向自己开枪」，也可以「放下枪」回去用道具。鼠标停在道具上会显示说明。

## 测试

```bash
# 首次需要先导入一次，生成 class_name 缓存
godot --headless --path . --import

# 规则单元测试 + 400 局 AI 自我对战
godot --headless --path . -s tests/run_tests.gd

# 加载真实场景，加速自动对局（至少 3 局，并且保证有一局打到了发道具的回合），检查流程不会卡死或报错
xvfb-run -a godot --path . --rendering-driver opengl3 -s tests/ui_autoplay.gd
# 也可以用 --headless 跑，但 Godot 4.3 的空渲染器会对程序生成的网格刷
# "mesh_get_surface_count" 错误。这是引擎在无头模式下的问题，用真实渲染器跑时没有这个错误。
```

## 目录结构

```
project.godot            工程配置（1280×720 渲染，GL Compatibility）
scenes/main.tscn         主场景（界面和 3D 场景都在代码里搭建）
scripts/
  game_state.gd          纯规则：子弹、生命、道具、回合、手铐，不依赖节点
  dealer_ai.gd           庄家 AI
  items.gd               道具定义（名称、说明）
  main.gd                游戏流程（async/await）、像素 HUD、菜单、后期特效调度；局与局之间庄家换装，顿帧等受击演出
  table_scene.gd         3D 场景：房间、吊灯（摆动、光锥、金色亮点）、庄家浣熊（三套装扮、受击迸星星贴创可贴、晕倒与换装）、枪、子弹、道具的摆放、动画、火光硝烟和鼠标拾取
  hit_overlay.gd         玩家中弹时画面四周冒出来的像素金星
  props.gd               材质表和模型入口：加载 art/models 的 glb，按材质名换上 art/textures 的像素贴图；星星、创可贴贴图
  crt_panel.gd           左上角计分板（奶油色玩具液晶屏、像素小红心）
  sfx.gd                 程序合成音效；背景音乐播放、交叉淡入淡出、开枪前的低通压闷
shaders/
  post.gdshader          后期：抖动、色阶量化、暖色调、提亮暗部、饱和度、淡暗角、受击色差、闪光/变暗
  light_cone.gdshader    吊灯下的加色光锥（代替体积雾）
  hit_overlay.gdshader   屏幕金星：一颗颗冒出来、一闪一闪的四角星
art/                     美术资源和生产管线（见 art/module.md）
  models/                Blender 导出的 glb：霰弹枪、霰弹、8 种道具、庄家浣熊（三套装扮的部件都在一个 glb 里）、赌桌（带星星贴花）、吊灯、儿童游戏房
  textures/              像素贴图（64–256px）
  music/                 背景音乐（CC0，OGG）
  blender/               建模脚本（kit.py 共用工具 + build_*.py）、贴图加工脚本 process_textures.py 和程序绘制贴图的 paint_textures.py
  source/                Codex 生成的概念图和贴图原图、建模预览图（Godot 不导入）
fonts/                   Fusion Pixel 12px 中文像素字体 + OFL 许可证
tests/
  run_tests.gd           规则测试
  ui_autoplay.gd         场景自动对局测试（可选截图）
```

## 重新生成美术资源

需要 [Blender 4.5 LTS](https://www.blender.org/download/lts/)（便携版即可）。在仓库根目录：

```bash
# 原图 → 像素贴图；再程序绘制桌游室和小熊用的贴图
blender -b --factory-startup --python art/blender/process_textures.py
blender -b --factory-startup --python art/blender/paint_textures.py
# 建模并导出 glb（每个脚本同时把检查图渲染到 art/source/previews/）
blender -b --factory-startup --python art/blender/build_shotgun.py   # 还有 build_shell / build_items / build_dealer / build_room
# 让 Godot 重新导入
godot --headless --path . --import
```

没有 Blender 也可以用 PyPI 上的 `bpy==4.5.*`（Python 3.11）跑这些脚本，具体命令和注意事项见 `art/module.md`。坐标、节点名、材质名的约定也在那里。

## 以后可以做

- 吹牛模式（参考 Liar's Bar）：出牌 + 左轮惩罚
- 本地双人 / 联机多人（参考 Headshot Roulette）
- 难度选择、无尽模式和排行榜
- 导出 Windows / Web 版本
- 开局的公文包发道具动画
