extends CanvasLayer
class_name TouchHUD

signal next_level_requested
signal retry_requested
signal ultra_visuals_toggled(enabled: bool)

var move_stick: VirtualJoystick
var aim_stick: VirtualJoystick

var _hp_bar: ProgressBar
var _hp_label: Label
var _ammo_label: Label
var _sector_label: Label
var _enemies_label: Label
var _dash_btn: Button
var _overlay: PanelContainer
var _overlay_title: Label
var _overlay_sub: Label
var _overlay_btn: Button
var _is_victory_all: bool = false

var _pause_btn: Button
var _ultra_hud_btn: Button
var _pause_panel: PanelContainer
var _ultra_menu_btn: Button

var _player: Player = null

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_top_left_hud()
	_build_top_right_hud()
	_build_bottom_left_controls()
	_build_bottom_right_controls()
	_build_overlay()
	_build_pause_menu()
	_sync_ultra_labels()

func bind_player(p: Player) -> void:
	_player = p
	p.health_changed.connect(_on_health_changed)
	p.ammo_changed.connect(_on_ammo_changed)
	p.dash_cooldown_changed.connect(_on_dash_cd_changed)
	_on_health_changed(p.hp, p.max_hp)
	_on_ammo_changed(p.mag_ammo, p.reserve_ammo, p.is_reloading)

func set_sector_info(sector_name: String, enemies_left: int) -> void:
	_sector_label.text = sector_name
	_enemies_label.text = "HOSTILES: %d" % enemies_left

func show_overlay(title_text: String, sub_text: String, btn_text: String, is_next: bool) -> void:
	_is_victory_all = is_next
	_overlay_title.text = title_text
	_overlay_sub.text = sub_text
	_overlay_btn.text = btn_text
	_overlay.visible = true

func hide_overlay() -> void:
	_overlay.visible = false

func _make_cyber_style(border_col: Color, bg_col: Color = Color(0.05, 0.08, 0.13, 0.78)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb

func _build_top_left_hud() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.position = Vector2(20, 18)
	panel.add_theme_stylebox_override("panel", _make_cyber_style(Color(0.0, 0.85, 1.0, 0.75)))
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	_sector_label = Label.new()
	_sector_label.text = "SECTOR 01 // LOADING BAY"
	_sector_label.add_theme_font_size_override("font_size", 14)
	_sector_label.add_theme_color_override("font_color", Color(0.0, 0.9, 1.0))
	vbox.add_child(_sector_label)

	var hp_row := HBoxContainer.new()
	hp_row.add_theme_constant_override("separation", 10)
	vbox.add_child(hp_row)

	_hp_bar = ProgressBar.new()
	_hp_bar.custom_minimum_size = Vector2(185, 18)
	_hp_bar.max_value = 100
	_hp_bar.value = 100
	_hp_bar.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.0, 0.9, 0.65)
	fill.set_corner_radius_all(4)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.12, 0.16, 0.22)
	bg.set_corner_radius_all(4)
	_hp_bar.add_theme_stylebox_override("fill", fill)
	_hp_bar.add_theme_stylebox_override("background", bg)
	hp_row.add_child(_hp_bar)

	_hp_label = Label.new()
	_hp_label.text = "100 HP"
	_hp_label.add_theme_font_size_override("font_size", 15)
	_hp_label.add_theme_color_override("font_color", Color.WHITE)
	hp_row.add_child(_hp_label)

	var stats_row := HBoxContainer.new()
	stats_row.add_theme_constant_override("separation", 18)
	vbox.add_child(stats_row)

	_ammo_label = Label.new()
	_ammo_label.text = "AMMO: 30 / 90"
	_ammo_label.add_theme_font_size_override("font_size", 18)
	_ammo_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
	stats_row.add_child(_ammo_label)

	_enemies_label = Label.new()
	_enemies_label.text = "HOSTILES: 2"
	_enemies_label.add_theme_font_size_override("font_size", 15)
	_enemies_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.35))
	stats_row.add_child(_enemies_label)

func _build_top_right_hud() -> void:
	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	hbox.offset_left = -290
	hbox.offset_top = 18
	hbox.offset_right = -20
	hbox.offset_bottom = 66
	hbox.alignment = BoxContainer.ALIGNMENT_END
	hbox.add_theme_constant_override("separation", 10)
	add_child(hbox)

	_ultra_hud_btn = _make_action_button("ULTRA VISUALS: ON", Color(0.72, 0.25, 1.0), Vector2(165, 42))
	_ultra_hud_btn.pressed.connect(_on_toggle_ultra)
	hbox.add_child(_ultra_hud_btn)

	_pause_btn = _make_action_button("PAUSE", Color(0.0, 0.85, 1.0), Vector2(88, 42))
	_pause_btn.pressed.connect(_toggle_pause)
	hbox.add_child(_pause_btn)

func _make_action_button(text_str: String, col: Color, btn_size: Vector2) -> Button:
	var btn := Button.new()
	btn.text = text_str
	btn.custom_minimum_size = btn_size
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_stylebox_override("normal", _make_cyber_style(col, Color(0.06, 0.1, 0.17, 0.72)))
	btn.add_theme_stylebox_override("pressed", _make_cyber_style(col, Color(col.r, col.g, col.b, 0.45)))
	btn.add_theme_stylebox_override("hover", _make_cyber_style(col, Color(0.1, 0.15, 0.24, 0.8)))
	return btn

func _build_bottom_left_controls() -> void:
	var container := Control.new()
	container.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	container.offset_left = 24
	container.offset_top = -185
	container.offset_right = 310
	container.offset_bottom = -20
	add_child(container)

	move_stick = VirtualJoystick.new()
	move_stick.is_aim_stick = false
	move_stick.accent_color = Color(0.0, 0.88, 1.0)
	move_stick.size = Vector2(148, 148)
	move_stick.position = Vector2(0, 12)
	move_stick.stick_changed.connect(func(v: Vector2, _f: bool):
		if _player != null and is_instance_valid(_player):
			_player.touch_move_x = v.x
	)
	container.add_child(move_stick)

	_dash_btn = _make_action_button("DASH", Color(0.0, 0.9, 1.0), Vector2(84, 58))
	_dash_btn.position = Vector2(168, 86)
	_dash_btn.button_down.connect(func():
		if _player != null and is_instance_valid(_player):
			_player.request_dash()
	)
	container.add_child(_dash_btn)

func _build_bottom_right_controls() -> void:
	var container := Control.new()
	container.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	container.offset_left = -330
	container.offset_top = -195
	container.offset_right = -24
	container.offset_bottom = -20
	add_child(container)

	aim_stick = VirtualJoystick.new()
	aim_stick.is_aim_stick = true
	aim_stick.accent_color = Color(1.0, 0.55, 0.15)
	aim_stick.size = Vector2(152, 152)
	aim_stick.position = Vector2(146, 16)
	aim_stick.stick_changed.connect(func(v: Vector2, firing: bool):
		if _player != null and is_instance_valid(_player):
			_player.touch_aim_vec = v
			_player.touch_firing = firing
	)
	container.add_child(aim_stick)

	var jump_btn := _make_action_button("JUMP", Color(0.2, 0.95, 0.6), Vector2(88, 58))
	jump_btn.position = Vector2(36, 98)
	jump_btn.button_down.connect(func():
		if _player != null and is_instance_valid(_player):
			_player.request_jump()
	)
	container.add_child(jump_btn)

	var reload_btn := _make_action_button("RELOAD", Color(1.0, 0.78, 0.2), Vector2(88, 52))
	reload_btn.position = Vector2(36, 30)
	reload_btn.button_down.connect(func():
		if _player != null and is_instance_valid(_player):
			_player.request_reload()
	)
	container.add_child(reload_btn)

func _build_overlay() -> void:
	_overlay = PanelContainer.new()
	_overlay.set_anchors_preset(Control.PRESET_CENTER)
	_overlay.custom_minimum_size = Vector2(420, 210)
	_overlay.offset_left = -210
	_overlay.offset_top = -105
	_overlay.offset_right = 210
	_overlay.offset_bottom = 105
	_overlay.add_theme_stylebox_override("panel", _make_cyber_style(Color(0.0, 0.9, 1.0), Color(0.04, 0.06, 0.11, 0.92)))
	_overlay.visible = false
	add_child(_overlay)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	_overlay.add_child(vbox)

	_overlay_title = Label.new()
	_overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_title.add_theme_font_size_override("font_size", 26)
	_overlay_title.add_theme_color_override("font_color", Color(0.0, 0.95, 1.0))
	vbox.add_child(_overlay_title)

	_overlay_sub = Label.new()
	_overlay_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_sub.add_theme_font_size_override("font_size", 16)
	_overlay_sub.add_theme_color_override("font_color", Color(0.85, 0.9, 0.96))
	vbox.add_child(_overlay_sub)

	_overlay_btn = _make_action_button("CONTINUE", Color(0.0, 0.9, 1.0), Vector2(200, 48))
	_overlay_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_overlay_btn.pressed.connect(func():
		if _is_victory_all:
			next_level_requested.emit()
		else:
			retry_requested.emit()
	)
	vbox.add_child(_overlay_btn)

func _build_pause_menu() -> void:
	_pause_panel = PanelContainer.new()
	_pause_panel.set_anchors_preset(Control.PRESET_CENTER)
	_pause_panel.custom_minimum_size = Vector2(420, 250)
	_pause_panel.offset_left = -210
	_pause_panel.offset_top = -125
	_pause_panel.offset_right = 210
	_pause_panel.offset_bottom = 125
	_pause_panel.add_theme_stylebox_override("panel", _make_cyber_style(Color(0.72, 0.25, 1.0), Color(0.04, 0.06, 0.11, 0.94)))
	_pause_panel.visible = false
	add_child(_pause_panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	_pause_panel.add_child(vbox)

	var title := Label.new()
	title.text = "TACTICAL PAUSE // SETTINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.0, 0.95, 1.0))
	vbox.add_child(title)

	_ultra_menu_btn = _make_action_button("ULTRA VISUALS: ON (CAS + GLOW)", Color(0.72, 0.25, 1.0), Vector2(310, 48))
	_ultra_menu_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_ultra_menu_btn.pressed.connect(_on_toggle_ultra)
	vbox.add_child(_ultra_menu_btn)

	var resume_btn := _make_action_button("RESUME MISSION", Color(0.0, 0.9, 1.0), Vector2(220, 44))
	resume_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	resume_btn.pressed.connect(_toggle_pause)
	vbox.add_child(resume_btn)

func _toggle_pause() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused
	_pause_panel.visible = paused

func _on_toggle_ultra() -> void:
	AudioFX.ultra_visuals = not AudioFX.ultra_visuals
	_sync_ultra_labels()
	ultra_visuals_toggled.emit(AudioFX.ultra_visuals)

func _sync_ultra_labels() -> void:
	if AudioFX.ultra_visuals:
		_ultra_hud_btn.text = "ULTRA VISUALS: ON"
		_ultra_menu_btn.text = "ULTRA VISUALS: ON (CAS + GLOW)"
	else:
		_ultra_hud_btn.text = "ULTRA VISUALS: OFF"
		_ultra_menu_btn.text = "PERFORMANCE MODE: 60-120 FPS"

func _on_health_changed(hp: int, max_hp: int) -> void:
	_hp_bar.max_value = max_hp
	_hp_bar.value = hp
	_hp_label.text = "%d HP" % hp
	var fill := _hp_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if fill:
		fill.bg_color = Color(1.0, 0.25, 0.25) if hp <= 30 else Color(0.0, 0.9, 0.65)

func _on_ammo_changed(mag: int, reserve: int, reloading: bool) -> void:
	if reloading:
		_ammo_label.text = "RELOADING..."
		_ammo_label.add_theme_color_override("font_color", Color(0.0, 0.9, 1.0))
	else:
		_ammo_label.text = "AMMO: %d / %d" % [mag, reserve]
		var col := Color(1.0, 0.3, 0.25) if mag <= 6 else Color(1.0, 0.82, 0.25)
		_ammo_label.add_theme_color_override("font_color", col)

func _on_dash_cd_changed(ratio: float) -> void:
	_dash_btn.modulate = Color.WHITE if ratio >= 0.99 else Color(0.55, 0.65, 0.75, 0.75)
