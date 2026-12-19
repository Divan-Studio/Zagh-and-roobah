extends Control

@onready var container = $Control/VHSContainer
var season_index := 0
var season_spacing := 1000
var level_index = 0
var level_spacing := 300
var is_snaping: bool = false

enum SELECT_STATE {season, level}
var current_state = SELECT_STATE.season
func _ready():
	for i in range(container.get_child_count()):
		container.get_child(i).position.x = i * season_spacing

func _on_areaL_input_event(_viewport: Node, event: InputEvent, _shape_idx: int):
	if event is InputEventScreenTouch and event.pressed and !is_snaping:
		match current_state:
			SELECT_STATE.season:
				season_index = max(season_index - 1, 0)
			SELECT_STATE.level:
				level_index = max(level_index - 1, 0)
		apply_carousel()

func _on_areaR_input_event(_viewport: Node, event: InputEvent, _shape_idx: int):
	if event is InputEventScreenTouch and event.pressed and !is_snaping:
		match current_state:
			SELECT_STATE.season:
				season_index = min(season_index + 1, container.get_child_count() - 1)
			SELECT_STATE.level:
				level_index = min(level_index + 1, )
		apply_carousel()

func apply_carousel():
	is_snaping = true
	var target_x = -season_index * season_spacing
	var tween = create_tween()
	tween.tween_property(
		container,
		"position:x",
		target_x,
		0.4
	).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUART)
	await tween.finished
	is_snaping = false

func _process(_delta):
	var center_x = get_viewport_rect().size.x / 2
	for child in container.get_children():
		var screen_x = child.global_position.x
		var distance = abs(screen_x - center_x)
		var t = clamp(distance / season_spacing, 0.0, 1.0)
		var scale_value = lerp(1.0, 0.75, t)
		child.scale = Vector2.ONE * scale_value
