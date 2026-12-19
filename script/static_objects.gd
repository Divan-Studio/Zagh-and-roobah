extends Area2D

@onready var player = $"../../Player"
@onready var effect_point = self.find_child("EffectPoint")
@onready var effect = preload("res://scenes/tree_effect.tscn")
var rotation_point: Marker2D
var rot

func _ready():
	rot = $"../../AnimationPlayer"
	rotation_point = get_parent()
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: CharacterBody2D):
	if body == player and not (player.is_dead or player.invincible):
		leaf_effect()
		player._on_hit()

func leaf_effect():
	rot.play("rot")
	var effect_id: Node2D = effect.instantiate()
	effect_id.z_index = 2
	effect_id.global_position = effect_point.global_position
	get_parent().get_parent().add_child(effect_id)
	
