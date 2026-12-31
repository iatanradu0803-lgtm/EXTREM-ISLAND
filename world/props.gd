extends Node3D

var resources: Dictionary = {}
var outpost: StaticBody3D
var terrain: Node3D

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
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.13
	trunk.bottom_radius = 0.23
	trunk.height = 2.4
	trunk.radial_segments = 5
	trunk.material = material(Color("#49372b"))
	batch(trunk, trees, 1.2)
	var crown := CylinderMesh.new()
	crown.top_radius = 0.0
	crown.bottom_radius = 1.25
	crown.height = 3.7
	crown.radial_segments = 6
	crown.material = material(Color("#284a3c"))
	batch(crown, trees, 3.0)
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
	create_outpost()

func batch(mesh: Mesh, transforms: Array[Transform3D], offset: float) -> void:
	var model := MultiMeshInstance3D.new()
	var instances := MultiMesh.new()
	instances.transform_format = MultiMesh.TRANSFORM_3D
	instances.mesh = mesh
	instances.instance_count = transforms.size()
	for index in range(transforms.size()):
		instances.set_instance_transform(index, transforms[index].translated_local(Vector3.UP * offset))
	model.multimesh = instances
	model.visibility_range_end = 210.0
	add_child(model)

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
		log_mesh.material = material(Color("#89573b"))
		model.mesh = log_mesh
		model.rotation.z = PI / 2.0
	else:
		var rock := SphereMesh.new()
		rock.radial_segments = 5
		rock.rings = 2
		rock.radius = 0.24
		rock.height = 0.38
		rock.material = material(Color("#a2aca9"))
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
