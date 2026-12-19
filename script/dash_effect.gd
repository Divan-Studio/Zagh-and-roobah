extends Node2D

@onready var wind: AnimatedSprite2D = $wind
@onready var par: AnimatedSprite2D = $par

signal showing

func _ready():
	hide()
	wind.hide()
	showing.connect(_show)
	wind.animation_finished.connect(_wind_end)
	par.animation_finished.connect(_par_end)

func _show():
	var player: CharacterBody2D = $"../Player"
	var dash_dir = Input.get_axis("left", "right")
	dash_dir = 1 if dash_dir >= 0 else -1
	global_position = player.global_position + (Vector2(-100 , 0) * dash_dir)
	scale.x = dash_dir
	wind.frame = 0
	par.frame = 0
	par.play("default")
	wind.play("dash_effect")
	wind.show()
	show()

func _wind_end():
	wind.hide()

func _par_end():
	hide()
