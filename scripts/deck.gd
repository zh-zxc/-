## 牌组管理类
## 管理一副扑克牌的创建、洗牌、抽牌和弃牌
class_name Deck
extends RefCounted

## 牌组中的牌
var cards: Array[Card] = []
## 弃牌堆
var discard_pile: Array[Card] = []
## 已使用的牌（当前手牌中的）
var in_hand: Array[Card] = []

## 初始化标准52张牌组
func init_standard_deck() -> void:
	cards.clear()
	discard_pile.clear()
	in_hand.clear()

	for suit in Card.Suit.values():
		for rank in Card.Rank.values():
			var card := Card.create(suit, rank)
			cards.append(card)

## 洗牌
func shuffle() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(cards.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var temp := cards[i]
		cards[i] = cards[j]
		cards[j] = temp

## 抽牌
func draw(count: int = 1) -> Array[Card]:
	var drawn: Array[Card] = []
	for i in range(count):
		if cards.is_empty():
			# 如果牌组空了，将弃牌堆洗入牌组
			if discard_pile.is_empty():
				break
			cards = discard_pile.duplicate()
			discard_pile.clear()
			shuffle()
		if not cards.is_empty():
			var card := cards.pop_back()
			in_hand.append(card)
			drawn.append(card)
	return drawn

## 弃牌
func discard(card: Card) -> void:
	in_hand.erase(card)
	discard_pile.append(card)

## 将多张牌弃掉
func discard_cards(cards_to_discard: Array[Card]) -> void:
	for card in cards_to_discard:
		discard(card)

## 将手牌全部弃掉
func discard_hand() -> void:
	for card in in_hand.duplicate():
		discard(card)

## 获取牌组剩余数量
func remaining() -> int:
	return cards.size()

## 获取总牌数
func total() -> int:
	return cards.size() + discard_pile.size() + in_hand.size()
