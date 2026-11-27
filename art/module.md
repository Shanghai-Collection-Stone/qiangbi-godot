# art 模块

## 模块名称 (Module Name)

art · 美术资源与生产管线

## 概述 (Overview)

项目的 3D 模型、像素贴图和生产脚本。Blender 生成暖色书房、拳套枪与桌面道具，并把图生 3D 得到的浣熊模型转换成游戏用的庄家，Godot 通过命名材质映射加载资源。

## 文件清单 (File List)

- `blender/kit.py` — Blender 图元、坐标、材质、UV、GLB 导出和预览。
- `blender/process_textures.py` — 加工原始贴图，并将道具标签输出为每边 256–512 像素的高清版本。
- `blender/paint_textures.py` — 书房的墨绿暗纹墙纸、窗外树林、金框油画、蒂凡尼彩色玻璃、棋盘，以及木地板、罗盘星纹、升级卡图案。
- `blender/build_shotgun.py` — 虚构拳套枪的机身、护木、仓盖、拳套和弹簧 → `models/shotgun.glb`。
- `blender/build_shell.py` — 轮盘弹匣用的独立弹壳 → `models/shell.glb`。
- `blender/build_items.py` — 八件桌面道具，含拳套升级卡 → `models/items/<id>.glb`。
- `blender/build_dealer.py` — 把图生 3D 的浣熊 `source/ai/boss.glb` 分块、减面、烘焙贴图，摆成游戏用的头、躯干、手臂和手，加上铆钉红皮椅和怀表 → `models/dealer.glb`、`textures/boss_*.png`。
- `blender/build_room.py` — 照待机页布置的暖色书房、带内嵌枪槽的绒布桌与蒂凡尼吊灯 → `models/room.glb`、`models/table.glb`、`models/lamp.glb`。
- `models/`、`textures/` — 运行时生成资产。 `source/` — 概念图、原始贴图和生成预览。
- `source/ai/boss.glb` — 图生 3D 工具生成的浣熊原模型（约 200 万面、68 MB、A 字站姿），只给 `build_dealer.py` 当输入；`source/` 下有 `.gdignore`，Godot 不会导入它。
- `music/` — CC0 背景音乐。
- `wait_screen.ogv` — 待机页循环视频（1280×720、24 帧/秒、10 秒、无音轨 Theora），由 `source/concepts/wait_screen/wait_screen_source.mp4`（Gemini 生成）原样转码；换视频时用 ffmpeg 转成无音轨 Theora 覆盖此文件。
- `wait_screen.png` — 没有待机视频时显示的静态待机图（视频第一帧）。
- `roulette_cover.png` — 旧版 Godot 渲染的待机封面，已由 `wait_screen` 取代，保留备用。
- `tutorial_voice/` — 教学台配 MP3 与生成流程，索引见 `tutorial_voice/module.md`。

## 函数清单 (Function List)

- `build_dealer.create_materials()` — 创建庄家用到的命名材质（颜色和 Props.MATERIALS 一致，只用于预览）。 | keywords: dealer-materials, named-materials, 行刑人材质, 命名材质
- `build_dealer.smoothstep(a, b, x)` — x 从 a 到 b 时由 0 平滑升到 1（a > b 时反过来由 1 降到 0）。 | keywords: smoothstep, soft-threshold, 平滑阶跃, 软边界
- `build_dealer.to_game(p)` — 原模型坐标的点换成游戏（Godot）坐标。 | keywords: model-to-game, place-point, 模型到游戏, 换算坐标
- `build_dealer.to_blender_matrix()` — 把原模型坐标放大并平移到游戏位置的 4×4 矩阵（作用在 Blender 坐标上）。 | keywords: model-placement, scale-offset, 模型摆放矩阵, 缩放平移
- `build_dealer.godot_matrix(basis, origin)` — 把 Godot 坐标里的线性变换（3×3）和平移换成作用在 Blender 坐标上的 4×4 矩阵。 | keywords: godot-to-blender-matrix, basis-convert, 变换矩阵换算, 基变换
- `build_dealer.only(obj)` — 只选中给定的物体，第一个设为活动物体。 | keywords: select-only, set-active, 单独选中, 设为活动
- `build_dealer.place(obj, matrix)` — 把网格的顶点整体变换一次（写进网格），物体自己的变换保持不动。 | keywords: transform-mesh, bake-transform, 变换网格, 写入变换
- `build_dealer.read_triangles(obj)` — 读出一个全是三角面的网格：返回 (顶点坐标, 每个三角面的三个顶点下标, 每个三角面的三个 UV)，没有 UV 时全填 0。 | keywords: read-triangles, mesh-arrays, 读取三角面, 网格数组
- `build_dealer.load_source(path)` — 导入原模型并应用变换，返回网格物体。 | keywords: load-source, import-model, 导入原模型, 导入模型
- `build_dealer.clean_shell(src)` — 把原模型重新网格化成一张干净的封闭表面（没有贴图），再三角化。 | keywords: voxel-remesh, clean-shell, 体素重建, 干净表面
- `build_dealer.classify(centers)` — 按三角面中心的位置（原模型坐标）分块，返回 {块名: 布尔数组}。 | keywords: classify-faces, split-parts, 三角面分块, 拆分部件
- `build_dealer.make_mesh(name, co, corners, uv, mask, material)` — 用选中的三角面新建一个网格物体（带原来的 UV；material 给了就挂上）。 | keywords: mesh-from-faces, extract-part, 三角面建网格, 提取部件
- `build_dealer.make_low(low, triangles, cell)` — 把干净表面上切下来的一块减到 triangles 个三角面，重新展 UV；cell 给了就把 UV 缩进三列两行图集里的那一格。 | keywords: decimate-unwrap, low-poly-part, 减面展UV, 低模部件
- `build_dealer.bake(high, low, color, normal)` — 把高模的颜色和表面起伏烘到低模的贴图里（多块共用一张图时不清空已有内容）。 | keywords: bake-maps, high-to-low, 烘焙贴图, 高模到低模
- `build_dealer.save_image(img, name)` — 把烘好的贴图存成 art/textures/<name>.png。 | keywords: save-baked, write-texture, 保存烘焙图, 写贴图
- `build_dealer.bake_parts(source_path)` — 导入原模型，分块、减面、烘焙并存好贴图，返回 {块名: (还在原模型坐标里的低模, 贴图名)}。 | keywords: bake-parts, convert-source, 烘焙各块, 转换原模型
- `build_dealer.smile_offset(p)` — 头上一点（原模型坐标）在「笑」这个形变里的位移（原模型单位）：嘴角往上往外提、两腮鼓起往上推、下眼睑往上收（眼睛眯起来）、上眼睑稍微往下压。 | keywords: smile-offset, expression-morph, 笑的位移, 表情形变
- `build_dealer.add_smile(head)` — 给头加一个叫 Smile 的形态键（导出成 glTF 的变形目标），游戏里从 0 推到 1 就是咧嘴笑。 | keywords: smile-shape-key, morph-target, 笑的形态键, 变形目标
- `build_dealer.unit_segment(obj, start, end, length)` — 把手臂的一段摆成游戏用的样子：沿 Godot 本地 Y 轴、原点居中，start→end 这一段正好占 -0.5..0.5。 | keywords: unit-arm-segment, canonical-bone, 单位手臂段, 规范骨段
- `build_dealer.flat_hand(obj, wrist, tip, side)` — 把一只手摆成平放在桌上的样子（Godot 本地坐标）：手背朝上、手指朝 +Z（玩家那边）、掌心中点在原点上方。 | keywords: flat-hand, palm-down, 平放的手, 掌心朝下
- `build_dealer.chair_half_width(y)` — 红皮椅靠背在高度 y 处的半宽：两侧往上略微外张，顶上收成一道圆弧。 | keywords: chair-outline, backrest-width, 椅背轮廓, 靠背宽度
- `build_dealer.build_chair(mats)` — 构建铆钉红皮椅：深色木框、菱形拉扣的皮面靠背、沿边一圈黄铜钉，皮面坐垫和扶手。 | keywords: dealer-chair, armchair, 行刑人椅子, 扶手椅
- `build_dealer.build_watch(mats)` — 构建第三局扣在桌上的黄铜怀表。 | keywords: pocket-watch, dealer-accessories, 怀表, 庄家配饰
- `build_dealer.assemble(lows, mats)` — 把烘好的各块摆成游戏用的节点：头、躯干（带肩头圆球）、单位长度的手臂段、肘部圆球、平放的手、握枪的手、眼睛高光和五角星的定位点，再加上红皮椅和怀表。 | keywords: assemble-dealer, game-nodes, 组装庄家, 游戏节点
- `build_dealer.solve_elbow(shoulder, wrist, pole)` — 两段手臂的解析 IK（和 table_scene.gd 的 _solve_arm 同一算法）：返回肘部位置，够不着时沿直线拉长。 | keywords: two-bone-ik, elbow-solve, 两段IK, 肘部求解
- `build_dealer.place_segment(obj, start, end)` — 仅为预览把单位长的手臂段摆到两点之间（Godot 坐标）。 | keywords: preview-segment, place-between, 预览手臂段, 两点摆放
- `build_dealer.render_previews(objects, points)` — 渲染检查图：双手搭在桌边的玩家视角、头部正面，以及平放的手和握枪的手。 | keywords: dealer-previews, visual-inspection, 行刑人预览, 视觉检查
- `build_dealer.main()` — 重置场景，把原模型转成各块并烘好贴图，组装成游戏节点导出，打印要同步到游戏脚本的坐标，最后渲染预览。 | keywords: build-dealer, export-dealer, 构建行刑人, 导出行刑人
- `build_items.make_materials()` — 创建八件道具使用的命名材质 | keywords: item-materials, material-keys, 道具材质, 材质键
- `build_items.torus(name, major, minor, center, mat, major_segments, minor_segments, rot)` — 创建以 Godot y 为法线的低模圆环 | keywords: torus-ring, low-poly-ring, 圆环, 低模环
- `build_items.polygon_prism(name, outline, bottom, top, mat)` — 把 Godot xz 平面轮廓挤成指定高度的薄实体 | keywords: polygon-prism, custom-outline, 多边形棱柱, 自定义轮廓
- `build_items.label_quad(name, width, length, y, center, mat, top_toward_negative_z)` — 将整张标签映射到朝上的矩形面，保持原始 UV 方向。 | keywords: label-quad, full-image-uv, 标签面, 整图UV
- `build_items.label_disk(name, radius, y, center, mat, segments)` — 创建中心映射到 UV 中心、外缘映射到半径 0.5 的圆形标签盘 | keywords: label-disk, radial-uv, 圆盘标签, 径向UV
- `build_items.finish_item(parts, item_id)` — 合并部件、清理材质槽并把原点设到底面中心 | keywords: finish-item, single-root, 完成道具, 单根节点
- `build_items.build_magnifier(m)` — 构建平放的镀铬放大镜 | keywords: build-magnifier, tabletop-prop, 构建放大镜, 桌面道具
- `build_items.build_cigarette(m)` — 构建打开、凹皱并露出香烟的烟盒 | keywords: build-cigarette, open-cigarette-pack, 构建香烟, 打开烟盒
- `build_items.build_beer(m)` — 构建带凹痕、卷边和拉环的立式啤酒罐 | keywords: build-beer, dented-can, 构建啤酒, 凹陷罐
- `build_items.ring_prism(name, outer, inner, bottom, top, mat)` — 带洞的薄实体：outer、inner 是点数相同的 Godot xz 轮廓（同向），之间的环形区域挤出成 bottom..top 的厚度 | keywords: ring-prism, holed-outline, 带孔棱柱, 镂空轮廓
- `build_items.rounded_outline(cx, cz, half_x, half_z, power, segments)` — Godot xz 平面上的圆角矩形轮廓（超椭圆） | keywords: rounded-outline, superellipse, 圆角轮廓, 超椭圆
- `build_items.build_boost(m)` — 生成印有拳头和向上升级箭头的纸牌。 | keywords: build-boost, upgrade-card, 构建强化道具, 升级卡片
- `build_items.build_handcuffs(m)` — 构建双环、锁盒、齿臂和交错链节的手铐 | keywords: build-handcuffs, chained-rings, 构建手铐, 链接双环
- `build_items.build_phone(m)` — 构建贴有整面屏幕键盘标签的廉价直板手机 | keywords: build-phone, candybar-phone, 构建手机, 直板机
- `build_items.build_inverter(m)` — 构建带发光环、面板、按钮和线缆头的极性反转器 | keywords: build-inverter, glowing-device, 构建反转器, 发光装置
- `build_items.build_medicine(m)` — 构建琥珀药瓶、环绕标签、防滑盖和散落药片 | keywords: build-medicine, pill-bottle, 构建药瓶, 过期药
- `build_items.render_isolated(obj, item_id)` — 隐藏其余模型并渲染单件三分之四俯视近景 | keywords: isolated-preview, item-closeup, 单件预览, 道具近景
- `build_items.main()` — 生成、导出、统计并预览全部八件道具 | keywords: build-all-items, export-previews, 构建全部道具, 导出预览
- `build_room.create_materials()` — 创建本脚本使用的全部命名材质（颜色和 Props.MATERIALS 一致，只用于预览）。 | keywords: room-materials, named-materials, 房间材质, 命名材质
- `build_room.add_torus(name, major_radius, minor_radius, center, axis, mat, major_segments, minor_segments)` — 创建沿指定 Godot 轴向的低模圆环。 | keywords: torus-primitive, ring-mesh, 圆环图元, 环形网格
- `build_room.add_beam(parts, name, start, end, radius, mat, segments)` — 在两个 Godot 坐标点之间添加圆柱梁并收集到部件列表。 | keywords: point-beam, cylinder-link, 点间圆梁, 圆柱连接
- `build_room.finish_join(parts, name, origin, uv_groups)` — 合并逻辑部件、设置原点，并按材质名应用盒式 UV。 | keywords: logical-join, origin-uv, 逻辑合并, 原点贴图
- `build_room.flat_face(name, coords, mat, uvs, facing)` — 一张平面多边形（Godot 坐标点列），法线朝 Godot 方向 facing（游戏里背面不画，所以要朝向镜头）。 | keywords: flat-face, facing-normal, 平面多边形, 朝向法线
- `build_room.build_gun_slot(mats)` — 构建带木质槽边、握把凹口和下沉托板的绒布台面。 | keywords: inset-gun-slot, recessed-felt, 内嵌枪槽, 下沉绒布
- `build_room.build_table(mats)` — 构建中央内嵌枪槽、持枪定位节点与木质包边赌桌。 | keywords: build-table, roulette-table, 构建赌桌, 轮盘赌桌
- `build_room.build_tiffany(mats, name, center, radius)` — 一盏蒂凡尼吊灯：彩色玻璃圆顶灯罩、黄铜底边和一圈流苏、里面的灯泡，链子一直挂到天花板。 | keywords: tiffany-lamp, stained-glass-shade, 蒂凡尼吊灯, 彩色玻璃灯罩
- `build_room.build_lamp(mats)` — 构建赌桌正上方的蒂凡尼吊灯（单独导出，游戏里绕挂点摆动）和独立灯泡子节点。 | keywords: build-lamp, pendant-lamp, 构建吊灯, 吊灯灯罩
- `build_room.make_poster(mats, center, size)` — 椅子后面墙上的金框油画：暖金色天空下的墨绿山丘。 | keywords: oil-painting, gilded-frame, 金框油画, 镀金画框
- `build_room.build_floor_walls(mats)` — 构建深色木地板、墨绿暗纹墙纸、深色木护墙板（带竖向分格、腰线、踢脚和顶线）和木天花板。 | keywords: room-shell, wainscot-walls, 房间外壳, 护墙板
- `build_room.build_window(mats)` — 后墙左边的大窗：窗外是阳光下的树林和远处的尖塔，深色木窗框分成三列四行；两边垂着墨绿丝绒窗帘，用黄铜流苏绳束在窗边，顶上一条丝绒帷幔和黄铜窗帘杆。 | keywords: daylight-window, velvet-curtains, 窗户, 丝绒窗帘
- `build_room.build_cabinet(mats)` — 窗下的深色木矮柜：两排六个抽屉带黄铜拉手，柜顶左边几摞书、中间一排立着的书，右边是黄铜浑天仪。 | keywords: window-cabinet, armillary-sphere, 窗下矮柜, 浑天仪
- `build_room.wood_uv(obj, size)` — 给一块木件单独做盒式 UV（合并前做，免得把画布、窗景、棋盘这些自带 UV 的面一起覆盖掉）。 | keywords: wood-uv, per-part-uv, 木件UV, 单件投影
- `build_room.bookcase_box(parts, frame, name, u, v, w, mat, rot, bevel)` — 在书柜自己的坐标里放一个盒子：u 沿着书柜、v 向上、w 朝屋里，各给 (起, 止)。 | keywords: bookcase-box, local-frame, 书柜盒子, 书柜坐标
- `build_room.fill_books(parts, frame, rng, mats, u0, u1, v0, v1, depth)` — 在书柜一格里从左到右塞满书：宽窄、高矮、颜色随机，偶尔空一点，大半的书脊上有两道金色烫印。 | keywords: fill-books, shelf-books, 摆满书, 书格
- `build_room.bookcase(parts, frame, rng, mats, length, depth, bays, shelves, specials)` — 一整面到顶的书柜：背板、两侧和分隔板、一层层隔板、顶上的檐口和底座，每格摆满书。 | keywords: bookcase, library-shelves, 书柜, 整面书墙
- `build_room.chess_piece(parts, name, at, mat, kind)` — 一枚车削出来的国际象棋棋子：pawn、rook、king 三种轮廓。 | keywords: chess-piece, lathe-piece, 国际象棋子, 车削棋子
- `build_room.build_bookcases(mats)` — 后墙右边和右墙上到顶的书柜，摆满彩色皮面书；后墙那面的格子里还有一块斜靠的棋盘、一排国际象棋和一只宝箱。 | keywords: library-wall, bookcases, 书墙, 书柜组
- `build_room.vine(parts, rng, mats, start, length, sway)` — 一根从 start 往下垂的常春藤：细茎左右摆着往下，两边交错长出心形小叶子。 | keywords: ivy-vine, hanging-leaves, 常春藤, 垂叶
- `build_room.build_ivy(mats)` — 书柜顶上、窗帘杆两头和左上角垂下来的几串常春藤，每个垂挂点再堆一团叶子。 | keywords: ivy-clusters, greenery, 常春藤丛, 绿植
- `build_room.build_plant(mats)` — 左后墙角一盆高高的宽叶绿植（陶盆），叶子朝屋里伸展。 | keywords: potted-plant, corner-greenery, 墙角绿植, 陶盆
- `build_room.build_rug(mats)` — 桌子底下的圆地毯：暗红底配一圈黄铜色花边。 | keywords: round-rug, concentric-rings, 圆地毯, 同心圆
- `build_room.build_room(mats)` — 汇总暖色书房全部顶层逻辑节点：地板墙面、窗户窗帘、矮柜、书柜、油画、两盏蒂凡尼吊灯、常春藤、绿植和地毯。 | keywords: build-room, room-assembly, 构建房间, 房间装配
- `build_room.render_all_previews(table, lamp, room_objects)` — 从玩家、桌面、房间全景和书柜机位渲染检查图。 | keywords: preview-angles, scene-review, 预览角度, 场景检查
- `build_room.main()` — 重置场景，构建、导出模型，打印预算并渲染预览。 | keywords: build-entry, export-assets, 构建入口, 导出资产
- `build_shell.hull_mesh(mat)` — 生成带柱面标签 UV 的塑料壳体和六瓣内凹星形折口 | keywords: shell-hull, star-crimp, 霰弹塑料壳, 星形折口
- `build_shell.ordered_slots(obj, materials)` — 按 hull、brass 的稳定顺序去重并重建霰弹材质槽 | keywords: shell-material-order, surface-slots, 霰弹材质排序, 表面槽位
- `build_shell.build_shell()` — 组合塑料壳、黄铜底座、宽底缘与底火为单一 Shell 网格 | keywords: build-shell, twelve-gauge, 构建霰弹, 十二号口径
- `build_shell.render_shell(shell)` — 渲染一张显示红色壳身、黄铜底座和折口的近景预览 | keywords: shell-preview, close-up, 霰弹预览, 近景渲染
- `build_shell.main()` — 重置场景、构建霰弹、导出 GLB、输出面数并渲染预览 | keywords: export-shell, shell-pipeline, 导出霰弹, 霰弹流程
- `build_shotgun.make_materials()` — 创建木握把、枪灰机身、旧黄铜和暗红皮革的预览材质。 | keywords: punch-materials, preview-shading, 拳套枪材质, 预览着色
- `build_shotgun.build_glove(mats)` — 以腕口为原点拼出圆拳面、独立拇指和包边，尖端朝本地 -Z。 | keywords: boxing-glove, glove-model, 拳击手套, 拳套模型
- `build_shotgun.build_body(mats)` — 拼出夸张的短机身、长木握把和黄铜边饰，保留双手拿枪的位置。 | keywords: punch-body, wooden-grip, 拳套枪身, 木质握把
- `build_shotgun.build_hatch(mats)` — 构建拳套仓的实心盖片，以顶边为翻转枢轴。 | keywords: glove-hatch, concealed-glove, 拳套仓盖, 隐藏拳套
- `build_shotgun.build_pump(mats)` — 创建可沿枪身滑动的木质护木并设置动画原点。 | keywords: pump-forearm, reload-slide, 泵动护木, 装填滑块
- `build_shotgun.build_spring(mats)` — 构建沿本地 -Z 延伸的单位长度装饰弹簧，供运行时拉伸。 | keywords: punch-spring, spring-mesh, 拳套弹簧, 弹簧网格
- `build_shotgun.main()` — 导出拳套枪模型并渲染收拢与展开两种状态。 | keywords: build-punch-gun, export-gun, 构建拳套枪, 导出枪模型
- `kit.g(x, y, z)` — Godot 坐标 (x 右, y 上, z 朝镜头) 换成 Blender 坐标 (x 右, y 朝里, z 上) | keywords: godot-to-blender, coordinate-convert, 坐标换算, Godot坐标
- `kit.axis_rotation(axis)` — 返回把 Blender 默认 +Z 朝向的图元（圆柱、圆锥）转到指定 Godot 轴的欧拉角 | keywords: axis-rotation, primitive-orient, 轴向旋转, 图元朝向
- `kit.reset_scene()` — 清空场景里的物体、网格和材质，得到一个干净的工作区 | keywords: reset-scene, clear-scene, 重置场景, 清空场景
- `kit.material(key, color, roughness, metallic, emission, preview_texture)` — 取得或新建名为 key 的材质（key 与游戏里 Props.material 的名字一致） | keywords: named-material, material-key, 命名材质, 材质键
- `kit.assign(obj, mat)` — 把材质设为物体唯一的材质槽 | keywords: assign-material, material-slot, 指定材质, 材质槽
- `kit._link(obj)` — 把新物体放进当前场景的根集合 | keywords: link-object, scene-collection, 加入场景, 场景集合
- `kit.mesh_object(name, bm, mat)` — 把 bmesh 写成新网格物体并放进场景 | keywords: mesh-object, bmesh-to-object, 网格物体, 生成物体
- `kit.box(name, size, center, mat, rot, bevel)` — 建一个盒子。size、center 用 Godot 坐标 (宽 x, 高 y, 深 z)；rot 是 Godot 轴上的欧拉角 (弧度) | keywords: box-primitive, cube, 盒子, 立方体
- `kit.cylinder(name, radius, length, center, axis, mat, segments, radius_top, cap)` — 建一个圆柱/圆台，沿 Godot 轴 axis 摆放，center 是中心点。带默认 UV（侧面横向展开 0..1） | keywords: cylinder-primitive, tube, 圆柱, 圆台
- `kit.sphere(name, radius, center, mat, segments, rings, scale)` — 建一个 UV 球，scale 用 Godot 轴 (x, y, z) | keywords: sphere-primitive, uv-sphere, 球体, 椭球
- `kit.lathe(name, profile, center, axis, mat, segments)` — 车床旋转体：profile 是 [(半径, 沿轴高度), ...]，从底到顶，绕 Godot 轴 axis 旋转一周 | keywords: lathe, revolve-profile, 车削, 旋转体
- `kit._godot_euler(rot)` — Godot 欧拉角 (rx, ry, rz)，按 Godot 默认的 YXZ 顺序，换成 Blender 欧拉角 | keywords: euler-convert, yxz-order, 欧拉角换算, 旋转顺序
- `kit.add_bevel(obj, width, segments)` — 加倒角修改器（导出时应用），让低模边缘在灯光下有高光 | keywords: bevel-modifier, edge-highlight, 倒角, 边缘高光
- `kit.apply_all(obj)` — 应用物体的全部修改器和变换，结果直接写进网格 | keywords: apply-modifiers, apply-transform, 应用修改器, 应用变换
- `kit.join(objs, name)` — 把多个物体（应用修改器和变换后）合并成一个，材质槽自动合并 | keywords: join-objects, merge-mesh, 合并物体, 合并网格
- `kit.fill_color(obj, color)` — 给网格的每个顶点写同一个颜色属性 "Col"（RGB，线性值） | keywords: fill-vertex-color, color-attribute, 填充顶点色, 颜色属性
- `kit.hex_color(h)` — 把 "#rrggbb"（sRGB，和游戏里 Props.MATERIALS 写的颜色一致）换成 Blender 材质用的线性 (r, g, b) | keywords: hex-to-linear, srgb-decode, 十六进制颜色, 线性颜色
- `kit.set_origin(obj, point)` — 把物体原点移到 Godot 坐标 point，网格位置不变（动画节点要用：泵动护木、手、头） | keywords: set-origin, pivot, 设置原点, 枢轴
- `kit.parent(child, parent_obj)` — 把 child 挂到 parent_obj 下并保持世界位置不变（导出成 Godot 子节点） | keywords: parent-object, hierarchy, 父子关系, 层级
- `kit.box_uv(obj, size, offset)` — 世界空间盒式投影 UV：1 个 UV 单位 = size 米，按面法线主轴选投影平面，平铺贴图密度一致 | keywords: box-uv, triplanar-projection, 盒式UV, 投影展开
- `kit.smooth(obj, angle)` — 按角度平滑着色：小于 angle 度的边平滑，硬边保留 | keywords: smooth-shading, auto-smooth, 平滑着色, 自动光滑
- `kit.triangle_count(objs)` — 统计物体（含修改器结果）的三角形总数，用来控制面数预算 | keywords: triangle-count, poly-budget, 三角面数, 面数预算
- `kit.export_glb(objs, rel_path, vertex_color)` — 把 objs（连同它们的子物体）导出为 art/models/<rel_path>.glb，Y 轴朝上，应用修改器，不嵌贴图；导出前把每个网格的活动颜色属性设成默认渲染颜色 | keywords: export-glb, gltf-export, 导出模型, 导出glb
- `kit.render_preview(rel_path, direction, target, distance, fov, resolution, objs)` — 渲染一张预览图到 art/source/previews/<rel_path>：相机从 Godot 方向 direction 看向物体中心 | keywords: render-preview, eevee-render, 渲染预览, 预览图
- `paint_textures.rgb(hex_color)` — 把 "#rrggbb" 换成 0..1 的 sRGB 数组。 | keywords: hex-color, srgb-array, 十六进制颜色, 颜色数组
- `paint_textures.save_png(rgba, name, alpha)` — 把从上往下排的 (高, 宽, 4) 数组写成 art/textures/<name>.png（Blender 的像素行序是从下往上，这里翻一下）。 | keywords: save-png, write-texture, 保存贴图, 写PNG
- `paint_textures.canvas(w, h, color, alpha)` — 一张填满 color 的 (高, 宽, 4) 画布。 | keywords: blank-canvas, fill-color, 空白画布, 填充颜色
- `paint_textures.tile_noise(w, h, cells, seed)` — 可平铺的值噪声（0..1）：cells×cells 的随机格点，按环绕方式做平滑插值。 | keywords: tileable-noise, value-noise, 平铺噪声, 值噪声
- `paint_textures.polygon_mask(w, h, points)` — 多边形内部的像素（奇偶规则，按像素中心判断）。 | keywords: polygon-fill, even-odd, 多边形填充, 奇偶规则
- `paint_textures.star_points(cx, cy, outer, inner, spikes, turn)` — 星形多边形的顶点（尖朝上），用于 polygon_mask。 | keywords: star-polygon, star-shape, 星形多边形, 星星形状
- `paint_textures.disc_mask(w, h, cx, cy, rx, ry)` — 椭圆（圆）内部的像素。 | keywords: disc-mask, ellipse-fill, 圆形遮罩, 椭圆填充
- `paint_textures.paint(img, mask, color, alpha)` — 在 mask 为真的像素上涂 color。 | keywords: paint-mask, fill-region, 涂色, 区域填充
- `paint_textures.paint_damask()` — 书房墙纸（128×128，可平铺）：墨绿底上一层织物的明暗起伏，菱形格线交点处一朵四瓣暗金小花，对比很低。 | keywords: damask-wallpaper, study-wall, 暗纹墙纸, 书房墙面
- `paint_textures.paint_planks()` — 木地板（128×128，可平铺）：16 像素一条的蜂蜜色木板，每条颜色略有不同，顺着木板方向的木纹，板与板之间一条深色缝，木板两头错开接缝。 | keywords: wood-planks, floorboards, 木地板, 地板条
- `paint_textures.paint_sky()` — 窗外的景色（200×256）：上方淡蓝的天空、左上角一团阳光，地平线上淡淡的远树和一座尖塔，两边是被阳光照亮的大树，底下一排树篱。 | keywords: window-view, sunlit-trees, 窗外景色, 阳光树林
- `paint_textures.paint_poster()` — 椅子后面的油画（192×128）：暖金色的黄昏天空、淡淡的落日，几层墨绿山丘和一棵树，四周压暗像旧清漆。 | keywords: oil-painting, golden-landscape, 油画, 金色风景
- `paint_textures.paint_tiffany()` — 蒂凡尼灯罩的彩色玻璃（128×128，左右可平铺）：不规则的玻璃块，底边一圈红橙、中间琥珀和蜜黄、顶上一圈绿叶色，玻璃块之间是深色的铅条。 | keywords: tiffany-glass, stained-glass, 蒂凡尼玻璃, 彩色玻璃
- `paint_textures.paint_chess()` — 书架上斜靠的棋盘（128×128）：八乘八的奶油色和深棕色方格，外面一圈木色边框。 | keywords: chessboard, checker-texture, 棋盘, 方格贴图
- `paint_textures.paint_table_star()` — 绘制低对比的细圆环和四角罗盘桌面贴花。 | keywords: compass-rose, felt-decal, 罗盘星纹, 绒布贴花
- `paint_textures.paint_boost_card()` — 以高清轮廓绘制纸牌上的暗红拳头、升级箭头和 ×2 标记。 | keywords: boost-card-art, fist-arrow, 强化卡图案, 拳头箭头
- `paint_textures.main()` — 画出全部程序贴图。 | keywords: paint-all, procedural-textures, 绘制全部, 程序贴图
- `process_textures.load_rgba(path)` — 读 PNG 为 (高, 宽, 4) 的 float 数组（Blender 的行序：从下往上，读写一致即可） | keywords: load-image, read-pixels, 读取图片, 读像素
- `process_textures.save_rgba(arr, path, alpha)` — 把 (高, 宽, 4) float 数组写成 PNG（alpha=False 时存 RGB） | keywords: save-image, write-png, 保存图片, 写PNG
- `process_textures.crop_to_aspect(arr, w, h)` — 居中裁切到目标宽高比 | keywords: center-crop, aspect-ratio, 居中裁切, 宽高比
- `process_textures.seamless_axis(arr, axis)` — 沿一个轴做交叉淡化无缝：去掉末尾一条带，把它淡入到开头，使首尾相接处连续 | keywords: seamless-tile, crossfade, 无缝平铺, 交叉淡化
- `process_textures._area_matrix(src, dst)` — 面积平均重采样矩阵 (dst × src)：每个目标像素平均它覆盖的源像素（按覆盖比例加权） | keywords: resample-matrix, box-filter, 重采样矩阵, 盒式滤波
- `process_textures.downscale(arr, w, h)` — 面积平均缩小到 w × h（不模糊、不锐化，像素块干净） | keywords: area-downscale, resample, 面积缩小, 重采样
- `process_textures.grade(arr, brightness, saturation)` — 调亮度与饱和度（在 sRGB 值上做，够用） | keywords: color-grade, saturation, 调色, 饱和度
- `process_textures.sprite_alpha(arr)` — 黑底特效图：用最大通道当 alpha，并把颜色除回去（反预乘），边缘不会发黑 | keywords: sprite-alpha, unpremultiply, 特效透明, 反预乘
- `process_textures.process(name, spec)` — 按 SPECS 里的一行加工一张贴图并写出。源文件不存在时跳过 | keywords: process-texture, texture-pipeline, 贴图加工, 贴图流水线
- `process_textures.main()` — 处理全部贴图 | keywords: process-all, batch-textures, 批量处理, 全部贴图

## 关键词索引 (Keyword Index)

| 中文 | English |
|---|---|
| 行刑人材质 | dealer-materials |
| 命名材质 | named-materials |
| 平滑阶跃 | smoothstep |
| 软边界 | soft-threshold |
| 模型到游戏 | model-to-game |
| 换算坐标 | place-point |
| 模型摆放矩阵 | model-placement |
| 缩放平移 | scale-offset |
| 变换矩阵换算 | godot-to-blender-matrix |
| 基变换 | basis-convert |
| 单独选中 | select-only |
| 设为活动 | set-active |
| 变换网格 | transform-mesh |
| 写入变换 | bake-transform |
| 读取三角面 | read-triangles |
| 网格数组 | mesh-arrays |
| 导入原模型 | load-source |
| 导入模型 | import-model |
| 体素重建 | voxel-remesh |
| 干净表面 | clean-shell |
| 三角面分块 | classify-faces |
| 拆分部件 | split-parts |
| 三角面建网格 | mesh-from-faces |
| 提取部件 | extract-part |
| 减面展UV | decimate-unwrap |
| 低模部件 | low-poly-part |
| 烘焙贴图 | bake-maps |
| 高模到低模 | high-to-low |
| 保存烘焙图 | save-baked |
| 写贴图 | write-texture |
| 烘焙各块 | bake-parts |
| 转换原模型 | convert-source |
| 笑的位移 | smile-offset |
| 表情形变 | expression-morph |
| 笑的形态键 | smile-shape-key |
| 变形目标 | morph-target |
| 单位手臂段 | unit-arm-segment |
| 规范骨段 | canonical-bone |
| 平放的手 | flat-hand |
| 掌心朝下 | palm-down |
| 椅背轮廓 | chair-outline |
| 靠背宽度 | backrest-width |
| 行刑人椅子 | dealer-chair |
| 扶手椅 | armchair |
| 怀表 | pocket-watch |
| 庄家配饰 | dealer-accessories |
| 组装庄家 | assemble-dealer |
| 游戏节点 | game-nodes |
| 两段IK | two-bone-ik |
| 肘部求解 | elbow-solve |
| 预览手臂段 | preview-segment |
| 两点摆放 | place-between |
| 行刑人预览 | dealer-previews |
| 视觉检查 | visual-inspection |
| 构建行刑人 | build-dealer |
| 导出行刑人 | export-dealer |
| 道具材质 | item-materials |
| 材质键 | material-keys |
| 圆环 | torus-ring |
| 低模环 | low-poly-ring |
| 多边形棱柱 | polygon-prism |
| 自定义轮廓 | custom-outline |
| 标签面 | label-quad |
| 整图UV | full-image-uv |
| 圆盘标签 | label-disk |
| 径向UV | radial-uv |
| 完成道具 | finish-item |
| 单根节点 | single-root |
| 构建放大镜 | build-magnifier |
| 桌面道具 | tabletop-prop |
| 构建香烟 | build-cigarette |
| 打开烟盒 | open-cigarette-pack |
| 构建啤酒 | build-beer |
| 凹陷罐 | dented-can |
| 带孔棱柱 | ring-prism |
| 镂空轮廓 | holed-outline |
| 圆角轮廓 | rounded-outline |
| 超椭圆 | superellipse |
| 构建强化道具 | build-boost |
| 升级卡片 | upgrade-card |
| 构建手铐 | build-handcuffs |
| 链接双环 | chained-rings |
| 构建手机 | build-phone |
| 直板机 | candybar-phone |
| 构建反转器 | build-inverter |
| 发光装置 | glowing-device |
| 构建药瓶 | build-medicine |
| 过期药 | pill-bottle |
| 单件预览 | isolated-preview |
| 道具近景 | item-closeup |
| 构建全部道具 | build-all-items |
| 导出预览 | export-previews |
| 房间材质 | room-materials |
| 圆环图元 | torus-primitive |
| 环形网格 | ring-mesh |
| 点间圆梁 | point-beam |
| 圆柱连接 | cylinder-link |
| 逻辑合并 | logical-join |
| 原点贴图 | origin-uv |
| 平面多边形 | flat-face |
| 朝向法线 | facing-normal |
| 内嵌枪槽 | inset-gun-slot |
| 下沉绒布 | recessed-felt |
| 构建赌桌 | build-table |
| 轮盘赌桌 | roulette-table |
| 蒂凡尼吊灯 | tiffany-lamp |
| 彩色玻璃灯罩 | stained-glass-shade |
| 构建吊灯 | build-lamp |
| 吊灯灯罩 | pendant-lamp |
| 金框油画 | oil-painting |
| 镀金画框 | gilded-frame |
| 房间外壳 | room-shell |
| 护墙板 | wainscot-walls |
| 窗户 | daylight-window |
| 丝绒窗帘 | velvet-curtains |
| 窗下矮柜 | window-cabinet |
| 浑天仪 | armillary-sphere |
| 木件UV | wood-uv |
| 单件投影 | per-part-uv |
| 书柜盒子 | bookcase-box |
| 书柜坐标 | local-frame |
| 摆满书 | fill-books |
| 书格 | shelf-books |
| 书柜 | bookcase |
| 整面书墙 | library-shelves |
| 国际象棋子 | chess-piece |
| 车削棋子 | lathe-piece |
| 书墙 | library-wall |
| 书柜组 | bookcases |
| 常春藤 | ivy-vine |
| 垂叶 | hanging-leaves |
| 常春藤丛 | ivy-clusters |
| 绿植 | greenery |
| 墙角绿植 | potted-plant |
| 陶盆 | corner-greenery |
| 圆地毯 | round-rug |
| 同心圆 | concentric-rings |
| 构建房间 | build-room |
| 房间装配 | room-assembly |
| 预览角度 | preview-angles |
| 场景检查 | scene-review |
| 构建入口 | build-entry |
| 导出资产 | export-assets |
| 霰弹塑料壳 | shell-hull |
| 星形折口 | star-crimp |
| 霰弹材质排序 | shell-material-order |
| 表面槽位 | surface-slots |
| 构建霰弹 | build-shell |
| 十二号口径 | twelve-gauge |
| 霰弹预览 | shell-preview |
| 近景渲染 | close-up |
| 导出霰弹 | export-shell |
| 霰弹流程 | shell-pipeline |
| 拳套枪材质 | punch-materials |
| 预览着色 | preview-shading |
| 拳击手套 | boxing-glove |
| 拳套模型 | glove-model |
| 拳套枪身 | punch-body |
| 木质握把 | wooden-grip |
| 拳套仓盖 | glove-hatch |
| 隐藏拳套 | concealed-glove |
| 泵动护木 | pump-forearm |
| 装填滑块 | reload-slide |
| 拳套弹簧 | punch-spring |
| 弹簧网格 | spring-mesh |
| 构建拳套枪 | build-punch-gun |
| 导出枪模型 | export-gun |
| 坐标换算 | godot-to-blender |
| Godot坐标 | coordinate-convert |
| 轴向旋转 | axis-rotation |
| 图元朝向 | primitive-orient |
| 重置场景 | reset-scene |
| 清空场景 | clear-scene |
| 命名材质 | named-material |
| 材质键 | material-key |
| 指定材质 | assign-material |
| 材质槽 | material-slot |
| 加入场景 | link-object |
| 场景集合 | scene-collection |
| 网格物体 | mesh-object |
| 生成物体 | bmesh-to-object |
| 盒子 | box-primitive |
| 立方体 | cube |
| 圆柱 | cylinder-primitive |
| 圆台 | tube |
| 球体 | sphere-primitive |
| 椭球 | uv-sphere |
| 车削 | lathe |
| 旋转体 | revolve-profile |
| 欧拉角换算 | euler-convert |
| 旋转顺序 | yxz-order |
| 倒角 | bevel-modifier |
| 边缘高光 | edge-highlight |
| 应用修改器 | apply-modifiers |
| 应用变换 | apply-transform |
| 合并物体 | join-objects |
| 合并网格 | merge-mesh |
| 填充顶点色 | fill-vertex-color |
| 颜色属性 | color-attribute |
| 十六进制颜色 | hex-to-linear |
| 线性颜色 | srgb-decode |
| 设置原点 | set-origin |
| 枢轴 | pivot |
| 父子关系 | parent-object |
| 层级 | hierarchy |
| 盒式UV | box-uv |
| 投影展开 | triplanar-projection |
| 平滑着色 | smooth-shading |
| 自动光滑 | auto-smooth |
| 三角面数 | triangle-count |
| 面数预算 | poly-budget |
| 导出模型 | export-glb |
| 导出glb | gltf-export |
| 渲染预览 | render-preview |
| 预览图 | eevee-render |
| 十六进制颜色 | hex-color |
| 颜色数组 | srgb-array |
| 保存贴图 | save-png |
| 写PNG | write-texture |
| 空白画布 | blank-canvas |
| 填充颜色 | fill-color |
| 平铺噪声 | tileable-noise |
| 值噪声 | value-noise |
| 多边形填充 | polygon-fill |
| 奇偶规则 | even-odd |
| 星形多边形 | star-polygon |
| 星星形状 | star-shape |
| 圆形遮罩 | disc-mask |
| 椭圆填充 | ellipse-fill |
| 涂色 | paint-mask |
| 区域填充 | fill-region |
| 暗纹墙纸 | damask-wallpaper |
| 书房墙面 | study-wall |
| 木地板 | wood-planks |
| 地板条 | floorboards |
| 窗外景色 | window-view |
| 阳光树林 | sunlit-trees |
| 油画 | oil-painting |
| 金色风景 | golden-landscape |
| 蒂凡尼玻璃 | tiffany-glass |
| 彩色玻璃 | stained-glass |
| 棋盘 | chessboard |
| 方格贴图 | checker-texture |
| 罗盘星纹 | compass-rose |
| 绒布贴花 | felt-decal |
| 强化卡图案 | boost-card-art |
| 拳头箭头 | fist-arrow |
| 绘制全部 | paint-all |
| 程序贴图 | procedural-textures |
| 读取图片 | load-image |
| 读像素 | read-pixels |
| 保存图片 | save-image |
| 写PNG | write-png |
| 居中裁切 | center-crop |
| 宽高比 | aspect-ratio |
| 无缝平铺 | seamless-tile |
| 交叉淡化 | crossfade |
| 重采样矩阵 | resample-matrix |
| 盒式滤波 | box-filter |
| 面积缩小 | area-downscale |
| 重采样 | resample |
| 调色 | color-grade |
| 饱和度 | saturation |
| 特效透明 | sprite-alpha |
| 反预乘 | unpremultiply |
| 贴图加工 | process-texture |
| 贴图流水线 | texture-pipeline |
| 批量处理 | process-all |
| 全部贴图 | batch-textures |
| 原模型路径 | source-model |
| 美术资源 | art |
| 方向矩阵 | direction-matrix |
| 模型放大倍率 | model-scale |
| 模型平移 | model-offset |
| 脖子高度 | neck-height |
| 胯部高度 | hip-height |
| 头部枢轴 | head-pivot |
| 手臂关节 | arm-joints |
| 眼睛高光位置 | eye-glints |
| 嘴角位置 | mouth-corners |
| 眼睛中心 | eye-centers |
| 星徽位置 | badge-spot |
| 手臂长度 | arm-lengths |
| 肘部方向 | elbow-poles |
| 握枪手朝向 | grip-drape |
| 握枪手偏移 | grip-offset |
| 体素边长 | voxel-size |
| 面数目标 | triangle-targets |
| 手臂图集格子 | arm-atlas-cells |
| 烘焙图集 | baked-atlases |
| 后墙位置 | back-wall |
| 侧墙位置 | side-walls |
| 地板高度 | floor-height |
| 窗户中心 | window-center |
| 窗户尺寸 | window-size |
| 蒂凡尼吊灯位置 | tiffany-lamps |
| 书脊颜色 | book-colors |
| 项目根目录 | project-root |
| 模型输出 | model-output |
| 贴图输入 | texture-input |
| 预览输出 | preview-output |
| 绘图输出 | paint-output |
| 原图目录 | source-images |
| 贴图输出 | texture-output |
| 贴图规格 | texture-specs |
| 接缝淡化 | seam-band |

## 类型导出 (Type Exports)

- `build_dealer.SOURCE`（常量）— 图生 3D 得到的原模型（放在不被 Godot 导入的 art/source 下） | keywords: source-model, art, 原模型路径, 美术资源
- `build_dealer.G2B`（常量）— 将Godot方向向量换算为Blender方向的矩阵 | keywords: direction-matrix, art, 方向矩阵, 美术资源
- `build_dealer.SCALE`（常量）— 原模型放大多少倍进游戏：头连腮毛宽约 0.74 米 | keywords: model-scale, art, 模型放大倍率, 美术资源
- `build_dealer.OFFSET`（常量）— 原模型放大后整体的平移（Blender 坐标） | keywords: model-offset, art, 模型平移, 美术资源
- `build_dealer.NECK_Z`（常量）— 脖子最细处的高度：以上算头，以下算躯干 | keywords: neck-height, art, 脖子高度, 美术资源
- `build_dealer.HIP_Z`（常量）— 躯干保留到胯部这个高度，再往下是腿 | keywords: hip-height, art, 胯部高度, 美术资源
- `build_dealer.HEAD_PIVOT`（常量）— 头部的中心（游戏里头绕它点头、后仰） | keywords: head-pivot, art, 头部枢轴, 美术资源
- `build_dealer.ARM_JOINTS`（常量）— 右半边（x > 0）的肩、肘、腕和指尖；左半边取镜像 | keywords: arm-joints, art, 手臂关节, 美术资源
- `build_dealer.EYE_GLINTS`（常量）— 两只眼睛高光的位置（x, z），深度由头部表面决定 | keywords: eye-glints, art, 眼睛高光位置, 美术资源
- `build_dealer.MOUTH_CORNERS`（常量）— 嘴巴两个嘴角的位置（x, z），笑的时候往上提 | keywords: mouth-corners, art, 嘴角位置, 美术资源
- `build_dealer.EYE_CENTERS`（常量）— 两只眼睛的中心（x, z），笑的时候下眼睑往上推、眯起来 | keywords: eye-centers, art, 眼睛中心, 美术资源
- `build_dealer.BADGE`（常量）— 胸前五角星的位置（x, z） | keywords: badge-spot, art, 星徽位置, 美术资源
- `build_dealer.ARM_LENGTHS`（常量）— 游戏里上臂、前臂的长度 | keywords: arm-lengths, art, 手臂长度, 美术资源
- `build_dealer.ELBOW_POLES`（常量）— 与游戏场景一致的肘部弯曲方向（预览摆姿势用） | keywords: elbow-poles, art, 肘部方向, 美术资源
- `build_dealer.DRAPE`（常量）— 握枪手相对平放的手的朝向 | keywords: grip-drape, art, 握枪手朝向, 美术资源
- `build_dealer.DRAPE_OFFSET`（常量）— 握枪手掌心相对被握的杆的偏移（杆沿本地 X 轴过原点） | keywords: grip-offset, art, 握枪手偏移, 美术资源
- `build_dealer.VOXEL`（常量）— 重新网格化用的体素边长（原模型单位），越小越贴合原来的毛尖 | keywords: voxel-size, art, 体素边长, 美术资源
- `build_dealer.TARGETS`（常量）— 各块减面后的目标三角面数 | keywords: triangle-targets, art, 面数目标, 美术资源
- `build_dealer.ARM_CELLS`（常量）— 手臂和手共用一张贴图，每块占三列两行里的一格 | keywords: arm-atlas-cells, art, 手臂图集格子, 美术资源
- `build_dealer.ATLASES`（常量）— 三张烘焙贴图的名字和边长：头、躯干、手臂和手 | keywords: baked-atlases, art, 烘焙图集, 美术资源
- `build_room.WALL_Z`（常量）— 后墙墙纸表面的纵向坐标 | keywords: back-wall, art, 后墙位置, 美术资源
- `build_room.SIDE_X`（常量）— 左右两面墙内表面的 x（右墙是 +SIDE_X） | keywords: side-walls, art, 侧墙位置, 美术资源
- `build_room.FLOOR_Y`（常量）— 地板表面的高度 | keywords: floor-height, art, 地板高度, 美术资源
- `build_room.WINDOW_CENTER`（常量）— 窗户在后墙平面的中心位置 | keywords: window-center, art, 窗户中心, 美术资源
- `build_room.WINDOW_SIZE`（常量）— 窗洞的宽度与高度 | keywords: window-size, art, 窗户尺寸, 美术资源
- `build_room.TIFFANY`（常量）— 两盏蒂凡尼吊灯的位置 | keywords: tiffany-lamps, art, 蒂凡尼吊灯位置, 美术资源
- `build_room.BOOK_COLORS`（常量）— 书脊的几种颜色（材质名） | keywords: book-colors, art, 书脊颜色, 美术资源
- `kit.ROOT`（常量）— 建模生产管线定位到的项目根目录 | keywords: project-root, art, 项目根目录, 美术资源
- `kit.MODELS_DIR`（常量）— 导出模型的目标目录 | keywords: model-output, art, 模型输出, 美术资源
- `kit.TEXTURES_DIR`（常量）— 预览材质读取像素贴图的目录 | keywords: texture-input, art, 贴图输入, 美术资源
- `kit.PREVIEWS_DIR`（常量）— 建模检查图的输出目录 | keywords: preview-output, art, 预览输出, 美术资源
- `paint_textures.ROOT`（常量）— 程序绘图定位到的项目根目录 | keywords: project-root, art, 项目根目录, 美术资源
- `paint_textures.OUT_DIR`（常量）— 程序绘制的儿童风像素贴图输出目录 | keywords: paint-output, art, 绘图输出, 美术资源
- `process_textures.ROOT`（常量）— 贴图加工定位到的项目根目录 | keywords: project-root, art, 项目根目录, 美术资源
- `process_textures.SOURCE_DIR`（常量）— 贴图和标签原图的输入目录 | keywords: source-images, art, 原图目录, 美术资源
- `process_textures.OUT_DIR`（常量）— 加工后像素贴图的输出目录 | keywords: texture-output, art, 贴图输出, 美术资源
- `process_textures.SPECS`（常量）— 各贴图的来源、尺寸、平铺模式和调色参数 | keywords: texture-specs, art, 贴图规格, 美术资源
- `process_textures.SEAM_BAND`（常量）— 无缝处理使用的边缘交叉淡化比例 | keywords: seam-band, art, 接缝淡化, 美术资源

## 模块功能描述 (Module Description)

- **待机封面**由 Godot 使用 `TableScene` 的第一局庄家和正式对局模型渲染，分辨率为 1920×1080。机位略偏左，画面包含庄家胸针、桌槽、放大镜和升级卡。待机界面叠加缓慢运镜、微尘和一行刷卡提示。

- **再生成**：先执行 `blender -b --factory-startup --python art/blender/paint_textures.py`，再执行相应的 `blender -b --factory-startup --python art/blender/build_<名字>.py`，最后用 `godot --headless --path . --import` 更新导入缓存。程序贴图使用最近邻采样与 mipmap。
- **材质约定**：GLB 的材质名对应 `Props.MATERIALS` 中的键，运行时按名称装配材质。程序使用 Godot 坐标，`kit.g()` 负责转换。
- **模型约定**：拳套枪维持 `shotgun.glb` 资源路径。顶层节点为 `Body`、`Pump`、`Hatch`、`Glove`、`Spring`。仓盖枢轴在顶边，拳套和单位弹簧以腕口为原点，朝本地 -Z。
- **道具约定**：升级卡兼容原道具文件 `items/saw.glb`，卡面由 256×384 的 `boost_card.png` 提供。卡以底面中心为原点，独立拾取。道具共用朝上的矩形或圆形标签面，避免从玩家视角被背面剔除。
- **浣熊庄家**：本体是图生 3D 工具生成的模型（黑马甲、白衬衣卷袖、领带、金色五角星），`build_dealer.py` 把它拆成 `Head`、`Body`、各侧的 `UpperArm`、`Forearm`、`Hand`，每块减面后把原模型的颜色和表面起伏烘成 `boss_head`、`boss_body`、`boss_arms` 三组贴图和法线贴图（材质同名）。腿和尾巴坐在桌后看不见，没有保留。脚本另外建了 `Chair`（铆钉红皮椅）、`Watch`、各侧的 `Elbow` 圆球、握枪用的 `Grip`（同一只手斜搭在枪上）、头下的眼睛高光 `PupilL`、`PupilR`，以及只起定位作用的空节点 `Brooch`（五角星烘在躯干贴图里）。
- **笑的表情**：`Head` 带一个叫 `Smile` 的形态键（导出成 glTF 变形目标），由 `build_dealer.add_smile` 按 `MOUTH_CORNERS`、`EYE_CENTERS` 生成：嘴角和两腮上提、下眼睑上推眯眼。游戏里从 0 推到 1 就是咧嘴偷笑。
- **庄家的尺寸**：原模型放大 1.8 倍，马甲下摆略低于桌面、肚子前沿贴着桌沿。原模型的手臂很短，上臂和前臂在游戏里各拉长了四五成才够得到桌面和枪。脚本结尾打印的 `HEAD_POS`、`SHOULDERS`、`OPEN_WRIST`、`FIST_WRIST` 要和 `scripts/table_scene.gd` 的同名常量一致，`ARM_LENGTHS` 对应 `UPPER_ARM`、`FOREARM`。
- **换模型**：把新的 GLB 放到 `source/ai/boss.glb`（或在命令后加 `-- <路径>`），按新模型重新量 `build_dealer.py` 里标着「原模型坐标」的几个常量（脖子和胯部高度、头部中心、肩肘腕指尖、眼睛高光、五角星），再跑脚本并同步打印出的坐标。
- **书房**：照待机页布置。顶层节点有 `Floor`、`Walls`（墨绿暗纹墙纸）、`Wainscot`（深色木护墙板和顶线）、`Ceiling`、`Rug`、`Window`（窗景、窗框、丝绒窗帘和流苏绳）、`Cabinet`（窗下矮柜、书和浑天仪）、`Bookcases`（后墙右边和右墙的书柜，含棋盘、国际象棋和宝箱）、`Poster`（金框油画）、`Plant`、`Ivy` 和两盏 `Tiffany1`、`Tiffany2`。书是随机宽窄、高矮、颜色的盒子，种子固定，每次生成一样。桌子正上方的 `Lamp` 也换成了蒂凡尼灯罩，仍然单独导出、绕挂点摆动。桌面中央由绒布面分块围合成开放枪槽，近侧带握把凹口。独立的 `GunSlotRim` 用于高亮，`GunDock` 标记枪的收纳原点，罗盘贴花移到槽前。


**音乐来源**：两首都是 Ruskerdax 发布在 OpenGameArt 上的 CC0（公有领域）曲目，可以随意使用、修改、商用，不要求署名（README 里仍然注明了出处）。原始 MP3 下载后只做了两件事：去掉结尾约 2 秒的静音、加 1.5 秒淡出，然后转成 OGG Vorbis（q6）。这两首还是原来偏恐怖的风格，和现在的儿童画风不太搭，以后可以换成轻快的曲目。
- `omen.ogg` — "Omen"（受早期 Nine Inch Nails 和恐怖片启发的工业曲，3:44），https://opengameart.org/content/omen
- `bleak_terminal.ogg` — "Bleak Terminal"（科幻/恐怖氛围曲，1:50），https://opengameart.org/content/bleak-terminal
