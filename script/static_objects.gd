extends Area2D

@onready var effect_point = self.find_child("EffectPoint")
@onready var effect = preload("res://scenes/tree_effect.tscn")
@onready var player: Node = get_tree().get_first_node_in_group("player")
var rotation_point: Marker2D
var rot: AnimationPlayer

func _ready():
	rot = owner.get_node_or_null("AnimationPlayer") as AnimationPlayer
	rotation_point = get_parent()
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: CharacterBody2D):
	if body.is_in_group("player") and body == player and not (player.is_dead or player.invincible):
		leaf_effect()
		player._on_hit()

func leaf_effect():
	if is_instance_valid(rot) and rot.has_animation("rot"):
		rot.play("rot")
	var effect_id: Node2D = effect.instantiate()
	effect_id.z_index = 2
	effect_id.global_position = effect_point.global_position
	owner.add_child(effect_id)
	
