## 商店系统
## 管理回合间的商店，出售小丑牌和卡包
class_name Shop
extends RefCounted

## 商店物品
class ShopItem:
	var type: String  ## "joker", "card_pack", "voucher", "planet"
	var item: Variant
	var cost: int
	var sold: bool = false

	func _init(p_type: String, p_item: Variant, p_cost: int) -> void:
		type = p_type
		item = p_item
		cost = p_cost

## 当前商店物品
var items: Array[ShopItem] = []

## 生成商店物品
func generate_shop(ante: int) -> void:
	items.clear()

	# 生成2个小丑牌
	var available_jokers := Joker.get_all_joker_ids()
	available_jokers.shuffle()

	for i in range(mini(2, available_jokers.size())):
		var joker := Joker.create_joker(available_jokers[i])
		# 根据ante调整价格
		var adjusted_cost := joker.cost + (ante - 1)
		items.append(ShopItem.new("joker", joker, adjusted_cost))

	# 生成1个星球牌（提升牌型等级）
	var planet_names := ["水星", "金星", "地球", "火星", "木星", "土星", "天王星", "海王星", "冥王星"]
	var planet_hand_types := [
		HandEvaluator.HandType.PAIR,
		HandEvaluator.HandType.THREE_OF_A_KIND,
		HandEvaluator.HandType.FULL_HOUSE,
		HandEvaluator.HandType.FOUR_OF_A_KIND,
		HandEvaluator.HandType.FLUSH,
		HandEvaluator.HandType.STRAIGHT,
		HandEvaluator.HandType.TWO_PAIR,
		HandEvaluator.HandType.STRAIGHT_FLUSH,
		HandEvaluator.HandType.HIGH_CARD
	]
	var planet_idx := randi() % planet_names.size()
	var planet_data := {
		"name": planet_names[planet_idx],
		"hand_type": planet_hand_types[planet_idx] if planet_idx < planet_hand_types.size() else HandEvaluator.HandType.HIGH_CARD,
		"chips_upgrade": 15,
		"mult_upgrade": 1
	}
	items.append(ShopItem.new("planet", planet_data, 3 + ante))

## 购买物品
func buy_item(index: int, money: int) -> Dictionary:
	if index < 0 or index >= items.size():
		return {"success": false, "message": "无效的物品索引"}

	var item := items[index]
	if item.sold:
		return {"success": false, "message": "该物品已售出"}

	if money < item.cost:
		return {"success": false, "message": "金币不足"}

	item.sold = true
	return {
		"success": true,
		"item": item,
		"cost": item.cost,
		"message": "购买成功: " + _get_item_name(item)
	}

## 获取物品名称
func _get_item_name(item: ShopItem) -> String:
	match item.type:
		"joker":
			return (item.item as Joker).joker_name
		"planet":
			return item.item["name"]
		_:
			return "未知物品"

## 获取未售出的物品
func get_available_items() -> Array[ShopItem]:
	var available: Array[ShopItem] = []
	for item in items:
		if not item.sold:
			available.append(item)
	return available
