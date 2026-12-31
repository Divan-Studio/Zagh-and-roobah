extends Area2D

var completed := false

func _on_body_entered(body: Node2D) -> void:
	if completed or not body.is_in_group("player"):
		return
	completed = true
	GameManager.call_deferred("complete_level")
