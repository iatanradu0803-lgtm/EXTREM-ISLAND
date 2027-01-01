extends CanvasLayer

const Models = preload("res://building/models.gd")
const RiggedHands = preload("res://player/rigged_hands.gd")

var viewport := SubViewport.new()
var rig := Node3D.new()
var left_arm := Node3D.new()
var right_arm := Node3D.new()
var hands := RiggedHands.new()
var pack_open := false
var pack_mix := 0.0
var pack := Node3D.new()
var pack_flap := Node3D.new()
const Grips = preload("res://player/item_grips.gd")
const HeldTorch = preload("res://player/held_torch.gd")

var tool := Node3D.new()
var torch_model: HeldTorch
var fire_on := true
var quality := 0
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
var action_rate := 3.6
var strike_ratio := 0.4
var attack_item := ""
var breaths := 0.0
var action_kind := ""
var equip_time := 0.0
var page_motion := 0.0
var equipped := ""
var base_left := Vector3(-0.35, -0.242, -0.77)
var base_right := Vector3(0.35, -0.242, -0.77)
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
	rig.add_child(hands)
	right_arm.add_child(tool)
	tool.position = Vector3(-0.01, 0.04, -0.075)
	tool.rotation = Vector3(-0.31, 0.05, -0.27)
	rig.add_child(book)
	rig.add_child(pack)
	pack.add_child(pack_flap)
	pack_flap.position = Vector3(0, 0.11, -0.07)
	var canvas := Color("#3d4837")
	Models.mesh_box(pack, Vector3.ZERO, Vector3(0.33, 0.22, 0.18), canvas)
	Models.mesh_box(pack, Vector3(0, -0.035, 0.10), Vector3(0.25, 0.11, 0.035), canvas.lightened(0.12))
	Models.mesh_box(pack_flap, Vector3(0, 0, 0.095), Vector3(0.34, 0.035, 0.195), canvas.lightened(0.08))
	for x in [-0.105, 0.105]:
		Models.mesh_box(pack, Vector3(x, -0.03, 0.12), Vector3(0.023, 0.14, 0.019), Color("#746047"))
	pack.hide()
	create_book()
	book.hide()
	left_arm.position = base_left
	right_arm.position = base_right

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
	torch_model = null
	if id == "wood" or id == "stone":
		create_held_resource(id)
	elif id == "torch":
		torch_model = HeldTorch.new()
		tool.add_child(torch_model)
	else:
		Models.populate(tool, id)
	var grip := Grips.profile(id)
	tool.position = grip.position
	tool.rotation = grip.rotation
	tool.scale = Vector3.ONE * float(grip.scale)

func create_held_resource(id: String) -> void:
	if id == "wood":
		var bark := Models.limb(tool, Vector3.ZERO, 0.065, 0.29, Models.WOOD)
		bark.material_override = HeldTorch.Forest.bark_material()
		Models.limb(bark, Vector3.UP * 0.146, 0.047, 0.003, Models.SAND)
		Models.limb(bark, Vector3.DOWN * 0.146, 0.054, 0.003, Models.SAND)
	else:
		var stone := SphereMesh.new()
		stone.radius = 0.084
		stone.height = 0.118
		stone.radial_segments = 6
		stone.rings = 2
		Models.model(tool, stone, Vector3.ZERO, Models.STEEL).material_override = HeldTorch.Forest.stone_material()

func attack(id: String, timings: Vector2) -> void:
	action("attack")
	attack_item = id
	action_rate = 1.0 / timings.y
	strike_ratio = timings.x / timings.y

func action(kind: String) -> void:
	action_rate = 3.6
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
	pack_mix = move_toward(pack_mix, 1.0 if pack_open else 0.0, delta * 4.0)
	var packing := smoothstep(0.0, 1.0, pack_mix)
	tool.visible = blend < 0.30 and packing < 0.30
	if is_instance_valid(torch_model):
		torch_model.update_flame(delta, fire_on and tool.visible, sway, quality)
	pack.visible = packing > 0.015
	pack.position = Vector3(0, lerpf(-0.74, -0.35, packing), -1.15)
	pack.rotation.x = lerpf(0.65, 0.21, packing)
	pack_flap.rotation.x = -1.42 * smoothstep(0.28, 1.0, packing)
	book.position = Vector3(0.0, lerpf(-0.72, -0.047, blend), -1.12)
	book.rotation.x = lerpf(0.80, -0.07, blend)
	right_page.rotation.y = -2.35 * (1.0 - blend) + sin(page_motion * PI) * 1.14
	page_motion = move_toward(page_motion, 0.0, delta * 3.5)
	action_time = move_toward(action_time, 0.0, delta * action_rate)
	equip_time = move_toward(equip_time, 0.0, delta * 4.4)
	var swing := sin(action_time * PI)
	var reach := swing * 0.18
	var windup := 0.0
	var strike := 0.0
	if action_kind == "attack" and action_time > 0.0:
		var progress := 1.0 - action_time
		windup = sin(PI * clampf(progress / strike_ratio, 0.0, 1.0))
		strike = 1.0 - smoothstep(strike_ratio, 0.89, progress) if progress >= strike_ratio else smoothstep(strike_ratio * 0.60, strike_ratio, progress)
		reach = strike * (0.34 if attack_item == "spear" else 0.20) - windup * 0.08
	breaths += delta
	var breathing := sin(breaths * 2.15) * 0.007
	var axe_arc := (windup * 0.23 - strike * 0.13) if attack_item == "axe" else 0.0
	var crafting := swing if action_kind == "craft" else 0.0
	var gathering := swing if action_kind == "collect" else 0.0
	var eating := swing if action_kind == "eat" else 0.0
	var withdrawal := obstruction * 0.13
	var left_pose := base_left + Vector3(sway.x * 0.4 + 0.13 * packing + crafting * 0.14, stride + breathing - withdrawal + packing * 0.015, -0.045 * packing - crafting * 0.13)
	var holding_resource := equipped in ["wood", "stone", "berries"]
	var held_height := 0.068 if holding_resource else (0.039 if not equipped.is_empty() else 0.0)
	var right_pose := base_right + Vector3(sway.x * 0.45 - 0.13 * packing - crafting * 0.11, -stride + breathing + axe_arc - withdrawal - sin(equip_time * PI) * 0.15 + packing * 0.015 + crafting * 0.09 + held_height * (1.0 - packing) + eating * 0.31, -reach - packing * 0.045 + eating * 0.21)
	left_arm.position = left_arm.position.lerp(left_pose.lerp(book.position + Vector3(-0.32, -0.244, 0.16), blend), weight)
	right_arm.position = right_arm.position.lerp(right_pose.lerp(book.position + Vector3(0.32, -0.244, 0.16), blend), weight)
	left_arm.rotation.z = lerpf(-0.22, -0.39, blend)
	right_arm.rotation.z = lerpf(0.22 - swing * 0.54, 0.39, blend)

	var left_direction := Vector3(0.19 + 0.15 * packing, 0.11 + 0.10 * crafting, -1.0).lerp(Vector3(0.38, 0.95, -0.34), blend)
	var carry := (1.0 - maxf(blend, packing)) if holding_resource else 0.0
	var right_direction := Vector3(-0.19 - 0.15 * packing, 0.11 + 0.12 * crafting + axe_arc * 2.0, -1.0)
	right_direction = right_direction.lerp(Vector3(-0.42, 0.03, -1.0), carry).lerp(Vector3(-0.38, 0.95, -0.34), blend)
	var right_grip := float(Grips.profile(equipped).curl) + (0.70 * strike if equipped.is_empty() else 0.0)
	hands.pose(0, left_arm.position, left_direction, lerpf(-0.22, -0.5, blend), 0.20 + 0.30 * blend + 0.32 * crafting)
	hands.pose(1, right_arm.position, right_direction, lerpf(0.22 + swing * 0.12 + axe_arc * 2.8, 0.5, blend) + carry * 2.63, clampf(lerpf(right_grip, 0.46, maxf(blend, packing)) + 0.27 * gathering, 0.0, 1.0))
