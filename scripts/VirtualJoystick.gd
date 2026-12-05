extends Control
class_name VirtualJoystick

signal stick_changed(vector: Vector2, is_firing: bool)

@export var is_aim_stick: bool = false
@export var accent_color: Color = Color(0.0, 0.88, 1.0)
@export var fire_threshold: float = 0.40

var output_vector: Vector2 = Vector2.ZERO
var is_firing: bool = false

var _touch_index: int = -1
var _knob_offset: Vector2 = Vector2.ZERO
var _max_radius: float = 52.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(140, 140)
	_max_radius = minf(size.x, size.y) * 0.38 if size.x > 0 else 52.0

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_max_radius = minf(size.x, size.y) * 0.38

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed and _touch_index == -1:
			_touch_index = st.index
			_update_stick(st.position)
			accept_event()
		elif not st.pressed and st.index == _touch_index:
			_reset_stick()
			accept_event()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _touch_index:
			_update_stick(sd.position)
			accept_event()

func _input(event: InputEvent) -> void:
	if _touch_index == -1:
		return
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if not st.pressed and st.index == _touch_index:
			_reset_stick()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _touch_index:
			var local_pos := get_global_transform_with_canvas().affine_inverse() * sd.position
			_update_stick(local_pos)

func _update_stick(local_pos: Vector2) -> void:
	var center := size * 0.5
	var delta := local_pos - center
	if delta.length() > _max_radius:
		delta = delta.normalized() * _max_radius
	_knob_offset = delta
	output_vector = delta / maxf(_max_radius, 1.0)
	is_firing = is_aim_stick and output_vector.length() >= fire_threshold
	stick_changed.emit(output_vector, is_firing)
	queue_redraw()

func _reset_stick() -> void:
	_touch_index = -1
	_knob_offset = Vector2.ZERO
	output_vector = Vector2.ZERO
	is_firing = false
	stick_changed.emit(output_vector, is_firing)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var ring_col := Color(1.0, 0.45, 0.1, 0.85) if is_firing else Color(accent_color.r, accent_color.g, accent_color.b, 0.55)
	draw_circle(center, _max_radius + 8.0, Color(0.05, 0.08, 0.14, 0.45))
	draw_arc(center, _max_radius + 8.0, 0.0, TAU, 36, ring_col, 2.5)
	if is_aim_stick:
		draw_arc(center, _max_radius * fire_threshold, 0.0, TAU, 24, Color(1.0, 0.4, 0.15, 0.3), 1.2)
	var knob_pos := center + _knob_offset
	draw_circle(knob_pos, 22.0, Color(ring_col.r, ring_col.g, ring_col.b, 0.35))
	draw_arc(knob_pos, 22.0, 0.0, TAU, 24, ring_col, 2.5)
