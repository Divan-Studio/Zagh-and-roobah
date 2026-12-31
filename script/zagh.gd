extends CharacterBody2D

@onready var player_anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var dash_effect_signal: Node2D = $"../DashEffect"
@onready var invincible_anim: AnimationPlayer = $InvincibleAnim

const hiteffect: PackedScene = preload("res://game assets/effects/zagh/hit_effect/hit_effect.tscn")
var is_dead = false

var dash_cooldown = 1
var dash_time = 0.2
var dash_speed = 700 * 2
var dash_acceleration = 10000 * 3

var max_height

var dash_timer = 0.0
var dash_cooldown_timer = 0.0
var invincible = false

enum State {fly , dash, death, hit}
var state = State.fly

var jump_speed = -325 * 2.3
var gravity = 700 * 3

var move_speed = 400 * 2
var acceleration = 2000

var current_animation: String
var next_animtion: String
var death_fall = false

signal death

func _ready():
	scale = Vector2(2.8 , 2.8)
	z_index = 0
	player_anim.animation = "Idle"
	change_animation("Idle")
	death.connect(_on_death)
	player_anim.animation_finished.connect(_on_animation_finished)

func _physics_process(delta):
	match state:
		State.death:
			velocity = Vector2.ZERO
		State.fly:
			fly_state(delta)
		State.dash:
			dash_state(delta)
		State.hit:
			hit_state(delta)
	move_and_slide()

func fly_state(delta):
	max_height = get_viewport_rect().size.y - 100
	#apply gravity
	if velocity.y < 450 * 1.7 and (max_height > global_position.y):
		velocity.y += gravity * delta
	else:
		if velocity.y > 0:
			velocity.y = move_toward(velocity.y, 0.0, 100.0 * delta)
	if global_position.y < max_height:
		next_animtion = "Idle"
	elif velocity.y > 0:
		next_animtion = "Fly"
	#horizontal control
	var dir = Input.get_axis("left","right")
	velocity.x = move_toward(velocity.x , move_speed * dir , acceleration * delta)
	
	#flap
	if Input.is_action_just_pressed("jump") and position.y > 100:
		change_animation("Fly")
		velocity.y = jump_speed

	#dash control
	if Input.is_action_just_pressed("dash") and dash_cooldown_timer <= 0 :
		dash_action()
		dash_effect()
	if dash_cooldown_timer > 0:
		dash_cooldown_timer = maxf(0.0, dash_cooldown_timer - delta)

func dash_action():
	state = State.dash
	dash_timer = dash_time
	dash_cooldown_timer = dash_cooldown

	var dir = Input.get_axis("left", "right")
	if is_zero_approx(dir):
		dir = 1.0
	if dir > 0.0:
		change_animation("F_dash")
	else:
		change_animation("B_dash")

	velocity = Vector2( dash_speed * dir , 0)

func dash_state(delta):
	dash_timer = maxf(0.0, dash_timer - delta)
	if dash_timer <= 0.0:
		velocity.x = move_toward(velocity.x , 0 , dash_acceleration * delta)
		state = State.fly

func _on_death():
	if is_dead:
		
		
		return
	is_dead = true
	change_animation("Death")
	velocity = Vector2.ZERO
	z_index = 5
	camera_zoom()
	state = State.death
	death_animation()
	await get_tree().create_timer(1.0, true).timeout
	if not is_inside_tree():
		return
	extra_death()
	await get_tree().create_timer(3.0, true).timeout
	GameManager.camera_shake(0.4, 50.0)

func camera_zoom():
	var camera: Camera2D = get_tree().get_first_node_in_group("camera")
	if not is_instance_valid(camera):
		return
	var max_pos = Vector2(1920, 1080)
	var min_pos = Vector2(0, 0)
	var target_pos = global_position.clamp(min_pos, max_pos)
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(camera, "position", target_pos, 1).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUINT)
	tween.tween_property(camera, "zoom", Vector2(1.5, 1.5), 1).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUINT)

func hit_state(delta):
	max_height = get_viewport_rect().size.y - 100
	velocity.y = move_toward(velocity.y, 0.0, 600.0 * delta)
	velocity.x = move_toward(velocity.x, 300.0 * signf(velocity.x), 3000.0 * delta)
	if velocity.y < 450.0 * 1.7 and max_height > global_position.y:
		velocity.y += gravity * delta
	else:
		velocity.y = move_toward(velocity.y, 0.0, 3000.0 * delta)
	if player_anim.animation != "Hit":
		change_animation("Hit")

func hit_effect():
	var effect_id = hiteffect.instantiate()
	get_parent().add_child(effect_id)
	effect_id.global_position = global_position
	effect_id.z_index = 50
	effect_id.scale /= 1.5
	$"../CanvasLayer/AnimationPlayer".play("hit_effect")
	$"../CanvasLayer".show()
	await _brief_hit_stop()

func death_animation():
	velocity = Vector2.ZERO
	z_index = 5
	var effect_id = hiteffect.instantiate()
	get_parent().add_child(effect_id)
	effect_id.global_position = global_position
	effect_id.z_index = 50
	effect_id.scale /= 1.5
	$"../CanvasLayer/AnimationPlayer".play("hit_effect")
	$"../CanvasLayer".show()

func extra_death():
	player_anim.frame += 1
	$"../CanvasLayer/AnimationPlayer".play("hit_effect")
	$"../CanvasLayer".show()
	await _brief_hit_stop()
	var fall_animation = create_tween()
	fall_animation.tween_property(self, "velocity", Vector2(0,-1000), 0.1).set_ease(Tween.EASE_IN)
	fall_animation.tween_property(self, "velocity", Vector2.ZERO, 0.3).set_ease(Tween.EASE_OUT)
	fall_animation.tween_property(self, "velocity", Vector2(0,10000), 1).set_ease(Tween.EASE_IN)
	player_anim.speed_scale = 1
	fall_animation.play()

func dash_effect():
	dash_effect_signal.emit_signal("showing")
	pass

func _on_animation_finished():
	if state == State.hit and player_anim.animation == "Hit":
		state = State.fly
		return
	change_animation(next_animtion)

func _brief_hit_stop() -> void:
	var was_paused := get_tree().paused
	get_tree().paused = true
	await get_tree().create_timer(0.2, true).timeout
	if is_inside_tree():
		get_tree().paused = was_paused

func change_animation(animation_input):
	if player_anim.animation == "Death":
		return
	player_anim.play(animation_input)
	player_anim.frame = 0

func _on_hit():
	if invincible or is_dead:
		return
	invinciblity()
	GameManager.take_damage(1)
	if GameManager.current_health <= 0:
		death.emit()
		GameManager.camera_shake(0.2, 25.0)
		return
	GameManager.camera_shake(0.2, 5.0)
	state = State.hit
	invincible_anim.play("InvincibleAnim")
	hit_effect()

func invinciblity():
	invincible = true
	$CollisionShape2D.call_deferred("set_disabled", true)
	await get_tree().create_timer(2.0, true).timeout
	if is_inside_tree():
		$CollisionShape2D.call_deferred("set_disabled", false)
		invincible = false
