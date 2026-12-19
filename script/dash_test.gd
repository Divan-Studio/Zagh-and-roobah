extends CharacterBody2D

func _physics_process(delta):
	
	if Input.is_action_just_pressed("dash"):
		var dash_effect = AnimatedSprite2D.new()
		dash_effect.sprite_frames = preload("res://game assets/effects/zagh/dash effect/dash_effect.tres")
		add_child(dash_effect)
		dash_effect.play()
		dash_effect.position -= Vector2(100,0)
		await dash_effect.animation_finished
		dash_effect.queue_free()
