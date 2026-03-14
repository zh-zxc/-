## 计分系统
## 处理Balatro风格的筹码和倍率计算
class_name Scoring
extends RefCounted

## 计分结果
class ScoreResult:
	var hand_type_name: String
	var total_chips: int = 0
	var total_mult: float = 1.0
	var final_score: int = 0
	var breakdown: Array[String] = []

	func calculate() -> void:
		final_score = int(total_chips * total_mult)

## 计算一手牌的得分
static func calculate_score(eval_result: HandEvaluator.EvalResult, jokers: Array[Joker] = [], all_cards: Array[Card] = []) -> ScoreResult:
	var result := ScoreResult.new()
	result.hand_type_name = eval_result.hand_name

	# 基础筹码和倍率
	result.total_chips = eval_result.base_chips
	result.total_mult = eval_result.base_mult
	result.breakdown.append("牌型 %s: %d筹码 x %d倍率" % [eval_result.hand_name, eval_result.base_chips, eval_result.base_mult])

	# 计分牌的筹码贡献
	for card in eval_result.scoring_cards:
		var chip_value := card.get_chip_value()
		result.total_chips += chip_value

		# 卡牌增强效果
		match card.enhancement:
			"bonus":
				result.total_chips += 30
				result.breakdown.append("%s 奖励+30筹码" % card.get_display_name())
			"mult":
				result.total_mult += 4
				result.breakdown.append("%s 倍率+4" % card.get_display_name())
			"glass":
				result.total_mult *= 2
				result.breakdown.append("%s 倍率x2" % card.get_display_name())
			"steel":
				result.total_mult *= 1.5
				result.breakdown.append("%s 倍率x1.5" % card.get_display_name())
			"stone":
				result.total_chips += 50
				result.breakdown.append("%s 石头+50筹码" % card.get_display_name())
			"lucky":
				# 1/5概率获得+20倍率
				if randf() < 0.2:
					result.total_mult += 20
					result.breakdown.append("%s 幸运! 倍率+20" % card.get_display_name())
			"gold":
				pass  # 金牌在回合结束时生效

	# 小丑牌效果
	for joker in jokers:
		joker.apply_effect(result, eval_result, all_cards)

	result.calculate()
	return result
