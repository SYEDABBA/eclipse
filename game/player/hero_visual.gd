extends Node3D
## Hero visual: a rigged humanoid with a locomotion state machine.
##
## The mesh is the CC0 Quaternius Universal Animation Library mannequin (43 clips,
## https://quaternius.com/packs/universalanimationlibrary.html, CC0 1.0). It is a real
## rigged body with real animation data, not a placeholder capsule, and it is restyled
## into the ECLIPSE palette here. The hand-sculpted Sera Vai body is still to come; until
## then this is what the build honestly ships.

const HERO_PATH := "res://assets/characters/ual/UAL1_Standard.glb"

const LOOP_IDLE := "Idle_Loop"
const LOOP_WALK := "Walk_Loop"
const LOOP_JOG := "Jog_Fwd_Loop"
const LOOP_SPRINT := "Sprint_Loop"
const LOOP_JUMP := "Jump_Loop"
const ACTION_JUMP := "Jump_Start"
const ACTION_LAND := "Jump_Land"
const ACTION_ROLL := "Roll"
const ACTION_HIT := "Hit_Chest"

const WALK_MAX := 6.2
const JOG_MAX := 8.0

var _anim: AnimationPlayer
var _current := ""
var _action := ""
var _was_on_floor := true

func _ready() -> void:
	var packed: PackedScene = load(HERO_PATH)
	if packed == null:
		push_warning("[ECLIPSE] hero mesh missing, keeping proxy body")
		return
	var body := packed.instantiate()
	body.name = "HeroBody"
	# The CC0 mannequin is authored facing +Z (toes and chest point +Z). Godot's forward is -Z,
	# and the controller turns the visual toward its movement direction assuming -Z forward.
	# Without this flip the hero runs away from the camera while facing it, which reads as
	# "the stick is inverted". Proven by the --selftest check in game_root.
	body.rotation.y = PI
	add_child(body)
	_restyle(body)
	_anim = body.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim == null:
		push_warning("[ECLIPSE] hero has no AnimationPlayer")
		return
	for loop_name in [LOOP_IDLE, LOOP_WALK, LOOP_JOG, LOOP_SPRINT, LOOP_JUMP]:
		if _anim.has_animation(loop_name):
			var a := _anim.get_animation(loop_name)
			if a != null:
				a.loop_mode = Animation.LOOP_LINEAR
	_anim.animation_finished.connect(_on_animation_finished)
	_play(LOOP_IDLE)

func _restyle(root: Node) -> void:
	# Keep the approved palette: indigo cloth, dark steel, one cyan light.
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in range(mi.mesh.get_surface_count()):
			var mat := mi.mesh.surface_get_material(i)
			var std := mat as StandardMaterial3D
			if std == null:
				continue
			var copy := std.duplicate() as StandardMaterial3D
			var n := std.resource_name.to_lower()
			if n.contains("joint"):
				copy.albedo_color = Color(0.20, 0.24, 0.34)
				copy.metallic = 0.55
				copy.roughness = 0.38
				copy.emission_enabled = true
				copy.emission = Color(0.10, 0.55, 0.60)
				copy.emission_energy_multiplier = 0.6
			else:
				copy.albedo_color = Color(0.26, 0.30, 0.44)
				copy.metallic = 0.18
				copy.roughness = 0.62
			mi.set_surface_override_material(i, copy)

func _play(name: String, blend := 0.18) -> void:
	if _anim == null or not _anim.has_animation(name):
		return
	if _current == name:
		return
	_current = name
	_anim.play(name, blend)

func _play_action(name: String) -> void:
	if _anim == null or not _anim.has_animation(name):
		return
	_action = name
	_current = name
	_anim.play(name, 0.1)

func _on_animation_finished(_name: String) -> void:
	_action = ""

func set_locomotion(speed: float, on_floor: bool, moving: bool) -> void:
	if _anim == null:
		return
	if _was_on_floor and not on_floor:
		_play_action(ACTION_JUMP)
	elif not _was_on_floor and on_floor:
		_play_action(ACTION_LAND)
	_was_on_floor = on_floor
	if _action != "":
		return
	if not on_floor:
		_play(LOOP_JUMP)
		return
	if not moving:
		_play(LOOP_IDLE)
	elif speed <= WALK_MAX:
		_play(LOOP_WALK)
	elif speed <= JOG_MAX:
		_play(LOOP_JOG)
	else:
		_play(LOOP_SPRINT)

func play_roll() -> void:
	_play_action(ACTION_ROLL)

func play_hit() -> void:
	_play_action(ACTION_HIT)

func is_ready() -> bool:
	return _anim != null
