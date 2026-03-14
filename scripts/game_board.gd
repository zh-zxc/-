## 游戏板UI
## 管理整个游戏界面的显示和交互
extends Control

@onready var hand_container: HBoxContainer = $MarginContainer/VBoxContainer/GameArea/HandArea/HandContainer
@onready var score_label: Label = $MarginContainer/VBoxContainer/TopBar/ScoreDisplay/ScoreLabel
@onready var target_label: Label = $MarginContainer/VBoxContainer/TopBar/ScoreDisplay/TargetLabel
@onready var round_label: Label = $MarginContainer/VBoxContainer/TopBar/RoundInfo/RoundLabel
@onready var money_label: Label = $MarginContainer/VBoxContainer/TopBar/RoundInfo/MoneyLabel
@onready var hands_label: Label = $MarginContainer/VBoxContainer/GameArea/ActionPanel/HandsLabel
@onready var discards_label: Label = $MarginContainer/VBoxContainer/GameArea/ActionPanel/DiscardsLabel
@onready var play_button: Button = $MarginContainer/VBoxContainer/GameArea/ActionPanel/PlayButton
@onready var discard_button: Button = $MarginContainer/VBoxContainer/GameArea/ActionPanel/DiscardButton
@onready var hand_type_label: Label = $MarginContainer/VBoxContainer/GameArea/HandTypeArea/HandTypeLabel
@onready var joker_container: HBoxContainer = $MarginContainer/VBoxContainer/JokerBar/JokerContainer

## 商店UI组件
@onready var shop_panel: PanelContainer = $ShopPanel
@onready var shop_items_container: VBoxContainer = $ShopPanel/MarginContainer/VBoxContainer/ShopItems
@onready var leave_shop_button: Button = $ShopPanel/MarginContainer/VBoxContainer/LeaveButton

## 游戏结束面板
@onready var game_over_panel: PanelContainer = $GameOverPanel
@onready var game_over_label: Label = $GameOverPanel/MarginContainer/VBoxContainer/ResultLabel
@onready var restart_button: Button = $GameOverPanel/MarginContainer/VBoxContainer/RestartButton

## 计分显示面板
@onready var score_popup: PanelContainer = $ScorePopup
@onready var score_popup_label: Label = $ScorePopup/MarginContainer/ScoreText

const CardUIScene := preload("res://scenes/card_ui.tscn")

func _ready() -> void:
	# 连接信号
	GameManager.hand_changed.connect(_on_hand_changed)
	GameManager.score_updated.connect(_on_score_updated)
	GameManager.money_updated.connect(_on_money_updated)
	GameManager.hand_played.connect(_on_hand_played)
	GameManager.round_started.connect(_on_round_started)
	GameManager.round_ended.connect(_on_round_ended)
	GameManager.game_state_changed.connect(_on_game_state_changed)
	GameManager.game_over.connect(_on_game_over)
	GameManager.jokers_changed.connect(_on_jokers_changed)

	play_button.pressed.connect(_on_play_pressed)
	discard_button.pressed.connect(_on_discard_pressed)
	leave_shop_button.pressed.connect(_on_leave_shop_pressed)
	restart_button.pressed.connect(_on_restart_pressed)

	# 隐藏弹窗
	shop_panel.visible = false
	game_over_panel.visible = false
	score_popup.visible = false

## 更新手牌显示
func _on_hand_changed() -> void:
	# 清除旧的卡牌UI
	for child in hand_container.get_children():
		child.queue_free()

	# 创建新的卡牌UI
	for card in GameManager.hand:
		var card_ui := CardUIScene.instantiate()
		hand_container.add_child(card_ui)
		card_ui.setup(card)
		card_ui.card_clicked.connect(_on_card_clicked)

	_update_action_labels()
	_update_hand_type_preview()

## 卡牌点击处理
func _on_card_clicked(card: Card) -> void:
	GameManager.toggle_card_selection(card)
	# 更新所有卡牌UI的选中状态
	for card_ui in hand_container.get_children():
		if card_ui.has_method("_update_offset"):
			card_ui._update_offset()
	_update_hand_type_preview()

## 更新手牌类型预览
func _update_hand_type_preview() -> void:
	if GameManager.selected_cards.is_empty():
		hand_type_label.text = "请选择要打出的牌"
		return

	var eval_result := HandEvaluator.evaluate(GameManager.selected_cards)
	hand_type_label.text = "%s (基础: %d筹码 x %d倍率)" % [
		eval_result.hand_name,
		eval_result.base_chips,
		eval_result.base_mult
	]

## 出牌按钮
func _on_play_pressed() -> void:
	if GameManager.selected_cards.is_empty():
		return
	GameManager.play_hand()

## 弃牌按钮
func _on_discard_pressed() -> void:
	if GameManager.selected_cards.is_empty():
		return
	GameManager.discard_selected()

## 更新动作标签
func _update_action_labels() -> void:
	hands_label.text = "出牌次数: %d" % GameManager.hands_remaining
	discards_label.text = "弃牌次数: %d" % GameManager.discards_remaining
	play_button.disabled = GameManager.selected_cards.is_empty() or GameManager.hands_remaining <= 0
	discard_button.disabled = GameManager.selected_cards.is_empty() or GameManager.discards_remaining <= 0

## 分数更新
func _on_score_updated(score: int) -> void:
	score_label.text = "分数: %d" % score

## 金币更新
func _on_money_updated(money: int) -> void:
	money_label.text = "金币: $%d" % money

## 出牌结果
func _on_hand_played(result: Scoring.ScoreResult) -> void:
	# 显示得分弹窗
	score_popup_label.text = "%s\n%d筹码 x %.1f倍率\n= %d分" % [
		result.hand_type_name,
		result.total_chips,
		result.total_mult,
		result.final_score
	]
	score_popup.visible = true
	_update_action_labels()

	# 自动隐藏
	await get_tree().create_timer(2.0).timeout
	score_popup.visible = false

## 回合开始
func _on_round_started(round_num: int, blind_target: int) -> void:
	round_label.text = GameManager.get_round_info()
	target_label.text = "目标: %d" % blind_target
	score_label.text = "分数: 0"
	shop_panel.visible = false
	_update_action_labels()

## 回合结束
func _on_round_ended(won: bool) -> void:
	if won:
		# 简短胜利提示
		score_popup_label.text = "🎉 过关!\n+$%d" % (1 + GameManager.hands_remaining)
		score_popup.visible = true
		await get_tree().create_timer(1.5).timeout
		score_popup.visible = false

## 游戏状态变化
func _on_game_state_changed(new_state: GameManager.GameState) -> void:
	match new_state:
		GameManager.GameState.SHOP:
			_show_shop()
		GameManager.GameState.GAME_OVER:
			pass  # 由game_over信号处理

## 显示商店
func _show_shop() -> void:
	shop_panel.visible = true

	# 清除旧商品
	for child in shop_items_container.get_children():
		child.queue_free()

	# 显示商品
	for i in range(GameManager.shop.items.size()):
		var item := GameManager.shop.items[i]
		if item.sold:
			continue

		var item_button := Button.new()
		match item.type:
			"joker":
				var joker: Joker = item.item
				item_button.text = "%s - %s ($%d)" % [joker.joker_name, joker.description, item.cost]
			"planet":
				var data: Dictionary = item.item
				item_button.text = "%s - 提升牌型等级 ($%d)" % [data["name"], item.cost]
			_:
				item_button.text = "物品 ($%d)" % item.cost

		var idx := i
		item_button.pressed.connect(func() -> void: _on_shop_item_pressed(idx))
		shop_items_container.add_child(item_button)

## 商品点击
func _on_shop_item_pressed(index: int) -> void:
	var result := GameManager.shop_buy(index)
	if result["success"]:
		_show_shop()  # 刷新商店显示

## 离开商店
func _on_leave_shop_pressed() -> void:
	GameManager.leave_shop()

## 游戏结束
func _on_game_over(won: bool) -> void:
	game_over_panel.visible = true
	if won:
		game_over_label.text = "🎉 恭喜通关!\n最高单次得分: %d" % GameManager.highest_score
	else:
		game_over_label.text = "💀 游戏结束\n未能达到目标分数\n最高单次得分: %d" % GameManager.highest_score

## 重新开始
func _on_restart_pressed() -> void:
	game_over_panel.visible = false
	shop_panel.visible = false
	GameManager.start_new_game()

## 小丑牌变化
func _on_jokers_changed() -> void:
	for child in joker_container.get_children():
		child.queue_free()

	for i in range(GameManager.jokers.size()):
		var joker := GameManager.jokers[i]
		var joker_btn := Button.new()
		joker_btn.text = "🃏 %s" % joker.joker_name
		joker_btn.tooltip_text = joker.description
		joker_btn.custom_minimum_size = Vector2(120, 40)
		var idx := i
		joker_btn.pressed.connect(func() -> void:
			# 右键出售 (简单实现：点击出售确认)
			GameManager.sell_joker(idx)
		)
		joker_container.add_child(joker_btn)
