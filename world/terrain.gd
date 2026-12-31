extends Node3D

const EXTENT := 250
const CHUNK := 50
const STEP := 5
var noise := FastNoiseLite.new()

func build(world_seed: int) -> void:
	noise.seed = world_seed
	noise.frequency = 0.007
	noise.fractal_octaves = 2
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	for z in range(-EXTENT, EXTENT, CHUNK):
		for x in range(-EXTENT, EXTENT, CHUNK):
			build_chunk(x, z, material)

	var sea := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(1800, 1800)
	var ocean := StandardMaterial3D.new()
	ocean.albedo_color = Color("#22566a")
	ocean.roughness = 0.35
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
	var sand := Color("#c0a475")
	var grass := Color("#45664b")
	var rock := Color("#636c68")
	var color := sand.lerp(grass, smoothstep(0.8, 4.0, y))
	color = color.lerp(rock, smoothstep(19.0, 39.0, y))
	var patches := noise.get_noise_2d(point.x * 4.7 + 427.0, point.y * 4.7)
	surface.set_color(color.lerp(Color("#333d30"), clampf((patches + 0.3) * 0.33, 0.0, 0.32)))
	surface.set_normal(Vector3(-dx, 2.0, -dz).normalized())
	surface.add_vertex(Vector3(point.x, y, point.y))
