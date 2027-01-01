extends RefCounted

static var bark_cache: ArrayMesh
static var needle_cache: ArrayMesh
static var grass_cache: ArrayMesh
static var brush_cache: ArrayMesh
static var far_cache: ArrayMesh

static func bark_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = preload("res://assets/terrain/pine_bark_diff.jpg")
	material.normal_enabled = true
	material.normal_texture = preload("res://assets/terrain/pine_bark_nor_gl.jpg")
	material.roughness_texture = preload("res://assets/terrain/pine_bark_rough.jpg")
	return material

static func stone_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = preload("res://assets/terrain/rock_boulder_cracked_diff.jpg")
	material.normal_enabled = true
	material.normal_texture = preload("res://assets/terrain/rock_boulder_cracked_nor_gl.jpg")
	material.roughness_texture = preload("res://assets/terrain/rock_boulder_cracked_rough.jpg")
	return material

static func pine() -> Array[ArrayMesh]:
	if bark_cache:
		return [bark_cache, needle_cache]
	var bark := SurfaceTool.new()
	bark.begin(Mesh.PRIMITIVE_TRIANGLES)
	bark.set_material(bark_material())
	var needles := SurfaceTool.new()
	needles.begin(Mesh.PRIMITIVE_TRIANGLES)
	var material := ShaderMaterial.new()
	material.shader = preload("res://world/foliage.gdshader")
	needles.set_material(material)
	branch(bark, Vector3.ZERO, Vector3(0.06, 6.4, -0.07), 0.19, 0.025, 7)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9662
	for tier in range(7):
		var height := 1.35 + tier * 0.67
		for index in range(5):
			var angle := index * TAU / 5.0 + tier * 0.78 + rng.randf_range(-0.15, 0.15)
			var direction := Vector3(cos(angle), 0, sin(angle))
			var lateral := Vector3(-direction.z, 0, direction.x)
			var length := (1.63 - tier * 0.18) * rng.randf_range(0.75, 1.25)
			var root := Vector3(0.03, height, -0.03)
			var tip := root + direction * length + Vector3.UP * rng.randf_range(0.27, 0.48)
			branch(bark, root, tip, 0.049, 0.008, 4)
			for twig in range(4):
				var center := root.lerp(tip, 0.32 + twig * 0.19)
				var width := length * (0.34 - twig * 0.047)
				card(needles, center, tip + direction * 0.18, lateral * width + Vector3.UP * 0.11)
				card(needles, center - lateral * width * 0.55, center + direction * length * 0.39 + Vector3.UP * 0.23, Vector3.UP * width)
				if twig < 3:
					card(needles, center, center + direction * length * 0.47 + lateral * width, lateral * width * 0.63 + Vector3.UP * width * 0.43)
	bark.generate_normals()
	bark.generate_tangents()
	needles.generate_normals()
	bark_cache = bark.commit()
	needle_cache = needles.commit()
	return [bark_cache, needle_cache]

static func distant_pine() -> ArrayMesh:
	if far_cache:
		return far_cache
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var material := ShaderMaterial.new()
	material.shader = preload("res://world/foliage.gdshader")
	material.set_shader_parameter("foliage_tint", Vector3(0.20, 0.31, 0.18))
	material.set_shader_parameter("cutoff", 0.31)
	mesh.set_material(material)
	for tier in range(6):
		var height := 1.15 + tier * 0.71
		var radius := 1.48 - tier * 0.19
		for i in range(3):
			var angle := TAU * i / 3.0 + tier * 0.39
			var axis := Vector3(cos(angle), 0.0, sin(angle)) * radius
			quad(mesh, Vector3.UP * height - axis, Vector3.UP * height + axis,
				Vector3.UP * (height + 0.94) + axis * 0.33, Vector3.UP * (height + 0.94) - axis * 0.33)
	mesh.generate_normals()
	far_cache = mesh.commit()
	return far_cache

static func grass() -> ArrayMesh:
	if grass_cache:
		return grass_cache
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var material := ShaderMaterial.new()
	material.shader = preload("res://world/foliage.gdshader")
	material.set_shader_parameter("foliage_tint", Vector3(0.33, 0.43, 0.20))
	material.set_shader_parameter("cutoff", 0.37)
	surface.set_material(material)
	for index in range(5):
		var angle := index * TAU / 5.0
		var forward := Vector3(cos(angle), 0, sin(angle))
		card(surface, forward * 0.12, forward * 0.30 + Vector3.UP * (0.25 + float(index % 3) * 0.09), Vector3(-forward.z, 0, forward.x) * 0.12)
	surface.generate_normals()
	grass_cache = surface.commit()
	return grass_cache

static func brush() -> ArrayMesh:
	if brush_cache:
		return brush_cache
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var material := ShaderMaterial.new()
	material.shader = preload("res://world/foliage.gdshader")
	material.set_shader_parameter("foliage_tint", Vector3(0.23, 0.39, 0.15))
	material.set_shader_parameter("cutoff", 0.29)
	surface.set_material(material)
	for leaf in range(8):
		var angle := leaf * TAU / 8.0
		var forward := Vector3(cos(angle), 0.0, sin(angle))
		var across := Vector3(-forward.z, 0, forward.x) * (0.23 - float(leaf % 2) * 0.04)
		var stem := forward * 0.09
		var middle := forward * 0.36 + Vector3.UP * 0.37
		var tip := forward * 0.63 + Vector3.UP * (0.26 + 0.1 * (leaf % 3))
		card(surface, stem, middle, across * 0.75)
		card(surface, middle - forward * 0.19, tip, across)
	surface.generate_normals()
	brush_cache = surface.commit()
	return brush_cache

static func card(surface: SurfaceTool, start: Vector3, end: Vector3, across: Vector3) -> void:
	quad(surface, start - across * 0.40, start + across * 0.40, end + across * 0.55, end - across * 0.55)

static func branch(surface: SurfaceTool, a: Vector3, b: Vector3, width_a: float, width_b: float, sides: int) -> void:
	var direction := (b - a).normalized()
	var x := direction.cross(Vector3.FORWARD).normalized()
	var y := direction.cross(x).normalized()
	for side in range(sides):
		var theta := side * TAU / sides
		var next := (side + 1) * TAU / sides
		var p := x * cos(theta) + y * sin(theta)
		var q := x * cos(next) + y * sin(next)
		quad(surface, a + p * width_a, a + q * width_a, b + q * width_b, b + p * width_b)

static func quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for vertex in [[a, Vector2(0,0)], [b, Vector2(1,0)], [c, Vector2(1,1)], [a, Vector2(0,0)], [c, Vector2(1,1)], [d, Vector2(0,1)]]:
		surface.set_uv(vertex[1])
		surface.add_vertex(vertex[0])
