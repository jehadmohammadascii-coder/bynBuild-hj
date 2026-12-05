extends CharacterBody2D
class_name Enemy

signal enemy_died(enemy: Enemy)

enum State { PATROL, COMBAT, SEARCH }

@export var max_hp: int = 75
@export var is_heavy: bool = false
@export var patrol_range: float = 110.0

var hp: int = 75
var state: State = State.PATROL
var _spawn_pos: Vector2 = Vector2.ZERO
var _patrol_dir: float = 1.0
var _aim_angle: float = 0.0
var _last_known_pos: Vector2 = Vector2.ZERO
var _search_timer: float = 0.0
var _fire_timer: float = 0.0
var _burst_count: int = 0
var _burst_cooldown: float = 0.0
var _hit_flash: float = 0.0

var _rig: CharacterRig
var _ray: RayCast2D
var _laser: Line2D
var _player: Node2D = null

const GRAVITY := 1350.0
const SIGHT_RANGE := 660.0
const BulletScript = preload("res://scripts/Bullet.gd")
const ShellScript = preload("res://scripts/BulletShell.gd")

func _ready() -> void:
	collision_layer = 4 # Layer 3: Enemy
	collision_mask = 1  # World
	_spawn_pos = global_position
	hp = max_hp

	var col := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 11.0 if is_heavy else 10.0
	shape.height = 44.0 if is_heavy else 42.0
	col.position = Vector2(0, -7)
	col.shape = shape
	add_child(col)

	_rig = CharacterRig.new()
	_rig.is_heavy = is_heavy
	_rig.accent_color = Color(1.0, 0.45, 0.05) if is_heavy else Color(1.0, 0.14, 0.25)
	_rig.armor_color = Color(0.22, 0.15, 0.18) if is_heavy else Color(0.18, 0.13, 0.17)
	add_child(_rig)

	_ray = RayCast2D.new()
	_ray.position = Vector2(0, -18)
	_ray.collision_mask = 1 | 2 # World + Player
	_ray.exclude_parent = true
	add_child(_ray)

	_laser = Line2D.new()
	_laser.width = 1.6
	_laser.default_color = Color(1.0, 0.15, 0.2, 0.42)
	add_child(_laser)

func take_damage(amount: int, hit_dir: Vector2 = Vector2.ZERO) -> void:
	hp -= amount
	_hit_flash = 0.12
	if state == State.PATROL:
		# Turn toward incoming fire and search
		_aim_angle = (-hit_dir).angle() if hit_dir.length_squared() > 0.01 else _aim_angle
		state = State.SEARCH
		_search_timer = 4.5
		if _player != null and is_instance_valid(_player):
			_last_known_pos = _player.global_position
	if hp <= 0:
		enemy_died.emit(self)
		queue_free()

func _physics_process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node2D

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if _hit_flash > 0.0:
		_hit_flash -= delta
		_rig.modulate = Color(2.0, 0.7, 0.7)
	else:
		_rig.modulate = Color.WHITE

	var can_see_player := _check_line_of_sight()

	match state:
		State.PATROL:
			_process_patrol(delta, can_see_player)
		State.COMBAT:
			_process_combat(delta, can_see_player)
		State.SEARCH:
			_process_search(delta, can_see_player)

	move_and_slide()
	_update_laser()

	_rig.aim_angle = _aim_angle
	_rig.move_speed_ratio = velocity.x / 180.0
	_rig.is_grounded = is_on_floor()

func _check_line_of_sight() -> bool:
	if _player == null or not is_instance_valid(_player) or _player.get("is_dead"):
		return false
	var eye := global_position + Vector2(0, -18)
	var target := _player.global_position + Vector2(0, -16)
	var to_player := target - eye
	var dist := to_player.length()
	if dist > SIGHT_RANGE:
		return false

	_ray.target_position = to_player
	_ray.force_raycast_update()
	if _ray.is_colliding():
		return _ray.get_collider() == _player
	return false

func _process_patrol(delta: float, can_see: bool) -> void:
	if can_see:
		state = State.COMBAT
		_last_known_pos = _player.global_position
		_fire_timer = 0.25
		return

	var move_speed := 75.0
	velocity.x = _patrol_dir * move_speed
	if absf(global_position.x - _spawn_pos.x) > patrol_range:
		_patrol_dir *= -1.0
	_aim_angle = lerp_angle(_aim_angle, 0.0 if _patrol_dir > 0.0 else PI, delta * 6.0)

func _process_combat(delta: float, can_see: bool) -> void:
	if not can_see:
		# Cover broke line of sight -> stop firing and search cautiously
		state = State.SEARCH
		_search_timer = 4.5
		return

	_last_known_pos = _player.global_position
	var eye := global_position + Vector2(0, -18)
	var target := _player.global_position + Vector2(0, -16)
	var desired_angle := (target - eye).angle()
	_aim_angle = lerp_angle(_aim_angle, desired_angle, delta * 10.0)

	var dist := eye.distance_to(target)
	if dist > 260.0:
		velocity.x = signf(target.x - eye.x) * (85.0 if is_heavy else 120.0)
	elif dist < 130.0:
		velocity.x = -signf(target.x - eye.x) * 80.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)

	if _burst_cooldown > 0.0:
		_burst_cooldown -= delta
		return

	_fire_timer -= delta
	if _fire_timer <= 0.0:
		_fire()
		_burst_count += 1
		var max_burst := 4 if is_heavy else 3
		if _burst_count >= max_burst:
			_burst_count = 0
			_burst_cooldown = 0.75 if is_heavy else 0.95
		else:
			_fire_timer = 0.16 if is_heavy else 0.19

func _process_search(delta: float, can_see: bool) -> void:
	if can_see:
		state = State.COMBAT
		_fire_timer = 0.2
		return

	_search_timer -= delta
	var dx := _last_known_pos.x - global_position.x
	if absf(dx) > 28.0:
		velocity.x = signf(dx) * 95.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)

	# Sweep laser sight cautiously while searching
	var base_dir := 0.0 if dx >= 0.0 else PI
	var sweep := sin(_search_timer * 3.5) * 0.42
	_aim_angle = lerp_angle(_aim_angle, base_dir + sweep, delta * 6.0)

	if _search_timer <= 0.0:
		state = State.PATROL

func _update_laser() -> void:
	var dir := Vector2.RIGHT.rotated(_aim_angle)
	_ray.target_position = dir * SIGHT_RANGE
	_ray.force_raycast_update()
	var end_local := dir * SIGHT_RANGE
	if _ray.is_colliding():
		end_local = _ray.get_collision_point() - (global_position + Vector2(0, -18))

	_laser.points = PackedVector2Array([Vector2(0, -18) + dir * 24.0, Vector2(0, -18) + end_local])
	if state == State.COMBAT:
		_laser.default_color = Color(1.0, 0.12, 0.18, 0.75)
		_laser.width = 2.0
	elif state == State.SEARCH:
		_laser.default_color = Color(1.0, 0.55, 0.1, 0.48)
		_laser.width = 1.6
	else:
		_laser.default_color = Color(1.0, 0.15, 0.25, 0.26)
		_laser.width = 1.3

func _fire() -> void:
	var parent := get_tree().current_scene
	if parent == null:
		return
	_rig.trigger_muzzle_flash(5.5)
	AudioFX.play_gunshot(false)

	var bullet := Area2D.new()
	bullet.set_script(BulletScript)
	bullet.global_position = _rig.get_muzzle_global_position()
	var spread := randf_range(-0.07, 0.07)
	var dir := Vector2.RIGHT.rotated(_aim_angle + spread)
	bullet.velocity = dir * 760.0
	bullet.damage = 16 if is_heavy else 11
	bullet.is_player_bullet = false
	bullet.shooter = self
	parent.add_child(bullet)

	var shell := RigidBody2D.new()
	shell.set_script(ShellScript)
	shell.global_position = _rig.get_ejection_global_position()
	var facing := 1.0 if cos(_aim_angle) >= 0.0 else -1.0
	shell.linear_velocity = Vector2(-facing * randf_range(50.0, 95.0), randf_range(-160.0, -100.0))
	shell.angular_velocity = randf_range(-12.0, 12.0)
	parent.add_child(shell)
