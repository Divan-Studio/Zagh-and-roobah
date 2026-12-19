extends Node2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D


var shahin_spawner
var player: CharacterBody2D
var animation

func _ready():
	visible = false
	anim.frame = 0
	await get_tree().create_timer(2).timeout
	visible = true
	anim.play("enter")
	shahin_spawner = get_tree().get_root().find_child("shahin spawner", true, false)
	player =  get_tree().get_root().find_child("Player", true, false)
	await get_tree().create_timer(2).timeout
	anim.play("exit")
	shahin_spawner.spawn_y = global_position.y
	await anim.animation_finished
	visible = false
	await get_tree().create_timer(0.5).timeout
	shahin_spawner.emit_signal("shahin_come")
	queue_free()

func _process(_delta):
	if !player :
		return
	
	global_position.y = player.global_position.y
