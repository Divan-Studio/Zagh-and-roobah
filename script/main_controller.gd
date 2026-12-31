extends Node2D

@onready var pause_button = $PauseButton/PauseButton
@onready var pause_panel = $PauseButton/PausePanel

func _ready():
	$CanvasLayer.hide()
	get_tree().paused = false
	pause_button.visible = true
	pause_panel.visible = false

func _on_pause_button_pressed():
	pause_game()

func _on_resume_button_pressed():
	resume_game()

func _on_settings_button_pressed():
	print("تنظیمات و بعدا اضافه میکنم حالا حال ندارم")

func _on_main_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/tests/game_manager.tscn")

func pause_game():
	get_tree().paused = true
	pause_panel.visible = true
	pause_button.visible = false

func resume_game():
	get_tree().paused = false
	pause_button.visible = true
	pause_panel.visible = false
