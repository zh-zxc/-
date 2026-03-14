## 卡牌数据类
## 表示一张扑克牌，包含花色、点数和显示属性
class_name Card
extends Resource

## 花色枚举
enum Suit {
	HEARTS,    ## 红心 ♥
	DIAMONDS,  ## 方块 ♦
	CLUBS,     ## 梅花 ♣
	SPADES     ## 黑桃 ♠
}

## 点数枚举
enum Rank {
	ACE = 1,
	TWO = 2,
	THREE = 3,
	FOUR = 4,
	FIVE = 5,
	SIX = 6,
	SEVEN = 7,
	EIGHT = 8,
	NINE = 9,
	TEN = 10,
	JACK = 11,
	QUEEN = 12,
	KING = 13
}

## 卡牌属性
@export var suit: Suit = Suit.HEARTS
@export var rank: Rank = Rank.ACE
@export var base_chips: int = 0  ## 基础筹码值
@export var bonus_chips: int = 0  ## 额外筹码加成
@export var is_face_up: bool = true
@export var is_selected: bool = false
@export var enhancement: String = ""  ## 增强效果: "bonus", "mult", "wild", "glass", "steel", "stone", "gold", "lucky"

## 花色符号映射
const SUIT_SYMBOLS := {
	Suit.HEARTS: "♥",
	Suit.DIAMONDS: "♦",
	Suit.CLUBS: "♣",
	Suit.SPADES: "♠"
}

## 花色名称映射
const SUIT_NAMES := {
	Suit.HEARTS: "红心",
	Suit.DIAMONDS: "方块",
	Suit.CLUBS: "梅花",
	Suit.SPADES: "黑桃"
}

## 花色颜色映射
const SUIT_COLORS := {
	Suit.HEARTS: Color.RED,
	Suit.DIAMONDS: Color.RED,
	Suit.CLUBS: Color.BLACK,
	Suit.SPADES: Color.BLACK
}

## 点数名称映射
const RANK_NAMES := {
	Rank.ACE: "A",
	Rank.TWO: "2",
	Rank.THREE: "3",
	Rank.FOUR: "4",
	Rank.FIVE: "5",
	Rank.SIX: "6",
	Rank.SEVEN: "7",
	Rank.EIGHT: "8",
	Rank.NINE: "9",
	Rank.TEN: "10",
	Rank.JACK: "J",
	Rank.QUEEN: "Q",
	Rank.KING: "K"
}

## 获取卡牌的基础筹码值
func get_chip_value() -> int:
	if base_chips > 0:
		return base_chips + bonus_chips
	# 默认筹码值
	match rank:
		Rank.ACE:
			return 11 + bonus_chips
		Rank.KING, Rank.QUEEN, Rank.JACK:
			return 10 + bonus_chips
		_:
			return int(rank) + bonus_chips

## 获取显示名称
func get_display_name() -> String:
	return RANK_NAMES.get(rank, "?") + SUIT_SYMBOLS.get(suit, "?")

## 获取完整描述
func get_description() -> String:
	return SUIT_NAMES.get(suit, "?") + RANK_NAMES.get(rank, "?")

## 获取花色颜色
func get_color() -> Color:
	return SUIT_COLORS.get(suit, Color.WHITE)

## 是否为花牌 (J, Q, K)
func is_face_card() -> bool:
	return rank in [Rank.JACK, Rank.QUEEN, Rank.KING]

## 创建卡牌
static func create(p_suit: Suit, p_rank: Rank) -> Card:
	var card := Card.new()
	card.suit = p_suit
	card.rank = p_rank
	return card

## 复制卡牌
func duplicate_card() -> Card:
	var card := Card.new()
	card.suit = suit
	card.rank = rank
	card.base_chips = base_chips
	card.bonus_chips = bonus_chips
	card.enhancement = enhancement
	return card
