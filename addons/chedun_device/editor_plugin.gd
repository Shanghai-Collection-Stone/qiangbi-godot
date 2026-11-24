@tool
extends EditorPlugin

const _DEVICE := preload("res://addons/chedun_device/device.gd")
const _AUTOLOAD := "ChedunDevice"
const _SCRIPT := "res://addons/chedun_device/device.gd"


## 编辑器加载插件时在「项目设置」里登记设备选项，便于勾选设备和填写打印机参数。
## @keyword-en device-settings, godot-addon
## @keyword-cn 设备设置, Godot 插件
func _enter_tree() -> void:
	_add_setting(_DEVICE.SETTING_DEVICES, _DEVICE.DEVICE_READER, TYPE_INT, PROPERTY_HINT_FLAGS, "读卡器 reader,打印机 printer")
	_add_setting(_DEVICE.SETTING_AUTO_START, true, TYPE_BOOL)
	_add_setting(_DEVICE.SETTING_HELPER, "", TYPE_STRING, PROPERTY_HINT_GLOBAL_FILE, "*.exe")
	_add_setting(_DEVICE.SETTING_READER_ALIAS, "card_read", TYPE_STRING, PROPERTY_HINT_PLACEHOLDER_TEXT, "留空 = 逐个 COM 口自动查找")
	_add_setting(_DEVICE.SETTING_OPS_URL, "http://127.0.0.1:9177/api/info", TYPE_STRING)
	_add_setting(_DEVICE.SETTING_PRINTER_PORT, "", TYPE_STRING, PROPERTY_HINT_PLACEHOLDER_TEXT, "留空自动识别，如 COM5")
	_add_setting(_DEVICE.SETTING_PRINTER_KEYWORD, "", TYPE_STRING, PROPERTY_HINT_PLACEHOLDER_TEXT, "留空 = VID_0403&PID_6001")
	_add_setting(_DEVICE.SETTING_PRINTER_BAUD, 9600, TYPE_INT, PROPERTY_HINT_ENUM_SUGGESTION, "9600,19200,38400,57600,115200")
	_add_setting(_DEVICE.SETTING_PRINTER_COLUMNS, 32, TYPE_INT, PROPERTY_HINT_RANGE, "16,96,1")


## 启用插件时注册运行期 AutoLoad「ChedunDevice」。
## @keyword-en register-device-client, godot-addon
## @keyword-cn 注册设备客户端, Godot 插件
func _enable_plugin() -> void:
	add_autoload_singleton(_AUTOLOAD, _SCRIPT)


## 禁用插件时注销运行期 AutoLoad。
## @keyword-en unregister-device-client, godot-addon
## @keyword-cn 注销设备客户端, Godot 插件
func _disable_plugin() -> void:
	remove_autoload_singleton(_AUTOLOAD)


## 登记一项项目设置：缺失时写入默认值，并声明默认值与编辑器提示。
## @keyword-en device-settings
## @keyword-cn 设备设置
func _add_setting(name: String, default: Variant, type: int, hint := PROPERTY_HINT_NONE, hint_string := "") -> void:
	if not ProjectSettings.has_setting(name):
		ProjectSettings.set_setting(name, default)
	ProjectSettings.set_initial_value(name, default)
	ProjectSettings.set_as_basic(name, true)
	ProjectSettings.add_property_info({"name": name, "type": type, "hint": hint, "hint_string": hint_string})
