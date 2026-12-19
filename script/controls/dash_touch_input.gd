extends TouchScreenButton


func _on_pressed():
	Input.action_press("dash")
	$"../../DashButtonAnimation".play("dash_button_pressed")


func _on_released():
	Input.action_release("dash")
