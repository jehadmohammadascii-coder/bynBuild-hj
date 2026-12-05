extends Node2D

var facing_dir: float = 1.0
var aim_angle: float = 0.0
var tint: Color = Color(0.0, 0.9, 1.0, 0.55)
var _life: float = 0.24
var _max_life: float = 0.24

func _process(delta: float) -> void:
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var alpha := clampf(_life / _max_life, 0.0, 1.0) * tint.a
	var col := Color(tint.r, tint.g, tint.b, alpha)
	# Silhouette torso, head, legs, and weapon
	draw_rect(Rect2(-7, -26, 14, 22), col)
	draw_circle(Vector2(0, -34), 7.5, col)
	draw_line(Vector2(-3, -4), Vector2(-7 * facing_dir, 14), col, 4.0)
	draw_line(Vector2(3, -4), Vector2(7 * facing_dir, 14), col, 4.0)
	var gun_end := Vector2.RIGHT.rotated(aim_angle) * 20.0
	draw_line(Vector2(0, -18), Vector2(0, -18) + gun_end, col, 4.5)
