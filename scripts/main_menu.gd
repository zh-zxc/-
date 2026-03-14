## 主菜单脚本
extends Control

@onready var start_button: Button = $CenterContainer/VBoxContainer/StartButton
@onready var title_label: Label = $CenterContainer/VBoxContainer/TitleLabel

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)

func _on_start_pressed() -> void:
	GameManager.start_new_game()
	get_tree().change_scene_to_file("res://scenes/game_board.tscn")
