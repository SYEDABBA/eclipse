extends Node3D
## Runtime bootstrap: assembles the scene graph (world, player, HUD, touch controller),
## wires signals, and supports a QA screenshot mode used by the build pipeline.
##
## Screenshot mode: run with `-- --shot=/abs/path.png [--shot-frames=120]` and the game
## renders a few frames, saves a PNG of the real viewport and quits. This is how build
## evidence is captured without a human holding the phone.

const BuildInfo := preload("res://core/build_info.gd")
const WorldBuilder := preload("res://world/world_builder.gd")
const PlayerController := preload("res://player/player_controller.gd")
const Hud := preload("res://ui/hud.gd")
const TouchControls := preload("res://ui/touch_controls.gd")

var world
var player
var hud
var controls

var _shot_path := ""
var _shot_frames := 0
var _spawn_at := Vector2.ZERO
var _has_spawn := false
var _look_at := Vector2.ZERO
var _has_look := false
var _qa_walk := 0

func _ready() -> void:
	_parse_cli()

	world = WorldBuilder.new()
	world.name = "World"
	add_child(world)

	player = PlayerController.new()
	player.name = "Player"
	add_child(player)
	if _has_spawn:
		player.global_position = Vector3(_spawn_at.x, world.height_at(_spawn_at.x, _spawn_at.y) + 0.6, _spawn_at.y)
	else:
		player.global_position = Vector3(0.0, world.spawn_height(), 0.0)
	if _has_look:
		player.look_toward(Vector3(_look_at.x, player.global_position.y + 1.2, _look_at.y))

	hud = Hud.new()
	hud.name = "HUD"
	add_child(hud)
	hud.set_build_label(BuildInfo.label())

	controls = TouchControls.new()
	controls.name = "TouchControls"
	add_child(controls)
	controls.look_sensitivity = GameState.camera_sensitivity
	controls.move_changed.connect(player.set_move_input)
	controls.look_changed.connect(player.add_look_input)
	controls.jump_pressed.connect(player.request_jump)
	controls.dash_pressed.connect(player.request_dash)
	player.state_changed.connect(hud.set_status)

	print("[ECLIPSE] %s ready | adapter=%s | device=%s | mobile=%s" % [
		BuildInfo.label(),
		RenderingServer.get_video_adapter_name(),
		OS.get_model_name(),
		str(OS.has_feature("mobile")),
	])

func _parse_cli() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			_shot_path = arg.substr(7)
			_shot_frames = 150
		elif arg.begins_with("--shot-frames="):
			_shot_frames = int(arg.substr(14))
		elif arg.begins_with("--at="):
			var parts := arg.substr(5).split(",")
			if parts.size() == 2:
				_spawn_at = Vector2(float(parts[0]), float(parts[1]))
				_has_spawn = true
		elif arg.begins_with("--walk="):
			_qa_walk = int(arg.substr(7))
		elif arg.begins_with("--look="):
			var lparts := arg.substr(7).split(",")
			if lparts.size() == 2:
				_look_at = Vector2(float(lparts[0]), float(lparts[1]))
				_has_look = true
	if _shot_path != "":
		_shot_frames = maxi(_shot_frames, 2)

func _process(_delta: float) -> void:
	if world != null and player != null:
		world.update_camera_proxies(player.global_position)
	if _qa_walk > 0 and player != null:
		_qa_walk -= 1
		player.set_move_input(Vector2(0.0, 1.0))
		if _qa_walk == 0:
			player.set_move_input(Vector2.ZERO)
	if _shot_frames <= 0:
		return
	_shot_frames -= 1
	if _shot_frames == 0:
		_capture_shot()

func _capture_shot() -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png(_shot_path)
	print("[ECLIPSE] screenshot %s -> %s (%dx%d)" % [_shot_path, error_string(err), img.get_width(), img.get_height()])
	get_tree().quit()
