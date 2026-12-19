extends Node2D

var game_speed = -4
var chunk_index = 1
var chunk
var previos_chunk
var max_index = 4

func _process(delta):
	if get_child_count() != 3 and chunk_index != max_index:
		chunk_spawn()

func chunk_spawn():
	chunk = load("res://scenes/test_chunks/test_chunk_" + str(chunk_index) + ".tscn")
	var current_chunk = chunk.instantiate()
	add_child(current_chunk)
	if previos_chunk != null :
		current_chunk.position = previos_chunk.connection_point.global_position
	else:
		current_chunk.position = Vector2.ZERO
	previos_chunk = current_chunk
	chunk_index += 1
	
