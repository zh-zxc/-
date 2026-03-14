## 小丑牌类
## 定义各种小丑牌及其效果
class_name Joker
extends Resource

## 小丑牌稀有度
enum Rarity {
	COMMON,     ## 普通
	UNCOMMON,   ## 罕见
	RARE,       ## 稀有
	LEGENDARY   ## 传说
}

@export var id: String = ""
@export var joker_name: String = ""
@export var description: String = ""
@export var rarity: Rarity = Rarity.COMMON
@export var cost: int = 1
@export var sell_value: int = 1

## 应用小丑效果到计分结果
func apply_effect(score: Scoring.ScoreResult, eval_result: HandEvaluator.EvalResult, _all_cards: Array[Card]) -> void:
	match id:
		"joker":
			score.total_mult += 4
			score.breakdown.append("%s: 倍率+4" % joker_name)
		"greedy_joker":
			var diamond_count := 0
			for card in eval_result.scoring_cards:
				if card.suit == Card.Suit.DIAMONDS:
					diamond_count += 1
			if diamond_count > 0:
				score.total_mult += 3 * diamond_count
				score.breakdown.append("%s: 方块牌 倍率+%d" % [joker_name, 3 * diamond_count])
		"lusty_joker":
			var heart_count := 0
			for card in eval_result.scoring_cards:
				if card.suit == Card.Suit.HEARTS:
					heart_count += 1
			if heart_count > 0:
				score.total_mult += 3 * heart_count
				score.breakdown.append("%s: 红心牌 倍率+%d" % [joker_name, 3 * heart_count])
		"wrathful_joker":
			var spade_count := 0
			for card in eval_result.scoring_cards:
				if card.suit == Card.Suit.SPADES:
					spade_count += 1
			if spade_count > 0:
				score.total_mult += 3 * spade_count
				score.breakdown.append("%s: 黑桃牌 倍率+%d" % [joker_name, 3 * spade_count])
		"gluttony_joker":
			var club_count := 0
			for card in eval_result.scoring_cards:
				if card.suit == Card.Suit.CLUBS:
					club_count += 1
			if club_count > 0:
				score.total_mult += 3 * club_count
				score.breakdown.append("%s: 梅花牌 倍率+%d" % [joker_name, 3 * club_count])
		"jolly_joker":
			if eval_result.hand_type == HandEvaluator.HandType.PAIR:
				score.total_mult += 8
				score.breakdown.append("%s: 含对子 倍率+8" % joker_name)
		"zany_joker":
			if eval_result.hand_type == HandEvaluator.HandType.THREE_OF_A_KIND:
				score.total_mult += 12
				score.breakdown.append("%s: 含三条 倍率+12" % joker_name)
		"mad_joker":
			if eval_result.hand_type == HandEvaluator.HandType.TWO_PAIR:
				score.total_mult += 10
				score.breakdown.append("%s: 含两对 倍率+10" % joker_name)
		"crazy_joker":
			if eval_result.hand_type == HandEvaluator.HandType.STRAIGHT:
				score.total_mult += 12
				score.breakdown.append("%s: 含顺子 倍率+12" % joker_name)
		"droll_joker":
			if eval_result.hand_type == HandEvaluator.HandType.FLUSH:
				score.total_mult += 10
				score.breakdown.append("%s: 含同花 倍率+10" % joker_name)
		"half_joker":
			if eval_result.scoring_cards.size() <= 3:
				score.total_mult += 20
				score.breakdown.append("%s: 手牌≤3 倍率+20" % joker_name)
		"banner":
			# 每剩余一次弃牌次数 +30筹码 (需要外部传入)
			score.total_chips += 30
			score.breakdown.append("%s: +30筹码" % joker_name)
		"scary_face":
			var face_count := 0
			for card in eval_result.scoring_cards:
				if card.is_face_card():
					face_count += 1
			if face_count > 0:
				score.total_chips += 30 * face_count
				score.breakdown.append("%s: 花牌 +%d筹码" % [joker_name, 30 * face_count])
		"ride_the_bus":
			# 连续无花牌的手牌数 x1倍率
			score.total_mult += 1
			score.breakdown.append("%s: 倍率+1" % joker_name)
		"blackboard":
			var all_black := true
			for card in _all_cards:
				if card.suit == Card.Suit.HEARTS or card.suit == Card.Suit.DIAMONDS:
					all_black = false
					break
			if all_black:
				score.total_mult *= 3
				score.breakdown.append("%s: 全黑牌 倍率x3" % joker_name)
		_:
			pass  # 未实现的小丑效果

## 创建预定义小丑牌
static func create_joker(joker_id: String) -> Joker:
	var joker := Joker.new()
	joker.id = joker_id

	match joker_id:
		"joker":
			joker.joker_name = "小丑"
			joker.description = "+4 倍率"
			joker.rarity = Rarity.COMMON
			joker.cost = 2
			joker.sell_value = 1
		"greedy_joker":
			joker.joker_name = "贪婪小丑"
			joker.description = "每张计分方块牌 +3 倍率"
			joker.rarity = Rarity.COMMON
			joker.cost = 5
			joker.sell_value = 2
		"lusty_joker":
			joker.joker_name = "色欲小丑"
			joker.description = "每张计分红心牌 +3 倍率"
			joker.rarity = Rarity.COMMON
			joker.cost = 5
			joker.sell_value = 2
		"wrathful_joker":
			joker.joker_name = "愤怒小丑"
			joker.description = "每张计分黑桃牌 +3 倍率"
			joker.rarity = Rarity.COMMON
			joker.cost = 5
			joker.sell_value = 2
		"gluttony_joker":
			joker.joker_name = "暴食小丑"
			joker.description = "每张计分梅花牌 +3 倍率"
			joker.rarity = Rarity.COMMON
			joker.cost = 5
			joker.sell_value = 2
		"jolly_joker":
			joker.joker_name = "快乐小丑"
			joker.description = "如果手牌包含对子 +8 倍率"
			joker.rarity = Rarity.COMMON
			joker.cost = 3
			joker.sell_value = 1
		"zany_joker":
			joker.joker_name = "疯狂小丑"
			joker.description = "如果手牌包含三条 +12 倍率"
			joker.rarity = Rarity.COMMON
			joker.cost = 4
			joker.sell_value = 2
		"mad_joker":
			joker.joker_name = "狂暴小丑"
			joker.description = "如果手牌包含两对 +10 倍率"
			joker.rarity = Rarity.COMMON
			joker.cost = 4
			joker.sell_value = 2
		"crazy_joker":
			joker.joker_name = "狂热小丑"
			joker.description = "如果手牌包含顺子 +12 倍率"
			joker.rarity = Rarity.COMMON
			joker.cost = 4
			joker.sell_value = 2
		"droll_joker":
			joker.joker_name = "滑稽小丑"
			joker.description = "如果手牌包含同花 +10 倍率"
			joker.rarity = Rarity.COMMON
			joker.cost = 4
			joker.sell_value = 2
		"half_joker":
			joker.joker_name = "半个小丑"
			joker.description = "如果手牌包含3张或更少的牌 +20 倍率"
			joker.rarity = Rarity.COMMON
			joker.cost = 5
			joker.sell_value = 2
		"scary_face":
			joker.joker_name = "可怕面孔"
			joker.description = "每张计分花牌 +30 筹码"
			joker.rarity = Rarity.COMMON
			joker.cost = 4
			joker.sell_value = 2
		"banner":
			joker.joker_name = "旗帜"
			joker.description = "每剩余一次弃牌次数 +30 筹码"
			joker.rarity = Rarity.COMMON
			joker.cost = 5
			joker.sell_value = 2
		"blackboard":
			joker.joker_name = "黑板"
			joker.description = "如果手中所有牌都是黑桃或梅花 x3 倍率"
			joker.rarity = Rarity.UNCOMMON
			joker.cost = 6
			joker.sell_value = 3
		_:
			joker.joker_name = "未知小丑"
			joker.description = "???"

	return joker

## 获取所有可用小丑ID列表
static func get_all_joker_ids() -> Array[String]:
	var ids: Array[String] = [
		"joker", "greedy_joker", "lusty_joker", "wrathful_joker", "gluttony_joker",
		"jolly_joker", "zany_joker", "mad_joker", "crazy_joker", "droll_joker",
		"half_joker", "scary_face", "banner", "blackboard"
	]
	return ids
