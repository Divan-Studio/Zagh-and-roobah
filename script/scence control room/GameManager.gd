extends Node

@warning_ignore("unused_signal")
signal health_changed(current_health, max_health)
var camera
var target_scene_path: String = ""
var current_level: int = 1
var unlocked_level: Array = [1]
var max_health: int = 3
var current_health: int = max_health

const SAVE_PATH = "user://SavedGame.json"

func _ready():
	load_game()

func complete_level():
	var next_level = current_level + 1
	var next_scene_path := "res://scenes/levels/level_%d.tscn" % next_level
	if ResourceLoader.exists(next_scene_path) and not next_level in unlocked_level:
		unlocked_level.append(next_level)
	if ResourceLoader.exists(next_scene_path):
		current_level = next_level
	save_game()
	target_scene_path = "res://scenes/tests/main_menu.tscn"
	reset_health()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/tests/loading_screen.tscn")

func go_to_level(level: int) -> void:
	if level < 1 or not unlocked_level.has(level):
		push_warning("Level %d is locked or invalid." % level)
		return
	var scene_path := "res://scenes/levels/level_%d.tscn" % level
	if not ResourceLoader.exists(scene_path):
		push_error("Level scene not found: %s" % scene_path)
		return
	current_level = level
	reset_health()
	target_scene_path = scene_path
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/tests/loading_screen.tscn")

func save_game():
	var data = {
		"unlocked_level": unlocked_level,
		"current_level": current_level,
	}
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()
	else:
		push_error("Could not save progress to %s." % SAVE_PATH)

func load_game():
	if !FileAccess.file_exists(SAVE_PATH):
		return
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var parsed = JSON.parse_string(file.get_as_text())
		file.close()
		if parsed is Dictionary:
			var saved_levels = parsed.get("unlocked_level", [1])
			if saved_levels is Array:
				unlocked_level.clear()
				for level in saved_levels:
					if level is int and level > 0 and not unlocked_level.has(level):
						unlocked_level.append(level)
			if unlocked_level.is_empty():
				unlocked_level = [1]
			var saved_current = parsed.get("current_level", 1)
			current_level = saved_current if saved_current is int and saved_current > 0 else 1
			current_health = max_health
			emit_signal("health_changed", current_health, max_health)

func load_screen(next_level: String):
	if not ResourceLoader.exists(next_level):
		push_error("Scene not found: %s" % next_level)
		return
	target_scene_path = next_level
	reset_health()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/tests/loading_screen.tscn")

func take_damage(amount: int = 1):
	if current_health <= 0:
		return
	current_health = max(0, current_health - amount)
	emit_signal("health_changed", current_health, max_health)

func reset_health():
	current_health = max_health
	emit_signal("health_changed", current_health, max_health)

func camera_shake(duration: float, strength: float):
	camera = get_tree().get_first_node_in_group("camera")
	if not is_instance_valid(camera):
		return
	var original_pos = camera.position
	var elapsed = 0.0
	while elapsed < duration:
		var offset = Vector2(
		randf_range(-strength, strength),
		randf_range(-strength, strength)
		)
		camera.position = original_pos + offset
		elapsed += get_process_delta_time()
		await get_tree().process_frame
	camera.position = original_pos
