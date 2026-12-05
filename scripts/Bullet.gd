extends Area2D

var velocity: Vector2 = Vector2.ZERO
var damage: int = 24
var is_player_bullet: bool = true
var shooter: Node = null
var _life: float = 1.8
var _trail: Line2D
var _light: PointLight2D
var _trail_points: PackedVector2Array = PackedVector2Array()

static var _light_tex: GradientTexture2D = null
static var _spark_tex: ImageTexture = null

func _ready() -> void:
	collision_layer = 8 # Layer 4: Bullets
	add_to_group("reflective_bullets")
	collision_mask = 1 | (4 if is_player_bullet else 2) # World + Enemy or Player

	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 4.0
	col.shape = shape
	add_child(col)

	if _light_tex == null:
		_light_tex = ProceduralAudio.create_radial_texture(96)
	if _spark_tex == null:
		var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_spark_tex = ImageTexture.create_from_image(img)

	_light = PointLight2D.new()
	_light.texture = _light_tex
	_light.color = Color(1.0, 0.72, 0.18) if is_player_bullet else Color(1.0, 0.22, 0.28)
	_light.energy = 1.65
	_light.texture_scale = 1.1
	_light.shadow_enabled = false
	add_child(_light)

	_trail = Line2D.new()
	_trail.top_level = true
	_trail.width = 3.2
	_trail.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_trail.end_cap_mode = Line2D.LINE_CAP_ROUND
	var grad := Gradient.new()
	if is_player_bullet:
		grad.colors = PackedColorArray([Color(1.0, 0.55, 0.1, 0.0), Color(1.0, 0.9, 0.45, 0.95)])
	else:
		grad.colors = PackedColorArray([Color(1.0, 0.1, 0.2, 0.0), Color(1.0, 0.45, 0.35, 0.95)])
	_trail.gradient = grad
	add_child(_trail)

	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return

	var prev_pos := global_position
	var next_pos := global_position + velocity * delta

	# Raycast check for fast bullets so they never tunnel through thin cover
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(prev_pos, next_pos, collision_mask)
	if shooter != null and is_instance_valid(shooter):
		query.exclude = [shooter.get_rid()]
	var hit := space.intersect_ray(query)
	if not hit.is_empty():
		global_position = hit.position
		_handle_hit(hit.collider, hit.normal)
		return

	global_position = next_pos
	_trail_points.append(global_position)
	if _trail_points.size() > 7:
		_trail_points.remove_at(0)
	_trail.points = _trail_points
	queue_redraw()

func _draw() -> void:
	var core_col := Color(1.0, 0.95, 0.7) if is_player_bullet else Color(1.0, 0.45, 0.45)
	var glow_col := Color(1.0, 0.65, 0.1, 0.8) if is_player_bullet else Color(1.0, 0.15, 0.2, 0.8)
	var dir := velocity.normalized()
	draw_line(-dir * 8.0, dir * 5.0, glow_col, 4.5, true)
	draw_line(-dir * 5.0, dir * 5.0, core_col, 2.2, true)

func _on_body_entered(body: Node) -> void:
	if body == shooter:
		return
	_handle_hit(body, -velocity.normalized())

func _handle_hit(body: Node, normal: Vector2) -> void:
	var is_character := body.has_method("take_damage")
	if is_character:
		body.take_damage(damage, velocity.normalized())
	_spawn_sparks(global_position, normal, not is_character)
	AudioFX.play_hit(not is_character)
	queue_free()

func _spawn_sparks(pos: Vector2, normal: Vector2, metallic: bool) -> void:
	var parent := get_tree().current_scene
	if parent == null:
		return
	var particles := GPUParticles2D.new()
	particles.global_position = pos
	var ultra: bool = AudioFX.ultra_visuals
	particles.amount = (22 if ultra else 7) if metallic else (12 if ultra else 5)
	particles.lifetime = 0.32
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.texture = _spark_tex

	var mat := ParticleProcessMaterial.new()
	var n := normal.normalized() if normal.length_squared() > 0.01 else Vector2.UP
	mat.direction = Vector3(n.x, n.y, 0.0)
	mat.spread = 58.0
	mat.initial_velocity_min = 90.0
	mat.initial_velocity_max = 260.0
	mat.gravity = Vector3(0.0, 520.0, 0.0)
	mat.scale_min = 0.7
	mat.scale_max = 1.4
	if metallic:
		mat.color = Color(1.0, 0.78, 0.25, 1.0)
	else:
		mat.color = Color(1.0, 0.28, 0.22, 1.0)
	particles.process_material = mat
	parent.add_child(particles)
	particles.emitting = true

	if AudioFX.ultra_visuals:
		var smoke := GPUParticles2D.new()
		smoke.global_position = pos
		smoke.amount = 6
		smoke.lifetime = 0.55
		smoke.one_shot = true
		smoke.explosiveness = 0.85
		smoke.texture = _spark_tex
		var smat := ParticleProcessMaterial.new()
		smat.direction = Vector3(n.x, n.y - 0.5, 0.0)
		smat.spread = 45.0
		smat.initial_velocity_min = 25.0
		smat.initial_velocity_max = 75.0
		smat.gravity = Vector3(0.0, -40.0, 0.0)
		smat.scale_min = 2.0
		smat.scale_max = 4.5
		smat.color = Color(0.55, 0.62, 0.72, 0.35)
		smoke.process_material = smat
		parent.add_child(smoke)
		smoke.emitting = true
		parent.get_tree().create_timer(0.7).timeout.connect(func():
			if is_instance_valid(smoke):
				smoke.queue_free()
		)

	var timer := parent.get_tree().create_timer(0.5)
	timer.timeout.connect(func():
		if is_instance_valid(particles):
			particles.queue_free()
	)
