extends TouchScreenButton


func _on_pressed():
	Input.action_press("left")
	$"../../LeftButtonAnimation".play("left_button_pressed")

func _on_released():
	Input.action_release("left")
	$"../../LeftButtonAnimation".play("left_button_released")
