extends Area2D

var ammo_amount: int = 30
var _bob_t: float = 0.0
var _light: PointLight2D

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2 # Player only

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(24, 18)
	col.shape = shape
	add_child(col)

	_light = PointLight2D.new()
	_light.texture = ProceduralAudio.create_radial_texture(96)
	_light.color = Color(0.1, 1.0, 0.55)
	_light.energy = 1.1
	_light.texture_scale = 1.3
	add_child(_light)

	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_bob_t += delta * 3.5
	queue_redraw()

func _draw() -> void:
	var y_off := sin(_bob_t) * 2.5
	var rect := Rect2(-11, -9 + y_off, 22, 16)
	draw_rect(rect, Color(0.1, 0.22, 0.18))
	draw_rect(rect, Color(0.15, 0.95, 0.55), false, 1.8)
	draw_line(Vector2(-6, y_off - 1), Vector2(6, y_off - 1), Color(0.2, 1.0, 0.6), 2.5)
	draw_line(Vector2(0, y_off - 5), Vector2(0, y_off + 3), Color(0.2, 1.0, 0.6), 2.5)

func _on_body_entered(body: Node) -> void:
	if body.has_method("add_ammo"):
		body.add_ammo(ammo_amount)
		if body.has_method("heal"):
			body.heal(20)
		AudioFX.play_reload()
		queue_free()
