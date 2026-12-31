extends Area2D

@onready var cheese: AnimatedSprite2D = $Cheese
@onready var cheese_effect: AnimatedSprite2D = $CheeseEffect

func _ready():
	cheese.speed_scale = 0
	cheese.frame = 0
	cheese_effect.play("spark")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		cheese.speed_scale = 1
		cheese.play("eaten")
		cheese_effect.play("destroy")
		await cheese.animation_finished
		cheese.hide()
		await cheese_effect.animation_finished
		queue_free()
