## 在玩家受击时绘制并渐隐屏幕边缘的像素金星
## @keyword-en hit-overlay, screen-effect
## @keyword-cn 受击覆盖层, 屏幕金星
class_name HitOverlay
extends TextureRect
## 玩家中弹时「眼冒金星」（shaders/hit_overlay.gdshader）：每次中弹现画一张 320×180 的遮罩，
## 最近邻放大到整个画面，和画面的像素一样大。画面四周一颗颗冒出闪烁的四角金星（中间留出来看得清桌面），
## 一秒多以后慢慢淡掉。

## 遮罩分辨率：画面 640×360 的一半
## @keyword-cn 金星遮罩, 遮罩尺寸
## @keyword-en star-mask, mask-size
const SIZE := Vector2i(320, 180)
## 屏幕金星的像素着色器资源
## @keyword-en star-shader, hit-overlay
## @keyword-cn 金星着色器, 屏幕金星
const SHADER := preload("res://shaders/hit_overlay.gdshader")

var _mat: ShaderMaterial
var _tween: Tween
var _rng := RandomNumberGenerator.new()


## 铺满画面、不接鼠标、最近邻放大，挂上金星着色器；平时隐藏
## @keyword-cn 金星初始化, 覆盖层
## @keyword-en overlay-init, star-overlay
func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	stretch_mode = STRETCH_SCALE
	texture_filter = TEXTURE_FILTER_NEAREST
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	material = _mat
	_rng.randomize()
	visible = false


## 眼冒金星：damage 越大星星越多越大；0.5 秒里一颗颗冒出来，0.9 秒后开始淡出
## @keyword-cn 眼冒金星, 中弹星星
## @keyword-en pop-stars, hit-stars
func pop(damage: int) -> void:
	texture = ImageTexture.create_from_image(_paint(damage))
	visible = true
	if _tween:
		_tween.kill()
	_set_param(1.0, "amount")
	_set_param(0.0, "reveal")
	_tween = create_tween()
	_tween.tween_method(_set_param.bind("reveal"), 0.0, 1.0, 0.5)
	_tween.parallel().tween_method(_set_param.bind("amount"), 1.0, 0.0, 1.0).set_delay(0.9)
	_tween.tween_callback(hide)


## 立刻收起（新开一盘时）
## @keyword-cn 收起星星, 清屏
## @keyword-en clear-stars, wipe
func clear() -> void:
	if _tween:
		_tween.kill()
	hide()


## 设置着色器参数（补间回调用）
## @keyword-cn 着色器参数, 补间回调
## @keyword-en shader-param, tween-callback
func _set_param(v: float, param: String) -> void:
	_mat.set_shader_parameter(param, v)


## 画遮罩：R = 有星星，G = 这颗星冒出来的时刻（0..1），B = 白色的星心（0 = 金黄的光芒）
## @keyword-cn 画星星, 遮罩
## @keyword-en paint-mask, star-layout
func _paint(damage: int) -> Image:
	var img := Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	for _k in 6 + damage * 3:
		var r := _rng.randf_range(4.0, 8.0) + damage * 1.5
		_sparkle(img, _edge_point(), r, _rng.randf_range(0.02, 0.9))
	return img


## 画面四周随机一点：上下各 40 像素、左右各 70 像素的边带
## @keyword-cn 边缘取点, 四周
## @keyword-en edge-point, border-band
func _edge_point() -> Vector2:
	match _rng.randi_range(0, 3):
		0:
			return Vector2(_rng.randf() * SIZE.x, _rng.randf() * 40.0)
		1:
			return Vector2(_rng.randf() * SIZE.x, SIZE.y - _rng.randf() * 40.0)
		2:
			return Vector2(_rng.randf() * 70.0, _rng.randf() * SIZE.y)
	return Vector2(SIZE.x - _rng.randf() * 70.0, _rng.randf() * SIZE.y)


## 一颗四角闪光星：上下左右四道越往外越细的光芒、四道短的斜光，中间一块白色星心
## @keyword-cn 四角星, 闪光
## @keyword-en sparkle-star, twinkle
func _sparkle(img: Image, center: Vector2, r: float, appear: float) -> void:
	var c := Vector2i(center)
	for dir in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		for d in int(r) + 1:
			var half := 1 if d < r * 0.4 else 0
			for w in range(-half, half + 1):
				var side := Vector2i(dir.y, dir.x) * w
				_dot(img, c + dir * d + side, appear, d < r * 0.3)
	for dir in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
		for d in int(r * 0.45) + 1:
			_dot(img, c + dir * d, appear, d == 0)


## 在遮罩上点一个星星像素（出界不画）
## @keyword-cn 星星像素, 点像素
## @keyword-en star-pixel, plot-pixel
func _dot(img: Image, p: Vector2i, appear: float, core: bool) -> void:
	if p.x < 0 or p.y < 0 or p.x >= SIZE.x or p.y >= SIZE.y:
		return
	var old := img.get_pixelv(p)
	var t := maxf(appear, 0.004) if old.r == 0.0 else minf(old.g, maxf(appear, 0.004))
	img.set_pixelv(p, Color(1.0, t, 1.0 if core or old.b > 0.5 else 0.0, 1.0))
