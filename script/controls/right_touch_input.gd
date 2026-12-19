extends TouchScreenButton


func _on_pressed():
	Input.action_press("right")
	$"../../RightButtonAnimation".play("right_button_pressed")


func _on_released() -> void:
	Input.action_release("right")
	$"../../RightButtonAnimation".play("right_button_released")
