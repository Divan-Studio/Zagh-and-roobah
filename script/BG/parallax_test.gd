extends ParallaxBackground

@export var scroll_speed: float = 100.0

func _process(delta):
	@warning_ignore("shadowed_variable_base_class")
	for layer in get_children():
		if layer is ParallaxLayer:
			layer.motion_offset.x -= scroll_speed * delta * layer.motion_scale.x
