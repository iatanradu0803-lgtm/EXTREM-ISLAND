extends CanvasLayer

const Models = preload("res://building/models.gd")

var viewport := SubViewport.new()
var rig := Node3D.new()
var left_arm := Node3D.new()
var right_arm := Node3D.new()
var tool := Node3D.new()
var book := Node3D.new()
var page := Node3D.new()
var right_page := Node3D.new()
var illustration := Node3D.new()
var heading := Label3D.new()
var recipe_text := Label3D.new()
var footer := Label3D.new()
var description := Label3D.new()
var open := false
var visible_mix := 0.0
var action_time := 0.0
var action_kind := ""
var equip_time := 0.0
var page_motion := 0.0
var equipped := ""
var base_left := Vector3(-0.36, -0.275, -0.76)
var base_right := Vector3(0.36, -0.275, -0.76)
var player: CharacterBody3D

func _ready() -> void:
	layer = 1
	var container := SubViewportContainer.new()
	add_child(container)
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.stretch = true
	viewport.size = Vector2i(1280, 720)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)
	var scene := Node3D.new()
	viewport.add_child(scene)
	var camera := Camera3D.new()
	camera.fov = 66
	camera.near = 0.02
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	scene.add_child(camera)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-33, -22, 0)
	key.light_energy = 1.25
	scene.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(28, 170, 0)
	fill.light_energy = 0.55
	scene.add_child(fill)
	scene.add_child(rig)
	rig.add_child(left_arm)
	rig.add_child(right_arm)
	left_arm.scale = Vector3.ONE * 0.84
	right_arm.scale = Vector3.ONE * 0.84
	create_arm(left_arm, -1.0)
	create_arm(right_arm, 1.0)
	right_arm.add_child(tool)
	tool.position = Vector3(0.0, 0.14, -0.18)
	tool.rotation = Vector3(-0.88, 0.05, -0.3)
	rig.add_child(book)
	create_book()
	book.hide()
	left_arm.position = base_left
	right_arm.position = base_right

func create_arm(arm: Node3D, side: float) -> void:
	var sleeve := Models.limb(arm, Vector3(side * 0.04, -0.22, 0.18), 0.096, 0.40, Color("#293d3c"))
	sleeve.rotation.x = -0.75
	var skin := Color("#b48262")
	var forearm := Models.limb(arm, Vector3(0, -0.10, 0.05), 0.076, 0.30, skin)
	forearm.rotation.x = -0.76
	Models.mesh_box(arm, Vector3(0, 0.045, -0.087), Vector3(0.125, 0.13, 0.15), skin, 0.10 * side)
	for finger in range(4):
		Models.mesh_box(arm, Vector3((finger - 1.5) * 0.027, 0.064, -0.155), Vector3(0.024, 0.065, 0.057), skin, 0.12)
	Models.mesh_box(arm, Vector3(-side * 0.073, 0.079, -0.076), Vector3(0.050, 0.078, 0.054), skin, 0.32 * side)

func create_book() -> void:
	book.add_child(page)
	book.add_child(right_page)
	var cover := Color("#29443a")
	var paper := Color("#ded7b8")
	Models.mesh_box(page, Vector3(-0.21, 0, -0.012), Vector3(0.44, 0.47, 0.022), cover)
	Models.mesh_box(right_page, Vector3(0.21, 0, -0.012), Vector3(0.44, 0.47, 0.022), cover)
	Models.mesh_box(page, Vector3(-0.21, 0, 0.008), Vector3(0.398, 0.433, 0.023), paper)
	Models.mesh_box(right_page, Vector3(0.21, 0, 0.008), Vector3(0.398, 0.433, 0.023), paper)
	for index in range(6):
		var ring := TorusMesh.new()
		ring.inner_radius = 0.013
		ring.outer_radius = 0.021
		ring.rings = 8
		ring.ring_segments = 8
		Models.model(book, ring, Vector3(0, (index - 2.5) * 0.066, 0.027), Color("#5d6658"))
	annotate(page, heading, Vector3(-0.21, 0.145, 0.027), 42)
	annotate(right_page, recipe_text, Vector3(0.21, 0.068, 0.027), 28)
	annotate(right_page, description, Vector3(0.21, -0.058, 0.027), 22)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.width = 475
	annotate(right_page, footer, Vector3(0.21, -0.135, 0.027), 23)
	page.add_child(illustration)
	illustration.position = Vector3(-0.21, -0.015, 0.106)

func annotate(parent: Node3D, label: Label3D, at: Vector3, font_size: int) -> void:
	parent.add_child(label)
	label.position = at
	label.font_size = font_size
	label.pixel_size = 0.0007
	label.outline_size = 0
	label.modulate = Color("#202920")
	label.no_depth_test = false

func show_recipe(recipe: Dictionary, counts: Dictionary, index: int, total: int, keys: String, available: bool, turn: bool) -> void:
	heading.text = "%s\n%02d / %02d" % [recipe.category.to_upper(), index + 1, total]
	var lines: Array[String] = [recipe.name, ""]
	for item in recipe.cost:
		lines.append("%s   %d / %d" % [item.capitalize(), int(counts.get(item, 0)), int(recipe.cost[item])])
	recipe_text.text = "\n".join(lines)
	description.text = recipe.description
	footer.text = keys + ("\nReady" if available else "\nUnavailable")
	if turn:
		page_motion = 1.0
	for child in illustration.get_children():
		illustration.remove_child(child)
		child.queue_free()
	var item_model := Node3D.new()
	illustration.add_child(item_model)
	item_model.scale = Vector3.ONE * (0.25 if recipe.kind == "craft" else 0.10)
	item_model.rotation = Vector3(0.22, -0.57, -0.30)
	Models.populate(item_model, recipe.id)

func equip(id: String) -> void:
	if equipped == id:
		return
	equipped = id
	equip_time = 1.0
	for child in tool.get_children():
		tool.remove_child(child)
		child.queue_free()
	Models.populate(tool, id)
	tool.scale = Vector3.ONE * 0.5

func action(kind: String) -> void:
	action_kind = kind
	action_time = 1.0

func update_pose(delta: float, obstruction: float) -> void:
	if not is_instance_valid(player):
		return
	var moving: bool = player.playing and player.is_on_floor() and player.get_real_velocity().length() > 0.4
	var sprinting: bool = moving and player.get_real_velocity().length() > 5.2
	var amplitude := 0.037 if sprinting else 0.017
	var stride := sin(player.gait) * amplitude if moving else 0.0
	var sway: Vector2 = player.mouse_sway
	var weight := minf(delta * 12.0, 1.0)
	visible_mix = move_toward(visible_mix, 1.0 if open else 0.0, delta * 4.7)
	var blend := smoothstep(0.0, 1.0, visible_mix)
	book.visible = blend > 0.01
	tool.visible = blend < 0.30
	book.position = Vector3(0.0, lerpf(-0.72, -0.047, blend), -1.12)
	book.rotation.x = lerpf(0.80, -0.07, blend)
	right_page.rotation.y = -2.35 * (1.0 - blend) + sin(page_motion * PI) * 1.14
	page_motion = move_toward(page_motion, 0.0, delta * 3.5)
	action_time = move_toward(action_time, 0.0, delta * 3.6)
	equip_time = move_toward(equip_time, 0.0, delta * 4.4)
	var swing := sin(action_time * PI)
	var reach := swing * (0.29 if action_kind == "attack" else 0.18)
	var withdrawal := obstruction * 0.13
	var left_pose := base_left + Vector3(sway.x * 0.4, stride - withdrawal, 0.0)
	var right_pose := base_right + Vector3(sway.x * 0.45, -stride - withdrawal - sin(equip_time * PI) * 0.19, -reach)
	left_arm.position = left_arm.position.lerp(left_pose.lerp(book.position + Vector3(-0.32, -0.244, 0.16), blend), weight)
	right_arm.position = right_arm.position.lerp(right_pose.lerp(book.position + Vector3(0.32, -0.244, 0.16), blend), weight)
	left_arm.rotation.z = lerpf(-0.22, -0.39, blend)
	right_arm.rotation.z = lerpf(0.22 - swing * 0.54, 0.39, blend)
