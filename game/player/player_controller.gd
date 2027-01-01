extends CharacterBody3D
## Third-person player controller.
##
## Movement, sprint, jump, dash (the first slice of VOID STEP) and an orbit camera.
## Touch input arrives through signals from the on-screen controller; keyboard and mouse
## are wired here as well so the same build is testable on a desktop run.

const WALK_SPEED := 5.2
const RUN_SPEED := 8.4
const GROUND_ACCEL := 14.0
const AIR_ACCEL := 4.0
const JUMP_VELOCITY := 7.0
const GRAVITY := 22.0
const DASH_SPEED := 17.0
const DASH_TIME := 0.16
const DASH_COOLDOWN := 1.1
const TURN_SPEED := 12.0
const LOOK_YAW_PER_PIXEL := 0.006
const LOOK_PITCH_PER_PIXEL := 0.005
const PITCH_MIN := -1.15
const PITCH_MAX := 0.5
const KEY_LOOK_SPEED := 2.6

signal state_changed(text: String)

var move_input := Vector2.ZERO
var sprinting := false

var _yaw := 0.0
var _pitch := -0.12
var _dash_time_left := 0.0
var _dash_cd_left := 0.0
var _dash_dir := Vector3.ZERO
var _visual: Node3D
var _pivot: Node3D
var _spring: SpringArm3D
var _camera: Camera3D
var _core_mat: StandardMaterial3D

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_max_angle = deg_to_rad(50.0)
	floor_snap_length = 0.4
	_build_body()
	_build_camera()
	_apply_camera_rotation()

func _build_body() -> void:
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.8
	shape.shape = cap
	shape.position = Vector3(0.0, 0.9, 0.0)
	add_child(shape)

	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual)

	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.42
	body_mesh.height = 1.8
	body_mesh.radial_segments = 16
	body_mesh.rings = 6
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.17, 0.21, 0.32)
	body_mat.metallic = 0.35
	body_mat.roughness = 0.38
	body_mesh.material = body_mat
	var body_node := MeshInstance3D.new()
	body_node.name = "BodyProxy"
	body_node.mesh = body_mesh
	body_node.position = Vector3(0.0, 0.9, 0.0)
	_visual.add_child(body_node)

	# Chest core: the only emissive part, so facing and lighting are readable in a build.
	var core := SphereMesh.new()
	core.radius = 0.13
	core.height = 0.26
	core.radial_segments = 12
	core.rings = 6
	_core_mat = StandardMaterial3D.new()
	_core_mat.albedo_color = Color(0.3, 0.95, 0.95)
	_core_mat.emission_enabled = true
	_core_mat.emission = Color(0.25, 0.95, 0.95)
	_core_mat.emission_energy_multiplier = 2.5
	core.material = _core_mat
	var core_node := MeshInstance3D.new()
	core_node.name = "Core"
	core_node.mesh = core
	core_node.position = Vector3(0.0, 1.15, -0.3)
	_visual.add_child(core_node)

func _build_camera() -> void:
	_pivot = Node3D.new()
	_pivot.name = "CameraPivot"
	_pivot.position = Vector3(0.0, 1.5, 0.0)
	add_child(_pivot)

	_spring = SpringArm3D.new()
	_spring.name = "SpringArm"
	_spring.spring_length = 3.9
	_spring.margin = 0.25
	_spring.collision_mask = 1 | 8
	var probe := SphereShape3D.new()
	probe.radius = 0.28
	_spring.shape = probe
	_spring.add_excluded_object(get_rid())
	_pivot.add_child(_spring)

	_camera = Camera3D.new()
	_camera.name = "Camera"
	_camera.fov = 70.0
	_camera.near = 0.1
	_camera.far = 400.0
	_camera.current = true
	_spring.add_child(_camera)

func set_move_input(v: Vector2) -> void:
	move_input = v.limit_length(1.0)

func add_look_input(delta_px: Vector2) -> void:
	_yaw -= delta_px.x * LOOK_YAW_PER_PIXEL
	_pitch = clampf(_pitch - delta_px.y * LOOK_PITCH_PER_PIXEL, PITCH_MIN, PITCH_MAX)
	_apply_camera_rotation()

func _apply_camera_rotation() -> void:
	if _pivot == null or _spring == null:
		return
	_pivot.rotation.y = _yaw
	_spring.rotation.x = _pitch

func request_jump() -> void:
	if is_on_floor() and _dash_time_left <= 0.0:
		velocity.y = JUMP_VELOCITY
		state_changed.emit("JUMP")

func request_dash() -> void:
	if _dash_cd_left > 0.0:
		return
	var dir := _wish_direction()
	if dir.length() < 0.1:
		dir = Vector3(sin(_yaw), 0.0, cos(_yaw)) * -1.0
	_dash_dir = dir.normalized()
	_dash_time_left = DASH_TIME
	_dash_cd_left = DASH_COOLDOWN
	state_changed.emit("VOID STEP")

func _wish_direction() -> Vector3:
	var forward := Vector3(-sin(_yaw), 0.0, -cos(_yaw))
	var right := Vector3(cos(_yaw), 0.0, -sin(_yaw))
	return (right * move_input.x + forward * move_input.y)

func _read_keyboard() -> Vector2:
	var kb := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		kb.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		kb.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		kb.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		kb.y -= 1.0
	return kb

func _process(delta: float) -> void:
	if move_input.length() < 0.05:
		var kb := _read_keyboard()
		if kb != Vector2.ZERO:
			move_input = kb.normalized()
		elif Input.is_key_pressed(KEY_ESCAPE):
			move_input = Vector2.ZERO
	sprinting = Input.is_key_pressed(KEY_SHIFT)
	if Input.is_key_pressed(KEY_SPACE):
		request_jump()
	if Input.is_key_pressed(KEY_E):
		request_dash()
	# Desktop camera look with the mouse, for editor and CI verification runs.
	if DisplayServer.get_name() != "headless" and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		var rel := Vector2.ZERO
		if Engine.get_frames_drawn() > 1:
			rel = get_viewport().get_mouse_position() - get_viewport().get_visible_rect().size * 0.5
		if rel.length() > 2.0:
			_yaw -= rel.x * 0.004 * delta * 60.0
			_pitch = clampf(_pitch - rel.y * 0.003 * delta * 60.0, PITCH_MIN, PITCH_MAX)
			_apply_camera_rotation()

func _physics_process(delta: float) -> void:
	_dash_cd_left = maxf(0.0, _dash_cd_left - delta)

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	var wish := _wish_direction()
	var target_speed := RUN_SPEED if sprinting else WALK_SPEED
	var target := wish.normalized() * target_speed if wish.length() > 0.05 else Vector3.ZERO

	if _dash_time_left > 0.0:
		_dash_time_left -= delta
		velocity.x = _dash_dir.x * DASH_SPEED
		velocity.z = _dash_dir.z * DASH_SPEED
	else:
		var accel := GROUND_ACCEL if is_on_floor() else AIR_ACCEL
		velocity.x = move_toward(velocity.x, target.x, accel * delta * target_speed)
		velocity.z = move_toward(velocity.z, target.z, accel * delta * target_speed)

	var before := global_position
	move_and_slide()
	GameState.distance_travelled += before.distance_to(global_position)

	if wish.length() > 0.05:
		var desired := atan2(-wish.x, -wish.z)
		_visual.rotation.y = lerp_angle(_visual.rotation.y, desired, clampf(TURN_SPEED * delta, 0.0, 1.0))

func set_yaw_degrees(deg: float) -> void:
	_yaw = deg_to_rad(deg)
	_apply_camera_rotation()

func look_toward(target: Vector3) -> void:
	# Used by QA framing so screenshots show the world rather than the player's back.
	var flat := Vector3(target.x - global_position.x, 0.0, target.z - global_position.z)
	_yaw = atan2(-flat.x, -flat.z)
	_pitch = clampf(-0.08, PITCH_MIN, PITCH_MAX)
	_apply_camera_rotation()
