extends CharacterBody2D

@onready var player_anim: AnimatedSprite2D = $AnimatedSprite2D
var dir
var dash_direction
var marked_pos = Vector2(300 , 0)
var dash_distance
var dash_speed
var dash_duratiion = 0.4
var is_dashing = false

enum State {fly , dash, death}
var state = State.fly

var jump_speed = -325         
var gravity = 700

var move_speed = 400
var acceleration = 1000

var current_anim = ""

signal death

func _physics_process(delta):
	
	if state == State.fly:
		if dir == 0:
			dir = 1
		marked_pos = position - Vector2(300, 0)
	
	match state:
		State.death:
			death
		State.fly:
			fly_state(delta)
		State.dash:
			dash_state(delta)
	
	update_animation()
	move_and_slide()
	if get_last_slide_collision():
		state = State.death

func fly_state(delta):
	#apply gravity
	if velocity.y < 450 :
		velocity.y += gravity * delta
	
	#input control
	dir = Input.get_axis("left","right")
	if Input.is_action_just_pressed("dash"):
		state = State.dash
		dash_distance = position.distance_to(marked_pos)
		dash_speed = (dash_distance / dash_duratiion) * dir
		return
	velocity.x = move_toward(velocity.x , move_speed * dir , acceleration * delta)
	#flap
	if Input.is_action_just_pressed("jump"):
		velocity.y = jump_speed
		player_anim.frame = 0

func dash_state(delta):
	dash_distance = position.distance_to(marked_pos)
	is_dashing = true
	if dash_distance > 30 and is_dashing:
		velocity.x = dash_speed
	else:
		is_dashing = false
		state = State.fly
	

func update_animation():
	var next_anim : String = ""
	
	match state:
		State.fly:
			if velocity.y < 0:
				next_anim = "Fly"
			else:
				next_anim = "Idle"
		State.dash:
			if dir < 0:
				next_anim = "B_dash"
			else:
				next_anim = "F_dash"
		State.death:
			next_anim = "Death"
	
	if current_anim != next_anim :
		current_anim = next_anim
		player_anim.play(current_anim)

func _on_death():
	state = State.death
	velocity = Vector2(0,0)
