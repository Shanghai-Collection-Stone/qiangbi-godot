## 构建儿童房赌桌并执行模型交互、持枪和卡通演出
## @keyword-en table-scene, scene-animation
## @keyword-cn 赌桌场景, 场景演出
class_name TableScene
extends Node3D
## 3D 赌桌：房间、吊灯、庄家、拳套枪、子弹、道具，以及所有演出动画。
## 规则不在这里，main.gd 根据 GameState 调用这里的函数。

signal item_clicked(index: int)
signal gun_clicked
signal hover_changed(text: String)
signal gun_motion_finished

## 玩家在场景双方数组中的下标
## @keyword-en player-id, table-scene
## @keyword-cn 玩家编号, 场景演出
const P := GameState.PLAYER
## 庄家在场景双方数组中的下标
## @keyword-en dealer-id, table-scene
## @keyword-cn 庄家编号, 场景演出
const D := GameState.DEALER
## 玩家视角相机的默认位置
## @keyword-en camera-position, table-scene
## @keyword-cn 相机位置, 场景演出
const CAMERA_POS := Vector3(0, 0.85, 1.3)
## 玩家视角相机默认注视的位置
## @keyword-en camera-target, table-scene
## @keyword-cn 相机目标, 场景演出
const CAMERA_TARGET := Vector3(0, 0.28, -0.5)
## 庄家头部的基准位置
## @keyword-en head-position, table-scene
## @keyword-cn 头部位置, 场景演出
const HEAD_POS := Vector3(0, 0.793, -1.208)
## 庄家两侧肩关节的基准位置
## @keyword-en shoulder-anchors, table-scene
## @keyword-cn 肩部锚点, 场景演出
const SHOULDERS := [Vector3(-0.297, 0.388, -1.274), Vector3(0.297, 0.388, -1.274)]
## 庄家双手平放桌面的默认位置
## @keyword-en hand-rest, table-scene
## @keyword-cn 平放双手, 场景演出
const HAND_REST := [Vector3(-0.3, 0.015, -0.74), Vector3(0.3, 0.015, -0.74)]
## 庄家被铐时双手靠拢的位置
## @keyword-en hand-cuffed, table-scene
## @keyword-cn 被铐双手, 场景演出
const HAND_CUFFED := [Vector3(-0.07, 0.015, -0.7), Vector3(0.07, 0.015, -0.7)]
## 道具格：每边 8 格，左右各 2×2
## @keyword-en slot-columns, table-scene
## @keyword-cn 道具列坐标, 场景演出
const SLOT_COLS := [-0.76, -0.52, 0.52, 0.76]
## 玩家和庄家道具格的纵向坐标
## @keyword-en slot-rows, table-scene
## @keyword-cn 道具行坐标, 场景演出
const SLOT_ROWS := [[0.26, 0.47], [-0.36, -0.58]]
## 优先放置道具的格子顺序
## @keyword-en slot-fill-order, table-scene
## @keyword-cn 道具填格顺序, 场景演出
const SLOT_FILL_ORDER := [1, 4, 3, 6, 0, 5, 2, 7]
## 桌面道具模型的统一缩放倍率
## @keyword-en item-scale, table-scene
## @keyword-cn 道具缩放, 场景演出
const ITEM_SCALE := 1.2
## 装弹展示时子弹排列的纵向坐标
## @keyword-en shell-row, table-scene
## @keyword-cn 子弹展示排, 场景演出
const SHELL_ROW_Z := 0.23
## 拳套枪模型的统一缩放倍率
## @keyword-en gun-scale, table-scene
## @keyword-cn 枪械缩放, 场景演出
const GUN_SCALE := 1.2
## 道具格键号使用的像素字体
## @keyword-en slot-key-font, terminal-keys
## @keyword-cn 键号字体, 终端键位
const SLOT_KEY_FONT := preload("res://fonts/fusion-pixel-12px-proportional-sc.woff2")
## 枪在槽位正上方的抬升距离，供拿起和放回的竖直段使用。
## @keyword-en dock-lift, gun-clearance
## @keyword-cn 离槽高度, 取放净空
const GUN_DOCK_LIFT := 0.31
## 庄家的手臂：上臂、前臂长度和肘部弯曲方向（和 art/blender/build_dealer.py 一致）
## @keyword-cn 手臂长度, 肘部方向
## @keyword-en arm-length, elbow-pole
const UPPER_ARM := 0.33
## 庄家前臂在解析手臂求解中的长度
## @keyword-en forearm-length, table-scene
## @keyword-cn 前臂长度, 场景演出
const FOREARM := 0.30
## 控制两侧肘部向下向外弯曲的方向
## @keyword-en elbow-poles, table-scene
## @keyword-cn 肘部方向, 场景演出
const ELBOW_POLES := [Vector3(-0.8, -1.0, -0.25), Vector3(0.8, -1.0, -0.25)]
## 前臂接到手上的位置：张开的手、握拳的手（各自本地坐标）
## @keyword-en open-wrist, table-scene
## @keyword-cn 张手腕点, 场景演出
const OPEN_WRIST := Vector3(0, 0.037, -0.085)
## 做手势时两边手肘往外、往前抬的方向：双爪凑到胸前时手臂从身体外侧绕过来，不从马甲里穿过去
## @keyword-en gesture-poles, table-scene
## @keyword-cn 手势肘部方向, 场景演出
const GESTURE_POLES := [Vector3(-1.0, -0.3, 0.7), Vector3(1.0, -0.3, 0.7)]
## 第二局搓爪子时两只爪子在胸前凑到一起的位置（在肚子前面、桌沿上方）
## @keyword-en rub-points, table-scene
## @keyword-cn 搓爪位置, 场景演出
const RUB_POINTS := [Vector3(-0.085, 0.10, -0.69), Vector3(0.085, 0.11, -0.69)]
## 第三局掏怀表时右爪停在马甲口袋前面的位置
## @keyword-en watch-pocket, table-scene
## @keyword-cn 怀表口袋, 场景演出
const WATCH_POCKET := Vector3(0.2, 0.30, -0.90)
## 握拳爪子时前臂末端的局部坐标
## @keyword-en fist-wrist, table-scene
## @keyword-cn 握拳腕点, 场景演出
const FIST_WRIST := Vector3(0, -0.113, 0.009)
## 拳套枪上的关键点（枪本地坐标）：托底板中心、手枪握把中心和轴向、前段枪管握持点
## @keyword-cn 枪托位置, 握把位置
## @keyword-en gun-butt, grip-point
const BUTT := Vector3(0, -0.07, 0.47)
## 拳套枪手枪握把的局部握持点
## @keyword-en pistol-grip, table-scene
## @keyword-cn 手枪握把, 场景演出
const PISTOL_GRIP := Vector3(0, -0.085, 0.195)
## 拳套枪手枪握把的局部轴向
## @keyword-en grip-axis, table-scene
## @keyword-cn 握把轴向, 场景演出
const PISTOL_GRIP_AXIS := Vector3(0, -0.83, 0.56)
## 拳套枪前段枪管的局部握持点
## @keyword-en barrel-grip, table-scene
## @keyword-cn 枪管握点, 场景演出
const BARREL_GRIP := Vector3(0, 0.0, -0.37)
## 庄家每个持枪姿势下两只手握哪里：[hands[0]（画面左边，庄家的右手）, hands[1]]
## grip = 手枪握把（扣扳机），pump = 泵动护木（跟着拉枪栓动），barrel = 前段枪管
## @keyword-en dealer-grips, table-scene
## @keyword-cn 庄家握点, 场景演出
const DEALER_GRIPS := {
	"dealer_hold": ["grip", "pump"],
	"dealer_at_player": ["grip", "pump"],
	"dealer_at_self": ["barrel", "pump"],
}
## 缩放动画的终点；不能是 0，否则带碰撞体或灯光的节点求逆矩阵会报错
## @keyword-en minimum-scale, table-scene
## @keyword-cn 最小缩放, 场景演出
const TINY := Vector3(0.001, 0.001, 0.001)
## 吊灯：灯罩中心和天花板上的挂点（吊灯绕挂点摆动）
## @keyword-cn 吊灯位置, 挂点
## @keyword-en lamp-position, lamp-pivot
const LAMP_POS := Vector3(0, 1.5, -0.25)
## 吊灯摆动使用的天花板挂点
## @keyword-en lamp-anchor, table-scene
## @keyword-cn 吊灯挂点, 场景演出
const LAMP_PIVOT := Vector3(0, 2.45, -0.25)
## 吊灯光锥着色器
## @keyword-cn 光锥着色器, 体积光
## @keyword-en light-cone-shader, fake-volumetric
const LIGHT_CONE_SHADER := preload("res://shaders/light_cone.gdshader")
## 窗外照进来的日光（窗户在 art/blender/build_room.py 的 WINDOW_CENTER）
## @keyword-cn 窗户日光, 日光
## @keyword-en window-light, daylight
const WINDOW_LIGHT_POS := Vector3(-1.5, 1.05, -2.25)
## 书房两盏蒂凡尼吊灯灯罩的位置（和 art/blender/build_room.py 的 TIFFANY 一致），各放一盏琥珀色的暖光
## @keyword-cn 蒂凡尼灯光, 吊灯暖光
## @keyword-en tiffany-lights, amber-lamps
const TIFFANY_LIGHTS := [Vector3(-1.45, 1.36, -1.95), Vector3(1.45, 1.36, -1.95)]
## 每局的庄家状态与开局动作说明。
## @keyword-en dealer-round-style, round-gesture
## @keyword-cn 庄家局名, 回合动作
const FORM_STYLE := {
	1: {"name": "致意", "line": "庄家向你点了点头。"},
	2: {"name": "搓爪", "line": "庄家搓了搓爪子。"},
	3: {"name": "怀表", "line": "庄家把怀表轻轻扣在桌上。"},
}

## 肩膀后仰时一起移动的身体和胸针节点。
## @keyword-en torso-nodes, brooch-node
## @keyword-cn 躯干节点, 胸针节点
const TORSO_NODES := ["Body", "Brooch"]

## 第三局怀表在桌上的落点。
## @keyword-en watch-position, dealer-watch
## @keyword-cn 怀表落点, 庄家怀表
const WATCH_REST := Vector3(0.12, 0.004, -0.71)


## 躯干前后仰的支点（髋部）：受击后仰、倒下前栽都绕它转，头、肩膀、身上的装扮跟着动
## @keyword-cn 躯干支点, 后仰
## @keyword-en hip-pivot, torso-lean
const HIP_PIVOT := Vector3(0, -0.35, -1.32)



var sfx: Sfx
## 玩家能否点击道具和枪
var interactive := false:
	set(v):
		interactive = v
		if not v:
			_set_hover(null)
var gun_pose := "rest"
var camera: Camera3D
## 当前画面比例下的基础垂直视角（度），受击时在它的基础上收缩
var base_fov := 68.0
var gun: Node3D
var hands: Array[Node3D] = []
var items := [[], []]

var _head: Node3D
var _upper_arms: Array[Node3D] = []
var _forearms: Array[Node3D] = []
var _elbows: Array[Node3D] = []
## 握枪时显示的握拳手（张开的手 hands[i] 这时隐藏，但位置跟着走，松手时从这里收回）
var _fists: Array[Node3D] = []
var _holding := false
## 两只手当前握的位置，以及换握法时的过渡（0 = 还在旧位置，1 = 到新位置）
var _grips := ["grip", "pump"]
var _grips_from := ["grip", "pump"]
var _grip_blend := 1.0
var _pupil: StandardMaterial3D
var _lamp: SpotLight3D
var _lamp_pivot: Node3D
var _light_cone: ShaderMaterial
## 吊灯摆角 (绕 x, 绕 z) 和角速度；开枪时给一下冲量
var _swing := Vector2.ZERO
var _swing_vel := Vector2.ZERO
var _glove: Node3D
var _spring: Node3D
var _hatch: Node3D
var _glove_home: Vector3
var _punch_tween: Tween
var _gun_flash: OmniLight3D
var _gun_dock: Node3D
var _gun_slot_rim: MeshInstance3D
var _gun_slot_hover: StandardMaterial3D
var _gun_slot_area: Area3D
var _gun_hover_ray := PhysicsRayQueryParameters3D.new()
var _moving_gun := false
var _cuffs := [null, null]
var _table_shells: Array[Node3D] = []
var _shell_effects := Node3D.new()
var _hover: Node3D = null
var _time := 0.0
var _shake := 0.0
## 庄家中弹时头部后仰（由补间驱动；负数是头往前垂）
var _head_kick := 0.0
## 庄家当前的形态（第几条命）
var dealer_form := 1
## 形态部件、躯干部件：名字 → 节点；躯干部件导入时的变换；部件长出来的程度（0..1，变身时补间）
var _dealer_nodes := {}
var _torso_base := {}
var _chair: Node3D
var _chair_home: Vector3
var _chair_slide := 0.0
var _watch: Node3D
var _nod := 0.0
## 手肘从平时的方向转到 GESTURE_POLES 的程度（0..1，做手势时补间）
var _gesture_pole := 0.0
## 笑的程度（0..1）：推动头部模型的 Smile 变形，眼睛高光跟着眯小
var _smile := 0.0:
	set(v):
		_smile = v
		if _head_mesh and _smile_shape >= 0:
			_head_mesh.set_blend_shape_value(_smile_shape, v)
		for glint in _glints:
			glint.scale = Vector3.ONE * (1.0 - 0.35 * v)
## 憋笑的抖动幅度（0..1）：头一点一点、肩膀跟着颤
var _chuckle := 0.0
var _laugh_tween: Tween
var _head_mesh: MeshInstance3D
var _smile_shape := -1
var _glints: Array[Node3D] = []
var _brooch_tilt := 0.0
## 躯干后仰角（弧度，正 = 往后仰，负 = 往前栽）；跟着躯干走的两个肩膀位置（每帧更新）
var _lean := 0.0
var _shoulders: Array[Vector3] = [SHOULDERS[0], SHOULDERS[1]]
## 这条命没了：眼睛里的高光熄灭、头上转着晕乎乎的小星星
var _dead := false
## 镜头：受击时视野一缩、玩家中拳时被打得仰头和歪斜
var _fov_kick := 0.0
var _cam_pitch := 0.0
var _cam_roll := 0.0
## 吊灯整体亮度（换装时暗下来）
var _lamp_dim := 1.0
## 挨打时迸出来的彩色星星和一团白色的卡通烟；本条命头上贴的创可贴（换命时清掉）
var _sparks: CPUParticles3D
var _puff: CPUParticles3D
## 晕倒时头顶上转圈的小星星（0 = 收起，1 = 完全展开）
var _dizzy: Node3D
var _dizzy_amount := 0.0


## 依次创建相机、儿童房、赌桌、灯光、庄家和特效
## @keyword-en scene-ready, table-scene
## @keyword-cn 场景初始化, 场景演出
func _ready() -> void:
	add_child(_shell_effects)
	_build_environment()
	_build_room()
	_build_table()
	_build_lamp()
	_build_dealer()
	_build_gun()
	camera = Camera3D.new()
	camera.fov = base_fov
	camera.near = 0.03
	add_child(camera)
	camera.position = CAMERA_POS
	camera.look_at(CAMERA_TARGET)
	camera.current = true


## 每帧同步吊灯、椅子、浣熊头部和手臂、头顶金星与镜头。
## @keyword-cn 每帧更新, 吊灯摆动
## @keyword-en frame-update, lamp-swing
func _process(delta: float) -> void:
	_time += delta
	_lamp.light_energy = 1.85 * _lamp_dim
	_light_cone.set_shader_parameter("flicker", _lamp_dim)
	# 吊灯是个阻尼单摆（摆长约 1 米），平时有一点点气流晃动。
	# 帧间隔大（卡顿、测试里加速）时拆成最长 1/60 秒的小步积分，否则会发散成 inf/NaN
	var idle := Vector2(sin(_time * 0.8), cos(_time * 0.55)) * 0.004
	var steps := clampi(ceili(delta * 60.0), 1, 8)
	var dt := delta / steps
	for _i in steps:
		_swing_vel += (-(_swing - idle) * 9.0 - _swing_vel * 0.5) * dt
		_swing += _swing_vel * dt
	_lamp_pivot.rotation = Vector3(_swing.x, 0, _swing.y)
	_chair.position = _chair_home + Vector3(0, 0, -_chair_slide)


	var lean := _lean_transform()
	for i in 2:
		_shoulders[i] = lean * (SHOULDERS[i] as Vector3)
	var giggle := sin(_time * 21.0) * _chuckle
	_head.position = lean * (HEAD_POS + Vector3(sin(_time * 0.9) * 0.01, sin(_time * 1.3) * 0.008 + absf(giggle) * 0.01,
		-_head_kick * 0.12))
	_head.rotation = Vector3(-_lean - _head_kick * 0.6 + _nod + sin(_time * 0.7) * 0.03 + giggle * 0.05 - _chuckle * 0.08,
		sin(_time * 0.4) * 0.06, sin(_time * 0.6) * 0.04 + _chuckle * 0.06)
	_place_dealer_parts(lean)
	for i in 2:
		var wrist: Vector3
		if _holding:
			var t := _grip_transform(i, _grips[i])
			if _grip_blend < 1.0 and _grips_from[i] != _grips[i]:
				t = _grip_transform(i, _grips_from[i]).interpolate_with(t, _grip_blend)
			_fists[i].transform = t
			hands[i].position = t.origin
			wrist = t * FIST_WRIST
		else:
			wrist = hands[i].transform * OPEN_WRIST
		_solve_arm(i, wrist)
	_dizzy.visible = _dizzy_amount > 0.01
	if _dizzy.visible:
		_dizzy.position = _head.position + Vector3(0, 0.36, 0.05)
		_dizzy.rotation = Vector3(0.25, _time * 3.0, 0)
		_dizzy.scale = Vector3.ONE * _dizzy_amount

	_shake = move_toward(_shake, 0.0, delta * 0.25)
	var jitter := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake
	var sway := Vector3(sin(_time * 0.5), sin(_time * 0.73), 0) * 0.004
	camera.position = CAMERA_POS + sway + jitter
	camera.look_at(CAMERA_TARGET + jitter * 0.5)
	if _cam_pitch != 0.0 or _cam_roll != 0.0:
		camera.rotate_object_local(Vector3.RIGHT, _cam_pitch)
		camera.rotate_object_local(Vector3.FORWARD, _cam_roll)
	camera.fov = base_fov - _fov_kick * 7.0


## 按画面宽高比设定垂直视角：16:9 时为 68°；比 16:9 更高的屏幕加大垂直视角，
## 保持 16:9 下的左右范围（两侧道具格不被裁掉），更宽的屏幕沿用 68° 并多看到两侧。
## @keyword-en fit-camera-aspect, fill-screen
## @keyword-cn 镜头适配比例, 铺满屏幕
func fit_aspect(aspect: float) -> void:
	var design := 16.0 / 9.0
	if aspect >= design or aspect <= 0.0:
		base_fov = 68.0
	else:
		base_fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(34.0)) * design / aspect))
	camera.fov = base_fov


# ---------------------------------------------------------------- 搭建场景

## 暖棕色背景、琥珀色的环境光、不加雾，灯罩、灯泡和枪口火光带一点柔光
## @keyword-cn 环境设置, 柔光
## @keyword-en world-environment, glow-bloom
func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("2a1d14")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.86, 0.68)
	env.ambient_light_energy = 0.44
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	# 蒂凡尼灯罩、灯泡、枪口火光这些亮过 1 的东西带一圈柔光
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)


## 暖色书房：窗口的午后阳光和一道斜照进来的光柱、两盏蒂凡尼吊灯的琥珀光、暖色补光，加上房间模型。
## @keyword-cn 房间模型, 补光
## @keyword-en room-model, fill-light
func _build_room() -> void:
	add_child(Props.model("room"))
	var window := OmniLight3D.new()
	window.light_color = Color(1.0, 0.88, 0.66)
	window.light_energy = 1.5
	window.omni_range = 4.5
	window.position = WINDOW_LIGHT_POS
	add_child(window)
	for at: Vector3 in TIFFANY_LIGHTS:
		var amber := OmniLight3D.new()
		amber.light_color = Color(1.0, 0.7, 0.4)
		amber.light_energy = 1.1
		amber.omni_range = 2.4
		amber.position = at + Vector3(0, -0.06, 0)
		add_child(amber)
	for x in [-1.9, 1.9]:
		var fill := OmniLight3D.new()
		fill.light_color = Color(1.0, 0.84, 0.62)
		fill.light_energy = 0.5
		fill.omni_range = 4.0
		fill.position = Vector3(x, 1.7, -1.3)
		add_child(fill)
	_build_sunbeam()


## 从窗户斜照进来的一道光柱：一根两头开口的长圆台，用吊灯光锥同一个加色着色器，只留很淡的金色
## @keyword-cn 窗口光柱, 阳光光束
## @keyword-en window-sunbeam, light-shaft
func _build_sunbeam() -> void:
	var beam := CylinderMesh.new()
	beam.top_radius = 0.42
	beam.bottom_radius = 0.75
	beam.height = 2.6
	beam.radial_segments = 20
	beam.cap_top = false
	beam.cap_bottom = false
	var glow := ShaderMaterial.new()
	glow.shader = LIGHT_CONE_SHADER
	glow.set_shader_parameter("strength", 0.035)
	glow.set_shader_parameter("color", Color(1.0, 0.86, 0.55))
	glow.set_shader_parameter("flicker", 1.0)
	var start := WINDOW_LIGHT_POS + Vector3(0, 0.1, -0.2)
	var end := Vector3(-0.75, -0.75, -1.0)
	var mid := (start + end) / 2.0
	var shaft := Props.part(self, beam, glow, mid)
	shaft.basis = Basis(Quaternion(Vector3.DOWN, (end - start).normalized())) * Basis.from_scale(
		Vector3(1, (end - start).length() / beam.height, 1))


## 加载桌面枪槽的定位点、槽边和两侧道具格。
## @keyword-cn 赌桌模型, 道具格
## @keyword-en table-model, item-slots
func _build_table() -> void:
	var table := Props.model("table")
	add_child(table)
	_gun_dock = table.find_child("GunDock", true, false) as Node3D
	_gun_slot_rim = table.find_child("GunSlotRim", true, false) as MeshInstance3D
	_gun_slot_hover = Props.glow(Color("d2ad70"), 0.65)
	var slot_mesh := PlaneMesh.new()
	slot_mesh.size = Vector2(0.2, 0.2)
	for side in 2:
		for slot in GameState.MAX_ITEMS:
			Props.part(self, slot_mesh, Props.material("slot"), slot_position(side, slot) + Vector3(0, 0.001, 0))
	for slot in GameState.MAX_ITEMS:
		_add_slot_key_label(slot)


## 在玩家一侧道具格的近角印上对应的道具键编号（1–8）。
## @keyword-en slot-key-label, terminal-keys
## @keyword-cn 道具格键号, 终端键位
func _add_slot_key_label(slot: int) -> void:
	var label := Label3D.new()
	label.text = str(slot + 1)
	label.font = SLOT_KEY_FONT
	label.font_size = 48
	label.pixel_size = 0.0019
	label.outline_size = 10
	label.modulate = Color("fff1a6")
	label.outline_modulate = Color(0.08, 0.13, 0.1, 0.9)
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	label.rotation.x = -PI / 2.0
	label.position = slot_position(P, slot) + Vector3(-0.07, 0.003, 0.064)
	add_child(label)


## 玩家第 slot 格（0–7）上道具在道具列表里的下标；空格返回 -1。
## @keyword-en slot-item-index, terminal-keys
## @keyword-cn 格子道具下标, 终端键位
func item_index_at(slot: int) -> int:
	for i in items[P].size():
		if items[P][i].get_meta("slot") == slot:
			return i
	return -1


## 放大正在查看说明的玩家道具；index 为 -1 时恢复原大小。
## @keyword-en focus-item, item-popup
## @keyword-cn 聚焦道具, 道具弹窗
func set_item_focus(index: int) -> void:
	for i in items[P].size():
		var model: Node3D = items[P][i]
		if model != _hover:
			model.scale = Vector3.ONE * ITEM_SCALE * (1.18 if i == index else 1.0)


## 吊灯挂在天花板的挂点上，灯、光锥和主光源一起摆动
## @keyword-cn 吊灯, 光锥
## @keyword-en pendant-lamp, light-cone
func _build_lamp() -> void:
	_lamp_pivot = Node3D.new()
	_lamp_pivot.position = LAMP_PIVOT
	add_child(_lamp_pivot)
	var lamp := Props.model("lamp")
	lamp.position = -LAMP_PIVOT
	_lamp_pivot.add_child(lamp)
	var hang := LAMP_POS - LAMP_PIVOT
	_lamp = SpotLight3D.new()
	_lamp.light_color = Color(1, 0.84, 0.62)
	_lamp.spot_range = 3.5
	_lamp.spot_angle = 50.0
	_lamp.spot_attenuation = 0.7
	_lamp.shadow_enabled = true
	_lamp.position = hang + Vector3(0, -0.1, 0)
	_lamp.rotation = Vector3(-PI / 2.0, 0, 0)
	_lamp_pivot.add_child(_lamp)

	var cone := CylinderMesh.new()
	cone.top_radius = 0.26
	cone.bottom_radius = 1.05
	cone.height = 1.45
	cone.radial_segments = 24
	cone.cap_top = false
	cone.cap_bottom = false
	_light_cone = ShaderMaterial.new()
	_light_cone.shader = LIGHT_CONE_SHADER
	# 房间够亮了，光锥只留一点暖意
	_light_cone.set_shader_parameter("strength", 0.05)
	_light_cone.set_shader_parameter("color", Color(1.0, 0.82, 0.5))
	Props.part(_lamp_pivot, cone, _light_cone, hang + Vector3(0, -0.8, 0))
	_build_dust()

	var face := SpotLight3D.new()
	face.light_color = Color(1.0, 0.9, 0.78)
	face.light_energy = 0.74
	face.spot_range = 1.9
	face.spot_angle = 30.0
	face.position = Vector3(0, 1.5, -0.45)
	add_child(face)
	face.look_at(HEAD_POS + Vector3(0, 0.02, 0))
	var fill := OmniLight3D.new()
	fill.light_color = Color(1.0, 0.88, 0.74)
	fill.light_energy = 0.6
	fill.omni_range = 1.8
	fill.position = Vector3(0, 0.55, 0.85)
	add_child(fill)


## 吊灯光里慢慢飘的金色小亮点
## @keyword-cn 灰尘粒子, 浮尘
## @keyword-en dust-particles, floating-dust
func _build_dust() -> void:
	var dust := CPUParticles3D.new()
	dust.amount = 14
	dust.lifetime = 12.0
	dust.preprocess = 12.0
	# 只在灯光照到的那一柱空间里（灰尘是不受光照的加色小点，放到暗处会像星星）
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	dust.emission_ring_axis = Vector3.UP
	dust.emission_ring_height = 0.9
	dust.emission_ring_radius = 0.55
	dust.emission_ring_inner_radius = 0.0
	dust.position = LAMP_POS + Vector3(0, -0.85, 0)
	dust.direction = Vector3.UP
	dust.spread = 180.0
	dust.initial_velocity_min = 0.004
	dust.initial_velocity_max = 0.02
	dust.gravity = Vector3(0, -0.003, 0)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.007, 0.007)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	quad.material = m
	dust.mesh = quad
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 0.9, 0.5, 0))
	fade.set_color(1, Color(1, 0.9, 0.5, 0))
	fade.add_point(0.2, Color(1, 0.88, 0.45, 0.7))
	fade.add_point(0.8, Color(1, 0.88, 0.45, 0.7))
	dust.color_ramp = fade
	add_child(dust)


## 加载浣熊庄家，缓存手臂、胸针定位点、怀表和红皮椅。
## @keyword-en build-dealer, table-scene
## @keyword-cn 创建庄家, 场景演出
func _build_dealer() -> void:
	_pupil = Props.glow(Color.WHITE, 2.0)
	var dealer := Props.dealer(_pupil)
	add_child(dealer)
	_head = dealer.get_node("Head")
	_head_mesh = _head as MeshInstance3D
	if _head_mesh and _head_mesh.mesh:
		_smile_shape = _head_mesh.find_blend_shape_by_name("Smile")
	for glint in ["PupilL", "PupilR"]:
		_glints.append(_head.get_node(glint))
	_chair = dealer.get_node("Chair")
	_chair_home = _chair.position
	_watch = dealer.get_node("Watch")
	for side in ["L", "R"]:
		hands.append(dealer.get_node("Hand" + side))
		_fists.append(dealer.get_node("Grip" + side))
		_upper_arms.append(dealer.get_node("UpperArm" + side))
		_forearms.append(dealer.get_node("Forearm" + side))
		_elbows.append(dealer.get_node("Elbow" + side))
	for i in 2:
		hands[i].position = HAND_REST[i]
	_show_fists(false)
	for n in TORSO_NODES:
		var node: Node3D = dealer.get_node(n)
		_dealer_nodes[n] = node
		_torso_base[n] = node.transform
	_build_hit_fx()
	_build_dizzy()
	set_dealer_form(1)


## 躯干前后仰的变换：绕髋部支点 HIP_PIVOT 转 _lean
## @keyword-cn 躯干变换, 后仰变换
## @keyword-en lean-transform, torso-pivot
func _lean_transform() -> Transform3D:
	var shake := sin(_time * 21.0 + 0.6) * _chuckle * 0.012
	return Transform3D(Basis(Vector3.RIGHT, -_lean - shake), HIP_PIVOT + Vector3(0, 0, -_chair_slide)) \
		* Transform3D(Basis.IDENTITY, -HIP_PIVOT)


## 同步马甲躯干与胸针的位置，带上胸针回正动画的角度。
## @keyword-en place-torso-parts, brooch-pose
## @keyword-cn 摆放躯干部件, 胸针姿势
func _place_dealer_parts(lean: Transform3D) -> void:
	for name in TORSO_NODES:
		var node: Node3D = _dealer_nodes[name]
		var pose: Transform3D = lean * (_torso_base[name] as Transform3D)
		if name == "Brooch":
			pose.basis = pose.basis.rotated(Vector3.BACK, _brooch_tilt)
		node.transform = pose


## 星星粒子共用的材质：朝镜头的星星贴图，颜色来自粒子颜色
## @keyword-cn 星星材质, 粒子材质
## @keyword-en star-material, particle-material
func _star_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.albedo_texture = Props.star_texture()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return m


## 庄家挨打时迸出来的东西：一把五颜六色、打着转的星星，和一团白色的卡通烟（换装时也用它们）
## @keyword-cn 星星粒子, 卡通烟
## @keyword-en star-burst, cartoon-puff
func _build_hit_fx() -> void:
	_sparks = CPUParticles3D.new()
	_sparks.emitting = false
	_sparks.one_shot = true
	_sparks.amount = 28
	_sparks.lifetime = 1.0
	_sparks.explosiveness = 0.95
	_sparks.local_coords = false
	_sparks.direction = Vector3(0, 0.6, 1)
	_sparks.spread = 75.0
	_sparks.initial_velocity_min = 0.8
	_sparks.initial_velocity_max = 2.0
	_sparks.gravity = Vector3(0, -2.2, 0)
	_sparks.damping_min = 0.6
	_sparks.damping_max = 1.4
	_sparks.angle_min = -180.0
	_sparks.angle_max = 180.0
	_sparks.angular_velocity_min = -360.0
	_sparks.angular_velocity_max = 360.0
	_sparks.scale_amount_min = 0.7
	_sparks.scale_amount_max = 1.4
	var star := QuadMesh.new()
	star.size = Vector2(0.08, 0.08)
	star.material = _star_material()
	_sparks.mesh = star
	# 每颗星星随机挑一种玩具颜色；整体随时间淡出
	var colors := Gradient.new()
	colors.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	colors.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8])
	colors.colors = PackedColorArray([Color("ffd23f"), Color("ff5d5d"), Color("4ab3ff"), Color("5fd068"),
		Color("ff9ec4")])
	_sparks.color_initial_ramp = colors
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.add_point(0.7, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	_sparks.color_ramp = fade
	add_child(_sparks)

	var puff_mat := StandardMaterial3D.new()
	puff_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puff_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	puff_mat.vertex_color_use_as_albedo = true
	puff_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	puff_mat.albedo_texture = Props.pixel_texture("smoke")
	puff_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_puff = CPUParticles3D.new()
	_puff.emitting = false
	_puff.one_shot = true
	_puff.amount = 9
	_puff.lifetime = 0.7
	_puff.explosiveness = 1.0
	_puff.local_coords = false
	_puff.direction = Vector3(0, 0.3, 1)
	_puff.spread = 90.0
	_puff.initial_velocity_min = 0.15
	_puff.initial_velocity_max = 0.5
	_puff.gravity = Vector3(0, 0.2, 0)
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.5))
	grow.add_point(Vector2(1, 1.6))
	_puff.scale_amount_curve = grow
	var puff := QuadMesh.new()
	puff.size = Vector2(0.14, 0.14)
	puff.material = puff_mat
	_puff.mesh = puff
	var puff_fade := Gradient.new()
	puff_fade.set_color(0, Color(1, 1, 1, 0.95))
	puff_fade.set_color(1, Color(1, 1, 1, 0))
	_puff.color_ramp = puff_fade
	add_child(_puff)


## 晕倒时头顶上转圈的五颗小黄星（在 _process 里跟着头、绕竖轴转）
## @keyword-cn 晕眩星星, 头顶转圈
## @keyword-en dizzy-stars, orbit-ring
func _build_dizzy() -> void:
	_dizzy = Node3D.new()
	_dizzy.visible = false
	add_child(_dizzy)
	var m := _star_material()
	m.vertex_color_use_as_albedo = false
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color = Color("ffd23f")
	var quad := QuadMesh.new()
	quad.size = Vector2(0.11, 0.11)
	for k in 5:
		var a := k * TAU / 5.0
		Props.part(_dizzy, quad, m, Vector3(cos(a) * 0.27, 0.03 * sin(a * 2.0), sin(a) * 0.27))


## 加载拳套枪，以桌面槽口作为固定的点击与悬停区域。
## @keyword-en build-gun, table-scene
## @keyword-cn 创建枪械, 场景演出
func _build_gun() -> void:
	gun = Props.punch_gun()
	add_child(gun)
	gun.transform = pose_transform("rest")
	_glove = gun.get_node("Glove")
	_glove_home = _glove.position
	_spring = gun.get_node("Spring")
	_hatch = gun.get_node("Hatch")
	_reset_punch()
	_gun_flash = OmniLight3D.new()
	_gun_flash.light_energy = 0.0
	_gun_flash.omni_range = 1.0
	_gun_flash.position = Vector3(0, 0.1, -0.1)
	gun.add_child(_gun_flash)

	_gun_slot_area = Area3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	var rim_bounds := _gun_slot_rim.get_aabb()
	# 仅覆盖槽主体，握把缺口之外的前排保持可拾取。
	var front := minf(rim_bounds.end.z, SHELL_ROW_Z - 0.10)
	box.size = Vector3(rim_bounds.size.x, 0.043, front - rim_bounds.position.z)
	shape.shape = box
	shape.position = to_local(_gun_slot_rim.to_global(
		Vector3(rim_bounds.get_center().x, 0.0, (rim_bounds.position.z + front) / 2.0)))
	_gun_slot_area.add_child(shape)
	add_child(_gun_slot_area)
	_gun_slot_area.input_event.connect(_on_gun_input)
	_gun_hover_ray.collide_with_areas = true
	_gun_hover_ray.collide_with_bodies = false





## 把双方编号与道具格编号转换成桌面位置
## @keyword-en slot-position, table-scene
## @keyword-cn 道具格位置, 场景演出
static func slot_position(side: int, slot: int) -> Vector3:
	var col: float = SLOT_COLS[slot % 2 + (2 if slot >= 4 else 0)]
	var row: float = SLOT_ROWS[side][(slot / 2) % 2]
	return Vector3(col, 0.0, row)


## 两段手臂 IK：肩固定，手腕到 wrist，肘按 ELBOW_POLES 往下往外弯；够不着时整条手臂沿直线拉长
## @keyword-cn 手臂IK, 肘部求解
## @keyword-en arm-ik, elbow-solve
func _solve_arm(i: int, wrist: Vector3) -> void:
	var shoulder := _shoulders[i]
	var to := wrist - shoulder
	var d := to.length()
	var dir := to / d
	var elbow: Vector3
	if d >= UPPER_ARM + FOREARM:
		elbow = shoulder + dir * UPPER_ARM * d / (UPPER_ARM + FOREARM)
	else:
		var cos_a := clampf((UPPER_ARM * UPPER_ARM + d * d - FOREARM * FOREARM) / (2.0 * UPPER_ARM * d), -1.0, 1.0)
		var pole: Vector3 = (ELBOW_POLES[i] as Vector3).lerp(GESTURE_POLES[i], _gesture_pole)
		var perp := (pole - dir * dir.dot(pole)).normalized()
		elbow = shoulder + dir * UPPER_ARM * cos_a + perp * UPPER_ARM * sqrt(1.0 - cos_a * cos_a)
	_place_segment(_upper_arms[i], shoulder, elbow)
	_place_segment(_forearms[i], elbow, wrist)
	_elbows[i].position = elbow


## 把沿本地 Y 轴长 1 米、原点居中的手臂段拉伸摆到两点之间
## @keyword-cn 手臂段, 两点摆放
## @keyword-en arm-segment, place-between
func _place_segment(segment: Node3D, from: Vector3, to: Vector3) -> void:
	var dir := to - from
	var rot := Basis(Quaternion(Vector3.UP, dir.normalized())) if dir.normalized().y > -0.999 else Basis(Vector3.RIGHT, PI)
	segment.transform = Transform3D(rot * Basis.from_scale(Vector3(1, dir.length(), 1)), (from + to) / 2.0)


## 握拳手在枪上某个握持点的变换：杆的轴向 = 本地 X，手腕（本地 -Y）尽量朝向肩膀
## @keyword-cn 握枪手势, 握持点
## @keyword-en gun-grip-pose, grip-anchor
func _grip_transform(i: int, where: String) -> Transform3D:
	var center: Vector3
	var axis := gun.transform.basis * Vector3.FORWARD
	match where:
		"grip":
			center = gun.transform * PISTOL_GRIP
			axis = gun.transform.basis * PISTOL_GRIP_AXIS
		"pump":
			center = gun.transform * (gun.get_node("Pump") as Node3D).position
		_:
			center = gun.transform * BARREL_GRIP
	if gun.position.y < 0.0:
		center.y = maxf(center.y, -0.035)
	var x := axis.normalized()
	var to_shoulder := _shoulders[i] - center
	var y := -(to_shoulder - x * x.dot(to_shoulder)).normalized()
	return Transform3D(Basis(x, y, x.cross(y)), center)


## 握枪时显示握拳手、隐藏张开的手（反之亦然）
## @keyword-cn 切换手型, 握拳手
## @keyword-en toggle-fist, hand-swap
func _show_fists(on: bool) -> void:
	for i in 2:
		hands[i].visible = not on
		_fists[i].visible = on


## 庄家伸手去拿桌上的枪：张开的手先伸到握把和护木上方，再换成握拳
## @keyword-cn 拿起枪, 伸手
## @keyword-en grab-gun, reach
func _grab_gun() -> void:
	var targets := [_grip_transform(0, "grip").origin, _grip_transform(1, "pump").origin]
	for i in 2:
		_tween_position(hands[i], targets[i] + Vector3(0, 0.04, 0), 0.28)
	await get_tree().create_timer(0.3).timeout
	_grips = ["grip", "pump"]
	_grips_from = _grips
	_grip_blend = 1.0
	_holding = true
	_show_fists(true)


## 枪放回桌上后松手，两只手收回桌边（被铐着就收到一起）
## @keyword-cn 放下枪, 松手
## @keyword-en release-gun, let-go
func _release_gun() -> void:
	_holding = false
	_show_fists(false)
	var rest: Array = HAND_CUFFED if _cuffs[D] != null else HAND_REST
	for i in 2:
		hands[i].position += Vector3(0, 0.04, 0)
		_tween_position(hands[i], rest[i], 0.3)
	await get_tree().create_timer(0.3).timeout


# ---------------------------------------------------------------- 交互

## 从玩家指针投射到槽口，保持悬停高亮与实际点击区域一致。
## @keyword-en dock-hover, pointer-ray
## @keyword-cn 枪槽高亮, 指针射线
func _physics_process(_delta: float) -> void:
	if not interactive or gun_pose != "rest" or _moving_gun:
		return
	var viewport := get_viewport()
	var pointer := viewport.get_mouse_position()
	if not viewport.get_visible_rect().has_point(pointer):
		_clear_hover(gun)
		return
	_gun_hover_ray.from = camera.project_ray_origin(pointer)
	_gun_hover_ray.to = _gun_hover_ray.from + camera.project_ray_normal(pointer) * camera.far
	var hit := get_world_3d().direct_space_state.intersect_ray(_gun_hover_ray)
	if hit.get("collider") == _gun_slot_area:
		_set_hover(gun)
	else:
		_clear_hover(gun)


## 枪已就位且允许操作时，处理槽口的左键拿枪。
## @keyword-en gun-input, table-scene
## @keyword-cn 枪械输入, 场景演出
func _on_gun_input(_camera: Node, event: InputEvent, _pos: Vector3, _normal: Vector3, _shape: int) -> void:
	if interactive and gun_pose == "rest" and not _moving_gun and _is_click(event):
		gun_clicked.emit()


## 在允许交互时把玩家道具点击转为道具下标信号
## @keyword-en item-input, table-scene
## @keyword-cn 道具输入, 场景演出
func _on_item_input(_camera: Node, event: InputEvent, _pos: Vector3, _normal: Vector3, _shape: int, model: Node3D) -> void:
	if interactive and _is_click(event) and items[P].has(model):
		item_clicked.emit(items[P].find(model))


## 判断输入事件是否为鼠标左键按下
## @keyword-en left-click, table-scene
## @keyword-cn 鼠标左键, 场景演出
func _is_click(event: InputEvent) -> bool:
	return event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT


## 悬停时点亮枪槽边缘或放大道具，并更新说明。
## @keyword-en set-hover, table-scene
## @keyword-cn 设置悬停, 场景演出
func _set_hover(target: Node3D) -> void:
	if _hover == target:
		return
	if _hover and is_instance_valid(_hover):
		if _hover == gun:
			_gun_slot_rim.material_override = null
		else:
			_hover.scale = Vector3.ONE * ITEM_SCALE
	_hover = target if interactive else null
	if _hover == null:
		hover_changed.emit("")
	elif _hover == gun:
		_gun_slot_rim.material_override = _gun_slot_hover
		hover_changed.emit("拳套枪：拿起来，决定朝谁出拳")
	else:
		var id: String = _hover.get_meta("id")
		# 用放大而不是抬高来高亮：抬高会让碰撞体离开鼠标，导致悬停闪烁
		_hover.scale = Vector3.ONE * ITEM_SCALE * 1.15
		hover_changed.emit("%s：%s" % [Items.display_name(id), Items.description(id)])


## 目标移出鼠标后清除其悬停状态
## @keyword-en clear-hover, table-scene
## @keyword-cn 清除悬停, 场景演出
func _clear_hover(target: Node3D) -> void:
	if _hover == target:
		_set_hover(null)


# ---------------------------------------------------------------- 道具

## 清空旧局道具、手铐、展示弹和退壳特效，让拳套枪回到槽内。
## @keyword-en reset-round, table-scene
## @keyword-cn 重置本局, 场景演出
func reset_round() -> void:
	for side in 2:
		for model in items[side]:
			model.queue_free()
		items[side].clear()
		set_cuffed(side, false)
	clear_shells()
	for effect in _shell_effects.get_children():
		effect.queue_free()
	_reset_punch()
	gun_pose = "rest"
	gun.transform = pose_transform("rest")
	_holding = false
	_show_fists(false)
	for i in 2:
		hands[i].position = HAND_REST[i]


## 将新发道具依次弹跳摆放到指定一侧的空格
## @keyword-en add-items, table-scene
## @keyword-cn 摆放道具, 场景演出
func add_items(side: int, ids: Array) -> void:
	for id in ids:
		var slot := _free_slot(side)
		if slot == -1:
			continue
		var model := Props.item(id)
		model.set_meta("id", id)
		model.set_meta("slot", slot)
		model.rotation.y = (PI if side == D else 0.0) + randf_range(-0.3, 0.3)
		model.position = slot_position(side, slot) + Vector3(0, 0.3, 0)
		model.scale = Vector3.ONE * 0.01
		add_child(model)
		items[side].append(model)
		if side == P:
			_make_pickable(model)
		var tw := create_tween().set_parallel().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tw.tween_property(model, "position:y", 0.0, 0.35)
		tw.tween_property(model, "scale", Vector3.ONE * ITEM_SCALE, 0.2)
		sfx.play("thud", -4.0)
		await get_tree().create_timer(0.14).timeout


## 按填格顺序查找指定一侧可用的道具格
## @keyword-en free-slot, table-scene
## @keyword-cn 空道具格, 场景演出
func _free_slot(side: int) -> int:
	var used := []
	for model in items[side]:
		used.append(model.get_meta("slot"))
	for slot in SLOT_FILL_ORDER:
		if not used.has(slot):
			return slot
	return -1


## 道具的点击范围：贴着模型网格的包围盒（四周留 1 厘米）。
## 不能用统一的高盒子：近排道具的高盒子在屏幕上会挡住远排道具的下半截，鼠标指着远排道具却选不中
## @keyword-cn 点击范围, 道具拾取
## @keyword-en pick-shape, item-picking
func _make_pickable(model: Node3D) -> void:
	var bounds := AABB()
	var first := true
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var to_model := Transform3D.IDENTITY
		var node: Node = mi
		while node != model:
			to_model = (node as Node3D).transform * to_model
			node = node.get_parent()
		var box_aabb: AABB = to_model * mi.get_aabb()
		bounds = box_aabb if first else bounds.merge(box_aabb)
		first = false
	bounds = bounds.grow(0.01)
	bounds.size.y = maxf(bounds.size.y, 0.03)
	var area := Area3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = bounds.size
	shape.shape = box
	shape.position = bounds.get_center()
	area.add_child(shape)
	model.add_child(area)
	area.input_event.connect(_on_item_input.bind(model))
	area.mouse_entered.connect(_set_hover.bind(model))
	area.mouse_exited.connect(_clear_hover.bind(model))


## 道具被使用：拿起来送到目标位置然后消失。庄家会伸手去拿。
## @keyword-en animate-item, table-scene
## @keyword-cn 道具动画, 场景演出
func animate_use(side: int, index: int, id: String) -> void:
	var model: Node3D = items[side][index]
	items[side].remove_at(index)
	_clear_hover(model)
	var target := _use_target(side, id)
	var hand: Node3D = null
	var hand_home := Vector3.ZERO
	if side == D:
		hand = hands[1] if model.position.x > 0.0 else hands[0]
		hand_home = hand.position
		await _tween_position(hand, model.position + Vector3(0, 0.02, -0.04), 0.3)
		_tween_position(hand, target + Vector3(0, -0.02, -0.06), 0.45)
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(model, "position", target, 0.45)
	tw.tween_property(model, "rotation", model.rotation + Vector3(0.5, 0.9, 0), 0.45)
	await tw.finished
	await get_tree().create_timer(0.15).timeout
	var shrink := create_tween()
	shrink.tween_property(model, "scale", TINY, 0.18)
	await shrink.finished
	model.queue_free()
	if hand:
		_tween_position(hand, hand_home, 0.35)


## 按使用者和道具类型计算使用动画目标位置
## @keyword-en item-target, table-scene
## @keyword-cn 道具目标, 场景演出
func _use_target(side: int, id: String) -> Vector3:
	match id:
		Items.BOOST:
			return _glove.global_position + Vector3(0, 0.10, 0)
		Items.MAGNIFIER, Items.INVERTER:
			return gun.global_transform * Vector3(0, 0.12, -0.2)
		Items.HANDCUFFS:
			return Vector3(0, 0.08, -0.68) if side == P else Vector3(0, 0.45, 0.9)
	return CAMERA_POS + Vector3(0, -0.2, -0.35) if side == P else HEAD_POS + Vector3(0, -0.1, 0.25)


## 显示或移除手铐并调整庄家双手位置
## @keyword-en set-cuffed, table-scene
## @keyword-cn 显示手铐, 场景演出
func set_cuffed(side: int, on: bool) -> void:
	if on == (_cuffs[side] != null):
		return
	if not on:
		_cuffs[side].queue_free()
		_cuffs[side] = null
		if side == D:
			for i in 2:
				_tween_position(hands[i], HAND_REST[i], 0.3)
		return
	var model := Props.item(Items.HANDCUFFS)
	add_child(model)
	_cuffs[side] = model
	if side == D:
		model.position = Vector3(0, 0.03, -0.66)
		for i in 2:
			_tween_position(hands[i], HAND_CUFFED[i], 0.3)
	else:
		model.position = Vector3(0, 0.5, 0.9)
		model.rotation = Vector3(1.0, 0, 0)
		model.scale = Vector3.ONE * 1.3


# ---------------------------------------------------------------- 子弹

## 将公开的实弹和空包弹立在桌上展示
## @keyword-en show-shells, table-scene
## @keyword-cn 展示子弹, 场景演出
func show_shells(shells: Array) -> void:
	clear_shells()
	var count := shells.size()
	for i in count:
		var s := Props.shell(shells[i])
		s.position = Vector3((i - (count - 1) / 2.0) * 0.065, 0.0, SHELL_ROW_Z)
		s.scale = Vector3.ONE * 0.01
		add_child(s)
		_table_shells.append(s)
		create_tween().tween_property(s, "scale", Vector3.ONE * 1.25, 0.15)
		sfx.play("insert", -10.0)
		await get_tree().create_timer(0.07).timeout


## 把桌上展示的子弹逐发移动到枪中
## @keyword-en animate-loading, table-scene
## @keyword-cn 装弹动画, 场景演出
func load_shells() -> void:
	var port := gun.global_transform * Vector3(0, -0.04, 0.0)
	for s in _table_shells:
		var tw := create_tween().set_parallel()
		tw.tween_property(s, "position", port, 0.16)
		tw.tween_property(s, "scale", Vector3.ONE * 0.3, 0.16)
		await tw.finished
		sfx.play("insert", -3.0)
		s.queue_free()
		await get_tree().create_timer(0.05).timeout
	_table_shells.clear()


## 移除桌上全部展示用子弹模型
## @keyword-en clear-shells, table-scene
## @keyword-cn 清空展示弹, 场景演出
func clear_shells() -> void:
	for s in _table_shells:
		s.queue_free()
	_table_shells.clear()


## 放大镜：在槽口上方亮出当前子弹，使结果高于桌面。
## @keyword-en peek-shell, table-scene
## @keyword-cn 查看子弹, 场景演出
func peek_shell(live: bool) -> void:
	var s := Props.shell(live, true)
	s.position = gun.global_transform.origin + Vector3(0, 0.09, 0.05)
	s.position.y = maxf(s.position.y, 0.155)
	s.scale = Vector3.ONE * 0.01
	_shell_effects.add_child(s)
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector3.ONE * 2.0, 0.2)
	tw.parallel().tween_property(s, "rotation:y", TAU, 1.6)
	tw.tween_interval(0.2)
	tw.tween_property(s, "scale", TINY, 0.2)
	tw.tween_callback(s.queue_free)


## 拉动泵动护木；eject 为 -1 时不退壳，0/1 表示退出空包弹/实弹
## @keyword-en rack-gun, table-scene
## @keyword-cn 拉动枪栓, 场景演出
func rack(eject := -1) -> void:
	var pump: Node3D = gun.get_node("Pump")
	var z0 := -0.24
	sfx.play("rack")
	var tw := create_tween()
	tw.tween_property(pump, "position:z", z0 + 0.08, 0.1)
	tw.tween_property(pump, "position:z", z0, 0.12)
	if eject != -1:
		_eject_shell(eject == 1)
	await tw.finished


## 生成指定颜色的弹壳并执行抛出动画
## @keyword-en eject-shell, table-scene
## @keyword-cn 抛出弹壳, 场景演出
func _eject_shell(live: bool) -> void:
	var s := Props.shell(live)
	var start := gun.global_transform * Vector3(0.04, 0.02, 0.0)
	var end := Vector3(clampf(start.x + 0.35, -0.9, 0.9), 0.017, SHELL_ROW_Z)
	var spin := Vector3(randf_range(4, 9), randf_range(4, 9), randf_range(4, 9))
	s.position = start
	_shell_effects.add_child(s)
	var tw := s.create_tween()
	tw.tween_method(_shell_arc.bind(s, start, end, spin), 0.0, 1.0, 0.55)
	tw.tween_property(s, "rotation", Vector3(PI / 2.0, randf() * TAU, 0), 0.06)
	tw.tween_interval(1.6)
	tw.tween_property(s, "scale", TINY, 0.3)
	tw.tween_callback(s.queue_free)


## 按动画进度更新弹壳抛物线和翻转姿态
## @keyword-en shell-arc, table-scene
## @keyword-cn 弹壳弧线, 场景演出
func _shell_arc(t: float, s: Node3D, start: Vector3, end: Vector3, spin: Vector3) -> void:
	s.position = start.lerp(end, t) + Vector3(0, sin(t * PI) * 0.22, 0)
	s.rotation = spin * t


# ---------------------------------------------------------------- 拳套枪

## 枪的收纳、离槽、持枪与瞄准姿势，收纳位置读取桌面模型定位点。
## @keyword-cn 持枪姿势, 瞄准姿势
## @keyword-en gun-pose, aim-pose
func pose_transform(pose: String) -> Transform3D:
	match pose:
		# 玩家持枪：枪放在画面右下、离镜头留出距离，枪身几乎顺着视线方向，画面上接近竖直不歪
		"player_hold":
			return _aim(Vector3(0.12, 0.42, 0.68), Vector3(0.06, 0.42, -1.2))
		"player_at_dealer":
			return _aim(Vector3(0.22, 0.43, 0.58), HEAD_POS + Vector3(0, -0.17, 0.18))
		"player_at_self":
			return _aim(Vector3(0.16, 0.36, 0.35), CAMERA_POS + Vector3(0.04, -0.13, 0))
		# 庄家：枪托夹在右胸前，右手握握把、左手托护木，枪口斜指桌面
		"dealer_hold":
			return _tucked(Vector3(-0.2, 0.28, -0.90), Vector3(0.55, 0.22, 0.1))
		# 枪托顶在胸口正中，枪口直指玩家的脸（稍微偏一点，看得出枪身）
		"dealer_at_player":
			return _tucked(Vector3(-0.08, 0.40, -0.93), CAMERA_POS + Vector3(-0.08, -0.12, 0))
		# 枪托搭在桌上，两只手握着前段把枪口拉到自己下巴底下
		"dealer_at_self":
			return _tucked(Vector3(0.02, 0.26, 0.16), HEAD_POS + Vector3(0, -0.20, 0.21))
	var dock_position := to_local(_gun_dock.global_position)
	if pose == "dock_clear":
		dock_position.y += GUN_DOCK_LIFT
	return _scaled(Transform3D(Basis.looking_at(Vector3.RIGHT, Vector3.BACK), dock_position))


## 构造枪口朝向目标并应用统一缩放的变换
## @keyword-en aim-transform, table-scene
## @keyword-cn 瞄准变换, 场景演出
func _aim(from: Vector3, target: Vector3) -> Transform3D:
	return _scaled(Transform3D(Basis.looking_at(target - from, Vector3.UP), from))


## 托底板放在 butt、枪口朝 target 的枪变换
## @keyword-cn 枪托定位, 持枪瞄准
## @keyword-en butt-placement, shouldered-aim
func _tucked(butt: Vector3, target: Vector3) -> Transform3D:
	var t := _aim(butt, target)
	t.origin = butt - t.basis * BUTT
	return t


## 为给定枪械变换应用统一模型缩放
## @keyword-en scaled-transform, table-scene
## @keyword-cn 缩放变换, 场景演出
func _scaled(t: Transform3D) -> Transform3D:
	return Transform3D(t.basis * Basis.from_scale(Vector3.ONE * GUN_SCALE), t.origin)


## 顺序执行取放和持枪动画；枪在槽边只做竖直升降，庄家的双爪随枪移动。
## @keyword-cn 移动枪, 握枪动画
## @keyword-en move-gun, hold-animation
func gun_to(pose: String, duration := 0.5) -> void:
	while _moving_gun:
		await gun_motion_finished
	if gun_pose == pose:
		return
	_moving_gun = true
	var was_docked := gun_pose == "rest"
	var will_dock := pose == "rest"
	if was_docked:
		_clear_hover(gun)
	var grips: Array = DEALER_GRIPS.get(pose, [])
	if not grips.is_empty() and not _holding:
		await _grab_gun()
	elif grips.is_empty() and _holding and not will_dock:
		await _release_gun()
	if _holding:
		_grips_from = _grips
		_grips = grips if not grips.is_empty() else ["grip", "pump"]
		_grip_blend = 0.0
	var from := gun.transform
	var to := pose_transform(pose)
	var clear := pose_transform("dock_clear")
	var tw := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if was_docked:
		tw.tween_method(_lerp_gun.bind(from, clear), 0.0, 1.0, 0.19)
		from = clear
	tw.tween_method(_lerp_gun.bind(from, clear if will_dock else to), 0.0, 1.0, duration)
	tw.parallel().tween_property(self, "_grip_blend", 1.0, duration)
	if will_dock:
		tw.tween_method(_lerp_gun.bind(clear, to), 0.0, 1.0, 0.19)
	await tw.finished
	if will_dock:
		sfx.play("click", -12.0)
	if _holding and grips.is_empty():
		await _release_gun()
	gun_pose = pose
	_moving_gun = false
	gun_motion_finished.emit()


## 在两种枪械变换之间插值更新枪的位置与姿态
## @keyword-en lerp-gun, table-scene
## @keyword-cn 枪械插值, 场景演出
func _lerp_gun(w: float, from: Transform3D, to: Transform3D) -> void:
	gun.transform = from.interpolate_with(to, w)


## 确定出拳后翻开仓盖，弹簧带着拳套伸向目标，随后收回并关盖。
## @keyword-en punch-shot, spring-extension
## @keyword-cn 出拳演出, 弹簧伸缩
func fire(target: int, boosted: bool) -> void:
	_reset_punch()
	var hit_at := CAMERA_POS + Vector3(0.05, -0.12, -0.33) if target == P else HEAD_POS + Vector3(0, -0.31, 0.30)
	var end := gun.to_local(hit_at)
	_glove.scale = Vector3.ONE * (1.4 if boosted else 1.0)
	_punch_tween = create_tween()
	_punch_tween.tween_property(_hatch, "rotation:x", 1.90, 0.075)
	_punch_tween.tween_method(_set_punch_position, _glove_home, end, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_swing_vel += Vector2(0.07, -0.06) * (1.5 if boosted else 1.0)
	await _punch_tween.finished
	_punch_tween = create_tween()
	_punch_tween.tween_interval(0.09)
	_punch_tween.tween_method(_set_punch_position, end, _glove_home, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_punch_tween.tween_property(_hatch, "rotation:x", 0.0, 0.10)
	_punch_tween.tween_property(_glove, "scale", Vector3.ONE, 0.0)


## 按拳套在枪身局部的位置同步弹簧的旋转和长度。
## @keyword-en position-glove, stretch-spring
## @keyword-cn 拳套位置, 拉伸弹簧
func _set_punch_position(at: Vector3) -> void:
	_glove.position = at
	var travel := at - _glove_home
	_spring.visible = travel.length_squared() > 0.0001
	_glove.visible = _spring.visible
	if _spring.visible:
		_spring.basis = Basis.looking_at(travel, Vector3.UP).scaled_local(Vector3(1, 1, travel.length()))


## 取消进行中的出拳，隐藏拳套并把仓盖恢复到统一闭合状态。
## @keyword-en reset-punch, closed-hatch
## @keyword-cn 重置拳套, 关闭仓盖
func _reset_punch() -> void:
	if _punch_tween:
		_punch_tween.kill()
	_glove.scale = Vector3.ONE
	_set_punch_position(_glove_home)
	_hatch.rotation.x = 0.0


## 道具作用在枪上时的一下彩色闪光
## @keyword-en flash-gun, table-scene
## @keyword-cn 枪械闪光, 场景演出
func flash_gun(color: Color) -> void:
	_gun_flash.light_color = color
	_gun_flash.light_energy = 4.0
	create_tween().tween_property(_gun_flash, "light_energy", 0.0, 0.5)


# ---------------------------------------------------------------- 庄家

## 轮到庄家时眼睛里的高光闪成金色，平时是白色；这条命没了（晕倒）时高光熄灭
## @keyword-cn 回合提示, 眼睛高光
## @keyword-en turn-indicator, eye-sparkle
func set_dealer_active(on: bool) -> void:
	var c := Color(0.08, 0.06, 0.05) if _dead else (Color("e7c98b") if on else Color.WHITE)
	_pupil.albedo_color = c
	_pupil.emission = c


## 同步当前局数与桌上怀表的显示。
## @keyword-en set-form, round-props
## @keyword-cn 设置阶段, 局间配饰
func set_dealer_form(form: int) -> void:
	dealer_form = form
	_watch.visible = form == 3
	_watch.position = WATCH_REST


## 开新盘时恢复浣熊姿态、椅子、配饰和灯光。
## @keyword-en reset-game, reset-dealer
## @keyword-cn 新开一盘, 重置庄家
func reset_game() -> void:
	_lean = 0.0
	_head_kick = 0.0
	_chair_slide = 0.0
	_nod = 0.0
	_brooch_tilt = 0.0
	_dizzy_amount = 0.0
	if _laugh_tween:
		_laugh_tween.kill()
	_smile = 0.0
	_chuckle = 0.0
	_gesture_pole = 0.0
	_lamp_dim = 1.0
	_dead = false
	_set_dealer_flush(0.0)
	set_dealer_active(false)
	set_dealer_form(1)


## 浣熊中拳时后仰并迸出星星；重拳把椅子向后推出，再滑回桌边。
## @keyword-cn 庄家受击, 受击反应
## @keyword-en dealer-hit, hit-reaction
func dealer_hit(damage: int) -> void:
	var heavy := damage > 1
	_brooch_tilt = -0.23 if heavy else -0.13
	if heavy:
		var slide := create_tween()
		slide.tween_property(self, "_chair_slide", 0.34, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		slide.tween_interval(0.38)
		slide.tween_property(self, "_chair_slide", 0.0, 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	_shake = 0.045 if heavy else 0.03
	_fov_kick = 0.8 if heavy else 0.55
	create_tween().tween_property(self, "_fov_kick", 0.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var kick := create_tween()
	kick.tween_property(self, "_head_kick", 1.3 if heavy else 1.0, 0.05)
	kick.tween_property(self, "_head_kick", 0.0, 1.1).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	var lean := create_tween()
	lean.tween_property(self, "_lean", 0.3 if heavy else 0.2, 0.07)
	lean.tween_property(self, "_lean", 0.0, 1.0).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	create_tween().tween_method(_set_dealer_flush, 0.6, 0.0, 0.8)
	_pupil.emission_energy_multiplier = 6.0
	create_tween().tween_property(_pupil, "emission_energy_multiplier", 2.0, 0.6)
	if not _holding:
		for i in 2:
			var rest := hands[i].position
			var spasm := create_tween()
			spasm.tween_property(hands[i], "position", rest + Vector3(0, 0.06, 0.02), 0.06)
			spasm.tween_property(hands[i], "position", rest, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_burst_stars(_head.global_transform * Vector3(0, 0.05, 0.15), 34 if heavy else 17, 6 if heavy else 3)
	if heavy:
		var dizzy := create_tween()
		dizzy.tween_property(self, "_dizzy_amount", 0.85, 0.22)
		dizzy.tween_interval(0.42)
		dizzy.tween_property(self, "_dizzy_amount", 0.0, 0.30)


## 浣熊全身泛红的程度（0 = 本来的颜色），受击时由补间从 0.6 退回 0
## @keyword-cn 受击泛红, 庄家变色
## @keyword-en hit-flush, dealer-flush
func _set_dealer_flush(amount: float) -> void:
	Props.set_dealer_tint(Color(1, 0.55, 0.55), amount)


## 在 at 处迸出 count 颗彩色星星和 puffs 朵白色的卡通烟（数量要在重新发射之前设好，发射中改会把粒子清掉）
## @keyword-cn 迸星星, 卡通烟
## @keyword-en burst-stars, puff-burst
func _burst_stars(at: Vector3, count: int, puffs := 9) -> void:
	_sparks.amount = count
	_sparks.global_position = at
	_sparks.restart()
	_puff.amount = puffs
	_puff.global_position = at
	_puff.restart()





## 玩家中拳：镜头被打得往上一仰、歪向一边，然后晕乎乎地慢慢晃回来
## @keyword-cn 玩家受击镜头, 镜头歪斜
## @keyword-en player-hit-camera, camera-knock
func player_hit(damage: int) -> void:
	_shake = 0.05 + 0.015 * damage
	_cam_pitch = 0.22
	_cam_roll = randf_range(0.15, 0.22) * (1.0 if randf() < 0.5 else -1.0)
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "_cam_pitch", 0.0, 1.6).set_delay(0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var roll := create_tween()
	roll.tween_interval(0.4)
	roll.tween_property(self, "_cam_roll", -_cam_roll * 0.25, 0.9).set_trans(Tween.TRANS_SINE)
	roll.tween_property(self, "_cam_roll", 0.0, 0.9).set_trans(Tween.TRANS_SINE)


## 这条命没了：浣熊晕倒了——上身往前一趴、头垂下来、眼睛里的高光熄灭，头顶冒出一圈转着的小星星
## @keyword-cn 庄家倒下, 一条命结束
## @keyword-en dealer-die, life-lost
func dealer_die() -> void:
	_dead = true
	set_dealer_active(false)
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "_lean", -0.3, 0.8)
	tw.tween_property(self, "_head_kick", -0.9, 0.9)
	create_tween().tween_property(self, "_dizzy_amount", 1.0, 0.4).set_delay(0.3).set_trans(Tween.TRANS_BACK) \
		.set_ease(Tween.EASE_OUT)
	sfx.play("thud", -2.0)
	sfx.play("tweet", -6.0)
	await tw.finished


## 庄家重新坐直，再进入对应开局动作。
## @keyword-en dealer-transition, next-round-gesture
## @keyword-cn 庄家过场, 下一局动作
func transform_to(form: int) -> void:
	_dead = false
	var rise := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	rise.tween_property(self, "_lean", 0.0, 0.48)
	rise.tween_property(self, "_head_kick", 0.0, 0.48)
	rise.tween_property(self, "_dizzy_amount", 0.0, 0.24)
	rise.tween_property(self, "_brooch_tilt", 0.0, 0.48)
	await rise.finished
	await dealer_gesture(form)


## 在三局开始时依次点头、搓爪子或把怀表扣在桌面。
## @keyword-en dealer-gesture, round-tell
## @keyword-cn 庄家动作, 局间演出
func dealer_gesture(form: int) -> void:
	match form:
		1:
			var nod := create_tween().set_trans(Tween.TRANS_SINE)
			nod.tween_property(self, "_nod", 0.18, 0.24)
			nod.tween_property(self, "_nod", 0.0, 0.30)
			await nod.finished
		2:
			set_dealer_form(form)
			await _rub_paws()
		3:
			var hand := hands[1]
			var rest := hand.position
			var pocket := WATCH_POCKET
			await _tween_position(hand, pocket, 0.27)
			set_dealer_form(form)
			_watch.position = pocket + Vector3(0, -0.033, 0)
			_tween_position(hand, WATCH_REST + Vector3(0, 0.032, 0), 0.39)
			await _tween_position(_watch, WATCH_REST, 0.39)
			sfx.play("thud", -8.0)
			await _tween_position(hand, rest, 0.22)


## 第二局开场：两只爪子从身体两边绕到胸前凑在一起，来回搓三下，再放回桌上。
## 这个模型的手臂短、肚子圆，手横过身体去够另一只手臂一定会从马甲里穿出来，所以动作只在胸前完成
## @keyword-en rub-paws, round-two-gesture
## @keyword-cn 搓爪子, 第二局动作
func _rub_paws() -> void:
	var rests := [hands[0].position, hands[1].position]
	var reach := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	reach.tween_property(self, "_gesture_pole", 1.0, 0.3)
	for i in 2:
		reach.tween_property(hands[i], "position", RUB_POINTS[i], 0.3)
		reach.tween_property(hands[i], "rotation", Vector3(0, 0.5 if i == 0 else -0.5, 0), 0.3)
	await reach.finished
	for k in 3:
		var rub := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var shift := Vector3(0, 0, 0.035 if k % 2 == 0 else -0.035)
		rub.tween_property(hands[0], "position", (RUB_POINTS[0] as Vector3) + shift, 0.11)
		rub.tween_property(hands[1], "position", (RUB_POINTS[1] as Vector3) - shift, 0.11)
		sfx.play("whoosh", -22.0)
		await rub.finished
	var back := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	back.tween_property(self, "_gesture_pole", 0.0, 0.32)
	for i in 2:
		back.tween_property(hands[i], "position", rests[i], 0.32)
		back.tween_property(hands[i], "rotation", Vector3.ZERO, 0.32)
	await back.finished


## 玩家中拳之后浣熊咧嘴一笑：等镜头被打歪的那一下过去，嘴角和两腮往上提、眼睛眯起来，
## 头一点一点地憋笑、肩膀跟着颤，一秒多以后慢慢收回。不阻塞流程
## @keyword-en dealer-laugh, gloat
## @keyword-cn 庄家偷笑, 得意
func dealer_laugh() -> void:
	if _laugh_tween:
		_laugh_tween.kill()
	_laugh_tween = create_tween()
	_laugh_tween.tween_interval(0.35)
	_laugh_tween.tween_property(self, "_smile", 1.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_laugh_tween.parallel().tween_property(self, "_chuckle", 1.0, 0.25)
	_laugh_tween.tween_interval(1.15)
	_laugh_tween.tween_property(self, "_chuckle", 0.0, 0.35)
	_laugh_tween.parallel().tween_property(self, "_smile", 0.0, 0.5).set_delay(0.15)


## 浣熊放下枪后伸手扶正被打歪的胸针。
## @keyword-en straighten-brooch, dealer-composure
## @keyword-cn 扶正胸针, 庄家镇定
func straighten_brooch() -> void:
	if _cuffs[D] != null:
		return
	var hand := hands[1]
	var rest := hand.position
	var brooch: Node3D = _dealer_nodes["Brooch"]
	await _tween_position(hand, brooch.position + Vector3(0.045, -0.01, 0.075), 0.24)
	create_tween().tween_property(self, "_brooch_tilt", 0.0, 0.19)
	await _tween_position(hand, rest, 0.27)


## 庄家对自己空响后放下枪，两爪短促地收紧又松开。
## @keyword-en dealer-relief, blank-reaction
## @keyword-cn 庄家松口气, 空响反应
func dealer_relief() -> void:
	if _cuffs[D] != null:
		return
	var reaction := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	for i in 2:
		reaction.tween_property(hands[i], "position", hands[i].position + Vector3(0, 0.045, 0.027), 0.15)
	var settle := reaction.chain().tween_property(hands[0], "position", HAND_REST[0], 0.19)
	settle.set_ease(Tween.EASE_OUT)
	reaction.parallel().tween_property(hands[1], "position", HAND_REST[1], 0.19)
	await reaction.finished


## 最后一条命也没了：浣熊彻底趴下，头顶的星星一直转
## @keyword-cn 最终死亡, 彻底趴下
## @keyword-en final-death, flop-down
func dealer_final_death() -> void:
	sfx.play("tweet", -4.0)
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "_lean", -0.38, 1.2)
	tw.tween_property(self, "_dizzy_amount", 1.2, 1.2)
	await tw.finished





## 增大当前镜头震动强度
## @keyword-en camera-shake, table-scene
## @keyword-cn 镜头震动, 场景演出
func shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


## 补间节点的位置并返回可等待的完成信号
## @keyword-en tween-position, table-scene
## @keyword-cn 位置补间, 场景演出
func _tween_position(node: Node3D, to: Vector3, duration: float) -> Signal:
	var tw := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(node, "position", to, duration)
	return tw.finished
