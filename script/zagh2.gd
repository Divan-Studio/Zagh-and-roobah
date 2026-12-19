extends CharacterBody2D

@onready var player_anim: AnimatedSprite2D = $AnimatedSprite2D
var dir = 1
var marked_pos
var dash_distance = 300 
var dash_tween: Tween
var dash_duratiion = 0.4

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
		marked_pos = position + Vector2(dash_distance, 0) * dir
	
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
		dash_tween.kill()

func fly_state(delta):
	#apply gravity
	if velocity.y < 450 :
		velocity.y += gravity * delta
	
	#input control
	
	if Input.is_action_just_pressed("dash"):
		state = State.dash
		return
	dir = Input.get_axis("left","right")
	velocity.x = move_toward(velocity.x , move_speed * dir , acceleration * delta)
	#flap
	if Input.is_action_just_pressed("jump"):
		velocity.y = jump_speed
		player_anim.frame = 0

func dash_state(delta):
	if not dash_tween:
		dash_tween = get_tree().create_tween()
		dash_tween.tween_property(self , "position", marked_pos, dash_duratiion).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
		dash_tween.play()
		await dash_tween.finished
		state = State.fly
		dash_tween = null
		velocity = Vector2.ZERO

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
