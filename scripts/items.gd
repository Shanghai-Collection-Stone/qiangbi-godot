## 定义全部道具标识、中文名称和效果说明
## @keyword-en item-catalog, items
## @keyword-cn 道具目录, 道具定义
class_name Items
extends RefCounted
## 道具定义：名称、说明。逻辑在 GameState.use_item 中实现，模型在 Props.item 中。

## 查看当前子弹的放大镜道具标识
## @keyword-en magnifier-id, items
## @keyword-cn 放大镜标识, 道具定义
const MAGNIFIER := "magnifier"
## 恢复一点生命的香烟道具标识
## @keyword-en cigarette-id, items
## @keyword-cn 香烟标识, 道具定义
const CIGARETTE := "cigarette"
## 退出当前子弹的啤酒道具标识
## @keyword-en beer-id, items
## @keyword-cn 啤酒标识, 道具定义
const BEER := "beer"
## 使下一次击发伤害加倍的拳套升级卡标识
## @keyword-en boost-id, items
## @keyword-cn 拳套升级卡标识, 道具定义
const BOOST := "saw" # 保留现有模型路径
## 让对手跳过回合的手铐道具标识
## @keyword-en handcuffs-id, items
## @keyword-cn 手铐标识, 道具定义
const HANDCUFFS := "handcuffs"
## 查看未来子弹的一次性手机道具标识
## @keyword-en phone-id, items
## @keyword-cn 手机标识, 道具定义
const PHONE := "phone"
## 翻转当前子弹类型的反转器道具标识
## @keyword-en inverter-id, items
## @keyword-cn 反转器标识, 道具定义
const INVERTER := "inverter"
## 随机恢复或扣除生命的过期药道具标识
## @keyword-en medicine-id, items
## @keyword-cn 过期药标识, 道具定义
const MEDICINE := "medicine"

## 可随机发放的全部道具标识
## @keyword-en all-items, items
## @keyword-cn 全部道具, 道具定义
const ALL := [MAGNIFIER, CIGARETTE, BEER, BOOST, HANDCUFFS, PHONE, INVERTER, MEDICINE]

## 按道具标识索引的中文名称与效果说明
## @keyword-en item-info, items
## @keyword-cn 道具说明表, 道具定义
const INFO := {
	MAGNIFIER: {"name": "放大镜", "desc": "查看枪膛里当前这一发是实弹还是空包弹。"},
	CIGARETTE: {"name": "香烟", "desc": "恢复 1 点生命（不超过上限）。"},
	BEER: {"name": "啤酒", "desc": "拉动枪栓，退出当前这一发（所有人都能看到它是什么）。"},
	BOOST: {"name": "拳套升级卡", "desc": "下次出拳时拳套变大，扣两颗心。空响也会消耗。"},
	HANDCUFFS: {"name": "手铐", "desc": "铐住对手，让对手跳过下一个回合。"},
	PHONE: {"name": "一次性手机", "desc": "神秘来电：告诉你之后某一发子弹的类型。"},
	INVERTER: {"name": "极性反转器", "desc": "把当前这一发反转：实弹变空包弹，空包弹变实弹。"},
	MEDICINE: {"name": "过期药", "desc": "50% 恢复 2 点生命，50% 失去 1 点生命。"},
}


## 按道具标识返回中文名称
## @keyword-en item-name, items
## @keyword-cn 道具名称, 道具定义
static func display_name(id: String) -> String:
	return INFO[id]["name"]


## 按道具标识返回效果说明
## @keyword-en item-description, items
## @keyword-cn 道具说明, 道具定义
static func description(id: String) -> String:
	return INFO[id]["desc"]
