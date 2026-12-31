extends Node2D

signal shahin_come
var spawn_y
func _on_shahin_come():
	var shahin_scene := preload("res://scenes/moving objects/fasl1/shahin.tscn")
	var shahin = shahin_scene.instantiate()
	shahin.spawn_y = spawn_y
	add_child(shahin)
