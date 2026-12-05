extends CharacterBody2D
class_name Player

signal health_changed(hp: int, max_hp: int)
signal ammo_changed(mag: int, reserve: int, is_reloading: bool)
signal dash_cooldown_changed(ready_ratio: float)
signal shake_requested(amount: float)
signal died

const SPEED := 315.0
const ACCEL := 2600.0
const FRICTION := 2300.0
const AIR_ACCEL := 1800.0
const JUMP_VELOCITY := -550.0
const GRAVITY := 1350.0

const DASH_SPEED := 860.0
const DASH_DURATION := 0.17
const DASH_COOLDOWN := 0.75

const MAG_SIZE := 30
const FIRE_INTERVAL := 0.105
const RELOAD_DURATION := 1.25

var max_hp: int = 100
var hp: int = 100
var mag_ammo: int = 30
var reserve_ammo: int = 90
var is_reloading: bool = false
var is_invulnerable: bool = false
var is_dead: bool = false

# Touch & Keyboard inputs
var touch_move_x: float = 0.0
var touch_aim_vec: Vector2 = Vector2.ZERO
var touch_firing: bool = false

var _aim_angle: float = 0.0
var _coyote_timer: float = 0.0
var _jump_buffer: float = 0.0
var _dash_timer: float = 0.0
var _dash_cd_timer: float = 0.0
var _dash_dir: float = 1.0
var _ghost_timer: float = 0.0
var _fire_timer: float = 0.0
var _reload_timer: float = 0.0
var _hit_flash: float = 0.0

var _rig: CharacterRig
var _visor_light: PointLight2D

const BulletScript = preload("res://scripts/Bullet.gd")
const ShellScript = preload("res://scripts/BulletShell.gd")
const GhostScript = preload("res://scripts/GhostTrail.gd")

func _ready() -> void:
	collision_layer = 2 # Layer 2: Player
	collision_mask = 1  # Collide with World
	add_to_group("player")

	var col := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 10.0
	shape.height = 42.0
	col.position = Vector2(0, -7)
	col.shape = shape
	add_child(col)

	_rig = CharacterRig.new()
	_rig.accent_color = Color(0.0, 0.92, 1.0)
	_rig.armor_color = Color(0.12, 0.17, 0.24)
	add_child(_rig)

	_visor_light = PointLight2D.new()
	_visor_light.texture = ProceduralAudio.create_radial_texture(256)
	_visor_light.color = Color(0.35, 0.85, 1.0)
	_visor_light.energy = 1.35
	_visor_light.texture_scale = 3.2
	_visor_light.shadow_enabled = true
	_visor_light.shadow_filter = PointLight2D.SHADOW_FILTER_PCF5
	_visor_light.position = Vector2(0, -20)
	add_child(_visor_light)

	health_changed.emit(hp, max_hp)
	ammo_changed.emit(mag_ammo, reserve_ammo, is_reloading)
	dash_cooldown_changed.emit(1.0)

func request_jump() -> void:
	_jump_buffer = 0.13

func request_dash() -> void:
	if _dash_cd_timer <= 0.0 and _dash_timer <= 0.0 and not is_dead:
		_start_dash()

func request_reload() -> void:
	if is_reloading or is_dead:
		return
	if mag_ammo >= MAG_SIZE or reserve_ammo <= 0:
		return
	is_reloading = true
	_reload_timer = RELOAD_DURATION
	AudioFX.play_reload()
	ammo_changed.emit(mag_ammo, reserve_ammo, is_reloading)

func add_ammo(amount: int) -> void:
	reserve_ammo += amount
	ammo_changed.emit(mag_ammo, reserve_ammo, is_reloading)

func heal(amount: int) -> void:
	hp = mini(max_hp, hp + amount)
	health_changed.emit(hp, max_hp)

func take_damage(amount: int, _knock_dir: Vector2 = Vector2.ZERO) -> void:
	if is_invulnerable or is_dead:
		return
	hp = maxi(0, hp - amount)
	_hit_flash = 0.15
	shake_requested.emit(0.45)
	health_changed.emit(hp, max_hp)
	if hp <= 0:
		is_dead = true
		died.emit()

func _start_dash() -> void:
	var move_x := _get_move_x()
	_dash_dir = signf(move_x) if absf(move_x) > 0.1 else (1.0 if cos(_aim_angle) >= 0.0 else -1.0)
	_dash_timer = DASH_DURATION
	_dash_cd_timer = DASH_COOLDOWN
	is_invulnerable = true
	_ghost_timer = 0.0
	AudioFX.play_dash()
	shake_requested.emit(0.15)

func _get_move_x() -> float:
	var kb := Input.get_axis("ui_left", "ui_right")
	if Input.is_key_pressed(KEY_A):
		kb -= 1.0
	if Input.is_key_pressed(KEY_D):
		kb += 1.0
	kb = clampf(kb, -1.0, 1.0)
	if absf(touch_move_x) > 0.08:
		return touch_move_x
	return kb

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	# Timers
	if _fire_timer > 0.0:
		_fire_timer -= delta
	if _dash_cd_timer > 0.0:
		_dash_cd_timer = maxf(0.0, _dash_cd_timer - delta)
		dash_cooldown_changed.emit(1.0 - (_dash_cd_timer / DASH_COOLDOWN))
	if _hit_flash > 0.0:
		_hit_flash -= delta
		_rig.modulate = Color(1.6, 0.5, 0.5)
	else:
		_rig.modulate = Color(0.55, 1.15, 1.35) if is_invulnerable else Color.WHITE

	# Reloading
	if is_reloading:
		_reload_timer -= delta
		if _reload_timer <= 0.0:
			var needed := MAG_SIZE - mag_ammo
			var take := mini(needed, reserve_ammo)
			mag_ammo += take
			reserve_ammo -= take
			is_reloading = false
			ammo_changed.emit(mag_ammo, reserve_ammo, is_reloading)

	# Keyboard jump / dash / reload
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_SPACE):
		if is_on_floor() or _coyote_timer > 0.0:
			_jump_buffer = 0.12
	if Input.is_key_pressed(KEY_SHIFT):
		request_dash()
	if Input.is_key_pressed(KEY_R):
		request_reload()

	# Gravity & Coyote
	if is_on_floor():
		_coyote_timer = 0.12
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
		if _dash_timer <= 0.0:
			velocity.y += GRAVITY * delta

	if _jump_buffer > 0.0:
		_jump_buffer -= delta
		if _coyote_timer > 0.0:
			velocity.y = JUMP_VELOCITY
			_coyote_timer = 0.0
			_jump_buffer = 0.0

	# Horizontal movement or Dash
	if _dash_timer > 0.0:
		_dash_timer -= delta
		velocity.x = _dash_dir * DASH_SPEED
		velocity.y = 0.0
		_ghost_timer -= delta
		if _ghost_timer <= 0.0:
			_spawn_ghost()
			_ghost_timer = 0.035
		if _dash_timer <= 0.0:
			is_invulnerable = false
			velocity.x *= 0.45
	else:
		var move_x := _get_move_x()
		var target_vx := move_x * SPEED
		var accel := ACCEL if is_on_floor() else AIR_ACCEL
		if absf(move_x) > 0.05:
			velocity.x = move_toward(velocity.x, target_vx, accel * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

	move_and_slide()

	# Aiming (Touch stick or Mouse fallback for desktop)
	if touch_aim_vec.length() > 0.15:
		_aim_angle = touch_aim_vec.angle()
	elif not DisplayServer.is_touchscreen_available() and not touch_firing:
		# Desktop mouse aim when not using touch stick
		var mouse_pos := get_global_mouse_position()
		var shoulder := global_position + Vector2(0, -18)
		if mouse_pos.distance_to(shoulder) > 10.0:
			_aim_angle = (mouse_pos - shoulder).angle()

	# Firing
	var wants_fire := touch_firing or (not DisplayServer.is_touchscreen_available() and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and touch_aim_vec.length() <= 0.15)
	if wants_fire and _fire_timer <= 0.0 and not is_reloading:
		_fire()

	# Update procedural rig
	_rig.aim_angle = _aim_angle
	_rig.move_speed_ratio = velocity.x / SPEED
	_rig.is_grounded = is_on_floor()
	_rig.is_dashing = _dash_timer > 0.0

func _fire() -> void:
	if mag_ammo <= 0:
		_fire_timer = 0.25
		AudioFX.play_empty_click()
		request_reload()
		return

	mag_ammo -= 1
	_fire_timer = FIRE_INTERVAL
	ammo_changed.emit(mag_ammo, reserve_ammo, is_reloading)

	_rig.trigger_muzzle_flash(7.5)
	AudioFX.play_gunshot(true)
	shake_requested.emit(0.16)

	var parent := get_tree().current_scene
	if parent == null:
		return

	# Spawn glowing bullet
	var bullet := Area2D.new()
	bullet.set_script(BulletScript)
	bullet.global_position = _rig.get_muzzle_global_position()
	var spread := randf_range(-0.035, 0.035)
	var dir := Vector2.RIGHT.rotated(_aim_angle + spread)
	bullet.velocity = dir * 1080.0
	bullet.damage = 28
	bullet.is_player_bullet = true
	bullet.shooter = self
	parent.add_child(bullet)

	# Eject brass shell casing
	var shell := RigidBody2D.new()
	shell.set_script(ShellScript)
	shell.global_position = _rig.get_ejection_global_position()
	var facing := 1.0 if cos(_aim_angle) >= 0.0 else -1.0
	shell.linear_velocity = Vector2(-facing * randf_range(65.0, 125.0), randf_range(-190.0, -120.0)) + velocity * 0.2
	shell.angular_velocity = randf_range(-14.0, 14.0)
	parent.add_child(shell)

	if mag_ammo == 0 and reserve_ammo > 0:
		request_reload()

func _spawn_ghost() -> void:
	var parent := get_tree().current_scene
	if parent == null:
		return
	var ghost := Node2D.new()
	ghost.set_script(GhostScript)
	ghost.global_position = global_position
	ghost.facing_dir = 1.0 if cos(_aim_angle) >= 0.0 else -1.0
	ghost.aim_angle = _aim_angle
	parent.add_child(ghost)
