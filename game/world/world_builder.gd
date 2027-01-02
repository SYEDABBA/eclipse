extends Node3D
## ECLIPSE world foundation (build 1).
##
## Procedural terrain, scattered vegetation and rock, a landmark ruin, and the lighting rig.
## No external art assets yet: this is the testable 3D environment that later region art
## replaces piece by piece. Every mesh here is generated at load, so the pipeline is proven
## end to end without shipping placeholder packs.

const TERRAIN_CELLS := 160
const TERRAIN_SPAN := 160.0
const FLAT_RADIUS := 18.0
const FLAT_FALLOFF := 30.0
const HEIGHT_SCALE := 26.0
const SPAWN_CLEAR_RADIUS := 13.0

const COL_GRASS := Color(0.15, 0.23, 0.16)
const COL_MOSS := Color(0.22, 0.29, 0.18)
const COL_ROCK := Color(0.25, 0.24, 0.26)
const COL_SNOW := Color(0.74, 0.77, 0.84)
const COL_STONE := Color(0.20, 0.19, 0.22)
const COL_RIFT := Color(0.25, 0.95, 0.95)

var _ridge: FastNoiseLite
var _detail: FastNoiseLite
var _rng := RandomNumberGenerator.new()
var _trees: Array[Transform3D] = []
var _proxy_root: Node3D
var _proxy_anchor := Vector3(1.0e9, 0.0, 0.0)
const PROXY_RADIUS := 30.0
const PROXY_REBUILD_DISTANCE := 6.0
const CAMERA_BLOCK_LAYER := 8
var _env: Environment
var _sun: DirectionalLight3D

func _ready() -> void:
	_ridge = FastNoiseLite.new()
	_ridge.seed = 20270101
	_ridge.frequency = 0.0055
	_ridge.fractal_octaves = 4
	_ridge.fractal_gain = 0.55

	_detail = FastNoiseLite.new()
	_detail.seed = 4711
	_detail.frequency = 0.045
	_detail.fractal_octaves = 2

	_rng.seed = 991177

	_build_environment()
	_build_terrain()
	_scatter_props()
	_build_landmark()

func spawn_height() -> float:
	return height_at(0.0, 0.0) + 0.4

func height_at(x: float, z: float) -> float:
	var h := _ridge.get_noise_2d(x, z) * HEIGHT_SCALE
	h += _detail.get_noise_2d(x, z) * 2.2
	var d := sqrt(x * x + z * z)
	var blend := clampf((d - FLAT_RADIUS) / FLAT_FALLOFF, 0.0, 1.0)
	return lerpf(0.0, h, blend * blend)

func _build_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.05, 0.07, 0.16)
	sky_mat.sky_horizon_color = Color(0.36, 0.33, 0.46)
	sky_mat.sky_curve = 0.18
	sky_mat.ground_bottom_color = Color(0.03, 0.04, 0.07)
	sky_mat.ground_horizon_color = Color(0.22, 0.20, 0.28)
	sky_mat.sun_angle_max = 18.0
	sky_mat.sun_curve = 0.08

	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_128

	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_env.ambient_light_energy = 1.15
	_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_env.tonemap_white = 6.0
	_env.glow_enabled = true
	_env.glow_intensity = 0.5
	_env.glow_bloom = 0.12
	_env.glow_hdr_threshold = 1.1
	_env.fog_enabled = true
	_env.fog_light_color = Color(0.42, 0.45, 0.62)
	_env.fog_density = 0.018
	_env.fog_sky_affect = 0.4
	_env.fog_aerial_perspective = 0.35
	_env.adjustment_enabled = true
	_env.adjustment_saturation = 1.08
	_env.adjustment_contrast = 1.05

	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = _env
	add_child(world_env)

	_sun = DirectionalLight3D.new()
	_sun.name = "Sun"
	_sun.rotation_degrees = Vector3(-38.0, 148.0, 0.0)
	_sun.light_color = Color(1.0, 0.86, 0.72)
	_sun.light_energy = 1.7
	_sun.shadow_enabled = true
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun.directional_shadow_max_distance = 90.0
	_sun.directional_shadow_blend_splits = true
	_sun.shadow_bias = 0.04
	add_child(_sun)

	GameState.quality_changed.connect(_on_quality_changed)
	_on_quality_changed(GameState.quality)

func _on_quality_changed(preset: int) -> void:
	var low := preset == GameState.Quality.LOW
	if _sun != null:
		_sun.shadow_enabled = not low
	if _env != null:
		_env.glow_enabled = preset >= GameState.Quality.HIGH
		_env.fog_density = 0.026 if low else 0.018

func _build_terrain() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := TERRAIN_SPAN * 0.5
	var step := TERRAIN_SPAN / float(TERRAIN_CELLS)
	for zi in range(TERRAIN_CELLS):
		var z0 := -half + float(zi) * step
		var z1 := z0 + step
		for xi in range(TERRAIN_CELLS):
			var x0 := -half + float(xi) * step
			var x1 := x0 + step
			var p00 := Vector3(x0, height_at(x0, z0), z0)
			var p10 := Vector3(x1, height_at(x1, z0), z0)
			var p01 := Vector3(x0, height_at(x0, z1), z1)
			var p11 := Vector3(x1, height_at(x1, z1), z1)
			_add_vertex(st, p00)
			_add_vertex(st, p01)
			_add_vertex(st, p11)
			_add_vertex(st, p00)
			_add_vertex(st, p11)
			_add_vertex(st, p10)
	st.generate_normals()
	var mesh := st.commit()

	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.93
	mat.metallic = 0.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(0, mat)

	var mi := MeshInstance3D.new()
	mi.name = "Terrain"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)

	var body := StaticBody3D.new()
	body.name = "TerrainBody"
	body.collision_layer = 1
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var hm := HeightMapShape3D.new()
	hm.map_width = TERRAIN_CELLS + 1
	hm.map_depth = TERRAIN_CELLS + 1
	var data := PackedFloat32Array()
	data.resize(hm.map_width * hm.map_depth)
	for zi in range(hm.map_depth):
		var z := -half + float(zi) * step
		for xi in range(hm.map_width):
			var x := -half + float(xi) * step
			data[zi * hm.map_width + xi] = height_at(x, z)
	hm.map_data = data
	cs.shape = hm
	body.add_child(cs)
	add_child(body)

func _add_vertex(st: SurfaceTool, p: Vector3) -> void:
	st.set_color(_terrain_color(p))
	st.set_uv(Vector2(p.x * 0.08, p.z * 0.08))
	st.add_vertex(p)

func _terrain_color(p: Vector3) -> Color:
	var t := clampf(p.y / (HEIGHT_SCALE * 0.85), 0.0, 1.0)
	var mottle := _detail.get_noise_2d(p.x * 0.3, p.z * 0.3) * 0.5 + 0.5
	var base := COL_GRASS.lerp(COL_MOSS, mottle)
	base = base.lerp(COL_ROCK, clampf((t - 0.42) / 0.33, 0.0, 1.0))
	return base.lerp(COL_SNOW, clampf((t - 0.76) / 0.22, 0.0, 1.0))

func _scatter_props() -> void:
	var trees: Array[Transform3D] = []
	var rocks: Array[Transform3D] = []
	var half := TERRAIN_SPAN * 0.5 - 6.0
	for i in range(2400):
		var x := _rng.randf_range(-half, half)
		var z := _rng.randf_range(-half, half)
		if sqrt(x * x + z * z) < SPAWN_CLEAR_RADIUS:
			continue
		var y := height_at(x, z)
		var slope := absf(height_at(x + 1.0, z) - y) + absf(height_at(x, z + 1.0) - y)
		if slope > 0.85:
			continue
		var s := _rng.randf_range(0.75, 1.5)
		var basis := Basis(Vector3.UP, _rng.randf_range(0.0, TAU)).scaled(Vector3(s, s * _rng.randf_range(0.9, 1.3), s))
		var xf := Transform3D(basis, Vector3(x, y, z))
		if y < HEIGHT_SCALE * 0.5 and _rng.randf() < 0.6:
			trees.append(xf)
		elif rocks.size() < 380:
			rocks.append(xf)

	var canopy_colors: Array[Color] = []
	for t in trees:
		canopy_colors.append(Color(0.07, 0.15, 0.12).lerp(Color(0.16, 0.24, 0.13), _rng.randf()))
	_build_multimesh("Trunks", _trunk_mesh(), trees, Vector3.ZERO)
	_build_multimesh("CanopyLow", _canopy_mesh(1.95, 3.6), trees, Vector3(0.0, 3.2, 0.0), canopy_colors)
	_build_multimesh("CanopyHigh", _canopy_mesh(1.35, 3.2), trees, Vector3(0.0, 5.4, 0.0), canopy_colors)
	_build_multimesh("Rocks", _rock_mesh(), rocks, Vector3.ZERO)
	_trees = trees

func update_camera_proxies(player_pos: Vector3) -> void:
	# Trees are drawn as MultiMeshes, which cannot collide. Rather than paying for a
	# body per tree, keep cheap cylinder blockers only around the player so the
	# third-person camera cannot slide inside a trunk or canopy.
	if _proxy_root == null:
		_proxy_root = Node3D.new()
		_proxy_root.name = "CameraProxies"
		add_child(_proxy_root)
	if player_pos.distance_to(_proxy_anchor) < PROXY_REBUILD_DISTANCE:
		return
	_proxy_anchor = player_pos
	for child in _proxy_root.get_children():
		child.queue_free()
	var shape := CylinderShape3D.new()
	shape.radius = 1.85
	shape.height = 9.0
	var count := 0
	for xf in _trees:
		var pos := xf.origin
		if absf(pos.x - player_pos.x) > PROXY_RADIUS or absf(pos.z - player_pos.z) > PROXY_RADIUS:
			continue
		if pos.distance_to(player_pos) > PROXY_RADIUS:
			continue
		var body := StaticBody3D.new()
		body.collision_layer = CAMERA_BLOCK_LAYER
		body.collision_mask = 0
		var cs := CollisionShape3D.new()
		cs.shape = shape
		cs.position = Vector3(0.0, 4.4, 0.0)
		body.add_child(cs)
		body.position = pos
		_proxy_root.add_child(body)

		# Trunk collision for the player too, but never right on top of the player:
		# a body created around the player would trap them inside geometry.
		if pos.distance_to(player_pos) > 1.4:
			var trunk := StaticBody3D.new()
			trunk.collision_layer = 1
			trunk.collision_mask = 0
			var tcs := CollisionShape3D.new()
			var tshape := CylinderShape3D.new()
			tshape.radius = 0.45
			tshape.height = 5.0
			tcs.shape = tshape
			tcs.position = Vector3(0.0, 2.5, 0.0)
			trunk.add_child(tcs)
			trunk.position = pos
			_proxy_root.add_child(trunk)
		count += 1
	print("[ECLIPSE] camera proxies: %d trees near player" % count)

func _build_multimesh(node_name: String, mesh: Mesh, transforms: Array, offset: Vector3, colors: Array = []) -> void:
	if transforms.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	if not colors.is_empty():
		mm.use_colors = true
	mm.instance_count = transforms.size()
	var off := Transform3D(Basis(), offset)
	for i in range(transforms.size()):
		mm.set_instance_transform(i, (transforms[i] as Transform3D) * off)
	if not colors.is_empty():
		for i in range(mini(colors.size(), transforms.size())):
			mm.set_instance_color(i, colors[i] as Color)
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mmi)

func _trunk_mesh() -> Mesh:
	var m := CylinderMesh.new()
	m.top_radius = 0.18
	m.bottom_radius = 0.32
	m.height = 4.6
	m.radial_segments = 6
	m.rings = 1
	m.material = _mat(Color(0.14, 0.11, 0.09), 0.95, 0.0)
	return m

func _canopy_mesh(bottom_r: float, height: float) -> Mesh:
	var m := CylinderMesh.new()
	m.top_radius = 0.05
	m.bottom_radius = bottom_r
	m.height = height
	m.radial_segments = 7
	m.rings = 2
	var cm := _mat(Color(0.09, 0.18, 0.13), 0.9, 0.0)
	cm.vertex_color_use_as_albedo = true
	m.material = cm
	return m

func _rock_mesh() -> Mesh:
	var m := SphereMesh.new()
	m.radius = 1.0
	m.height = 1.6
	m.radial_segments = 6
	m.rings = 4
	m.material = _mat(COL_ROCK, 0.95, 0.0)
	return m

func _mat(albedo: Color, roughness: float, metallic: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = albedo
	m.roughness = roughness
	m.metallic = metallic
	return m

func _build_landmark() -> void:
	# A broken gate and a rift shard: the first readable landmark of the region.
	var root := Node3D.new()
	root.name = "Landmark"
	var base := Vector3(22.0, 0.0, -26.0)
	base.y = height_at(base.x, base.z)
	root.position = base
	add_child(root)

	var stone := _mat(COL_STONE, 0.88, 0.0)
	var pillar := BoxMesh.new()
	pillar.size = Vector3(2.4, 9.0, 2.4)
	pillar.material = stone

	for side in [-1.0, 1.0]:
		var p := MeshInstance3D.new()
		p.mesh = pillar
		p.position = Vector3(3.6 * side, 4.5, 0.0)
		p.rotation_degrees = Vector3(0.0, 0.0, 2.5 * side)
		root.add_child(p)

	var lintel := BoxMesh.new()
	lintel.size = Vector3(10.4, 1.6, 2.0)
	lintel.material = stone
	var l := MeshInstance3D.new()
	l.mesh = lintel
	l.position = Vector3(0.0, 9.2, 0.0)
	l.rotation_degrees = Vector3(0.0, 0.0, -1.5)
	root.add_child(l)

	var shard := BoxMesh.new()
	shard.size = Vector3(0.5, 4.2, 0.5)
	var shard_mat := StandardMaterial3D.new()
	shard_mat.albedo_color = COL_RIFT
	shard_mat.emission_enabled = true
	shard_mat.emission = COL_RIFT
	shard_mat.emission_energy_multiplier = 3.0
	shard_mat.roughness = 0.25
	shard_mat.metallic = 0.4
	shard.material = shard_mat
	var s := MeshInstance3D.new()
	s.mesh = shard
	s.position = Vector3(0.0, 4.6, 0.0)
	s.rotation_degrees = Vector3(6.0, 24.0, 4.0)
	root.add_child(s)

	var rift_light := OmniLight3D.new()
	rift_light.light_color = COL_RIFT
	rift_light.light_energy = 2.4
	rift_light.omni_range = 14.0
	rift_light.position = Vector3(0.0, 4.8, 0.0)
	root.add_child(rift_light)

	# Collision for the gate so the player cannot walk through the stone.
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	for side in [-1.0, 1.0]:
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(2.4, 9.0, 2.4)
		cs.shape = shape
		cs.position = Vector3(3.6 * side, 4.5, 0.0)
		body.add_child(cs)
	root.add_child(body)
