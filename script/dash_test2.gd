extends CharacterBody2D

var dash_duration = 0.2
var is_dashing = false
var dash_target: Vector2
@onready var marker_2d: Marker2D = $"../Marker2D"
var speed = 50
var gravity = 10
enum State {fly , dash}
var state = State.fly
var dash_distance
var dash_speed
var dash_direction
func _physics_process(delta):
	match state:
		State.fly:
			marker_2d.position = position + Vector2(300,0)
			dash_target = marker_2d.position
			velocity.x = move_toward(velocity.x , speed, 100)
			if velocity.y < 100:
				velocity.y += gravity
			if Input.is_action_just_pressed("dash"):
				dash_distance = position.distance_to(dash_target)
				dash_speed = dash_distance / dash_duration
				state = State.dash
		State.dash:
			dash_distance = position.distance_to(dash_target)
			dash_direction = (dash_target - position).normalized()
			is_dashing = true
			if dash_distance > 30 and is_dashing:
				velocity = dash_speed * dash_direction
			else:
				is_dashing = false
				state = State.fly
	move_and_slide()
