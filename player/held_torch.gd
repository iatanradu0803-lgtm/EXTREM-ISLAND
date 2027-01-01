extends Node3D
const Models = preload("res://building/models.gd")
const Forest = preload("res://world/forest_mesh.gd")

var fire := Node3D.new()
var glow := OmniLight3D.new()
var sparks := CPUParticles3D.new()
var smoke := CPUParticles3D.new()
var time := 0.0

func _ready() -> void:
	var handle := Models.limb(self, Vector3.ZERO, 0.044, 0.67, Models.WOOD)
	handle.material_override = Forest.bark_material()
	var head := Models.limb(self, Vector3.UP * 0.335, 0.067, 0.16, Color("#40372a"))
	head.rotation.z = 0.12
	for i in range(5):
		var band := Models.limb(self, Vector3.UP * (0.271 + i * 0.025), 0.069 - i * 0.0016, 0.013, Color("#8c7657").darkened(i * 0.097))
		band.rotation.z = (i - 2) * 0.08
	add_child(fire)
	fire.position.y = 0.405
	var flame_material := ShaderMaterial.new()
	flame_material.shader = preload("res://player/torch_flame.gdshader")
	for angle in [0.0, PI / 3.0, -PI / 3.0]:
		var card := MeshInstance3D.new()
		var surface := QuadMesh.new()
		surface.size = Vector2(0.38, 0.58)
		card.mesh = surface
		card.material_override = flame_material
		card.rotation.y = angle
		card.position.y = 0.28
		card.scale.y = -1.0
		card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fire.add_child(card)
	add_particles(sparks, false)
	add_particles(smoke, true)
	fire.add_child(glow)
	glow.light_color = Color("#ffb166")
	glow.omni_range = 1.0
	glow.light_energy = 0.62

func add_particles(particles: CPUParticles3D, vapor: bool) -> void:
	var mesh := QuadMesh.new()
	mesh.size = Vector2.ONE * (0.068 if vapor else 0.012)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var fade := Gradient.new()
	fade.set_color(0, Color(1,1,1,0.65))
	fade.set_color(1, Color(1,1,1,0.0))
	particles.color_ramp = fade
	var shape := GradientTexture2D.new()
	var edge := Gradient.new()
	edge.set_color(0, Color(1,1,1,1))
	edge.set_color(1, Color(1,1,1,0))
	shape.gradient = edge
	shape.fill = GradientTexture2D.FILL_RADIAL
	shape.fill_from = Vector2(0.5, 0.5)
	shape.fill_to = Vector2(1.0, 0.5)
	shape.width = 32
	shape.height = 32
	material.albedo_texture = shape
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color(0.40, 0.41, 0.43, 0.25) if vapor else Color(1.0, 0.54, 0.14, 0.86)
	mesh.material = material
	particles.mesh = mesh
	particles.amount = 7 if vapor else 14
	particles.lifetime = 0.90 if vapor else 0.50
	particles.direction = Vector3.UP
	particles.spread = 22.0 if vapor else 38.0
	particles.gravity = Vector3.UP * 0.12
	particles.initial_velocity_min = 0.22
	particles.initial_velocity_max = 0.69 if vapor else 1.25
	particles.local_coords = true
	particles.position.y = 0.29
	fire.add_child(particles)

func update_flame(delta: float, lit: bool, sway: Vector2, quality: int) -> void:
	time += delta
	fire.visible = lit
	sparks.emitting = lit
	smoke.emitting = lit and quality > 0
	fire.rotation.z = clampf(-sway.x * 2.4, -0.29, 0.29)
	fire.rotation.x = clampf(-sway.y * 2.4, -0.15, 0.15)
	glow.light_energy = 0.60 + sin(time * 21.3) * 0.10 + sin(time * 13.7) * 0.08
