extends Node2D
class_name FloorReflections

var floor_y: float = 640.0
var level_width: float = 1800.0
var static_lights: Array = []
var ultra_enabled: bool = true

func _ready() -> void:
	z_index = 2

func set_ultra_mode(enabled: bool) -> void:
	ultra_enabled = enabled
	visible = enabled
	queue_redraw()

func _process(_delta: float) -> void:
	if ultra_enabled:
		queue_redraw()

func _draw() -> void:
	if not ultra_enabled:
		return

	# Subtle metallic sheen strip along the floor surface
	draw_rect(Rect2(0, floor_y, level_width, 28), Color(0.05, 0.09, 0.14, 0.25))

	# 1. Overhead neon fixture reflections on metallic floor
	for l in static_lights:
		var lpos: Vector2 = l["pos"]
		var lcol: Color = l["color"]
		var dist_y := maxf(40.0, floor_y - lpos.y)
		var spread := clampf(dist_y * 0.38, 65.0, 210.0)
		var alpha := clampf(160.0 / dist_y, 0.08, 0.28)
		var rcol := Color(lcol.r, lcol.g, lcol.b, alpha)
		draw_rect(Rect2(lpos.x - spread, floor_y + 1, spread * 2.0, 14), rcol)
		draw_line(Vector2(lpos.x - spread * 0.65, floor_y + 2), Vector2(lpos.x + spread * 0.65, floor_y + 2),
				  Color(lcol.r, lcol.g, lcol.b, alpha * 1.7), 3.0)

	# 2. Dynamic bullet & muzzle flash reflections
	for b in get_tree().get_nodes_in_group("reflective_bullets"):
		if not is_instance_valid(b):
			continue
		var bpos: Vector2 = b.global_position
		if bpos.y < floor_y:
			var h := floor_y - bpos.y
			if h < 280.0:
				var falloff := 1.0 - (h / 280.0)
				var is_p: bool = b.get("is_player_bullet")
				var col := Color(1.0, 0.72, 0.2, 0.52 * falloff) if is_p else Color(1.0, 0.2, 0.25, 0.48 * falloff)
				var w := 24.0 + (1.0 - falloff) * 32.0
				draw_rect(Rect2(bpos.x - w, floor_y + 1, w * 2.0, 8), col)
				draw_line(Vector2(bpos.x - w * 0.5, floor_y + 2), Vector2(bpos.x + w * 0.5, floor_y + 2),
						  Color(col.r, col.g, col.b, col.a * 1.4), 2.5)

	# 3. Player visor & muzzle reflection on floor
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and is_instance_valid(player):
		var ppos := player.global_position
		var ph := maxf(0.0, floor_y - ppos.y)
		if ph < 220.0:
			var pfall := 1.0 - (ph / 220.0)
			draw_rect(Rect2(ppos.x - 24, floor_y + 1, 48, 9), Color(0.0, 0.85, 1.0, 0.26 * pfall))
