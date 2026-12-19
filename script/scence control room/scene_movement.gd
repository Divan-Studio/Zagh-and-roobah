extends Node2D

var chunk_speed : int
var next_chunk
@onready var connection_point = $"connection point"
func _ready():
	chunk_speed = self.get_parent().game_speed


func _physics_process(delta):
	translate(Vector2(chunk_speed,0))
	if connection_point.global_position.x <= 0:
		queue_free()
