extends Node2D

var shahin_path
signal shahin_come
var spawn_y
func _on_shahin_come():
	shahin_path = load("res://scenes/moving objects/fasl1/shahin.tscn")
	add_child(shahin_path.instantiate())
