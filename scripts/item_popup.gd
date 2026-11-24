## 道具说明弹窗：左侧是独立小场景里慢慢转动的道具模型，右侧是名称、效果说明、
## 当前不能使用的原因和按键提示。第一次按道具键打开，再按同一个键使用。
## @keyword-en item-popup, item-preview
## @keyword-cn 道具弹窗, 道具预览
class_name ItemPopup
extends PanelContainer

## 预览模型最长边缩放到的尺寸（米）
## @keyword-en preview-size, item-preview
## @keyword-cn 预览尺寸, 道具预览
const PREVIEW_SIZE := 0.2

## 当前展示的道具格（0–7）；弹窗关闭时为 -1。
var slot := -1
var _view: SubViewport
var _pivot: Node3D
var _title: Label
var _body: Label
var _note: Label
var _hint: Label


## 搭建左图右文的布局和带灯光的独立预览场景，默认隐藏。
## @keyword-en build-item-popup, item-preview
## @keyword-cn 搭建道具弹窗, 道具预览
func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)

	_view = SubViewport.new()
	_view.size = Vector2i(256, 256)
	_view.own_world_3d = true
	_view.transparent_bg = true
	_view.msaa_3d = Viewport.MSAA_4X
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("fff1dc")
	env.environment.ambient_light_energy = 0.55
	_view.add_child(env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-42, 35, 0)
	key.light_energy = 1.25
	_view.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-20, -150, 0)
	rim.light_energy = 0.5
	rim.light_color = Color("cfe3ff")
	_view.add_child(rim)
	var camera := Camera3D.new()
	camera.fov = 30.0
	camera.position = Vector3(0, 0.17, 0.42)
	_view.add_child(camera)
	camera.look_at(Vector3.ZERO)
	_pivot = Node3D.new()
	_view.add_child(_pivot)

	var picture := TextureRect.new()
	picture.texture = _view.get_texture()
	picture.custom_minimum_size = Vector2(120, 120)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	picture.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(picture)

	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(220, 0)
	column.add_theme_constant_override("separation", 6)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(column)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 24)
	_title.add_theme_color_override("font_color", Color("dfbe81"))
	column.add_child(_title)
	_body = Label.new()
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_body)
	_note = Label.new()
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.add_theme_color_override("font_color", Color("ff8a5c"))
	column.add_child(_note)
	_hint = Label.new()
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.add_theme_color_override("font_color", Color("fff1a6"))
	column.add_child(_hint)
	hide()


## 展示指定格子的道具；block_reason 非空时说明为什么现在用不了。
## @keyword-en open-item-popup, item-preview
## @keyword-cn 打开道具弹窗, 道具预览
func open(slot_index: int, id: String, block_reason: String) -> void:
	slot = slot_index
	_title.text = "%d · %s" % [slot_index + 1, Items.display_name(id)]
	_body.text = Items.description(id)
	_note.text = block_reason
	_note.visible = not block_reason.is_empty()
	_hint.text = "再按 %d 号键使用　放枪键收起" % (slot_index + 1)
	for child in _pivot.get_children():
		child.queue_free()
	_pivot.rotation = Vector3.ZERO
	_pivot.add_child(_centered_model(id))
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	show()


## 收起弹窗并停止渲染预览场景。
## @keyword-en close-item-popup, item-preview
## @keyword-cn 收起道具弹窗, 道具预览
func close() -> void:
	slot = -1
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	hide()


## 按真实时间转动预览模型，不受弹窗期间的慢动作影响。
## @keyword-en spin-preview, item-preview
## @keyword-cn 转动预览, 道具预览
func _process(_delta: float) -> void:
	if visible:
		_pivot.rotation.y = fposmod(Time.get_ticks_msec() / 1000.0 * 0.9, TAU)


## 实例化道具模型，按包围盒缩放到统一大小并把中心移到原点。
## @keyword-en center-preview-model, item-preview
## @keyword-cn 居中预览模型, 道具预览
func _centered_model(id: String) -> Node3D:
	var model := Props.item(id)
	var bounds := AABB()
	var first := true
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var to_model := Transform3D.IDENTITY
		var node: Node = mi
		while node != model:
			to_model = (node as Node3D).transform * to_model
			node = node.get_parent()
		var box: AABB = to_model * mi.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	var longest := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	var factor := PREVIEW_SIZE / longest if longest > 0.0 else 1.0
	var holder := Node3D.new()
	holder.scale = Vector3.ONE * factor
	model.position = -bounds.get_center()
	holder.add_child(model)
	return holder
