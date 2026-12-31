extends Control

var target_scene: String = ""
var transition_started := false

func _ready() -> void:
	target_scene = GameManager.target_scene_path
	if target_scene.is_empty():
		push_error("Loading screen opened without a target scene.")
		get_tree().change_scene_to_file("res://scenes/tests/main_menu.tscn")
		return
	var error := ResourceLoader.load_threaded_request(target_scene)
	if error != OK:
		push_error("Could not start loading %s (error %d)." % [target_scene, error])
		get_tree().change_scene_to_file("res://scenes/tests/main_menu.tscn")

func _process(_delta: float) -> void:
	if transition_started or target_scene.is_empty():
		return
	var progress: Array = []
	var state := ResourceLoader.load_threaded_get_status(target_scene, progress)
	match state:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			if not progress.is_empty():
				$CenterContainer/VBoxContainer/ProgressBar.value = progress[0] * 100.0
		ResourceLoader.THREAD_LOAD_LOADED:
			var game_scene := ResourceLoader.load_threaded_get(target_scene) as PackedScene
			if game_scene == null:
				push_error("Loaded scene is null: %s" % target_scene)
				get_tree().change_scene_to_file("res://scenes/tests/main_menu.tscn")
				return
			transition_started = true
			await get_tree().create_timer(0.4, true).timeout
			if is_inside_tree():
				get_tree().change_scene_to_packed(game_scene)
		ResourceLoader.THREAD_LOAD_FAILED:
			transition_started = true
			push_error("Failed to load scene: %s" % target_scene)
			get_tree().change_scene_to_file("res://scenes/tests/main_menu.tscn")
