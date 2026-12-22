extends CharacterBody2D

@onready var player_anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var dash_effect_signal: Node2D = $"../dash_effect2"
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

@export var jump_speed = -325 * 2.3
@export var gravity = 700 * 3

var move_speed = 400 * 2
@export var acceleration = 1000

var current_animation: String
var next_animtion: String
var death_fall = false

# --- attack ---
@export var attack_cooldown = 0.35
@export var attack_duration = 0.15
@export var attack_damage = 1
# این دو تا در scale پرنده (2.8) ضرب میشن
@export var attack_size = Vector2(50, 42)
@export var attack_offset = Vector2(50,0)
@export_flags_2d_physics var attack_mask: int = 0xFFFFFFFF
var attack_cooldown_timer = 0.0

signal death

func _ready():
	scale = Vector2(2.8 , 2.8)
	z_index = 0
	player_anim.animation = "Idle"
	change_animation("Idle")
	death.connect(_on_death)
	player_anim.animation_finished.connect(_on_animation_finished)

func _physics_process(delta):
	if attack_cooldown_timer > 0:
		attack_cooldown_timer -= delta
	if Input.is_action_just_pressed("attack") and attack_cooldown_timer <= 0:
		if state == State.fly or state == State.dash:
			attack_action()

	match state:
		State.death:
			emit_signal("death")
			next_animtion = "Death"
			if player_anim.frame == 13 and !death_fall:
				player_anim.speed_scale = 0
				death_fall = true
				await get_tree().create_timer(1).timeout
				extra_death()
		State.fly:
			fly_state(delta)
		State.dash:
			dash_state(delta)
		State.hit:
			hit(delta)
	move_and_slide()

func fly_state(delta):
	max_height = get_viewport_rect().size.y - 100
	#apply gravity
	if velocity.y < 1000 and (max_height > global_position.y):
		velocity.y += gravity * delta
	else:
		if velocity.y > 0:
			velocity.y = move_toward(velocity.y , 0 , 100)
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
	if dash_cooldown_timer > 0 :
		dash_cooldown_timer -= delta

func attack_action():
	attack_cooldown_timer = attack_cooldown

	# باکس اتک جلوی پرنده (سمت راست)
	var area := Area2D.new()
	area.position = attack_offset
	area.collision_layer = 0
	area.collision_mask = attack_mask

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = attack_size
	shape.shape = rect
	area.add_child(shape)

	var already_hit = []
	area.body_entered.connect(_on_attack_hit.bind(already_hit))
	area.area_entered.connect(_on_attack_hit.bind(already_hit))

	var slash := create_slash_effect()
	area.add_child(slash)
	add_child(area)

	# افکت بزرگ و محو میشه، بعد کل باکس پاک میشه
	var tween := area.create_tween()
	tween.set_parallel(true)
	tween.tween_property(slash, "scale", Vector2(1.2, 1.2), attack_duration).set_ease(Tween.EASE_OUT)
	tween.tween_property(slash, "modulate:a", 0.0, attack_duration).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(area.queue_free)

func create_slash_effect() -> Polygon2D:
	# یه هلال ساده به عنوان پروتوتایپ
	var slash := Polygon2D.new()
	slash.polygon = PackedVector2Array([
		Vector2(-6, -16), Vector2(6, -11), Vector2(12, 0), Vector2(6, 11),
		Vector2(-6, 16), Vector2(2, 7), Vector2(5, 0), Vector2(2, -7)
	])
	slash.color = Color(1.0, 0.95, 0.6)
	slash.scale = Vector2(3, 3)
	slash.z_index = 10
	return slash

func _on_attack_hit(target: Node, already_hit: Array):
	if target == self or target in already_hit:
		return
	already_hit.append(target)
	if target.has_method("take_hit"):
		target.take_hit(attack_damage)
		GameManager.camera_shake(0.1, 5.0)

func dash_action():
	state = State.dash
	dash_timer = dash_time
	dash_cooldown_timer = dash_cooldown

	var dir = Input.get_axis("left","right")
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
	camera_zoom()
	state = State.death
	await get_tree().create_timer(4).timeout
	GameManager.camera_shake(0.4, 50.0)

func camera_zoom():
	var camera: Camera2D = get_tree().get_first_node_in_group("camera")
	var max_pos = Vector2(1920, 1080)
	var min_pos = Vector2(0, 0)
	var target_pos = global_position.clamp(min_pos, max_pos)
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(camera, "position", target_pos, 1).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUINT)
	tween.tween_property(camera, "zoom", Vector2(1.5, 1.5), 1).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUINT)

func hit(delta):
	max_height = get_viewport_rect().size.y - 100
	velocity.y = move_toward(velocity.y , 0 , 10)
	velocity.x = move_toward(velocity.x , 300 * sign(velocity.x) , 50)
	#apply gravity
	if velocity.y < 450 * 1.7 and (max_height > global_position.y):
		velocity.y += gravity * delta
	else: velocity.y = move_toward(velocity.y , 0 , 50)
	player_anim.animation = "Hit"
	await player_anim.animation_finished
	state = State.fly

func hit_effect():
	var effect_id = hiteffect.instantiate()
	get_parent().add_child(effect_id)
	effect_id.global_position = global_position
	effect_id.z_index = 50
	effect_id.scale /= 1.5
#	$"../CanvasLayer/AnimationPlayer".play("hit_effect")
#	$"../CanvasLayer".show()
	get_tree().paused = true
	await get_tree().create_timer(0.2).timeout
	get_tree().paused = false

func death_animation():
	velocity = Vector2.ZERO
	z_index = 5
	hit_effect()

func extra_death():
	player_anim.frame += 1
	$"../CanvasLayer/AnimationPlayer".play("hit_effect")
	$"../CanvasLayer".show()
	get_tree().paused = true
	await get_tree().create_timer(0.2).timeout
	get_tree().paused = false
	var fall_animation = create_tween()
	fall_animation.tween_property(self, "velocity", Vector2(0,-1000), 0.1).set_ease(Tween.EASE_IN)
	fall_animation.tween_property(self, "velocity", Vector2.ZERO, 0.3).set_ease(Tween.EASE_OUT)
	fall_animation.tween_property(self, "velocity", Vector2(0,10000), 1).set_ease(Tween.EASE_IN)
	player_anim.speed_scale = 1
	fall_animation.play()

func dash_effect():
	dash_effect_signal.emit_signal("showing")

func _on_animation_finished():
	change_animation(next_animtion)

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
		_on_death()
		GameManager.camera_shake(0.2, 25.0)
		return
	GameManager.camera_shake(0.2, 5.0)
	state = State.hit
	invincible_anim.play("InvincibleAnim")
	hit_effect()

func invinciblity():
	invincible = true
	$CollisionShape2D.call_deferred("set_disabled", true)
	await get_tree().create_timer(2).timeout
	$CollisionShape2D.call_deferred("set_disabled" , false)
	invincible = false
