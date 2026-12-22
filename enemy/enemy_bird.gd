extends Area2D

@export var speed: float = 350.0
@export var bob_height: float = 25.0   # مقدار بالا و پایین رفتن
@export var bob_speed: float = 4.0
@export var flap_speed: float = 14.0

@onready var visual: Node2D = $Visual
@onready var wing: Polygon2D = $Visual/Wing
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D

var is_dead := false
var time := 0.0
var start_y := 0.0

func _ready():
	start_y = position.y
	time = randf() * TAU
	body_entered.connect(_on_body_entered)
	notifier.screen_exited.connect(queue_free)

func _physics_process(delta):
	if is_dead:
		return
	time += delta
	position.x -= speed * delta   # از راست به چپ
	position.y = start_y + sin(time * bob_speed) * bob_height
	wing.scale.y = sin(time * flap_speed)   # بال زدن

func _on_body_entered(body: Node):
	if not is_dead and body.has_method("_on_hit"):
		body._on_hit()

# اتک بازیکن این تابع رو صدا می‌زنه. با هر ضربه‌ای می‌میره
func take_hit(_damage):
	if is_dead:
		return
	is_dead = true
	collision.set_deferred("disabled", true)
	visual.modulate = Color(3, 3, 3)   # فلش سفید

	var tween := create_tween()
	tween.tween_property(visual, "modulate", Color.WHITE, 0.1)
	tween.tween_property(self, "position", position + Vector2(60, -40), 0.15).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position", position + Vector2(120, 500), 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(self, "rotation", TAU, 0.6)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.6)
	tween.tween_callback(queue_free)
