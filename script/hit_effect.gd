extends Node2D

@onready var effect: AnimatedSprite2D = $Effect



func _on_par_animation_finished():
	queue_free()


func _on_effect_animation_finished():
	effect.queue_free()
