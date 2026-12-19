extends Area2D

var speed = Vector2(-2000,0)

func _ready():
	global_position.y = get_parent().spawn_y
	global_position.x = get_viewport_rect().size.x
	
func _physics_process(delta):
	
	translate(speed * delta)

func _on_body_entered(body):
	if body.name == "Player":
		speed = Vector2.ZERO
		body.emit_signal("death")
