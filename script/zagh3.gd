extends CharacterBody2D

@onready var player_anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var dash_effect_signal: Node2D = $dash_effect

var dash_cooldown = 1
var dash_time = 0.2
var dash_speed = 700 * 2
var dash_acceleration = 10000 * 3

var max_height

var dash_timer = 0.0
var dash_cooldown_timer = 0.0

enum State {fly , dash, death}
var state = State.fly


var jump_speed = -325 * 2.3
var gravity = 700 * 3

var move_speed = 400 * 2
var acceleration = 1000 * 2

var current_anim = ""
var next_anim : String = ""
var fly_animation = false

signal death

func _ready():
	player_anim.animation = "Idle"
	player_anim.speed_scale = 1
	death.connect(_on_death)
	player_anim.animation_looped.connect(_animation_looped)


func _physics_process(delta):
	
	match state:
		State.death:
			emit_signal("death")
		State.fly:
			fly_state(delta)
		State.dash:
			dash_state(delta)
	
	update_animation()
	move_and_slide()

func fly_state(delta):
	max_height = get_viewport_rect().size.y - 100
	#apply gravity
	if velocity.y < 450 * 1.7 and (max_height > global_position.y):
		velocity.y += gravity * delta
	else:
		if velocity.y > 0:
			velocity.y = move_toward(velocity.y , 0 , 100)
	
	#horizontal control
	var dir = Input.get_axis("left","right")
	velocity.x = move_toward(velocity.x , move_speed * dir , acceleration * delta)
	#flap
	if Input.is_action_just_pressed("jump") and position.y > 100:
		velocity.y = jump_speed
		player_anim.frame = 0
	
	#dash control
	if Input.is_action_just_pressed("dash") and dash_cooldown_timer <= 0 :
		dash_action()
		dash_effect()
	if dash_cooldown_timer > 0 :
		dash_cooldown_timer -= delta

func dash_action():
	state = State.dash
	dash_timer = dash_time
	dash_cooldown_timer = dash_cooldown
	
	var dir = Input.get_axis("left","right")
	if dir == 0 :
		dir = 1
	
	velocity = Vector2( dash_speed * dir , 0)

func dash_state(delta):
	dash_cooldown_timer -= delta
	dash_timer -= delta
	if dash_timer <= 0 :
		velocity.x = move_toward(velocity.x , 0 , dash_acceleration * delta)
		state = State.fly

func _animation_looped():
	if velocity.y > 0 and fly_animation:
		next_anim = "Idle"
		fly_animation = false
		player_anim.play("Idle")

func update_animation():
	match state:
		State.fly:
			if velocity.y <= 0:
				next_anim = "Fly"
				fly_animation = true
		State.dash:
			if velocity.x >= 0:
				next_anim = "F_dash"
			else:
				next_anim = "B_dash"
		State.death:
			next_anim = "Death"
	if current_anim != next_anim:
		current_anim = next_anim
		player_anim.play(current_anim)

func _on_death():
	velocity = Vector2(0,0)
	state = State.death

func dash_effect():
	dash_effect_signal.emit_signal("showing")
