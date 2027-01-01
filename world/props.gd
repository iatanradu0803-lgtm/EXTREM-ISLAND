extends Node3D

const Forest = preload("res://world/forest_mesh.gd")

var resources: Dictionary = {}
var outpost: StaticBody3D
var terrain: Node3D
var tree_regions: Array[MultiMeshInstance3D] = []
var distant_regions: Array[MultiMeshInstance3D] = []
var grass_regions: Array[MultiMeshInstance3D] = []

func populate(ground: Node3D, world_seed: int) -> void:
	terrain = ground
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed
	var trees: Array[Transform3D] = []
	for index in range(800):
		var x := rng.randf_range(-181, 181)
		var z := rng.randf_range(-181, 181)
		var y: float = ground.height_at(x, z)
		if y < 3.0 or Vector2(x, z).length() < 23.0:
			continue
		var scale_factor := rng.randf_range(0.65, 1.4)
		var basis := Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * scale_factor)
		trees.append(Transform3D(basis, Vector3(x, y, z)))
	var pines := Forest.pine()
	batch(pines[0], trees, 98.0)
	batch(pines[1], trees, 98.0)
	batch(Forest.distant_pine(), trees, 180.0, true)
	for index in range(100):
		var angle := rng.randf_range(0, TAU)
		var radius := rng.randf_range(6, 125)
		var x := cos(angle) * radius
		var z := sin(angle) * radius
		var y: float = ground.height_at(x, z)
		if y > 1.0 and Vector2(x + 13, z + 14).length() > 5.0:
			if index < 12:
				continue
			add_pickup("scatter_%d" % index, "wood" if index % 2 == 0 else "stone", Vector3(x, y + 0.18, z))
	for index in range(12):
		var x := -5.0 + index % 6 * 2.0
		var z := -5.0 - floorf(index / 6.0) * 2.0
		add_pickup("start_%d" % index, "wood" if index % 2 == 0 else "stone", Vector3(x, ground.height_at(x, z) + 0.18, z))
	for i in range(7):
		var angle := 0.4 + (TAU * i / 7.0)
		var x := sin(angle) * 16.3
		var z := cos(angle) * 16.3
		add_pickup("berries_%d" % i, "berries", Vector3(x, ground.height_at(x, z) + 0.16, z))
	create_outpost()
	scatter_ground_cover(rng)

func batch(mesh: Mesh, transforms: Array[Transform3D], distance: float, distant: bool = false) -> void:
	var regions := {}
	for transform in transforms:
		var region := Vector2i(floori(transform.origin.x / 42.0), floori(transform.origin.z / 42.0))
		if not regions.has(region):
			regions[region] = []
		regions[region].append(transform)
	for region: Vector2i in regions:
		var model := MultiMeshInstance3D.new()
		var origin := Vector3(region.x * 42.0, 0, region.y * 42.0)
		var instances := MultiMesh.new()
		instances.transform_format = MultiMesh.TRANSFORM_3D
		instances.mesh = mesh
		instances.instance_count = regions[region].size()
		for index in range(instances.instance_count):
			var item: Transform3D = regions[region][index]
			item.origin -= origin
			instances.set_instance_transform(index, item)
		model.position = origin
		model.multimesh = instances
		model.visibility_range_end = distance
		model.visibility_range_end_margin = 8.0
		model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(model)
		if distant:
			distant_regions.append(model)
		elif distance == 74.0:
			grass_regions.append(model)
		elif distance == 98.0:
			tree_regions.append(model)

func set_detail(quality: int) -> void:
	var lod_switch: float = [66.0, 97.0, 126.0][quality]
	for trees in tree_regions:
		trees.visibility_range_end = lod_switch
		trees.visibility_range_end_margin = 0.0
	for distant in distant_regions:
		distant.visibility_range_begin = lod_switch
		distant.visibility_range_end = [147.0, 188.0, 230.0][quality]
	for plants in grass_regions:
		plants.visibility_range_end = [39.0, 62.0, 86.0][quality]
		plants.multimesh.visible_instance_count = roundi(plants.multimesh.instance_count * [0.55, 0.78, 1.0][quality])

func scatter_ground_cover(rng: RandomNumberGenerator) -> void:
	var plants: Array[Transform3D] = []
	var shrubs: Array[Transform3D] = []
	for index in range(4400):
		var x := rng.randf_range(-150.0, 150.0)
		var z := rng.randf_range(-150.0, 150.0)
		if Vector2(x, z).length() < 7 or Vector2(x + 13, z + 14).length() < 6:
			continue
		var height: float = terrain.height_at(x, z)
		if height < 3.7 or sin(x * 0.15 + cos(z * 0.12)) * cos(z * 0.12) < -0.25:
			continue
		var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * rng.randf_range(0.7, 1.6))
		if index % 12 == 0:
			shrubs.append(Transform3D(basis, Vector3(x, height - 0.03, z)))
		else:
			plants.append(Transform3D(basis, Vector3(x, height - 0.03, z)))
	batch(Forest.grass(), plants, 74.0)
	batch(Forest.brush(), shrubs, 74.0)
	scatter_boulders(rng)

func scatter_boulders(rng: RandomNumberGenerator) -> void:
	var model := SphereMesh.new()
	model.radius = 1.0
	model.height = 1.65
	model.radial_segments = 8
	model.rings = 4
	model.material = Forest.stone_material()
	var positions: Array[Transform3D] = []
	for index in range(46):
		var angle := rng.randf_range(0.0, TAU)
		var distance := rng.randf_range(73.0, 159.0)
		var p := Vector3(sin(angle) * distance, 0, cos(angle) * distance)
		p.y = terrain.height_at(p.x, p.z)
		if p.y < 3.2:
			continue
		var size := rng.randf_range(0.42, 2.25)
		var basis := Basis(Vector3.UP, angle).scaled(Vector3(size, size * 0.72, size * 0.69))
		positions.append(Transform3D(basis, p + Vector3.UP * 0.26 * size))
		if size > 1.30 and p.y > 18.0:
			var body := StaticBody3D.new()
			body.position = p
			body.collision_layer = 2
			var shape := SphereShape3D.new()
			shape.radius = size * 0.69
			var collision := CollisionShape3D.new()
			collision.shape = shape
			body.add_child(collision)
			add_child(body)
	batch(model, positions, 155.0)

func material(color: Color) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	return result

func add_pickup(id: String, kind: String, at: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = at
	body.collision_layer = 2
	body.set_meta("pickup", kind)
	body.set_meta("resource_id", id)
	add_child(body)
	resources[id] = body
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.78, 0.42, 0.49)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	if kind not in ["wood", "stone"]:
		var drop_model := Node3D.new()
		drop_model.rotation.z = PI / 2.0
		drop_model.scale = Vector3.ONE * 0.65
		body.add_child(drop_model)
		preload("res://building/models.gd").populate(drop_model, kind)
		return
	var model := MeshInstance3D.new()
	if kind == "wood":
		var log_mesh := CylinderMesh.new()
		log_mesh.top_radius = 0.13
		log_mesh.bottom_radius = 0.18
		log_mesh.height = 0.72
		log_mesh.radial_segments = 6
		log_mesh.material = Forest.bark_material()
		model.mesh = log_mesh
		model.rotation.z = PI / 2.0
	else:
		var rock := SphereMesh.new()
		rock.radial_segments = 5
		rock.rings = 2
		rock.radius = 0.24
		rock.height = 0.38
		rock.material = Forest.stone_material()
		model.mesh = rock
	body.add_child(model)

func create_outpost() -> void:
	var center := Vector3(-13, terrain.height_at(-13, -14) + 1.4, -14)
	var shelter := StaticBody3D.new()
	shelter.position = center
	shelter.collision_layer = 2
	add_child(shelter)
	var steel := Color("#4b595c")
	add_box(shelter, Vector3(0, -0.15, 0), Vector3(5, 0.3, 5), steel, true)
	add_box(shelter, Vector3(0, 2.9, 0), Vector3(5, 0.2, 5), steel, true)
	add_box(shelter, Vector3(0, 1.4, -2.4), Vector3(5, 2.8, 0.2), steel, true)
	for x in [-2.4, 2.4]:
		add_box(shelter, Vector3(x, 1.4, 0), Vector3(0.2, 2.8, 5), steel, true)
	for index in range(5):
		add_box(shelter, Vector3(0, -0.15 - index * 0.25, 2.7 + index * 0.42), Vector3(2.6, 0.34, 0.6), steel, true)
	for x in [-2.32, 2.32]:
		for z in [-2.30, 0.0, 2.30]:
			add_box(shelter, Vector3(x, 1.41, z), Vector3(0.25, 2.8, 0.16), Color("#26303a"), false)
		add_box(shelter, Vector3(x, 0.35, 0), Vector3(0.24, 0.30, 4.72), Color("#544a40"), false)
		add_box(shelter, Vector3(x, 2.57, 0), Vector3(0.25, 0.15, 4.70), Color("#44484b"), false)
	for index in range(10):
		var x := (index - 4.5) * 0.47
		add_box(shelter, Vector3(x, 2.88, 2.48), Vector3(0.20, 0.11, 0.07), Color("#ad7938") if index % 2 == 0 else Color("#25272b"), false)
	add_box(shelter, Vector3(-2.28, 1.40, -0.60), Vector3(0.24, 0.73, 0.62), Color("#7d805e"), false)
	add_box(shelter, Vector3(-2.13, 1.58, -0.60), Vector3(0.033, 0.10, 0.16), Color("#bb5237"), false)
	add_box(shelter, Vector3(-2.27, 2.25, -0.60), Vector3(0.08, 1.08, 0.07), Color("#343236"), false)
	add_box(shelter, Vector3(0, 0.04, -2.13), Vector3(2.63, 0.05, 0.32), Color("#303338"), false)
	var sign := Label3D.new()
	sign.text = "STATION 04"
	sign.position = Vector3(0, 2.55, 2.53)
	sign.font_size = 48
	sign.pixel_size = 0.006
	sign.modulate = Color("#d9c68a")
	shelter.add_child(sign)
	var warning := OmniLight3D.new()
	warning.position = Vector3(0, 2.45, -1.7)
	warning.light_color = Color("#ff432c")
	warning.light_energy = 1.8
	warning.omni_range = 5.0
	shelter.add_child(warning)
	for x in [-1.4, 1.4]:
		add_box(shelter, Vector3(x, 0.28, -1.7), Vector3(0.68, 0.56, 0.65), Color("#5d6656"), true)
	outpost = StaticBody3D.new()
	outpost.collision_layer = 2
	outpost.position = center + Vector3(0, 0.6, -1.5)
	outpost.set_meta("clue", true)
	add_child(outpost)
	add_box(outpost, Vector3.ZERO, Vector3(1.0, 1.2, 0.6), Color("#b27648"), true)

func add_box(parent: Node3D, at: Vector3, size: Vector3, color: Color, solid: bool) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material(color)
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = at
	parent.add_child(instance)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		collision.position = at
		parent.add_child(collision)

func remove_resource(id: String) -> void:
	if resources.has(id):
		resources[id].get_parent().remove_child(resources[id])
		resources[id].queue_free()
		resources.erase(id)
