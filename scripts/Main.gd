extends Node2D

const PlayerScript = preload("res://scripts/Player.gd")
const EnemyScript = preload("res://scripts/Enemy.gd")
const PickupScript = preload("res://scripts/AmmoPickup.gd")

var current_level_idx: int = 0
var _world_container: Node2D
var _player: Player
var _camera: Camera2D
var _hud: TouchHUD
var _post_process: PostProcessLayer
var _world_env: WorldEnvironment
var _reflections: FloorReflections
var _enemies_remaining: int = 0
var _shake_trauma: float = 0.0
var _level_name: String = ""

func _ready() -> void:
	_post_process = PostProcessLayer.new()
	add_child(_post_process)

	_hud = TouchHUD.new()
	_hud.next_level_requested.connect(_on_next_level)
	_hud.retry_requested.connect(_on_retry)
	_hud.ultra_visuals_toggled.connect(_apply_ultra_visuals)
	add_child(_hud)

	_load_level(0)

func _load_level(idx: int) -> void:
	current_level_idx = idx
	_hud.hide_overlay()

	if _world_container != null and is_instance_valid(_world_container):
		_world_container.queue_free()

	_world_container = Node2D.new()
	add_child(_world_container)

	var data := LevelData.get_level(idx)
	_level_name = data["name"]
	var built := LevelBuilder.build_level(_world_container, data)
	_world_env = built["world_env"]
	_reflections = built["reflections"]
	_apply_ultra_visuals(AudioFX.ultra_visuals)

	# Spawn Player
	_player = CharacterBody2D.new()
	_player.set_script(PlayerScript)
	_player.global_position = data["player_spawn"]
	_player.shake_requested.connect(func(amt: float): _shake_trauma = minf(1.0, _shake_trauma + amt))
	_player.died.connect(_on_player_died)
	_world_container.add_child(_player)

	# Camera2D with smooth follow & limits
	_camera = Camera2D.new()
	_camera.position_smoothing_enabled = true
	_camera.position_smoothing_speed = 7.5
	var lsize: Vector2 = data["size"]
	_camera.limit_left = 0
	_camera.limit_top = 0
	_camera.limit_right = int(lsize.x)
	_camera.limit_bottom = int(lsize.y)
	_player.add_child(_camera)
	_camera.make_current()

	_hud.bind_player(_player)

	# Spawn Enemies
	var enemy_list: Array = data["enemies"]
	_enemies_remaining = enemy_list.size()
	for e_info in enemy_list:
		var enemy := CharacterBody2D.new()
		enemy.set_script(EnemyScript)
		enemy.global_position = e_info["pos"]
		enemy.is_heavy = e_info["heavy"]
		enemy.max_hp = 135 if e_info["heavy"] else 75
		enemy.patrol_range = e_info["patrol"]
		enemy.enemy_died.connect(_on_enemy_died)
		_world_container.add_child(enemy)

	# Spawn Tactical Ammo Pickups
	for p_info in data["pickups"]:
		var pickup := Area2D.new()
		pickup.set_script(PickupScript)
		pickup.global_position = p_info["pos"]
		pickup.ammo_amount = p_info["ammo"]
		_world_container.add_child(pickup)

	_hud.set_sector_info(_level_name, _enemies_remaining)

func _apply_ultra_visuals(enabled: bool) -> void:
	if _post_process != null and is_instance_valid(_post_process):
		_post_process.set_ultra_mode(enabled)
	if _world_env != null and is_instance_valid(_world_env) and _world_env.environment != null:
		_world_env.environment.glow_enabled = enabled
	if _reflections != null and is_instance_valid(_reflections):
		_reflections.set_ultra_mode(enabled)

func _process(delta: float) -> void:
	if _camera != null and is_instance_valid(_camera):
		if _shake_trauma > 0.0:
			_shake_trauma = maxf(0.0, _shake_trauma - delta * 2.2)
			var mag := _shake_trauma * _shake_trauma * 16.0
			_camera.offset = Vector2(randf_range(-mag, mag), randf_range(-mag, mag))
		else:
			_camera.offset = Vector2.ZERO

func _on_enemy_died(_enemy: Enemy) -> void:
	_enemies_remaining = maxi(0, _enemies_remaining - 1)
	_hud.set_sector_info(_level_name, _enemies_remaining)
	if _enemies_remaining == 0:
		if current_level_idx < 4:
			_hud.show_overlay("SECTOR CLEARED", "All hostiles neutralized. Proceed to next sector.", "NEXT SECTOR", true)
		else:
			_hud.show_overlay("MISSION ACCOMPLISHED", "All 5 industrial sectors secured!", "PLAY AGAIN", true)

func _on_player_died() -> void:
	_hud.show_overlay("MIA // OPERATOR DOWN", "Use crates for cover and Dash to dodge fire.", "RETRY SECTOR", false)

func _on_next_level() -> void:
	if current_level_idx < 4:
		_load_level(current_level_idx + 1)
	else:
		_load_level(0)

func _on_retry() -> void:
	_load_level(current_level_idx)
