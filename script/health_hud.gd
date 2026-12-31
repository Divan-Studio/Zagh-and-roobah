extends Control

@export var heart_scene: PackedScene
@export var hearts_container: HBoxContainer

var hearts: Array[Node] = []

func _ready() -> void:
	if heart_scene == null or hearts_container == null:
		push_error("Health HUD needs a heart scene and a hearts container.")
		return
	if not GameManager.health_changed.is_connected(_update_hearts):
		GameManager.health_changed.connect(_update_hearts)
	for _index in GameManager.max_health:
		var heart := heart_scene.instantiate()
		hearts_container.add_child(heart)
		hearts.append(heart)
	_update_hearts(GameManager.current_health, GameManager.max_health)

func _exit_tree() -> void:
	if GameManager.health_changed.is_connected(_update_hearts):
		GameManager.health_changed.disconnect(_update_hearts)

func _update_hearts(current: int, _max_health: int) -> void:
	for index in hearts.size():
		if is_instance_valid(hearts[index]):
			hearts[index].set_full(index < current)
