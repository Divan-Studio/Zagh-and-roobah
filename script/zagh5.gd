extends CharacterBody2D

@onready var player_anim: AnimatedSprite2D = $AnimatedSprite2D
#@onready var dash_effect_signal: Node2D = $"../dash_effect2"
var is_dead = false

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

var current_animation: String
var next_animtion: String

#Touch
var touch_start_pos = Vector2.ZERO
var touch_end_pos = Vector2.ZERO
var tap_max_distance = 30
var swipe_threshold = 80

signal death

func _ready():
	z_index = 0
	player_anim.animation = "Idle"
	change_animation("Idle")
	death.connect(_on_death)
	player_anim.animation_finished.connect(_on_animation_finished)

func _physics_process(delta):
	
	match state:
		State.death:
			emit_signal("death")
			next_animtion = "Death"
		State.fly:
			fly_state(delta)
		State.dash:
			dash_state(delta)

	move_and_slide()

func fly_state(delta):
	max_height = get_viewport_rect().size.y - 100
	#apply gravity
	if velocity.y < 450 * 1.7 and (max_height > global_position.y):
		velocity.y += gravity * delta
	else:
		if velocity.y > 0:
			velocity.y = move_toward(velocity.y , 0 , 100)
	#animation
	if global_position.y < max_height:
		next_animtion = "Idle"
	elif velocity.y > 0:
		next_animtion = "Fly"
	#horizontal control
	var dir = Input.get_axis("left","right")
	velocity.x = move_toward(velocity.x , move_speed * dir , acceleration * delta)
	
	if dash_cooldown_timer > 0 :
		dash_cooldown_timer -= delta

func input(event):
	if event is InputEventScreenTouch:
		var screen_half = get_viewport_rect().size.x / 2
		
		if event.position.x > screen_half:
			return
		if event.pressed:
			touch_start_pos = event.position
		else:
			touch_end_pos = event.position
			var distance = touch_end_pos.distance_to(touch_start_pos)
			if distance < tap_max_distance:
				change_animation("Fly")
				velocity.y = jump_speed
			else:
				var swipe_dir = (touch_end_pos - touch_start_pos).normalized()
				if abs(swipe_dir.x > 0.5):
					dash_action(sign(swipe_dir))

func dash_action(dir):
	if dash_cooldown_timer > 0:
		return
	state = State.dash
	dash_timer = dash_time
	dash_cooldown_timer = dash_cooldown
	
	if dir >= 0 :
		dir = 1
		change_animation("F_dash")
	else:
		change_animation("B_dash")

	velocity = Vector2( dash_speed * dir , 0)

func dash_state(delta):
	dash_cooldown_timer -= delta
	dash_timer -= delta
	if dash_timer <= 0 :
		velocity.x = move_toward(velocity.x , 0 , dash_acceleration * delta)
		state = State.fly

func _on_death():
	if is_dead:
		return
	is_dead = true
	change_animation("Death")
	death_animation()
	state = State.death

func hit_effect():
	$"../CanvasLayer/AnimationPlayer".play("hit_effect")
	$"../CanvasLayer".show()
	get_tree().paused = true
	await get_tree().create_timer(0.2).timeout
	get_tree().paused = false

func death_animation():
	z_index = 5
	var fall_animation = create_tween()
	velocity.x = 0
	fall_animation.tween_property(self, "velocity", Vector2(0,-600), 0.1).set_ease(Tween.EASE_IN)
	fall_animation.tween_property(self, "velocity", Vector2.ZERO, 0.3).set_ease(Tween.EASE_OUT)
	fall_animation.tween_property(self, "velocity", Vector2(0,10000), 1).set_ease(Tween.EASE_IN)
	fall_animation.play()
	hit_effect()

func dash_effect():
	#dash_effect_signal.emit_signal("showing")
	pass

func _on_animation_finished():
	change_animation(next_animtion)

func change_animation(animation_input):
	if player_anim.animation == "Death":
		return
	player_anim.play(animation_input)
	player_anim.frame = 0

func _on_hit():
	GameManager.take_damage(1)
	if GameManager.current_health <= 0:
		_on_death()
		return
	hit_effect()
