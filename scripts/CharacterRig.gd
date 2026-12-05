extends Node2D
class_name CharacterRig

@export var accent_color: Color = Color(0.0, 0.9, 1.0)
@export var armor_color: Color = Color(0.14, 0.18, 0.25)
@export var is_heavy: bool = false

var aim_angle: float = 0.0
var move_speed_ratio: float = 0.0
var is_grounded: bool = true
var is_dashing: bool = false
var recoil_offset: float = 0.0
var muzzle_flash_timer: float = 0.0

var _walk_phase: float = 0.0
var _muzzle_light: PointLight2D
var _muzzle_world_pos: Vector2 = Vector2.ZERO

static var _flash_tex: GradientTexture2D = null

func _ready() -> void:
	if _flash_tex == null:
		_flash_tex = ProceduralAudio.create_radial_texture(128)
	_muzzle_light = PointLight2D.new()
	_muzzle_light.texture = _flash_tex
	_muzzle_light.color = Color(1.0, 0.75, 0.25)
	_muzzle_light.energy = 0.0
	_muzzle_light.texture_scale = 2.2
	_muzzle_light.shadow_enabled = true
	add_child(_muzzle_light)

func trigger_muzzle_flash(recoil_kick: float = 7.0) -> void:
	recoil_offset = recoil_kick
	muzzle_flash_timer = 0.055
	_muzzle_light.energy = 2.6

func get_muzzle_global_position() -> Vector2:
	var dir := Vector2.RIGHT.rotated(aim_angle)
	var shoulder := global_position + Vector2(0, -18)
	return shoulder + dir * (28.0 - recoil_offset)

func get_ejection_global_position() -> Vector2:
	var dir := Vector2.RIGHT.rotated(aim_angle)
	var shoulder := global_position + Vector2(0, -18)
	return shoulder + dir * (10.0 - recoil_offset)

func _process(delta: float) -> void:
	recoil_offset = lerpf(recoil_offset, 0.0, clampf(delta * 22.0, 0.0, 1.0))
	if muzzle_flash_timer > 0.0:
		muzzle_flash_timer -= delta
		if muzzle_flash_timer <= 0.0:
			_muzzle_light.energy = 0.0
	else:
		_muzzle_light.energy = 0.0

	if absf(move_speed_ratio) > 0.05 and is_grounded:
		_walk_phase += delta * (8.5 + absf(move_speed_ratio) * 6.5)
	else:
		_walk_phase = lerpf(_walk_phase, 0.0, clampf(delta * 10.0, 0.0, 1.0))

	var dir := Vector2.RIGHT.rotated(aim_angle)
	_muzzle_light.position = Vector2(0, -18) + dir * (28.0 - recoil_offset)
	queue_redraw()

func _draw() -> void:
	var facing := 1.0 if cos(aim_angle) >= 0.0 else -1.0
	var lean := facing * (0.22 if is_dashing else move_speed_ratio * 0.08)
	var body_scale := 1.15 if is_heavy else 1.0

	# Legs (articulated 2-segment procedural animation)
	var stride := sin(_walk_phase) * 9.0 * clampf(absf(move_speed_ratio), 0.0, 1.0)
	var lift_l := maxf(0.0, -cos(_walk_phase)) * 5.0 * clampf(absf(move_speed_ratio), 0.0, 1.0)
	var lift_r := maxf(0.0, cos(_walk_phase)) * 5.0 * clampf(absf(move_speed_ratio), 0.0, 1.0)

	if not is_grounded:
		stride = 5.0 * facing
		lift_l = 4.0
		lift_r = 2.0

	var hip := Vector2(0, -5)
	var foot_l := Vector2(-4 * facing - stride, 14 - lift_l)
	var foot_r := Vector2(4 * facing + stride, 14 - lift_r)
	var leg_col := armor_color.darkened(0.25)

	draw_line(hip + Vector2(-2, 0), foot_l, leg_col, 4.5 * body_scale, true)
	draw_line(hip + Vector2(2, 0), foot_r, leg_col.lightened(0.1), 4.5 * body_scale, true)

	# Torso (Tactical Armor Vest)
	var torso_top := Vector2(lean * 18.0, -25 * body_scale)
	var torso_rect := Rect2(torso_top.x - 7 * body_scale, torso_top.y, 14 * body_scale, 21 * body_scale)
	draw_rect(torso_rect, armor_color)
	draw_rect(torso_rect, armor_color.lightened(0.2), false, 1.5)
	# Neon chest core / tactical strap
	draw_line(Vector2(torso_rect.position.x + 2, torso_rect.position.y + 5),
			  Vector2(torso_rect.end.x - 2, torso_rect.position.y + 5), accent_color, 2.0)

	# Head & Helmet
	var head_pos := torso_top + Vector2(lean * 6.0, -8 * body_scale)
	draw_circle(head_pos, 7.5 * body_scale, armor_color.lightened(0.08))
	draw_arc(head_pos, 7.5 * body_scale, 0.0, TAU, 16, armor_color.lightened(0.28), 1.3)
	# Glowing Cyber Visor
	var visor_x := head_pos.x + (2.0 * facing)
	draw_rect(Rect2(visor_x - 3.5, head_pos.y - 2.5, 7.0, 3.2), accent_color)

	# 360-degree Weapon & Arms Pivot
	var shoulder := torso_top + Vector2(0, 7 * body_scale)
	var dir := Vector2.RIGHT.rotated(aim_angle)
	var perp := Vector2(-dir.y, dir.x) * facing

	var recoil_vec := -dir * recoil_offset
	var gun_start := shoulder + dir * 4.0 + recoil_vec
	var gun_end := shoulder + dir * 26.0 + recoil_vec

	# Back arm holding barrel
	var hand_front := gun_start + dir * 13.0 + perp * 2.0
	draw_line(shoulder + dir * 2.0, hand_front, armor_color.lightened(0.15), 3.6, true)

	# Weapon body
	draw_line(gun_start, gun_end, Color(0.22, 0.25, 0.31), 5.0, true)
	draw_line(gun_start + dir * 4.0, gun_end - dir * 3.0, Color(0.4, 0.45, 0.52), 2.5, true)
	# Glowing neon barrel/mag strip
	draw_line(gun_start + dir * 7.0, gun_start + dir * 14.0, accent_color, 1.8, true)

	# Muzzle flash polygon
	if muzzle_flash_timer > 0.0:
		var tip := gun_end + dir * 2.0
		var flash_pts := PackedVector2Array([
			tip,
			tip + dir * 18.0 + perp * 4.0,
			tip + dir * 10.0,
			tip + dir * 22.0,
			tip + dir * 10.0,
			tip + dir * 18.0 - perp * 4.0
		])
		draw_colored_polygon(flash_pts, Color(1.0, 0.85, 0.35, 0.95))
