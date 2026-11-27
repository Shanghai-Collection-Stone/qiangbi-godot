## 加载模型并提供像素材质、道具和卡通贴图
## @keyword-en game-props, props
## @keyword-cn 游戏模型, 模型材质
class_name Props
extends RefCounted
## 模型、材质和贴图的入口。模型由 art/blender/ 下的 Blender 脚本生成（art/models/*.glb），
## 贴图由 art/blender/process_textures.py 和 art/blender/paint_textures.py 生成。
## GLB 材质加载时按名称替换：环境用最近邻采样，桌面道具用线性各向异性采样。
## 模型约定：霰弹枪枪口朝本地 -Z；子弹、道具的原点在底部中心。

## 模型和贴图目录（由 art 模块生成）
## @keyword-cn 资源目录, 模型目录
## @keyword-en asset-dir, model-dir
const MODEL_DIR := "res://art/models/"
## 环境贴图与道具标签的资源根目录
## @keyword-en texture-dir, props
## @keyword-cn 贴图目录, 模型材质
const TEXTURE_DIR := "res://art/textures/"

## 材质表：key → [颜色, 粗糙度, 金属度, 贴图名（空 = 无贴图）, 自发光强度（0 = 不发光）]
## key 与 Blender 脚本里的材质名逐字一致。
## @keyword-cn 材质规格, 材质键
## @keyword-en material-spec, material-key
const MATERIALS := {
	"felt": [Color("9dbab6"), 0.95, 0.0, "felt", 0.0],
	"wood": [Color(1, 1, 1), 0.6, 0.0, "wood", 0.0],
	"metal": [Color(1, 1, 1), 0.4, 0.7, "metal", 0.0],
	"metal_dark": [Color(0.55, 0.55, 0.58), 0.5, 0.6, "metal", 0.0],
	"metal_bright": [Color(0.85, 0.87, 0.9), 0.25, 0.85, "", 0.0],
	"rust": [Color(1, 1, 1), 0.9, 0.3, "rust", 0.0],
	"brass": [Color("bc9555"), 0.46, 0.55, "", 0.0],
	"rubber": [Color(0.04, 0.04, 0.04), 0.9, 0.0, "", 0.0],
	"black": [Color(0.01, 0.01, 0.01), 1.0, 0.0, "", 0.0],
	"plastic_black": [Color(0.05, 0.05, 0.055), 0.45, 0.0, "", 0.0],
	"hull": [Color(1, 1, 1), 0.5, 0.0, "shell_hull", 0.0],
	"lens": [Color(0.6, 0.85, 0.95, 0.45), 0.05, 0.0, "", 0.3],
	"cigs": [Color(1, 1, 1), 0.8, 0.0, "cigs", 0.0],
	"paper": [Color(0.92, 0.91, 0.87), 0.9, 0.0, "", 0.0],
	"filter": [Color(0.8, 0.5, 0.2), 0.9, 0.0, "", 0.0],
	"beer": [Color(1, 1, 1), 0.35, 0.5, "beer", 0.0],
	"pills": [Color(1, 1, 1), 0.8, 0.0, "pills", 0.0],
	"amber": [Color(0.55, 0.25, 0.05), 0.2, 0.0, "", 0.0],
	"cap_white": [Color(0.88, 0.88, 0.85), 0.6, 0.0, "", 0.0],
	"phone": [Color(1, 1, 1), 0.45, 0.0, "phone", 0.0],
	"inverter": [Color(1, 1, 1), 0.5, 0.4, "inverter", 0.0],
	"inverter_glow": [Color(0.78, 0.42, 0.98), 1.0, 0.0, "", 1.6],
	"red_paint": [Color(0.55, 0.08, 0.05), 0.6, 0.0, "", 0.0],
	"slot": [Color(1, 1, 1), 1.0, 0.0, "", 0.0],
	# 赌桌和吊灯
	"rail": [Color("c4a58a"), 0.63, 0.0, "wood", 0.0],
	"table_star": [Color(1, 1, 1, 0.92), 0.9, 0.0, "table_star", 0.0],
	"lamp_inner": [Color("fff0d0"), 0.6, 0.0, "", 0.0],
	"bulb": [Color(1, 0.93, 0.78), 1.0, 0.0, "", 3.0],
	# 蒂凡尼灯罩的彩色玻璃：不受光照、颜色乘到 1 以上，在柔光里发亮
	"tiffany": [Color(1.5, 1.3, 1.1), 1.0, 0.0, "tiffany", 1.0],
	# 暖色书房
	"planks": [Color("8a6a52"), 0.75, 0.0, "planks", 0.0],
	"ceiling": [Color("4a3226"), 0.8, 0.0, "wood", 0.0],
	"wood_dark": [Color("6e4a36"), 0.55, 0.0, "wood", 0.0],
	"damask": [Color.WHITE, 0.9, 0.0, "damask", 0.0],
	"velvet": [Color("2b4a36"), 0.95, 0.0, "", 0.0],
	"sky": [Color(1, 1, 1), 1.0, 0.0, "sky", 1.0],
	"poster": [Color(1, 1, 1), 0.7, 0.0, "poster", 0.0],
	"book_red": [Color("7a2a22"), 0.6, 0.0, "", 0.0],
	"book_green": [Color("2f5a3c"), 0.6, 0.0, "", 0.0],
	"book_brown": [Color("6b4528"), 0.6, 0.0, "", 0.0],
	"book_navy": [Color("2b3550"), 0.6, 0.0, "", 0.0],
	"book_cream": [Color("c9b48a"), 0.7, 0.0, "", 0.0],
	"ivy": [Color("4f7a35"), 0.6, 0.0, "", 0.0],
	"chess": [Color.WHITE, 0.4, 0.0, "chess", 0.0],
	"chess_white": [Color("e9dcc0"), 0.4, 0.0, "", 0.0],
	"chess_black": [Color("2a1d16"), 0.35, 0.0, "", 0.0],
	"rug_red": [Color("7c2b24"), 0.95, 0.0, "", 0.0],
	"pot": [Color("a4553a"), 0.6, 0.0, "", 0.0],
	"glove_leather": [Color("a43f39"), 0.61, 0.0, "", 0.0],
	"glove_trim": [Color("71342d"), 0.72, 0.0, "", 0.0],
	"boost_card": [Color.WHITE, 0.85, 0.0, "boost_card", 0.0],
	# 浣熊庄家：本体来自图生 3D 模型，boss_* 的贴图和同名加 _n 的法线贴图由 art/blender/build_dealer.py 烘焙。
	# 颜色比白色略暗，房间灯光下白衬衣和白毛才不会过曝；boss_shirt 是肩头和肘部圆球的纯色
	"boss_head": [Color("dedbd7"), 0.85, 0.0, "boss_head", 0.0],
	"boss_body": [Color("cfccc8"), 0.85, 0.0, "boss_body", 0.0],
	"boss_arms": [Color("cfccc8"), 0.85, 0.0, "boss_arms", 0.0],
	"boss_shirt": [Color("b3b0ac"), 0.9, 0.0, "", 0.0],
	"blush": [Color("ff9aa8"), 0.9, 0.0, "", 0.0],
	"chair_leather": [Color("7b2a25"), 0.42, 0.0, "", 0.0],
	"chair_wood": [Color("6b4a37"), 0.55, 0.0, "wood", 0.0],
	"hat": [Color(0.32, 0.32, 0.38), 0.6, 0.0, "cloth", 0.0],
	"pirate_navy": [Color("2f3a6e"), 0.7, 0.0, "", 0.0],
	"glass": [Color(0.78, 0.92, 1.0, 0.3), 0.05, 0.0, "", 0.0],
	"panel_glow": [Color("66f2ff"), 1.0, 0.0, "", 1.5],
}

## 浣熊身上受击时一起泛红的材质
## @keyword-en dealer-skin-keys, hit-tint
## @keyword-cn 庄家皮肤材质, 受击变色
const DEALER_SKIN := ["boss_head", "boss_body", "boss_arms"]

static var _cache := {}


# ---------------------------------------------------------------- 网格节点（特效、光锥和桌上的道具格在用）

## 生成一个网格节点挂到 parent 下
## @keyword-cn 网格节点, 拼装部件
## @keyword-en mesh-part, add-mesh
static func part(parent: Node3D, mesh: Mesh, material: Material, pos := Vector3.ZERO,
		rot := Vector3.ZERO, scl := Vector3.ONE, node_name := "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	if node_name != "":
		mi.name = node_name
	parent.add_child(mi)
	return mi


# ---------------------------------------------------------------- 材质

## 新建一个最近邻采样的标准材质
## @keyword-cn 新建材质, 像素材质
## @keyword-en new-material, pixel-material
static func mat(color: Color, roughness := 0.85, metallic := 0.0, texture: Texture2D = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	if texture:
		m.albedo_texture = texture
	return m


## 不受光照影响的发光材质
## @keyword-cn 发光材质, 自发光
## @keyword-en glow-material, emissive
static func glow(color: Color, energy := 2.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m


## 按名称与采样方式缓存材质；道具贴图使用线性及各向异性采样。
## @keyword-cn 材质表, 材质缓存
## @keyword-en material-table, material-cache
static func material(key: String, smooth_textures := false) -> StandardMaterial3D:
	var cache_key := "smooth/" + key if smooth_textures else key
	if _cache.has(cache_key):
		return _cache[cache_key]
	var m: StandardMaterial3D
	if not MATERIALS.has(key):
		m = mat(Color.MAGENTA)
	else:
		var spec: Array = MATERIALS[key]
		var energy: float = spec[4]
		var tex_name: String = spec[3]
		if key == "slot":
			m = mat(Color.WHITE, 1.0, 0.0, _slot_texture())
		elif energy > 0.0 and key != "lens":
			m = glow(spec[0], energy)
			if tex_name != "":
				# 窗外的天空：不受灯光影响，直接显示贴图
				m.albedo_texture = pixel_texture(tex_name)
				m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		else:
			m = mat(spec[0], spec[1], spec[2], pixel_texture(tex_name) if tex_name != "" else null)
			# 同名加 _n 的法线贴图存在就一并用上
			if tex_name != "" and ResourceLoader.exists(TEXTURE_DIR + tex_name + "_n.png"):
				m.normal_enabled = true
				m.normal_texture = pixel_texture(tex_name + "_n")
		if key in ["slot", "table_star"]:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		elif key == "glass":
			# 宇航员头盔的玻璃泡：大部分透明，高光和边缘一圈亮一点，看得出是个玻璃罩
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.metallic_specular = 1.0
			m.rim_enabled = true
			m.rim = 1.0
			m.rim_tint = 0.3
		if key == "lens":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.emission_enabled = true
			m.emission = Color(0.15, 0.25, 0.3)
			m.emission_energy_multiplier = energy
	if smooth_textures and m.albedo_texture:
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_cache[cache_key] = m
	return m


## 弹壳塑料壳材质：同一张灰色贴图染成实弹红或空包弹蓝；glowing 时自发光（放大镜亮弹）
## @keyword-cn 弹壳材质, 实弹颜色
## @keyword-en shell-hull-material, live-blank-color
static func hull_material(live: bool, glowing := false) -> StandardMaterial3D:
	var key := "hull_%s%s" % ["live" if live else "blank", "_glow" if glowing else ""]
	if _cache.has(key):
		return _cache[key]
	var color := Color(0.85, 0.12, 0.08) if live else Color(0.16, 0.36, 0.85)
	var m := material("hull").duplicate() as StandardMaterial3D
	m.albedo_color = color
	if glowing:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 1.6
	_cache[key] = m
	return m


## 星星贴图（白色，用粒子颜色染色）：一颗胖胖的五角星，中心一圈更亮（程序生成，16×16）。
## 行刑人挨打时迸出来的彩色星星、换装时的彩纸、晕倒时头上转圈的小星星都用它
## @keyword-cn 星星贴图, 彩色星星
## @keyword-en star-sprite, sparkle-texture
static func star_texture() -> ImageTexture:
	if _cache.has("star"):
		return _cache["star"]
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var center := Vector2(8, 8.6)
	for y in 16:
		for x in 16:
			var d := Vector2(x + 0.5, y + 0.5) - center
			# 五角星的极坐标轮廓：尖朝上，在内外半径之间按角度来回插值
			var a := fposmod(d.angle() + PI / 2.0, TAU / 5.0) / (TAU / 5.0)
			var r := lerpf(7.6, 3.4, absf(a * 2.0 - 1.0) * -1.0 + 1.0)
			if d.length() <= r:
				img.set_pixel(x, y, Color(1, 1, 1, 1) if d.length() < 2.6 else Color(0.9, 0.9, 0.9, 1))
	var tex := ImageTexture.create_from_image(img)
	_cache["star"] = tex
	return tex


## 创可贴贴图（24×8）：两头圆的粉色胶布，中间一块白色纱布垫，胶布上几个深粉色小透气孔（程序生成）。
## 行刑人每挨一枪，头上就多贴一个交叉的「×」
## @keyword-cn 创可贴, 胶布贴图
## @keyword-en bandaid-texture, plaster
static func bandaid_texture() -> ImageTexture:
	if _cache.has("bandaid"):
		return _cache["bandaid"]
	var img := Image.create(24, 8, false, Image.FORMAT_RGBA8)
	var tape := Color("ffb8cf")
	var pad := Color("ffffff")
	var hole := Color("ff7fa6")
	for y in 8:
		for x in 24:
			var nearest := Vector2(clampf(x + 0.5, 4.0, 20.0), 4.0)
			if Vector2(x + 0.5, y + 0.5).distance_to(nearest) > 4.0:
				continue
			var c := tape
			if x >= 9 and x <= 14 and y >= 1 and y <= 6:
				c = pad
			elif (x == 3 or x == 6 or x == 17 or x == 20) and (y == 3 or y == 5):
				c = hole
			img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	_cache["bandaid"] = tex
	return tex


## 加载 art/textures/ 下的像素贴图
## @keyword-cn 加载贴图, 像素贴图
## @keyword-en load-texture, pixel-texture
static func pixel_texture(tex_name: String) -> Texture2D:
	return load(TEXTURE_DIR + tex_name + ".png")


## 道具格：窄的暖灰边线与半透明底纹。
## @keyword-cn 道具格, 格子贴图
## @keyword-en item-slot, slot-texture
static func _slot_texture() -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var edge := x == 0 or y == 0 or x == 31 or y == 31
			var corner := (x < 6 or x > 25) and (y < 6 or y > 25)
			if edge and corner:
				img.set_pixel(x, y, Color(0.86, 0.78, 0.60, 0.85))
			elif edge:
				img.set_pixel(x, y, Color(0.81, 0.78, 0.68, 0.55))
			else:
				img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.1))
	return ImageTexture.create_from_image(img)


# ---------------------------------------------------------------- 模型

## 实例化模型，并按名称与指定的贴图采样方式替换材质。
## overrides 里的 key 优先（例如行刑人每个实例自己的皮肤材质）。
## @keyword-cn 加载模型, 替换材质
## @keyword-en load-model, material-override
static func model(path: String, overrides := {}, smooth_textures := false) -> Node3D:
	var node: Node3D = load(MODEL_DIR + path + ".glb").instantiate()
	_apply_materials(node, overrides, smooth_textures)
	return node


## 递归替换各网格表面材质，传递贴图采样方式。
## @keyword-cn 递归换材质, 面材质
## @keyword-en apply-materials, surface-override
static func _apply_materials(node: Node, overrides: Dictionary, smooth_textures: bool) -> void:
	var mi := node as MeshInstance3D
	if mi and mi.mesh:
		for i in mi.mesh.get_surface_count():
			var placeholder := mi.mesh.surface_get_material(i)
			var key := placeholder.resource_name if placeholder else ""
			if overrides.has(key):
				mi.set_surface_override_material(i, overrides[key])
			elif MATERIALS.has(key):
				mi.set_surface_override_material(i, material(key, smooth_textures))
			else:
				push_warning("模型 %s 用了材质表里没有的材质「%s」" % [node.name, key])
	for child in node.get_children():
		_apply_materials(child, overrides, smooth_textures)


## 加载带独立拳套、弹簧和护木的虚构轮盘枪。
## @keyword-en punch-gun, gun-model
## @keyword-cn 拳套枪, 枪模型
static func punch_gun() -> Node3D:
	var model_root := model("shotgun")
	model_root.name = "PunchGun"
	return model_root


## 一发霰弹：实弹红、空包弹蓝；glowing 时自发光
## @keyword-cn 霰弹, 子弹模型
## @keyword-en shotgun-shell, shell-model
static func shell(live: bool, glowing := false) -> Node3D:
	return model("shell", {"hull": hull_material(live, glowing)})


## 加载指定道具，使用适合斜视桌面的平滑贴图材质。
## @keyword-cn 道具模型, 桌面道具
## @keyword-en item-model, table-item
static func item(id: String) -> Node3D:
	return model("items/" + id, {}, true)


## 让浣熊全身泛出 color，amount 是混合比例（0 = 恢复本来的颜色）。浣熊的材质只有庄家在用，直接改缓存里的那份
## @keyword-cn 庄家泛色, 受击变色
## @keyword-en dealer-tint, hit-tint
static func set_dealer_tint(color: Color, amount: float) -> void:
	for key: String in DEALER_SKIN:
		material(key, true).albedo_color = (MATERIALS[key][0] as Color).lerp(color, amount)


## 浣熊庄家：红皮椅、身体、头、眼睛高光、持枪手臂、五角星的定位点和独立怀表。
## pupil 是这个实例自己的材质，场景会改它的颜色做回合提示。
## @keyword-cn 行刑人, 庄家模型
## @keyword-en dealer, dealer-model
static func dealer(pupil: Material) -> Node3D:
	var d := model("dealer", {"pupil": pupil}, true)
	d.name = "Dealer"
	return d
