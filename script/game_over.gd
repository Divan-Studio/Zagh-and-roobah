extends CanvasLayer

@onready var panel: Control = $Panel

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel.hide()
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		push_error("Game over panel could not find the player.")
		return
	if not player.has_signal("death"):
		push_error("Player node has no death signal.")
		return
	var on_death := Callable(self, "_show_game_over")
	if not player.is_connected("death", on_death):
		player.connect("death", on_death)
	$Panel/CenterContainer/VBoxContainer/RetryButton.pressed.connect(_retry)
	$Panel/CenterContainer/VBoxContainer/MenuButton.pressed.connect(_return_to_menu)

func _show_game_over() -> void:
	panel.show()

func _retry() -> void:
	GameManager.load_screen(get_tree().current_scene.scene_file_path)

func _return_to_menu() -> void:
	GameManager.load_screen("res://scenes/tests/main_menu.tscn")
