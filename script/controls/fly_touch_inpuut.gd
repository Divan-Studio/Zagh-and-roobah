extends TouchScreenButton


func _on_pressed() -> void:
	Input.action_press("jump")
	$"../../FlyButtonAnimation".play("jump_button_pressed")


func _on_released() -> void:
	Input.action_release("jump")
	$"../../FlyButtonAnimation".play("jump_button_released")
