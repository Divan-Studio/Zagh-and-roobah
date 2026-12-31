extends Node2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D


var shahin_spawner
var player: CharacterBody2D
var animation

func _ready():
	visible = false
	anim.frame = 0
	await get_tree().create_timer(2.0, true).timeout
	if not is_inside_tree():
		return
	visible = true
	anim.play("enter")
	shahin_spawner = get_tree().get_first_node_in_group("shahin_spawner")
	player = get_tree().get_first_node_in_group("player")
	await get_tree().create_timer(2.0, true).timeout
	if not is_inside_tree() or not is_instance_valid(shahin_spawner):
		return
	anim.play("exit")
	shahin_spawner.spawn_y = global_position.y
	await anim.animation_finished
	if not is_inside_tree() or not is_instance_valid(shahin_spawner):
		return
	visible = false
	await get_tree().create_timer(0.5, true).timeout
	if not is_inside_tree() or not is_instance_valid(shahin_spawner):
		return
	shahin_spawner.emit_signal("shahin_come")
	queue_free()

func _process(_delta):
	if !player :
		return
	
	global_position.y = player.global_position.y
