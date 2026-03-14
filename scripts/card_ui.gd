## 卡牌UI节点
## 显示单张扑克牌，处理选中/悬停效果
extends Control

signal card_clicked(card: Card)

@onready var card_bg: Panel = $CardBG
@onready var rank_label: Label = $CardBG/RankLabel
@onready var suit_label: Label = $CardBG/SuitLabel
@onready var center_suit: Label = $CardBG/CenterSuit

var card_data: Card
var is_hovered: bool = false
var target_position: Vector2 = Vector2.ZERO
var original_y: float = 0.0

const CARD_WIDTH := 100
const CARD_HEIGHT := 140
const HOVER_OFFSET := -20
const SELECT_OFFSET := -30

func _ready() -> void:
	custom_minimum_size = Vector2(CARD_WIDTH, CARD_HEIGHT)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func setup(card: Card) -> void:
	card_data = card
	_update_display()

func _update_display() -> void:
	if not card_data:
		return
	if not is_node_ready():
		await ready

	var rank_text := Card.RANK_NAMES.get(card_data.rank, "?")
	var suit_text := Card.SUIT_SYMBOLS.get(card_data.suit, "?")
	var color := card_data.get_color()

	rank_label.text = rank_text
	rank_label.add_theme_color_override("font_color", color)

	suit_label.text = suit_text
	suit_label.add_theme_color_override("font_color", color)

	center_suit.text = suit_text
	center_suit.add_theme_color_override("font_color", color)

	# 增强效果标记
	if card_data.enhancement != "":
		modulate = _get_enhancement_color()
	else:
		modulate = Color.WHITE

func _get_enhancement_color() -> Color:
	match card_data.enhancement:
		"bonus":
			return Color(0.6, 0.8, 1.0)
		"mult":
			return Color(1.0, 0.6, 0.6)
		"wild":
			return Color(0.8, 0.6, 1.0)
		"glass":
			return Color(0.9, 0.9, 1.0, 0.8)
		"steel":
			return Color(0.7, 0.8, 0.9)
		"stone":
			return Color(0.6, 0.6, 0.6)
		"gold":
			return Color(1.0, 0.85, 0.0)
		"lucky":
			return Color(0.5, 1.0, 0.5)
		_:
			return Color.WHITE

func _on_mouse_entered() -> void:
	is_hovered = true
	_update_offset()

func _on_mouse_exited() -> void:
	is_hovered = false
	_update_offset()

func _update_offset() -> void:
	if card_data and card_data.is_selected:
		position.y = original_y + SELECT_OFFSET
	elif is_hovered:
		position.y = original_y + HOVER_OFFSET
	else:
		position.y = original_y

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			card_clicked.emit(card_data)
			if card_data:
				_update_offset()
