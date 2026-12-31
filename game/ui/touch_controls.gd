extends Control
## On-screen mobile controller.
##
## Layout is resolution independent: every element is placed from fractions of the
## viewport and its radius is clamped against the shorter screen edge, so a 720p phone
## and a 1440p phone get the same usable thumb geometry.
##
## Implemented now: movement stick, camera drag, JUMP, VOID STEP (dash).
## Attack, heavy, lock-on and the five Reality Shift slots are intentionally absent:
## they ship with the systems that make them real, not before.

signal move_changed(v: Vector2)
signal look_changed(delta_px: Vector2)
signal jump_pressed
signal dash_pressed

const JOY_CENTER := Vector2(0.145, 0.75)
const JOY_RADIUS_FRAC := 0.115
const JOY_RADIUS_MIN := 70.0
const JOY_RADIUS_MAX := 200.0
const KNOB_FRAC := 0.42

const BTN_RADIUS_FRAC := 0.062
const BTN_RADIUS_MIN := 40.0
const BTN_RADIUS_MAX := 104.0
const JUMP_CENTER := Vector2(0.83, 0.58)
const DASH_CENTER := Vector2(0.94, 0.78)
const TOUCH_SLOP := 1.15

var look_sensitivity := 1.0

var _joy_index := -1
var _look_index := -1
var _jump_index := -1
var _dash_index := -1

var _joy_center := Vector2.ZERO
var _joy_radius := 120.0
var _knob := Vector2.ZERO
var _jump_pos := Vector2.ZERO
var _dash_pos := Vector2.ZERO
var _btn_radius := 70.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layout()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_ENTER_TREE:
		_layout()

func _layout() -> void:
	var s := get_viewport_rect().size
	if s.x <= 0.0 or s.y <= 0.0:
		return
	var short_edge := minf(s.x, s.y)
	_joy_radius = clampf(short_edge * JOY_RADIUS_FRAC, JOY_RADIUS_MIN, JOY_RADIUS_MAX)
	_btn_radius = clampf(short_edge * BTN_RADIUS_FRAC, BTN_RADIUS_MIN, BTN_RADIUS_MAX)
	_joy_center = Vector2(s.x * JOY_CENTER.x, s.y * JOY_CENTER.y)
	_jump_pos = Vector2(s.x * JUMP_CENTER.x, s.y * JUMP_CENTER.y)
	_dash_pos = Vector2(s.x * DASH_CENTER.x, s.y * DASH_CENTER.y)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			_on_down(t.index, t.position)
		else:
			_on_up(t.index)
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		_on_drag(d.index, d.position, d.relative)

func _on_down(index: int, pos: Vector2) -> void:
	if pos.distance_to(_jump_pos) <= _btn_radius * TOUCH_SLOP and _jump_index == -1:
		_jump_index = index
		jump_pressed.emit()
		queue_redraw()
		return
	if pos.distance_to(_dash_pos) <= _btn_radius * TOUCH_SLOP and _dash_index == -1:
		_dash_index = index
		dash_pressed.emit()
		queue_redraw()
		return
	if pos.x < get_viewport_rect().size.x * 0.5:
		if _joy_index == -1:
			_joy_index = index
			_update_stick(pos)
		return
	if _look_index == -1:
		_look_index = index

func _on_up(index: int) -> void:
	if index == _joy_index:
		_joy_index = -1
		_knob = Vector2.ZERO
		move_changed.emit(Vector2.ZERO)
		queue_redraw()
	elif index == _look_index:
		_look_index = -1
	elif index == _jump_index:
		_jump_index = -1
		queue_redraw()
	elif index == _dash_index:
		_dash_index = -1
		queue_redraw()

func _on_drag(index: int, pos: Vector2, relative: Vector2) -> void:
	if index == _joy_index:
		_update_stick(pos)
	elif index == _look_index:
		look_changed.emit(relative * look_sensitivity)

func _update_stick(pos: Vector2) -> void:
	var offset := pos - _joy_center
	var dist := offset.length()
	if dist > _joy_radius:
		offset = offset.normalized() * _joy_radius
	_knob = offset
	var v := offset / _joy_radius
	if v.length() < GameState.move_deadzone:
		v = Vector2.ZERO
	move_changed.emit(Vector2(v.x, -v.y))
	queue_redraw()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	var dim := Color(0.75, 0.85, 1.0, 0.30)
	var live := Color(0.35, 0.95, 0.95, 0.55)

	# Movement stick
	draw_circle(_joy_center, _joy_radius, Color(0.06, 0.08, 0.14, 0.28))
	draw_arc(_joy_center, _joy_radius, 0.0, TAU, 48, dim, 2.0, true)
	draw_circle(_joy_center + _knob, _joy_radius * KNOB_FRAC, Color(0.35, 0.95, 0.95, 0.35))

	# Action buttons
	_draw_button(_jump_pos, _btn_radius, "JUMP", _jump_index != -1, font, dim, live)
	_draw_button(_dash_pos, _btn_radius * 0.92, "VOID STEP", _dash_index != -1, font, dim, live)

func _draw_button(center: Vector2, radius: float, label: String, active: bool, font: Font, dim: Color, live: Color) -> void:
	var fill := Color(0.35, 0.95, 0.95, 0.35) if active else Color(0.06, 0.08, 0.14, 0.30)
	draw_circle(center, radius, fill)
	draw_arc(center, radius, 0.0, TAU, 48, live if active else dim, 2.0, true)
	var font_size := int(clampf(radius * 0.34, 11.0, 26.0))
	var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	draw_string(font, center - Vector2(text_size.x * 0.5, -text_size.y * 0.32), label, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, Color(0.88, 0.94, 1.0, 0.85))
