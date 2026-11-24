# art 模块

## 模块名称 (Module Name)

art · 美术资源与生产管线

## 概述 (Overview)

项目的 3D 模型、像素贴图和生产脚本。Blender 生成日光桌游室、浣熊庄家、拳套枪与桌面道具，Godot 通过命名材质映射加载资源。

## 文件清单 (File List)

- `blender/kit.py` — Blender 图元、坐标、材质、UV、GLB 导出和预览。
- `blender/process_textures.py` — 加工原始贴图，并将道具标签输出为每边 256–512 像素的高清版本。
- `blender/paint_textures.py` — 绒毛、暖灰壁面、木地板、天光、山景挂画、罗盘星纹、升级卡图案。
- `blender/build_shotgun.py` — 虚构拳套枪的机身、护木、仓盖、拳套和弹簧 → `models/shotgun.glb`。
- `blender/build_shell.py` — 轮盘弹匣用的独立弹壳 → `models/shell.glb`。
- `blender/build_items.py` — 八件桌面道具，含拳套升级卡 → `models/items/<id>.glb`。
- `blender/build_dealer.py` — 浣熊、椅子、铜胸针、怀表与持枪动作部件 → `models/dealer.glb`。
- `blender/build_room.py` — 日光桌游室、带内嵌枪槽的绒布桌与暖光吊灯 → `models/room.glb`、`models/table.glb`、`models/lamp.glb`。
- `models/`、`textures/` — 运行时生成资产。 `source/` — 概念图、原始贴图和生成预览。
- `music/` — CC0 背景音乐。
- `wait_screen.ogv` — 待机页循环视频（1280×720、24 帧/秒、10 秒、无音轨 Theora），由 `source/concepts/wait_screen/wait_screen_source.mp4`（Gemini 生成）原样转码；换视频时用 ffmpeg 转成无音轨 Theora 覆盖此文件。
- `wait_screen.png` — 没有待机视频时显示的静态待机图（视频第一帧）。
- `roulette_cover.png` — 旧版 Godot 渲染的待机封面，已由 `wait_screen` 取代，保留备用。
- `tutorial_voice/` — 教学台配 MP3 与生成流程，索引见 `tutorial_voice/module.md`。

## 函数清单 (Function List)

- `build_dealer.create_materials()` — 创建泰迪熊使用的全部命名材质（颜色和 Props.MATERIALS 一致，只用于预览） | keywords: dealer-materials, named-materials, 行刑人材质, 命名材质
- `build_dealer.frame(normal, roll)` — 一个 Godot 坐标的旋转矩阵：本地 z 朝 normal，本地 x 尽量朝世界 +x，再绕 normal 转 roll 弧度 | keywords: orient-frame, normal-basis, 朝向坐标系, 法线基
- `build_dealer.blob(name, center, size, mat, normal, roll, segments, rings)` — 一个椭球：center 是 Godot 坐标，size 是 frame(normal, roll) 里 x、y、z 三个方向的半径（z 沿 normal）。熊的头、耳朵、口鼻、眼睛、肚皮、爪子、装扮的大部分零件都用它拼 | keywords: ellipsoid-blob, oriented-ellipsoid, 椭球块, 定向椭球
- `build_dealer.head_point(x, y, out)` — 头部椭球正面 (x, y) 处的表面点和法线（头部局部坐标），点沿法线外推 out（负数往里埋） | keywords: head-surface, ellipsoid-point, 头部表面, 椭球表面点
- `build_dealer.muzzle_point(x, y, out)` — 口鼻椭球正面 (x, y) 处的表面点（头部局部坐标），沿近似法线外推 out。嘴巴的线条贴着它画 | keywords: muzzle-surface, snout-point, 口鼻表面, 嘴部取点
- `build_dealer.oriented_box(name, center, axes, size, mat)` — 沿任意 Godot 坐标轴组摆放的长方体（胸前的控制面板等贴表面的零件）。axes 为三根单位向量，size 为全长 | keywords: oriented-box, surface-detail, 定向盒子, 表面细节
- `build_dealer.star_prism(name, center, radius, thickness, normal, mat, roll)` — 一颗有厚度的五角星（帽徽、装饰），星面朝 normal（Godot 方向），尖朝上 | keywords: star-prism, star-badge, 五角星, 星星徽章
- `build_dealer.ray_front(bvh, x, y, origin_z)` — 从 Godot +z 方向朝 -z 打射线，返回 (命中点 Godot 坐标, 法线 Godot 方向)，没打中返回 None | keywords: front-raycast, surface-sample, 正面射线, 表面采样
- `build_dealer.superellipse_ring(y, half_width, depth_front, depth_back, center_z, segments, power)` — 躯干放样用的圆角截面（Godot 坐标点列），前半可以比后半更饱满；power = 2 时是椭圆 | keywords: superellipse, loft-section, 圆角截面, 放样截面
- `build_dealer.loft(name, rings, mat)` — 把一串同点数的截面（Godot 坐标，自下而上）放样成封口的管状网格 | keywords: loft-mesh, section-sweep, 截面放样, 管状网格
- `build_dealer.surface_panel(name, outline, bvh, offset, mat, thickness, cuts)` — 把一个 Godot (x, y) 平面轮廓从正面投影到躯干表面上，沿法线浮起 offset，做成贴身的布片（海盗围巾）。thickness > 0 时加实体化修改器，边缘在灯光下有阴影线 | keywords: surface-panel, projected-decal, 贴身衣片, 投影贴片
- `build_dealer.cylinder_between(name, start, end, radius, mat, segments, radius_end)` — 生成连接两个 Godot 坐标点的圆柱或圆台 | keywords: cylinder-between, limb-segment, 两点圆柱, 肢体分节
- `build_dealer.scale_about(obj, center, factor)` — 把物体以 Godot 坐标 center 为中心整体缩放 factor 倍（改世界矩阵，之后 apply 时写进网格） | keywords: scale-about, uniform-scale, 中心缩放, 等比放大
- `build_dealer.tube_path(name, points, radius, mat)` — 沿一串 Godot 坐标点的细管（每段一个圆柱，关节处一个小球），用来画嘴巴的线条 | keywords: tube-path, line-stroke, 折线细管, 线条
- `build_dealer.build_chair(mats)` — 构建灰绿布面扶手椅，靠背带细滚边和绗缝扣。 | keywords: dealer-chair, armchair, 行刑人椅子, 扶手椅
- `build_dealer.build_body(mats)` — 构建衬衣和马甲包覆的躯干，给独立胸针提供表面采样。 | keywords: dealer-body, waistcoat, 庄家躯干, 马甲
- `build_dealer.build_head(mats)` — 构建浣熊头，带浅口鼻、深色眼罩与独立眼睛高光节点。 | keywords: dealer-head, raccoon-mask, 庄家头部, 浣熊眼罩
- `build_dealer.build_accessories(mats, bvh)` — 构建贴合衣襟的铜胸针、桌上的怀表。 | keywords: dealer-accessories, pocket-watch, 庄家配饰, 怀表
- `build_dealer.build_hand(name, center, mats)` — 构建一只平放在桌上的圆爪子：扁圆的爪子、前面三个小肉球似的趾头，后面一截手腕接前臂 | keywords: paw, open-hand, 熊爪, 张开的手
- `build_dealer.build_arm_segment(name, profile, mats)` — 手臂的一段（上臂或前臂）：沿本地 Y 轴长 1 米、原点居中的毛绒圆管，-y 端是近端（肩或肘）。游戏每帧把它拉伸到两个关节之间 | keywords: arm-segment, unit-sleeve, 手臂分段, 单位袖管
- `build_dealer.build_elbow(name, mats)` — 肘关节：一个毛绒球，游戏每帧放到肘部，盖住上臂和前臂的接缝 | keywords: elbow-joint, sleeve-ball, 肘关节, 关节球
- `build_dealer.build_fist(name, side, mats)` — 握拳的爪子（握枪用）：一个圆滚滚的爪子把一根沿本地 X 轴、半径 FIST_BAR 的杆整个包住，原点在杆的中心；侧面一个拇指小球（side 决定在 ±X 哪边），手腕朝下后方，末端在 FIST_WRIST | keywords: gripping-fist, gun-grip-paw, 握拳手, 握枪爪子
- `build_dealer.solve_elbow(shoulder, wrist, pole)` — 两段手臂的解析 IK（和 table_scene.gd 的 _solve_arm 同一算法）：返回肘部位置，够不着时沿直线拉长 | keywords: two-bone-ik, elbow-solve, 两段IK, 肘部求解
- `build_dealer.place_segment(obj, start, end)` — 仅为预览把单位长的手臂段摆到两点之间（Godot 坐标） | keywords: preview-segment, place-between, 预览手臂段, 两点摆放
- `build_dealer.reset_transform(obj)` — 把物体恢复到导出所需的原点、零旋转、单位缩放 | keywords: reset-transform, export-ready, 重置变换, 导出就绪
- `build_dealer.render_previews(objects)` — 渲染三个阶段的玩家视角和头部特写，以及握拳爪子检查图。 | keywords: dealer-previews, visual-inspection, 行刑人预览, 视觉检查
- `build_dealer.print_statistics(objects)` — 打印各逻辑节点与头部子节点的三角面数统计 | keywords: dealer-statistics, triangle-budget, 行刑人统计, 三角面预算
- `build_dealer.main()` — 重置场景、构建全部节点、导出 GLB 并生成预览 | keywords: build-dealer, export-dealer, 构建行刑人, 导出行刑人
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
- `build_room.create_materials()` — 创建本脚本使用的全部命名材质（颜色和 Props.MATERIALS 一致，只用于预览） | keywords: room-materials, named-materials, 房间材质, 命名材质
- `build_room.add_torus(name, major_radius, minor_radius, center, axis, mat, major_segments, minor_segments)` — 创建沿指定 Godot 轴向的低模圆环 | keywords: torus-primitive, ring-mesh, 圆环图元, 环形网格
- `build_room.add_beam(parts, name, start, end, radius, mat, segments)` — 在两个 Godot 坐标点之间添加圆柱梁并收集到部件列表 | keywords: point-beam, cylinder-link, 点间圆梁, 圆柱连接
- `build_room.finish_join(parts, name, origin, uv_groups)` — 合并逻辑部件、设置原点，并按材质名应用盒式 UV | keywords: logical-join, origin-uv, 逻辑合并, 原点贴图
- `build_room.flat_face(name, coords, mat, uvs, facing)` — 一张平面多边形（Godot 坐标点列），法线朝 Godot 方向 facing（游戏里背面不画，所以要朝向镜头）。uvs 给了就逐点写 UV | keywords: flat-face, facing-normal, 平面多边形, 朝向法线
- `build_room.build_gun_slot(mats)` — 构建带木质槽边、握把凹口和下沉托板的绒布台面。 | keywords: inset-gun-slot, recessed-felt, 内嵌枪槽, 下沉绒布
- `build_room.build_table(mats)` — 构建中央内嵌枪槽、持枪定位节点与木质包边赌桌。 | keywords: build-table, roulette-table, 构建赌桌, 轮盘赌桌
- `build_room.build_lamp(mats)` — 构建灰绿双层灯罩、电线灯座以及独立灯泡子节点。 | keywords: build-lamp, pendant-lamp, 构建吊灯, 吊灯灯罩
- `build_room.make_poster(mats, left, bottom)` — 将暖色和灰蓝的山景印刷画装进木框，挂在窗户对侧。 | keywords: wall-print, landscape-frame, 山景挂画, 木质画框
- `build_room.build_floor_walls(mats)` — 构建木地板、暖灰壁面、灰绿护墙板、腰线和天花板。 | keywords: room-shell, wainscot-walls, 房间外壳, 护墙板
- `build_room.build_window(mats)` — 后墙左侧的窗户带远山天光、浅色窗棂和亚麻色布帘。 | keywords: daylight-window, curtains, 窗户, 窗帘
- `build_room.build_shelf(mats)` — 构建木制矮柜，隔层收纳桌游盒，顶面叠放几本薄册。 | keywords: board-game-shelf, storage-cabinet, 桌游柜, 木制矮柜
- `build_room.build_plant(mats)` — 构建阳光窗边的陶盆与宽叶植物。 | keywords: potted-plant, window-greenery, 窗边绿植, 陶盆
- `build_room.build_clock(mats)` — 左墙上的圆挂钟（朝 +x）：灰蓝外圈、白色表盘、十二个刻度点和两根指针。 | keywords: wall-clock, clock-face, 挂钟, 表盘
- `build_room.build_rug(mats)` — 桌子底下的圆地毯，灰蓝面料配一圈浅边。 | keywords: round-rug, concentric-rings, 圆地毯, 同心圆
- `build_room.build_room(mats)` — 汇总日光桌游室全部顶层逻辑节点并统一设置世界原点。 | keywords: build-room, room-assembly, 构建房间, 房间装配
- `build_room.render_all_previews(table, lamp, room_objects)` — 从玩家、桌面、房间全景和桌游柜机位渲染检查图。 | keywords: preview-angles, scene-review, 预览角度, 场景检查
- `build_room.main()` — 重置场景，构建、导出模型，打印预算并渲染预览 | keywords: build-entry, export-assets, 构建入口, 导出资产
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
- `paint_textures.rgb(hex_color)` — 把 "#rrggbb" 换成 0..1 的 sRGB 数组 | keywords: hex-color, srgb-array, 十六进制颜色, 颜色数组
- `paint_textures.save_png(rgba, name, alpha)` — 把从上往下排的 (高, 宽, 4) 数组写成 art/textures/<name>.png（Blender 的像素行序是从下往上，这里翻一下） | keywords: save-png, write-texture, 保存贴图, 写PNG
- `paint_textures.canvas(w, h, color, alpha)` — 一张填满 color 的 (高, 宽, 4) 画布 | keywords: blank-canvas, fill-color, 空白画布, 填充颜色
- `paint_textures.tile_noise(w, h, cells, seed)` — 可平铺的值噪声（0..1）：cells×cells 的随机格点，按环绕方式做平滑插值 | keywords: tileable-noise, value-noise, 平铺噪声, 值噪声
- `paint_textures.polygon_mask(w, h, points)` — 多边形内部的像素（奇偶规则，按像素中心判断）。points 是 [(x, y), ...] 像素坐标，y 向下 | keywords: polygon-fill, even-odd, 多边形填充, 奇偶规则
- `paint_textures.star_points(cx, cy, outer, inner, spikes, turn)` — 星形多边形的顶点（尖朝上），用于 polygon_mask | keywords: star-polygon, star-shape, 星形多边形, 星星形状
- `paint_textures.disc_mask(w, h, cx, cy, rx, ry)` — 椭圆（圆）内部的像素 | keywords: disc-mask, ellipse-fill, 圆形遮罩, 椭圆填充
- `paint_textures.paint(img, mask, color, alpha)` — 在 mask 为真的像素上涂 color | keywords: paint-mask, fill-region, 涂色, 区域填充
- `paint_textures.paint_fur()` — 熊的绒毛（64×64，可平铺）：接近白色的底，材质颜色负责染成棕色或奶油色； | keywords: fur-texture, plush, 绒毛贴图, 毛绒
- `paint_textures.paint_wallpaper()` — 暖灰砂浆墙面像素贴图，低对比细纹可无缝平铺。 | keywords: wallpaper, plaster-texture, 墙纸, 砂浆墙面
- `paint_textures.paint_planks()` — 木地板（128×128，可平铺）：16 像素一条的蜂蜜色木板，每条颜色略有不同，顺着木板方向的木纹，板与板之间一条深色缝，木板两头错开接缝 | keywords: wood-planks, floorboards, 木地板, 地板条
- `paint_textures.paint_sky()` — 绘制灰蓝天光与远山剪影，供窗户自发光材质使用。 | keywords: window-sky, distant-hills, 窗外天空, 远山剪影
- `paint_textures.paint_poster()` — 绘制米白衬纸上的灰绿山景，远山、前景和落日只用少量色块。 | keywords: landscape-print, wall-art, 山景印刷画, 墙面装饰
- `paint_textures.paint_table_star()` — 绘制低对比的细圆环和四角罗盘桌面贴花。 | keywords: compass-rose, felt-decal, 罗盘星纹, 绒布贴花
- `paint_textures.paint_boost_card()` — 以高清轮廓绘制纸牌上的暗红拳头、升级箭头和 ×2 标记。 | keywords: boost-card-art, fist-arrow, 强化卡图案, 拳头箭头
- `paint_textures.main()` — 画出全部程序贴图 | keywords: paint-all, procedural-textures, 绘制全部, 程序贴图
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
| 朝向坐标系 | orient-frame |
| 法线基 | normal-basis |
| 椭球块 | ellipsoid-blob |
| 定向椭球 | oriented-ellipsoid |
| 头部表面 | head-surface |
| 椭球表面点 | ellipsoid-point |
| 口鼻表面 | muzzle-surface |
| 嘴部取点 | snout-point |
| 定向盒子 | oriented-box |
| 表面细节 | surface-detail |
| 五角星 | star-prism |
| 星星徽章 | star-badge |
| 正面射线 | front-raycast |
| 表面采样 | surface-sample |
| 圆角截面 | superellipse |
| 放样截面 | loft-section |
| 截面放样 | loft-mesh |
| 管状网格 | section-sweep |
| 贴身衣片 | surface-panel |
| 投影贴片 | projected-decal |
| 两点圆柱 | cylinder-between |
| 肢体分节 | limb-segment |
| 中心缩放 | scale-about |
| 等比放大 | uniform-scale |
| 折线细管 | tube-path |
| 线条 | line-stroke |
| 行刑人椅子 | dealer-chair |
| 扶手椅 | armchair |
| 庄家躯干 | dealer-body |
| 马甲 | waistcoat |
| 庄家头部 | dealer-head |
| 浣熊眼罩 | raccoon-mask |
| 庄家配饰 | dealer-accessories |
| 怀表 | pocket-watch |
| 熊爪 | paw |
| 张开的手 | open-hand |
| 手臂分段 | arm-segment |
| 单位袖管 | unit-sleeve |
| 肘关节 | elbow-joint |
| 关节球 | sleeve-ball |
| 握拳手 | gripping-fist |
| 握枪爪子 | gun-grip-paw |
| 两段IK | two-bone-ik |
| 肘部求解 | elbow-solve |
| 预览手臂段 | preview-segment |
| 两点摆放 | place-between |
| 重置变换 | reset-transform |
| 导出就绪 | export-ready |
| 行刑人预览 | dealer-previews |
| 视觉检查 | visual-inspection |
| 行刑人统计 | dealer-statistics |
| 三角面预算 | triangle-budget |
| 构建行刑人 | build-dealer |
| 导出行刑人 | export-dealer |
| 头部中心 | head-center |
| 美术资源 | art |
| 熊头半径 | head-radii |
| 大头倍率 | head-scale |
| 眼睛位置 | eye-positions |
| 口鼻中心 | muzzle-center |
| 口鼻半径 | muzzle-radii |
| 躯干中心 | torso-center |
| 方向矩阵 | direction-matrix |
| 上臂长度 | upper-arm |
| 前臂长度 | forearm |
| 肩部位置 | shoulder-points |
| 肘部方向 | elbow-poles |
| 握杆半径 | fist-bar |
| 握拳腕点 | fist-wrist |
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
| 构建吊灯 | build-lamp |
| 吊灯灯罩 | pendant-lamp |
| 山景挂画 | wall-print |
| 木质画框 | landscape-frame |
| 房间外壳 | room-shell |
| 护墙板 | wainscot-walls |
| 窗户 | daylight-window |
| 窗帘 | curtains |
| 桌游柜 | board-game-shelf |
| 木制矮柜 | storage-cabinet |
| 窗边绿植 | potted-plant |
| 陶盆 | window-greenery |
| 挂钟 | wall-clock |
| 表盘 | clock-face |
| 圆地毯 | round-rug |
| 同心圆 | concentric-rings |
| 构建房间 | build-room |
| 房间装配 | room-assembly |
| 预览角度 | preview-angles |
| 场景检查 | scene-review |
| 构建入口 | build-entry |
| 导出资产 | export-assets |
| 后墙位置 | back-wall |
| 窗户中心 | window-center |
| 窗户尺寸 | window-size |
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
| 项目根目录 | project-root |
| 模型输出 | model-output |
| 贴图输入 | texture-input |
| 预览输出 | preview-output |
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
| 绒毛贴图 | fur-texture |
| 毛绒 | plush |
| 墙纸 | wallpaper |
| 砂浆墙面 | plaster-texture |
| 木地板 | wood-planks |
| 地板条 | floorboards |
| 窗外天空 | window-sky |
| 远山剪影 | distant-hills |
| 山景印刷画 | landscape-print |
| 墙面装饰 | wall-art |
| 罗盘星纹 | compass-rose |
| 绒布贴花 | felt-decal |
| 强化卡图案 | boost-card-art |
| 拳头箭头 | fist-arrow |
| 绘制全部 | paint-all |
| 程序贴图 | procedural-textures |
| 绘图输出 | paint-output |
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
| 原图目录 | source-images |
| 贴图输出 | texture-output |
| 贴图规格 | texture-specs |
| 接缝淡化 | seam-band |

## 类型导出 (Type Exports)

- `build_dealer.HEAD_CENTER`（常量）— 熊头在场景中的基准中心 | keywords: head-center, art, 头部中心, 美术资源
- `build_dealer.HEAD_RADII`（常量）— 熊头放大前的椭球设计半径 | keywords: head-radii, art, 熊头半径, 美术资源
- `build_dealer.HEAD_SCALE`（常量）— 建成熊头及头部装扮的统一放大倍率 | keywords: head-scale, art, 大头倍率, 美术资源
- `build_dealer.EYES`（常量）— 两只眼睛在头部局部平面的坐标 | keywords: eye-positions, art, 眼睛位置, 美术资源
- `build_dealer.MUZZLE_CENTER`（常量）— 浅色口鼻椭球的局部中心 | keywords: muzzle-center, art, 口鼻中心, 美术资源
- `build_dealer.MUZZLE_RADII`（常量）— 浅色口鼻椭球的三个半径 | keywords: muzzle-radii, art, 口鼻半径, 美术资源
- `build_dealer.TORSO_Z`（常量）— 躯干建模使用的纵向中心坐标 | keywords: torso-center, art, 躯干中心, 美术资源
- `build_dealer.G2B`（常量）— 将Godot方向向量换算为Blender方向的矩阵 | keywords: direction-matrix, art, 方向矩阵, 美术资源
- `build_dealer.UPPER_ARM`（常量）— 与游戏场景一致的上臂长度 | keywords: upper-arm, art, 上臂长度, 美术资源
- `build_dealer.FOREARM`（常量）— 与游戏场景一致的前臂长度 | keywords: forearm, art, 前臂长度, 美术资源
- `build_dealer.SHOULDERS`（常量）— 两侧肩部在Godot坐标中的位置 | keywords: shoulder-points, art, 肩部位置, 美术资源
- `build_dealer.ELBOW_POLES`（常量）— 与游戏场景一致的肘部弯曲方向 | keywords: elbow-poles, art, 肘部方向, 美术资源
- `build_dealer.FIST_BAR`（常量）— 握拳爪子包裹的握持杆半径 | keywords: fist-bar, art, 握杆半径, 美术资源
- `build_dealer.FIST_WRIST`（常量）— 握拳爪子连接前臂的局部腕点 | keywords: fist-wrist, art, 握拳腕点, 美术资源
- `build_room.WALL_Z`（常量）— 后墙墙纸表面的纵向坐标 | keywords: back-wall, art, 后墙位置, 美术资源
- `build_room.WINDOW_CENTER`（常量）— 窗户在后墙平面的中心位置 | keywords: window-center, art, 窗户中心, 美术资源
- `build_room.WINDOW_SIZE`（常量）— 窗洞的宽度与高度 | keywords: window-size, art, 窗户尺寸, 美术资源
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
- **浣熊庄家**：头部含两枚独立眼睛高光，其他独立部件包括 `Chair`、`Body`、`Brooch`、`Watch`、各侧的 `Hand`、`Grip`、`UpperArm`、`Forearm` 与 `Elbow`。
- **桌游室**：地板、灰绿护墙板、窗户、绿植、木柜和山景画保持独立逻辑节点。桌面中央由绒布面分块围合成开放枪槽，近侧带握把凹口。独立的 `GunSlotRim` 用于高亮，`GunDock` 标记枪的收纳原点，罗盘贴花移到槽前。


**音乐来源**：两首都是 Ruskerdax 发布在 OpenGameArt 上的 CC0（公有领域）曲目，可以随意使用、修改、商用，不要求署名（README 里仍然注明了出处）。原始 MP3 下载后只做了两件事：去掉结尾约 2 秒的静音、加 1.5 秒淡出，然后转成 OGG Vorbis（q6）。这两首还是原来偏恐怖的风格，和现在的儿童画风不太搭，以后可以换成轻快的曲目。
- `omen.ogg` — "Omen"（受早期 Nine Inch Nails 和恐怖片启发的工业曲，3:44），https://opengameart.org/content/omen
- `bleak_terminal.ogg` — "Bleak Terminal"（科幻/恐怖氛围曲，1:50），https://opengameart.org/content/bleak-terminal
