extends Node2D
class_name LevelBuilder

class IndustrialBackdrop extends Node2D:
	var level_size: Vector2 = Vector2(1800, 760)
	func _draw() -> void:
		# Deep night industrial sky/wall
		draw_rect(Rect2(-200, -200, level_size.x + 400, level_size.y + 400), Color(0.035, 0.045, 0.075))

		# Background steel pillars & cross girders
		var x := 0.0
		while x < level_size.x:
			draw_rect(Rect2(x, 0, 26, level_size.y), Color(0.06, 0.075, 0.115))
			draw_line(Vector2(x + 13, 0), Vector2(x + 13, level_size.y), Color(0.085, 0.11, 0.16), 2.0)
			# Horizontal overhead pipes
			draw_rect(Rect2(x, 82, 220, 12), Color(0.07, 0.09, 0.13))
			draw_rect(Rect2(x, 108, 220, 7), Color(0.055, 0.07, 0.105))
			# Neon background vertical strips (cyan & purple)
			var neon_col := Color(0.0, 0.78, 1.0, 0.55) if int(x / 240) % 2 == 0 else Color(0.68, 0.15, 1.0, 0.55)
			draw_line(Vector2(x + 4, 150), Vector2(x + 4, 340), neon_col, 3.0)
			x += 240.0

		# Distant industrial catwalk silhouette
		draw_rect(Rect2(0, 280, level_size.x, 8), Color(0.05, 0.065, 0.1))

class SolidVisual extends Node2D:
	var rect: Rect2
	var solid_type: String = "crate"
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, rect.size)
		match solid_type:
			"crate":
				draw_rect(r, Color(0.14, 0.17, 0.22))
				draw_rect(r, Color(0.26, 0.33, 0.42), false, 2.0)
				draw_line(Vector2(4, 4), r.size - Vector2(4, 4), Color(0.2, 0.25, 0.32), 2.0)
				draw_line(Vector2(r.size.x - 4, 4), Vector2(4, r.size.y - 4), Color(0.2, 0.25, 0.32), 2.0)
				draw_rect(Rect2(6, 6, r.size.x - 12, 4), Color(0.0, 0.85, 1.0, 0.65))
			"barrier":
				draw_rect(r, Color(0.16, 0.19, 0.25))
				draw_rect(r, Color(0.35, 0.42, 0.52), false, 2.0)
				# Hazard warning stripes at top
				var sx := 4.0
				while sx < r.size.x - 6.0:
					draw_rect(Rect2(sx, 4, 6, 8), Color(0.95, 0.65, 0.1))
					sx += 12.0
			"platform":
				draw_rect(r, Color(0.12, 0.15, 0.21))
				draw_line(Vector2(0, 2), Vector2(r.size.x, 2), Color(0.0, 0.85, 1.0, 0.8), 2.5)
				draw_rect(r, Color(0.25, 0.32, 0.42), false, 1.5)
			"floor":
				draw_rect(r, Color(0.08, 0.10, 0.14))
				draw_line(Vector2(0, 1), Vector2(r.size.x, 1), Color(0.0, 0.72, 0.92, 0.75), 3.0)
				var gx := 0.0
				while gx < r.size.x:
					draw_line(Vector2(gx, 0), Vector2(gx, 24), Color(0.15, 0.2, 0.28), 1.5)
					gx += 64.0
			_:
				draw_rect(r, Color(0.07, 0.09, 0.13))

class LightFixtureVisual extends Node2D:
	var light_color: Color = Color.CYAN
	func _draw() -> void:
		draw_rect(Rect2(-24, -6, 48, 8), Color(0.15, 0.18, 0.24))
		draw_rect(Rect2(-20, 0, 40, 4), light_color * 1.4)

static func build_level(parent: Node2D, data: Dictionary) -> Dictionary:
	var size: Vector2 = data["size"]

	# 1. WorldEnvironment with Glow/Bloom
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.glow_enabled = true
	env.glow_intensity = 1.15
	env.glow_strength = 1.0
	env.glow_bloom = 0.32
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.glow_hdr_threshold = 0.75
	world_env.environment = env
	parent.add_child(world_env)

	# 2. CanvasModulate for Dark Cinematic Atmosphere
	var mod := CanvasModulate.new()
	mod.color = Color(0.18, 0.21, 0.30, 1.0)
	parent.add_child(mod)

	# 3. Industrial Backdrop
	var bg := IndustrialBackdrop.new()
	bg.level_size = size
	bg.z_index = -10
	parent.add_child(bg)

	# 4. Solids + LightOccluder2D
	for s in data["solids"]:
		var r: Rect2 = s["rect"]
		var stype: String = s["type"]
		var body := StaticBody2D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = r.position

		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = r.size
		col.shape = shape
		col.position = r.size * 0.5
		body.add_child(col)

		var vis := SolidVisual.new()
		vis.rect = r
		vis.solid_type = stype
		body.add_child(vis)

		# Dynamic shadow casting occluder on crates, barriers, platforms, and walls
		if stype in ["crate", "barrier", "platform", "wall"]:
			var occ := LightOccluder2D.new()
			var poly := OccluderPolygon2D.new()
			poly.cull_mode = OccluderPolygon2D.CULL_DISABLED
			poly.polygon = PackedVector2Array([
				Vector2(0, 0),
				Vector2(r.size.x, 0),
				Vector2(r.size.x, r.size.y),
				Vector2(0, r.size.y)
			])
			occ.occluder = poly
			body.add_child(occ)

		parent.add_child(body)

	# 5. Overhead Neon PointLight2D with Real-Time Shadows
	var tex: GradientTexture2D = ProceduralAudio.create_radial_texture(256)
	for l in data["lights"]:
		var lpos: Vector2 = l["pos"]
		var lcol: Color = l["color"]
		var pt := PointLight2D.new()
		pt.position = lpos
		pt.texture = tex
		pt.color = lcol
		pt.energy = l["energy"]
		pt.texture_scale = l["scale"]
		pt.shadow_enabled = true
		pt.shadow_filter = PointLight2D.SHADOW_FILTER_PCF5
		parent.add_child(pt)

		var fix := LightFixtureVisual.new()
		fix.position = lpos
		fix.light_color = lcol
		parent.add_child(fix)

	# 6. Dynamic Metallic Floor Reflections
	var floor_y: float = 640.0
	for s in data["solids"]:
		if s["type"] == "floor":
			floor_y = s["rect"].position.y
			break

	var reflections := FloorReflections.new()
	reflections.floor_y = floor_y
	reflections.level_width = size.x
	reflections.static_lights = data["lights"]
	parent.add_child(reflections)

	return {"world_env": world_env, "reflections": reflections}
