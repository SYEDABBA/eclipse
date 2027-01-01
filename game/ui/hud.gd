extends CanvasLayer
## HUD: build identity, live performance readout, graphics preset switch and action status.
## Only real values are shown. There are no fake health or XP bars: combat does not exist yet.

const BuildInfo := preload("res://core/build_info.gd")

var _build_label: Label
var _stats_label: Label
var _perf_label: Label
var _status_label: Label
var _hint_label: Label
var _quality_button: Button

var _status_timer := 0.0
var _fps_window := 0.0
var _fps_frames := 0
var _fps := 0.0
var _frame_samples: Array[float] = []
const FRAME_SAMPLE_COUNT := 180
var _frame_ms := 0.0
var _frame_ms_low := 0.0
var _mem_mb := 0.0
var _draw_calls := 0
var _objects := 0

func _ready() -> void:
	layer = 5
	var root := Control.new()
	root.name = "Root"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_build_label = _make_label(root, 15, Color(0.82, 0.90, 1.0))
	_build_label.position = Vector2(18, 14)

	_stats_label = _make_label(root, 14, Color(0.72, 0.80, 0.92))
	_stats_label.position = Vector2(18, 38)

	_perf_label = _make_label(root, 14, Color(0.62, 0.86, 0.78))
	_perf_label.position = Vector2(18, 58)

	_status_label = _make_label(root, 22, Color(0.35, 0.95, 0.95))
	_status_label.position = Vector2(18, 82)
	_status_label.text = ""

	_hint_label = _make_label(root, 13, Color(0.66, 0.70, 0.80))
	_hint_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_hint_label.position = Vector2(18, -34)
	_hint_label.text = "Left stick: move   -   Right side: look   -   JUMP / VOID STEP on the right"

	_quality_button = Button.new()
	_quality_button.name = "QualityButton"
	_quality_button.text = "GFX: " + GameState.preset_name()
	_quality_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_quality_button.position = Vector2(-150, 14)
	_quality_button.custom_minimum_size = Vector2(130, 40)
	_quality_button.focus_mode = Control.FOCUS_NONE
	_quality_button.pressed.connect(_on_quality_pressed)
	root.add_child(_quality_button)

func _make_label(parent: Control, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func set_build_label(text: String) -> void:
	if _build_label != null:
		_build_label.text = text

func set_status(text: String) -> void:
	if _status_label == null:
		return
	_status_label.text = text
	_status_timer = 0.9

func _on_quality_pressed() -> void:
	GameState.cycle_quality()
	_quality_button.text = "GFX: " + GameState.preset_name()

func _process(delta: float) -> void:
	# Frame timing from real deltas, including the 1% low that actually decides
	# whether a phone feels smooth. These are the numbers reported for a device test.
	_frame_samples.append(delta * 1000.0)
	if _frame_samples.size() > FRAME_SAMPLE_COUNT:
		_frame_samples.pop_front()
	if _frame_samples.size() >= 30:
		var total := 0.0
		for v in _frame_samples:
			total += v
		_frame_ms = total / float(_frame_samples.size())
		var sorted := _frame_samples.duplicate()
		sorted.sort()
		var idx := int(float(sorted.size()) * 0.99)
		_frame_ms_low = sorted[clampi(idx, 0, sorted.size() - 1)]
	_mem_mb = float(OS.get_static_memory_usage()) / 1048576.0
	_draw_calls = int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	_objects = int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME))

	_fps_window += delta
	_fps_frames += 1
	if _fps_window >= 0.5:
		_fps = float(_fps_frames) / _fps_window
		_fps_window = 0.0
		_fps_frames = 0

	if _status_timer > 0.0:
		_status_timer -= delta
		if _status_timer <= 0.0 and _status_label != null:
			_status_label.text = ""

	if _perf_label != null:
		_perf_label.text = "frame %.1f ms  |  1%% low %.1f ms  |  mem %.0f MB  |  draws %d  |  objects %d" % [
			_frame_ms, _frame_ms_low, _mem_mb, _draw_calls, _objects,
		]

	if _stats_label != null:
		_stats_label.text = "FPS %d  |  GFX %s  |  dist %dm  |  %s" % [
			int(round(_fps)),
			GameState.preset_name(),
			int(GameState.distance_travelled),
			"mobile" if OS.has_feature("mobile") else DisplayServer.get_name(),
		]
