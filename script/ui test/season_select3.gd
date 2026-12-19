extends Control

@onready var container = $Control/VHSContainer

const SPACING := 1000.0
const FRICTION := 0.88
const SNAP_STRENGTH := 0.12
const DRAG_SCALE := 0.4
const SNAP_THRESHOLD := 2.0

var current_index: int
var velocity := 0.0
var is_dragging := false
var last_touch_x := 0.0
var should_snap := false
var target_index := 0

var snap_tween: Tween

func _ready():
	for i in range(container.get_child_count()):
		container.get_child(i).position.x = i * SPACING
	center_on(0)

func _input(event: InputEvent):
	if event is InputEventScreenTouch:
		if event.pressed:
			is_dragging = true
			should_snap = false
			velocity = 0.0
			last_touch_x = event.position.x
			if snap_tween and snap_tween.is_running():
				snap_tween.kill()

		else:
			is_dragging = false
			should_snap = true
	
	elif event is InputEventScreenDrag and is_dragging:
		var delta = event.position.x - last_touch_x
		velocity = delta
		
		var new_x = container.position.x + delta
		if _is_out_of_bounds(new_x):
			delta *= DRAG_SCALE
		
		container.position.x += delta
		last_touch_x = event.position.x

func _process(delta):
	_update_scales()
	if is_dragging:
		return
	
	if should_snap and abs(velocity) < SNAP_THRESHOLD:
		_do_snap()
		should_snap = false
		velocity = 0.0
		return
	
	velocity *= FRICTION * delta
	container.position.x += velocity
	
	var bounded = _get_bounded_x(container.position.x)
	if bounded != container.position.x:
		container.position.x = lerp(container.position.x, bounded, 0.15)
		velocity *= 0.7

func _do_snap():
	var center_x = get_viewport_rect().size.x / 2.0
	var closest_index := 0
	var closest_dist := INF
	
	for i in range(container.get_child_count()):
		var screen_x = container.position.x + container.get_child(i).position.x
		var dist = abs(screen_x - center_x)
		if dist < closest_dist:
			closest_dist = dist
			closest_index = i
	
	center_on(closest_index)

func center_on(index: int):
	current_index = index
	var center_x = get_viewport_rect().size.x / 2.0
	var target_x = center_x - index * SPACING
	snap_tween = create_tween()
	snap_tween\
		.tween_property(container, "position:x", target_x, 0.45)\
		.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_EXPO)

func _is_out_of_bounds(x: float) -> bool:
	return x != _get_bounded_x(x)

func _get_bounded_x(x: float) -> float:
	var center_x = get_viewport_rect().size.x / 2.0
	var min_x = center_x - (container.get_child_count() - 1) * SPACING
	var max_x = center_x
	return clamp(x, min_x, max_x)

func _update_scales():
	var center_x = get_viewport_rect().size.x / 2.0
	for child in container.get_children():
		var screen_x = child.global_position.x
		var t = clamp(abs(screen_x - center_x) / SPACING, 0.0, 1.0)
		child.scale = Vector2.ONE * lerp(1.0, 0.75, t)
