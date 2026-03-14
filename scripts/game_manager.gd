## 游戏管理器 (自动加载单例)
## 管理整个游戏流程：回合、盲注、商店、胜负判定
extends Node

## 信号定义
signal game_state_changed(new_state: GameState)
signal score_updated(score: int)
signal money_updated(money: int)
signal hand_played(result: Scoring.ScoreResult)
signal round_started(round_num: int, blind_target: int)
signal round_ended(won: bool)
signal game_over(won: bool)
signal hand_changed()
signal jokers_changed()

## 游戏状态枚举
enum GameState {
	MENU,       ## 主菜单
	PLAYING,    ## 出牌阶段
	SCORING,    ## 计分动画
	SHOP,       ## 商店
	GAME_OVER   ## 游戏结束
}

## 游戏配置
const MAX_HAND_SIZE := 8       ## 最大手牌数
const MAX_PLAY_SIZE := 5       ## 最大出牌数
const INITIAL_HANDS := 4       ## 初始出牌次数
const INITIAL_DISCARDS := 3    ## 初始弃牌次数
const INITIAL_MONEY := 4       ## 初始金币
const MAX_JOKERS := 5          ## 最大小丑牌数
const INTEREST_RATE := 0.2     ## 利息率（每5金币获得1金币利息）
const MAX_INTEREST := 5        ## 最大利息

## 盲注目标分数 [小盲注, 大盲注, Boss盲注]
const BLIND_TARGETS := {
	1: [300, 450, 600],
	2: [800, 1200, 1600],
	3: [2000, 3000, 4200],
	4: [5000, 7500, 10000],
	5: [11000, 16500, 22000],
	6: [20000, 30000, 42000],
	7: [35000, 52500, 70000],
	8: [50000, 75000, 100000]
}

## 游戏状态
var state: GameState = GameState.MENU
var deck: Deck
var hand: Array[Card] = []         ## 当前手牌
var selected_cards: Array[Card] = []  ## 已选择的牌
var jokers: Array[Joker] = []      ## 持有的小丑牌
var shop: Shop

## 回合数据
var current_ante: int = 1          ## 当前ante (1-8)
var current_blind: int = 0         ## 当前盲注 (0=小, 1=大, 2=Boss)
var round_score: int = 0           ## 当前回合累计分数
var blind_target: int = 300        ## 当前盲注目标分数

## 玩家资源
var money: int = INITIAL_MONEY
var hands_remaining: int = INITIAL_HANDS
var discards_remaining: int = INITIAL_DISCARDS

## 牌型等级提升
var hand_type_levels := {}

## 统计数据
var total_rounds_won: int = 0
var highest_score: int = 0

func _ready() -> void:
	_init_hand_type_levels()

## 初始化牌型等级
func _init_hand_type_levels() -> void:
	for hand_type in HandEvaluator.HandType.values():
		hand_type_levels[hand_type] = 1

## 开始新游戏
func start_new_game() -> void:
	# 重置所有状态
	current_ante = 1
	current_blind = 0
	round_score = 0
	money = INITIAL_MONEY
	jokers.clear()
	_init_hand_type_levels()
	total_rounds_won = 0
	highest_score = 0

	# 初始化牌组
	deck = Deck.new()
	deck.init_standard_deck()
	deck.shuffle()

	# 初始化商店
	shop = Shop.new()

	# 开始第一回合
	_start_round()

## 开始新回合
func _start_round() -> void:
	hands_remaining = INITIAL_HANDS
	discards_remaining = INITIAL_DISCARDS
	round_score = 0

	# 设置盲注目标
	var targets: Array = BLIND_TARGETS.get(current_ante, [300, 450, 600])
	blind_target = targets[mini(current_blind, targets.size() - 1)]

	# 将所有牌回收并重新洗牌
	deck.discard_hand()
	deck.cards.append_array(deck.discard_pile)
	deck.discard_pile.clear()
	deck.in_hand.clear()
	deck.shuffle()

	# 抽取手牌
	hand = deck.draw(MAX_HAND_SIZE)
	selected_cards.clear()

	state = GameState.PLAYING
	game_state_changed.emit(state)
	round_started.emit(current_ante * 3 + current_blind, blind_target)
	hand_changed.emit()
	money_updated.emit(money)

## 选择/取消选择卡牌
func toggle_card_selection(card: Card) -> bool:
	if state != GameState.PLAYING:
		return false

	if card in selected_cards:
		selected_cards.erase(card)
		card.is_selected = false
		return true
	elif selected_cards.size() < MAX_PLAY_SIZE:
		selected_cards.append(card)
		card.is_selected = true
		return true
	return false

## 出牌
func play_hand() -> Scoring.ScoreResult:
	if state != GameState.PLAYING:
		return null
	if selected_cards.is_empty():
		return null
	if hands_remaining <= 0:
		return null

	hands_remaining -= 1

	# 评估手牌
	var eval_result := HandEvaluator.evaluate(selected_cards)

	# 应用牌型等级加成
	var level: int = hand_type_levels.get(eval_result.hand_type, 1)
	if level > 1:
		eval_result.base_chips += (level - 1) * 10
		eval_result.base_mult += (level - 1)

	# 计算分数
	var score_result := Scoring.calculate_score(eval_result, jokers, hand)
	round_score += score_result.final_score
	highest_score = max(highest_score, score_result.final_score)

	# 弃掉打出的牌
	for card in selected_cards:
		card.is_selected = false
		hand.erase(card)
		deck.discard(card)

	# 补牌
	var cards_needed := MAX_HAND_SIZE - hand.size()
	if cards_needed > 0:
		var new_cards := deck.draw(cards_needed)
		hand.append_array(new_cards)

	selected_cards.clear()

	hand_played.emit(score_result)
	score_updated.emit(round_score)
	hand_changed.emit()

	# 检查是否达到目标
	if round_score >= blind_target:
		_win_round()
	elif hands_remaining <= 0:
		_lose_round()

	return score_result

## 弃牌
func discard_selected() -> bool:
	if state != GameState.PLAYING:
		return false
	if selected_cards.is_empty():
		return false
	if discards_remaining <= 0:
		return false

	discards_remaining -= 1

	# 弃掉选中的牌
	for card in selected_cards:
		card.is_selected = false
		hand.erase(card)
		deck.discard(card)

	# 补牌
	var cards_needed := MAX_HAND_SIZE - hand.size()
	if cards_needed > 0:
		var new_cards := deck.draw(cards_needed)
		hand.append_array(new_cards)

	selected_cards.clear()
	hand_changed.emit()
	return true

## 赢得回合
func _win_round() -> void:
	total_rounds_won += 1

	# 计算奖励金币
	var reward := 1  # 基础奖励
	# 利息 (每5金币获得1金币，最多5金币)
	var interest := mini(int(money * INTEREST_RATE), MAX_INTEREST)
	# 剩余出牌次数奖励
	var hand_bonus := hands_remaining

	money += reward + interest + hand_bonus

	round_ended.emit(true)
	money_updated.emit(money)

	# 进入下一阶段
	current_blind += 1
	if current_blind >= 3:
		current_blind = 0
		current_ante += 1
		if current_ante > 8:
			# 游戏胜利
			state = GameState.GAME_OVER
			game_state_changed.emit(state)
			game_over.emit(true)
			return

	# 进入商店
	_enter_shop()

## 输掉回合
func _lose_round() -> void:
	state = GameState.GAME_OVER
	game_state_changed.emit(state)
	game_over.emit(false)

## 进入商店
func _enter_shop() -> void:
	state = GameState.SHOP
	shop.generate_shop(current_ante)
	game_state_changed.emit(state)

## 在商店购买物品
func shop_buy(index: int) -> Dictionary:
	var result := shop.buy_item(index, money)
	if result["success"]:
		money -= result["cost"]
		var item: Shop.ShopItem = result["item"]

		match item.type:
			"joker":
				if jokers.size() < MAX_JOKERS:
					jokers.append(item.item as Joker)
					jokers_changed.emit()
				else:
					result["success"] = false
					result["message"] = "小丑牌栏位已满"
					money += result["cost"]  # 退款
					item.sold = false
			"planet":
				var planet_data: Dictionary = item.item
				var hand_type: HandEvaluator.HandType = planet_data["hand_type"]
				hand_type_levels[hand_type] = hand_type_levels.get(hand_type, 1) + 1

		money_updated.emit(money)
	return result

## 出售小丑牌
func sell_joker(index: int) -> bool:
	if index < 0 or index >= jokers.size():
		return false
	var joker := jokers[index]
	money += joker.sell_value
	jokers.remove_at(index)
	jokers_changed.emit()
	money_updated.emit(money)
	return true

## 离开商店，开始下一回合
func leave_shop() -> void:
	if state == GameState.SHOP:
		_start_round()

## 获取盲注名称
func get_blind_name() -> String:
	match current_blind:
		0:
			return "小盲注"
		1:
			return "大盲注"
		2:
			return "Boss盲注"
		_:
			return "盲注"

## 获取当前回合显示信息
func get_round_info() -> String:
	return "Ante %d - %s" % [current_ante, get_blind_name()]
