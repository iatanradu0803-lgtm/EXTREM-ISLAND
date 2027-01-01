extends Node3D

const EXTENT := 250
const CHUNK := 50
const STEP := 5
var noise := FastNoiseLite.new()

func build(world_seed: int) -> void:
	noise.seed = world_seed
	noise.frequency = 0.007
	noise.fractal_octaves = 2
	var material := ShaderMaterial.new()
	material.shader = preload("res://world/terrain_surface.gdshader")
	material.set_shader_parameter("forest", preload("res://assets/terrain/forest_ground_04_diff.jpg"))
	material.set_shader_parameter("beach", preload("res://assets/terrain/sandy_gravel_diff.jpg"))
	material.set_shader_parameter("rock", preload("res://assets/terrain/rock_boulder_cracked_diff.jpg"))
	material.set_shader_parameter("forest_normal", preload("res://assets/terrain/forest_ground_04_nor_gl.jpg"))
	material.set_shader_parameter("forest_roughness", preload("res://assets/terrain/forest_ground_04_rough.jpg"))
	material.set_shader_parameter("beach_normal", preload("res://assets/terrain/sandy_gravel_nor_gl.jpg"))
	material.set_shader_parameter("beach_roughness", preload("res://assets/terrain/sandy_gravel_rough.jpg"))
	material.set_shader_parameter("rock_normal", preload("res://assets/terrain/rock_boulder_cracked_nor_gl.jpg"))
	material.set_shader_parameter("rock_roughness", preload("res://assets/terrain/rock_boulder_cracked_rough.jpg"))
	for z in range(-EXTENT, EXTENT, CHUNK):
		for x in range(-EXTENT, EXTENT, CHUNK):
			build_chunk(x, z, material)

	var sea := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(1800, 1800)
	var ocean := ShaderMaterial.new()
	ocean.shader = preload("res://world/ocean_surface.gdshader")
	plane.material = ocean
	sea.mesh = plane
	sea.position.y = -0.15
	add_child(sea)

func height_at(x: float, z: float) -> float:
	var radius := Vector2(x, z).length()
	var coast := 19.0 - radius * 0.105
	var inland := maxf(0.0, 1.0 - radius / 234.0)
	var terrain_height := coast + noise.get_noise_2d(x, z) * (3.0 + 22.0 * inland)
	return lerpf(16.0, terrain_height, smoothstep(24.0, 62.0, radius))

func legacy_height(x: float, z: float) -> float:
	var old_noise := FastNoiseLite.new()
	old_noise.seed = noise.seed
	old_noise.frequency = 0.012
	var radius := Vector2(x, z).length()
	var inland := maxf(0.0, 1.0 - radius / 234.0)
	var height := 19.0 - radius * 0.105 + old_noise.get_noise_2d(x, z) * (4.0 + 34.0 * inland)
	return lerpf(16.0, height, smoothstep(25.0, 60.0, radius))

func build_chunk(origin_x: int, origin_z: int, material: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	for z in range(origin_z, origin_z + CHUNK, STEP):
		for x in range(origin_x, origin_x + CHUNK, STEP):
			var a := Vector2(x, z)
			var b := a + Vector2(STEP, 0)
			var c := a + Vector2(0, STEP)
			var d := a + Vector2(STEP, STEP)
			for point in [a, b, c, b, d, c]:
				add_vertex(surface, point)
	var chunk := MeshInstance3D.new()
	chunk.mesh = surface.commit()
	add_child(chunk)
	chunk.create_trimesh_collision()
	chunk.get_child(0).set_meta("ground", true)

func add_vertex(surface: SurfaceTool, point: Vector2) -> void:
	var y := height_at(point.x, point.y)
	var dx := height_at(point.x + 1.0, point.y) - height_at(point.x - 1.0, point.y)
	var dz := height_at(point.x, point.y + 1.0) - height_at(point.x, point.y - 1.0)
	surface.set_uv(point / 3.2)
	surface.set_tangent(Plane(1, dx * 0.5, 0, 1))
	surface.set_normal(Vector3(-dx, 2.0, -dz).normalized())
	surface.add_vertex(Vector3(point.x, y, point.y))
