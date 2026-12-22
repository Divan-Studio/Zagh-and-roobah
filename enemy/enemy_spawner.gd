extends Node2D

const ENEMY: PackedScene = preload("res://enemy/enemy_bird.tscn")

@export var spawn_interval: float = 2.0
@export var margin: float = 150.0   # فاصله از بالا و پایین صفحه

func _ready():
	var timer := Timer.new()
	timer.wait_time = spawn_interval
	timer.autostart = true
	timer.timeout.connect(spawn)
	add_child(timer)

func spawn():
	# محدوده‌ای که دوربین الان نشون میده
	var view: Rect2 = get_viewport().get_canvas_transform().affine_inverse() * get_viewport_rect()
	var enemy = ENEMY.instantiate()
	var pos := Vector2(view.end.x + 30, randf_range(view.position.y + margin, view.end.y - margin))
	enemy.position = to_local(pos)
	add_child(enemy)
