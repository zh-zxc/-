## 扑克手牌评估器
## 检测扑克牌型并计算基础得分
class_name HandEvaluator
extends RefCounted

## 牌型枚举（从高到低排列）
enum HandType {
	FLUSH_FIVE,       ## 同花五条
	FLUSH_HOUSE,      ## 同花葫芦
	FIVE_OF_A_KIND,   ## 五条
	STRAIGHT_FLUSH,   ## 同花顺
	FOUR_OF_A_KIND,   ## 四条
	FULL_HOUSE,       ## 葫芦
	FLUSH,            ## 同花
	STRAIGHT,         ## 顺子
	THREE_OF_A_KIND,  ## 三条
	TWO_PAIR,         ## 两对
	PAIR,             ## 一对
	HIGH_CARD         ## 高牌
}

## 牌型名称
const HAND_NAMES := {
	HandType.FLUSH_FIVE: "同花五条",
	HandType.FLUSH_HOUSE: "同花葫芦",
	HandType.FIVE_OF_A_KIND: "五条",
	HandType.STRAIGHT_FLUSH: "同花顺",
	HandType.FOUR_OF_A_KIND: "四条",
	HandType.FULL_HOUSE: "葫芦",
	HandType.FLUSH: "同花",
	HandType.STRAIGHT: "顺子",
	HandType.THREE_OF_A_KIND: "三条",
	HandType.TWO_PAIR: "两对",
	HandType.PAIR: "一对",
	HandType.HIGH_CARD: "高牌"
}

## 牌型基础筹码
const BASE_CHIPS := {
	HandType.FLUSH_FIVE: 160,
	HandType.FLUSH_HOUSE: 140,
	HandType.FIVE_OF_A_KIND: 120,
	HandType.STRAIGHT_FLUSH: 100,
	HandType.FOUR_OF_A_KIND: 60,
	HandType.FULL_HOUSE: 40,
	HandType.FLUSH: 35,
	HandType.STRAIGHT: 30,
	HandType.THREE_OF_A_KIND: 30,
	HandType.TWO_PAIR: 20,
	HandType.PAIR: 10,
	HandType.HIGH_CARD: 5
}

## 牌型基础倍率
const BASE_MULT := {
	HandType.FLUSH_FIVE: 16,
	HandType.FLUSH_HOUSE: 14,
	HandType.FIVE_OF_A_KIND: 12,
	HandType.STRAIGHT_FLUSH: 8,
	HandType.FOUR_OF_A_KIND: 7,
	HandType.FULL_HOUSE: 4,
	HandType.FLUSH: 4,
	HandType.STRAIGHT: 4,
	HandType.THREE_OF_A_KIND: 3,
	HandType.TWO_PAIR: 2,
	HandType.PAIR: 2,
	HandType.HIGH_CARD: 1
}

## 评估结果
class EvalResult:
	var hand_type: HandType
	var scoring_cards: Array[Card]  ## 参与计分的牌
	var base_chips: int
	var base_mult: int
	var hand_name: String

	func _init(p_type: HandType, p_cards: Array[Card]) -> void:
		hand_type = p_type
		scoring_cards = p_cards
		base_chips = BASE_CHIPS[p_type]
		base_mult = BASE_MULT[p_type]
		hand_name = HAND_NAMES[p_type]

## 评估一手牌
static func evaluate(cards: Array[Card]) -> EvalResult:
	if cards.is_empty():
		return EvalResult.new(HandType.HIGH_CARD, [])

	var sorted_cards := cards.duplicate()
	sorted_cards.sort_custom(func(a: Card, b: Card) -> bool: return a.rank > b.rank)

	# 统计点数出现次数
	var rank_counts := {}
	for card in sorted_cards:
		if not rank_counts.has(card.rank):
			rank_counts[card.rank] = []
		rank_counts[card.rank].append(card)

	# 检测同花
	var is_flush := _check_flush(sorted_cards)
	# 检测顺子
	var is_straight := _check_straight(sorted_cards)

	# 获取点数分组（按数量排序）
	var groups := rank_counts.values()
	groups.sort_custom(func(a: Array, b: Array) -> bool: return a.size() > b.size())

	var max_count := groups[0].size() if groups.size() > 0 else 0
	var second_count := groups[1].size() if groups.size() > 1 else 0

	# 同花五条
	if is_flush and max_count == 5:
		return EvalResult.new(HandType.FLUSH_FIVE, sorted_cards)

	# 同花葫芦
	if is_flush and max_count == 3 and second_count == 2:
		return EvalResult.new(HandType.FLUSH_HOUSE, sorted_cards)

	# 五条
	if max_count == 5:
		return EvalResult.new(HandType.FIVE_OF_A_KIND, groups[0])

	# 同花顺
	if is_flush and is_straight:
		return EvalResult.new(HandType.STRAIGHT_FLUSH, sorted_cards)

	# 四条
	if max_count == 4:
		return EvalResult.new(HandType.FOUR_OF_A_KIND, groups[0])

	# 葫芦
	if max_count == 3 and second_count == 2:
		var scoring: Array[Card] = []
		scoring.append_array(groups[0])
		scoring.append_array(groups[1])
		return EvalResult.new(HandType.FULL_HOUSE, scoring)

	# 同花
	if is_flush:
		return EvalResult.new(HandType.FLUSH, sorted_cards)

	# 顺子
	if is_straight:
		return EvalResult.new(HandType.STRAIGHT, sorted_cards)

	# 三条
	if max_count == 3:
		return EvalResult.new(HandType.THREE_OF_A_KIND, groups[0])

	# 两对
	if max_count == 2 and second_count == 2:
		var scoring: Array[Card] = []
		scoring.append_array(groups[0])
		scoring.append_array(groups[1])
		return EvalResult.new(HandType.TWO_PAIR, scoring)

	# 一对
	if max_count == 2:
		return EvalResult.new(HandType.PAIR, groups[0])

	# 高牌
	return EvalResult.new(HandType.HIGH_CARD, [sorted_cards[0]])

## 检查是否为同花
static func _check_flush(cards: Array[Card]) -> bool:
	if cards.size() < 5:
		return false
	var first_suit := cards[0].suit
	for card in cards:
		if card.suit != first_suit:
			# 检查wild牌
			if card.enhancement != "wild":
				return false
	return true

## 检查是否为顺子
static func _check_straight(cards: Array[Card]) -> bool:
	if cards.size() < 5:
		return false

	var ranks := []
	for card in cards:
		ranks.append(int(card.rank))
	ranks.sort()

	# 检查常规顺子
	var is_regular_straight := true
	for i in range(1, ranks.size()):
		if ranks[i] - ranks[i - 1] != 1:
			is_regular_straight = false
			break

	if is_regular_straight:
		return true

	# 检查A高顺子 (10-J-Q-K-A)
	if ranks.size() == 5 and ranks[0] == 1 and ranks[1] == 10 and ranks[2] == 11 and ranks[3] == 12 and ranks[4] == 13:
		return true

	return false
