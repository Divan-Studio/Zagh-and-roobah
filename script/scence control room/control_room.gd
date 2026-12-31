extends Node2D

var game_speed = -240
var chunk_index = 1
var previous_chunk: Node2D
var max_index = 4

func _process(_delta: float) -> void:
	while get_child_count() < 3 and chunk_index <= max_index:
		if not chunk_spawn():
			break

func chunk_spawn() -> bool:
	var scene_path := "res://scenes/test_chunks/test_chunk_%d.tscn" % chunk_index
	var chunk_scene := load(scene_path) as PackedScene
	if chunk_scene == null:
		push_error("Could not load chunk: %s" % scene_path)
		return false
	var current_chunk := chunk_scene.instantiate() as Node2D
	add_child(current_chunk)
	if is_instance_valid(previous_chunk):
		var previous_connection := previous_chunk.get_node_or_null("connection point") as Node2D
		if previous_connection == null:
			push_error("Chunk %s has no connection point." % previous_chunk.name)
			current_chunk.queue_free()
			return false
		current_chunk.global_position = previous_connection.global_position
	previous_chunk = current_chunk
	chunk_index += 1
	return true
