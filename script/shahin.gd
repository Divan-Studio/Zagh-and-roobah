extends Area2D

var speed = Vector2(-2000,0)
@export var spawn_y: float

func _ready():
	global_position = Vector2(get_viewport_rect().size.x, spawn_y)
	
func _physics_process(delta):
	
	translate(speed * delta)

func _on_body_entered(body):
	if body.is_in_group("player"):
		speed = Vector2.ZERO
		body.emit_signal("death")
