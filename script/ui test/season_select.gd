extends Control

@onready var container = $Control/VHSContainer

const spacing := 1000.0
var dragging := false
var last_touch_x := 0.0
var velocity := 0.0
var momentum := 0.0
var momentum_tween: Tween

func _ready():
	for i in range(container.get_child_count()):
		container.get_child(i).position.x = i * spacing
	center_on(0)

func _input(event: InputEvent):
	var max_x = get_viewport_rect().size.x / 2
	var min_x = get_viewport_rect().size.x / 2 - (container.get_child_count() - 1) * spacing
	if event is InputEventScreenTouch:
		if event.pressed:
			dragging = true
			last_touch_x = event.position.x
			if momentum_tween:
				momentum_tween.kill()
		else:
			dragging = false
			apply_momentum()
	elif event is InputEventScreenDrag and dragging:
		var delta = event.position.x - last_touch_x
		velocity = delta
		var new_x = container.position.x + delta
		if new_x > max_x:
			delta *= 0.25
		elif new_x < min_x:
			delta *= 0.25
		container.position.x += delta
		last_touch_x = event.position.x

func apply_momentum():
	var momentum_distance = velocity * 8
	momentum_tween = create_tween()
	momentum_tween.tween_property(
		container,
		"position:x",
		container.position.x + momentum_distance,
		0.4
	)
	await momentum_tween.finished
	snap_to_closest()

func snap_to_closest():
	var center_x = get_viewport_rect().size.x / 2
	var closest_index := 0
	var closest_distance := INF
	
	for i in range(container.get_child_count()):
		var vhs = container.get_child(i)
		var screen_x = container.position.x + vhs.position.x
		var dist = abs(screen_x - center_x)
		if dist < closest_distance:
			closest_distance = dist
			closest_index = i
	center_on(closest_index)

func center_on(index: int):
	var center_x = get_viewport_rect().size.x / 2
	var target_x = center_x - index * spacing
	create_tween()\
		.tween_property(
			container,
			"position:x",
			target_x,
			0.4
		)\
		.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUART)

func _process(_delta):
	var center_x = get_viewport_rect().size.x / 2
	for child in container.get_children():
		var screen_x = child.global_position.x
		var distance = abs(screen_x - center_x)
		var t = clamp(distance / spacing, 0.0, 1.0)
		var scale_value = lerp(1.0, 0.75, t)
		child.scale = Vector2.ONE * scale_value
