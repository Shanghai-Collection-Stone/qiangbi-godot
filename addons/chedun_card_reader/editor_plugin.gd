@tool
extends EditorPlugin

## 启用插件时注册游戏运行期的读卡客户端。
## @keyword-en register-card-reader, godot-addon
## @keyword-cn 注册读卡器, Godot 插件
func _enable_plugin() -> void:
	add_autoload_singleton("ChedunCardReader", "res://addons/chedun_card_reader/card_reader.gd")


## 禁用插件时注销读卡客户端。
## @keyword-en unregister-card-reader, godot-addon
## @keyword-cn 注销读卡器, Godot 插件
func _disable_plugin() -> void:
	remove_autoload_singleton("ChedunCardReader")
