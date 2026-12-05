extends RigidBody2D

var _life: float = 2.8
var _fade_started: bool = false

func _ready() -> void:
	collision_layer = 16 # Layer 5: Shells
	collision_mask = 1   # Collide with World only
	gravity_scale = 1.0
	mass = 0.15
	var mat := PhysicsMaterial.new()
	mat.bounce = 0.42
	mat.friction = 0.65
	physics_material_override = mat

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(6, 3)
	col.shape = shape
	add_child(col)

func _process(delta: float) -> void:
	_life -= delta
	if _life <= 0.6 and not _fade_started:
		_fade_started = true
	if _fade_started:
		modulate.a = clampf(_life / 0.6, 0.0, 1.0)
	if _life <= 0.0:
		queue_free()

func _draw() -> void:
	draw_rect(Rect2(-3, -1.5, 6, 3), Color(0.95, 0.76, 0.25, 1.0))
	draw_rect(Rect2(-3, -1.5, 1.5, 3), Color(0.75, 0.55, 0.15, 1.0))
