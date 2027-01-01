extends RefCounted

const WOOD := Color("#694630")
const STEEL := Color("#87968d")
const SAND := Color("#b49a65")

static func mesh_box(parent: Node3D, at: Vector3, size: Vector3, color: Color, tilt := 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return model(parent, mesh, at, color, tilt)

static func limb(parent: Node3D, at: Vector3, width: float, length: float, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = width * 0.8
	mesh.bottom_radius = width
	mesh.height = length
	mesh.radial_segments = 8
	return model(parent, mesh, at, color)

static func model(parent: Node3D, mesh: Mesh, at: Vector3, color: Color, tilt := 0.0) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	instance.material_override = material
	instance.mesh = mesh
	instance.position = at
	instance.rotation.z = tilt
	parent.add_child(instance)
	return instance

static func block(parent: Node3D, at: Vector3, size: Vector3, color: Color, solid: bool, tilt := 0.0) -> void:
	mesh_box(parent, at, size, color, tilt)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		collision.position = at
		collision.rotation.z = tilt
		parent.add_child(collision)

static func populate(parent: Node3D, id: String, solid := false) -> void:
	match id:
		"berries":
			var berry := SphereMesh.new()
			berry.radius = 0.066
			berry.height = 0.13
			berry.radial_segments = 8
			berry.rings = 4
			for i in range(5):
				var angle := TAU * i / 5.0
				model(parent, berry, Vector3(cos(angle) * 0.065, (i % 2) * 0.045, sin(angle) * 0.065), Color("#934252"))
		"wood":
			limb(parent, Vector3.ZERO, 0.11, 0.40, WOOD)
		"stone":
			mesh_box(parent, Vector3.ZERO, Vector3(0.21, 0.16, 0.18), STEEL, 0.2)
		"axe", "spear", "torch":
			limb(parent, Vector3.ZERO, 0.045, 0.65 if id != "spear" else 1.05, WOOD)
			if id == "axe":
				mesh_box(parent, Vector3(0.06, 0.27, 0), Vector3(0.25, 0.14, 0.10), STEEL, 0.2)
			elif id == "spear":
				var blade := CylinderMesh.new()
				blade.top_radius = 0.0
				blade.bottom_radius = 0.08
				blade.height = 0.24
				blade.radial_segments = 4
				model(parent, blade, Vector3(0, 0.57, 0), STEEL)
			else:
				limb(parent, Vector3(0, 0.31, 0), 0.072, 0.17, Color("#695441"))
		"campfire":
			for index in range(8):
				var angle := index * TAU / 8.0
				mesh_box(parent, Vector3(cos(angle) * 0.45, 0.12, sin(angle) * 0.45), Vector3(0.22, 0.22, 0.22), STEEL)
			mesh_box(parent, Vector3(0, 0.14, 0), Vector3(0.68, 0.18, 0.22), WOOD)
			mesh_box(parent, Vector3(0, 0.23, 0), Vector3(0.22, 0.14, 0.66), WOOD)
			block(parent, Vector3(0, 0.36, 0), Vector3(0.55, 0.7, 0.55), Color("#e98a3c"), solid)
		"shelter":
			for x in [-1.0, 1.0]:
				for z in [-0.85, 0.85]:
					block(parent, Vector3(x, 0.94, z), Vector3(0.16, 1.88, 0.16), WOOD, solid)
			block(parent, Vector3(0, 1.98, 0), Vector3(2.5, 0.16, 2.15), SAND, solid, 0.20)
			block(parent, Vector3(0, 0.75, -0.88), Vector3(2.1, 1.5, 0.14), WOOD, solid)
		"cache":
			block(parent, Vector3(0, 0.28, 0), Vector3(0.9, 0.56, 0.62), WOOD, solid)
			mesh_box(parent, Vector3(0, 0.58, 0), Vector3(0.96, 0.09, 0.68), SAND)
			for x in [-0.31, 0.31]:
				mesh_box(parent, Vector3(x, 0.29, 0.32), Vector3(0.075, 0.55, 0.035), STEEL)
		"wall":
			for index in range(9):
				block(parent, Vector3((index - 4) * 0.22, 0.89, 0), Vector3(0.21, 1.78 + (index % 2) * 0.08, 0.19), WOOD, solid)
			mesh_box(parent, Vector3(0, 0.82, 0.12), Vector3(2.0, 0.14, 0.12), SAND)
		"alarm":
			for x in [-0.48, 0.48]:
				block(parent, Vector3(x, 0.25, 0), Vector3(0.12, 0.50, 0.14), WOOD, solid)
			block(parent, Vector3(0, 0.22, 0), Vector3(1.0, 0.055, 0.08), SAND, false)
			if solid:
				var target := CollisionShape3D.new()
				var shape := BoxShape3D.new()
				shape.size = Vector3(0.7, 0.22, 0.11)
				target.shape = shape
				target.position.y = 0.23
				parent.add_child(target)

static func footprint(id: String) -> Vector2:
	match id:
		"shelter": return Vector2(1.25, 1.1)
		"wall": return Vector2(1.02, 0.23)
		"cache": return Vector2(0.51, 0.38)
		"alarm": return Vector2(0.59, 0.27)
	return Vector2(0.60, 0.60)
