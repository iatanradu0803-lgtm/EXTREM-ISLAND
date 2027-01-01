extends Node3D

const Terrain = preload("res://world/terrain.gd")
const Controller = preload("res://player/controller.gd")
const Props = preload("res://world/props.gd")
const Saves = preload("res://saves/store.gd")
const ITEMS = preload("res://inventory/items.json")
const RECIPES = preload("res://crafting/recipes.json")
const FieldKit = preload("res://ui/field_kit.gd")
const GENERATOR_VERSION := 2

const Vitals = preload("res://survival/vitals.gd")
const Forage = preload("res://world/forage.gd")
const IslandAudio = preload("res://audio/island_audio.gd")

const AdminPanel = preload("res://ui/admin_panel.gd")
var admin: AdminPanel

const Hotbar = preload("res://ui/hotbar.gd")

var kit: FieldKit
var hotbar: Hotbar
var dropped: Dictionary = {}
var next_drop_id := 0
var vitals := Vitals.new()
var forage: Forage
var island_audio: IslandAudio
var survival_bars: Array[ProgressBar] = []
var survival_labels: Array[Label] = []
var survival_tick := 0.0
var next_chop := 0.0
const SETTINGS_PATH := "user://graphics.cfg"

var menu := CanvasLayer.new()
var hud := CanvasLayer.new()
var seed_field := LineEdit.new()
var menu_status := Label.new()
var resume_button: Button
var load_button: Button
var save_button: Button
var status := Label.new()
var prompt := Label.new()
var crosshair := Label.new()
var inventory_label := Label.new()
var inventory: Dictionary = {}
var removed: Array = []
var fires: Array = []
var clue_found := false
var world: Terrain
var props: Props
var player: Controller
var sun: DirectionalLight3D
var sky_surface: ShaderMaterial
var daylight := 0.0
var rainy := false
var rain: CPUParticles3D
var infinite_resources := false
var world_seed := 0
var graphics := ConfigFile.new()
var warmup_started := 0
var measure_started := 0
var measured_frames := 0
var benchmark := false

func _ready() -> void:
	for binding in [["forward", KEY_W], ["back", KEY_S], ["left", KEY_A], ["right", KEY_D], ["sprint", KEY_SHIFT], ["jump", KEY_SPACE], ["interact", KEY_E], ["craft", KEY_C], ["build", KEY_B], ["save_world", KEY_F5], ["crouch", KEY_CTRL], ["inventory", KEY_I], ["page_previous", KEY_Q], ["page_next", KEY_R], ["rotate_blueprint", KEY_R]]:
		bind_key(binding[0], binding[1])
	create_lighting()
	create_menu()
	for index in range(Hotbar.SIZE):
		bind_key("slot_%d" % (index + 1), KEY_1 + index)
	bind_key("drop_stack", KEY_G)
	bind_key("admin_mode", KEY_F10)
	create_hud()
	bind_mouse("primary", MOUSE_BUTTON_LEFT)
	bind_mouse("secondary", MOUSE_BUTTON_RIGHT)
	kit = FieldKit.new()
	add_child(kit)
	kit.setup(self, hud)
	admin = AdminPanel.new()
	hud.add_child(admin)
	admin.grant_requested.connect(admin_grant)
	admin.protection_requested.connect(set_god_mode)
	admin.close_requested.connect(set_admin_open.bind(false))
	admin.test_command.connect(admin_command)
	menu.layer = 4
	island_audio = IslandAudio.new()
	add_child(island_audio)
	graphics.load(SETTINGS_PATH)
	apply_graphics()
	if "--benchmark" in OS.get_cmdline_user_args():
		graphics.set_value("video", "quality", 0)
		graphics.set_value("video", "fps", 0)
		graphics.set_value("video", "display", 0)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		start_world(1847, {})
		get_window().size = Vector2i(1920, 1080)
		print("BENCHMARK viewport=", get_viewport().get_visible_rect().size, " adapter=", RenderingServer.get_video_adapter_name())
		warmup_started = Time.get_ticks_usec()
		benchmark = true

func bind_key(action: StringName, code: Key) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	var key := InputEventKey.new()
	key.physical_keycode = code
	InputMap.action_add_event(action, key)

func bind_mouse(action: StringName, button_index: MouseButton) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	var event := InputEventMouseButton.new()
	event.button_index = button_index
	InputMap.action_add_event(action, event)

func create_lighting() -> void:
	var scene_environment := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode = Environment.BG_SKY
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color("#acc5df")
	var sky := Sky.new()
	sky_surface = ShaderMaterial.new()
	sky_surface.shader = preload("res://world/island_sky.gdshader")
	sky.sky_material = sky_surface
	sky.process_mode = Sky.PROCESS_MODE_REALTIME
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	settings.sky = sky
	settings.fog_enabled = true
	settings.fog_light_color = Color("#708792")
	settings.fog_density = 0.0040
	scene_environment.environment = settings
	add_child(scene_environment)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -28, 0)
	add_child(sun)

func button(panel: Container, caption: String, action: Callable) -> Button:
	var control := Button.new()
	control.text = caption
	control.pressed.connect(action)
	panel.add_child(control)
	return control

func create_menu() -> void:
	add_child(menu)
	var root := CenterContainer.new()
	menu.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame := PanelContainer.new()
	root.add_child(frame)
	var margins := MarginContainer.new()
	for side in ["top", "bottom", "left", "right"]:
		margins.add_theme_constant_override("margin_" + side, 22)
	frame.add_child(margins)
	var panel := VBoxContainer.new()
	panel.custom_minimum_size.x = 320
	panel.add_theme_constant_override("separation", 10)
	margins.add_child(panel)
	var title := Label.new()
	title.text = "EXTREM ISLAND"
	title.add_theme_font_size_override("font_size", 32)
	panel.add_child(title)
	seed_field.placeholder_text = "World seed (optional)"
	panel.add_child(seed_field)
	button(panel, "New Game", new_world)
	resume_button = button(panel, "Resume", set_playing.bind(true))
	load_button = button(panel, "Load saved world", load_world)
	save_button = button(panel, "Save world", save_world)
	for setting in [["Quality", ["Low", "Medium", "High"], "quality", 1], ["Display", ["Windowed", "Fullscreen"], "display", 0], ["FOV", ["70°", "78°", "90°", "100°"], "fov", 1], ["FPS limit", ["Unlimited", "60", "120"], "fps", 1]]:
		var label := Label.new()
		label.text = setting[0]
		panel.add_child(label)
		var options := OptionButton.new()
		for value in setting[1]:
			options.add_item(value)
		graphics.load(SETTINGS_PATH)
		options.select(clampi(int(graphics.get_value("video", setting[2], setting[3])), 0, options.item_count - 1))
		options.item_selected.connect(change_setting.bind(setting[2]))
		panel.add_child(options)
	menu_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(menu_status)
	button(panel, "Exit", get_tree().quit)
	refresh_menu()

func create_hud() -> void:
	add_child(hud)
	var layout := Control.new()
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(layout)
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.add_child(crosshair)
	crosshair.text = "+"
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.position -= crosshair.get_minimum_size() / 2.0
	layout.add_child(inventory_label)
	inventory_label.position = Vector2(18, 14)
	layout.add_child(status)
	status.position = Vector2(18, 48)
	layout.add_child(prompt)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.offset_top = -76
	create_survival_hud(layout)
	hotbar = Hotbar.new()
	layout.add_child(hotbar)
	hotbar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	hotbar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hotbar.offset_left = -200
	hotbar.offset_right = 200
	hotbar.offset_top = -105
	hotbar.offset_bottom = -11
	hud.hide()

func create_survival_hud(layout: Control) -> void:
	var panel := VBoxContainer.new()
	panel.position = Vector2(18, 83)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_constant_override("separation", 3)
	layout.add_child(panel)
	for color in [Color("#da6661"), Color("#75bfde"), Color("#e3b16f"), Color("#be8bb5"), Color("#a7c387")]:
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(row)
		var bar := ProgressBar.new()
		bar.max_value = 100
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(118, 8)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fill := StyleBoxFlat.new()
		fill.bg_color = color
		fill.set_corner_radius_all(3)
		bar.add_theme_stylebox_override("fill", fill)
		var background := StyleBoxFlat.new()
		background.bg_color = Color(0.06, 0.08, 0.08, 0.83)
		background.set_corner_radius_all(3)
		bar.add_theme_stylebox_override("background", background)
		row.add_child(bar)
		survival_bars.append(bar)
		var label := Label.new()
		label.add_theme_font_size_override("font_size", 13)
		label.add_theme_color_override("font_shadow_color", Color.BLACK)
		label.add_theme_constant_override("shadow_offset_y", 1)
		row.add_child(label)
		survival_labels.append(label)

func update_survival_hud() -> void:
	var values := [vitals.health, vitals.hydration, (vitals.temperature - 31.0) / 6.0 * 100.0, vitals.food, vitals.stamina]
	var labels := ["Health %d" % roundi(vitals.health), "Hydration %d" % roundi(vitals.hydration), "Body %.1f°C%s" % [vitals.temperature, " · Cold" if vitals.temperature < 35.0 else ""], "Food %d" % roundi(vitals.food), "Stamina %d" % roundi(vitals.stamina)]
	for index in range(survival_bars.size()):
		survival_bars[index].value = values[index]
		survival_labels[index].text = labels[index]

func refresh_menu() -> void:
	resume_button.visible = player != null
	save_button.visible = player != null
	load_button.disabled = Saves.read().is_empty()

func change_setting(value: int, key: String) -> void:
	graphics.set_value("video", key, value)
	if graphics.save(SETTINGS_PATH) != OK:
		menu_status.text = "Could not save settings."
	apply_graphics()

func apply_graphics() -> void:
	var quality := clampi(int(graphics.get_value("video", "quality", 1)), 0, 2)
	sun.shadow_enabled = quality > 0
	kit.view.quality = quality
	if is_instance_valid(props):
		props.set_detail(quality)
	sun.directional_shadow_max_distance = 55.0 if quality == 1 else 120.0
	var window := get_window()
	window.mode = Window.MODE_FULLSCREEN if graphics.get_value("video", "display", 0) == 1 else Window.MODE_WINDOWED
	Engine.max_fps = [0, 60, 120][clampi(int(graphics.get_value("video", "fps", 1)), 0, 2)]
	if player != null:
		player.camera.fov = [70.0, 78.0, 90.0, 100.0][clampi(int(graphics.get_value("video", "fov", 1)), 0, 3)]
		player.camera.far = [260.0, 450.0, 650.0][quality]

func new_world() -> void:
	var seed_text := seed_field.text.strip_edges()
	var chosen := randi() if seed_text.is_empty() else seed_text.hash()
	if seed_text.is_valid_int():
		chosen = seed_text.to_int()
	start_world(chosen, {})

func start_world(chosen: int, data: Dictionary) -> void:
	if world != null:
		remove_child(world)
		world.queue_free()
		remove_child(player)
		player.queue_free()
	world_seed = chosen
	inventory = data.get("inventory", {}).duplicate()
	dropped = data.get("dropped", {}).duplicate(true)
	next_drop_id = int(data.get("next_drop_id", 0))
	removed = data.get("removed", []).duplicate()
	fires = []
	daylight = float(data.get("daylight", 0.0))
	rainy = bool(data.get("rainy", false))
	infinite_resources = false
	clue_found = bool(data.get("clue", false))
	world = Terrain.new()
	add_child(world)
	world.build(world_seed)
	props = Props.new()
	world.add_child(props)
	props.populate(world, world_seed)
	for id in dropped:
		spawn_drop(id, dropped[id])
	var prior_drops := dropped.size()
	migrate_inventory(str(data.get("equipped", "axe")))
	var overflow_moved := dropped.size() > prior_drops
	hotbar.restore(data.get("hotbar", []), inventory)
	forage = Forage.new()
	world.add_child(forage)
	forage.populate(world, world_seed, data.get("trees", {}))
	island_audio.connect_spring(forage.spring)
	vitals.god_mode = false
	vitals.restore(data.get("vitals", {}))
	admin.hide()
	survival_tick = 0.0
	next_chop = 0.0
	update_survival_hud()
	for id in removed:
		props.remove_resource(id)
	for location in data.get("fires", []):
		if location is Array and location.size() == 3:
			var fire_at := array_to_vector(location)
			if int(data.get("generator", 1)) < GENERATOR_VERSION:
				fire_at.y = world.height_at(fire_at.x, fire_at.z)
			spawn_fire(fire_at)
	player = Controller.new()
	player.position = array_to_vector(data.position) if data.has("position") else spawn_point()
	if data.has("position") and int(data.get("generator", 1)) < GENERATOR_VERSION:
		var at := player.position
		var ground := world.height_at(at.x, at.z)
		player.position.y = ground + clampf(at.y - world.legacy_height(at.x, at.z), 0.96, 3.0)
	player.collision_layer = 4
	player.collision_mask = 3
	add_child(player)
	create_rain()
	player.rotation.y = float(data.get("yaw", 0))
	player.camera.rotation.x = float(data.get("pitch", 0))
	kit.reset(data)
	status.text = "Extra items are beside the starting point." if overflow_moved else "F5 Save   ·   C Craft axe"
	update_inventory()
	apply_graphics()
	set_playing(true)

func spawn_point() -> Vector3:
	return Vector3(0, world.height_at(0.0, 0.0) + 1.3, 0)

func array_to_vector(values: Array) -> Vector3:
	return Vector3(float(values[0]), float(values[1]), float(values[2]))

func save_world() -> void:
	var p := player.position
	var snapshot := {"version": Saves.VERSION, "seed": str(world_seed), "position": [p.x, p.y, p.z], "yaw": player.rotation.y, "pitch": player.camera.rotation.x, "inventory": inventory, "removed": removed, "fires": fires, "daylight": daylight, "clue": clue_found}
	snapshot["generator"] = GENERATOR_VERSION
	snapshot["rainy"] = rainy
	snapshot["vitals"] = vitals.snapshot()
	snapshot["trees"] = forage.damage.duplicate()
	write_inventory_state(snapshot)
	kit.serialize(snapshot)
	var result := Saves.write(snapshot)
	status.text = "World saved." if result == OK else "Save failed (%s)." % error_string(result)
	menu_status.text = status.text
	refresh_menu()

func load_world() -> void:
	var data := Saves.read()
	if data.is_empty():
		menu_status.text = "No readable save."
		return
	start_world(data.seed.to_int(), data)

func set_playing(playing: bool) -> void:
	if not playing:
		kit.close_panels()
		kit.cancel_preview()
	player.playing = playing
	menu.visible = not playing
	hud.visible = playing
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if playing else Input.MOUSE_MODE_VISIBLE
	if not playing:
		refresh_menu()

func looked_at(distance: float = 5.0) -> Dictionary:
	var origin := player.camera.global_position
	var ray := PhysicsRayQueryParameters3D.create(origin, origin - player.camera.global_basis.z * distance, 3)
	ray.exclude = [player.get_rid()]
	return world.get_world_3d().direct_space_state.intersect_ray(ray)

func interact(hit: Dictionary) -> void:
	if hit.is_empty():
		return
	var body: Node3D = hit.collider
	if kit.interact(body):
		return
	if body.has_meta("fresh_water"):
		if vitals.drink():
			status.text = "You drank from the spring."
			kit.view.action("use")
			update_survival_hud()
		else:
			status.text = "Hydration is full."
		return
	if body.has_meta("pickup"):
		kit.view.action("collect")
		var kind: String = body.get_meta("pickup")
		var id: String = body.get_meta("resource_id")
		var yield_count := int(body.get_meta("stack_count", 2 if kind == "wood" and kit.equipped == "axe" else 1))
		if not collect_stack(kind, yield_count):
			status.text = "All four slots are full. Drop a stack with %s." % kit.key_for("drop_stack")
			return
		status.text = "Collected %d %s." % [yield_count, ITEMS.data[kind].name]
		if dropped.has(id):
			dropped.erase(id)
		else:
			removed.append(id)
		props.remove_resource(id)
		update_inventory()
	elif body.has_meta("clue"):
		clue_found = true
		status.text = "Station 04 log: power failed at dusk. The lower hatch was sealed from inside."

func chop_tree(body: StaticBody3D) -> void:
	if kit.equipped != "axe":
		status.text = "Equip a stone axe to chop this pine."
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now < next_chop:
		return
	var strikes := forage.chop(body, player.global_position)
	if strikes == 0:
		return
	next_chop = now + 0.23
	island_audio.chop(strikes == 3)
	if strikes == 3:
		if collect_stack("wood", 6):
			update_inventory()
			status.text = "Pine felled. Collected 6 wood."
		else:
			add_drop("wood", 6, body.position + Vector3(0.65, 0, 0.4))
			status.text = "Pine felled. Wood left on the ground."
	else:
		status.text = "Chopping pine · %d / 3" % strikes

func collect_stack(id: String, count: int) -> bool:
	if not can_add_stack(id) or count <= 0:
		return false
	inventory[id] = int(inventory.get(id, 0)) + count
	return true

func can_add_stack(id: String, costs: Dictionary = {}) -> bool:
	var used := 0
	for key in inventory:
		if int(inventory[key]) - int(costs.get(key, 0)) <= 0:
			continue
		if key == id:
			return true
		used += 1
	return used < Hotbar.SIZE

func migrate_inventory(preferred: String) -> void:
	var keep: Array[String] = []
	if int(inventory.get(preferred, 0)) > 0:
		keep.append(preferred)
	for id in inventory.keys():
		var count := int(inventory[id])
		if count <= 0 or keep.has(id):
			continue
		if keep.size() < Hotbar.SIZE:
			keep.append(id)
		else:
			add_drop(id, count, Vector3(2.0 + dropped.size() * 0.8, 0, 2.2))
			inventory.erase(id)

func spawn_drop(id: String, data: Dictionary) -> void:
	props.add_pickup(id, data.kind, array_to_vector(data.position))
	props.resources[id].set_meta("stack_count", int(data.count))

func add_drop(kind: String, count: int, at: Vector3) -> void:
	var id := "drop_%d" % next_drop_id
	next_drop_id += 1
	at.y = world.height_at(at.x, at.z) + 0.23
	var data := {"kind":kind, "count":count, "position":[at.x,at.y,at.z]}
	dropped[id] = data
	spawn_drop(id, data)

func write_inventory_state(snapshot: Dictionary) -> void:
	snapshot["dropped"] = dropped.duplicate(true)
	snapshot["next_drop_id"] = next_drop_id
	snapshot["hotbar"] = hotbar.slots.duplicate()

func drop_equipped() -> void:
	var id := kit.equipped
	if id.is_empty() or int(inventory.get(id, 0)) <= 0:
		return
	drop_stack(id, int(inventory[id]))

func drop_stack(id: String, amount: int) -> void:
	var count := mini(int(inventory.get(id, 0)), amount)
	if count <= 0:
		return
	var at := player.position - player.global_basis.z * 1.65
	add_drop(id, count, at)
	inventory[id] -= count
	if int(inventory[id]) == 0:
		inventory.erase(id)
	update_inventory()
	status.text = "Dropped %d × %s" % [count, ITEMS.data[id].name]

func refresh_hotbar() -> void:
	var key_names: Array[String] = []
	for index in range(Hotbar.SIZE):
		key_names.append(kit.key_for("slot_%d" % (index + 1)))
	hotbar.redraw(inventory, kit.equipped, key_names)

func update_inventory() -> void:
	hotbar.reconcile(inventory)
	if not kit.equipped.is_empty() and int(inventory.get(kit.equipped, 0)) <= 0:
		kit.set_equipped("")
	refresh_hotbar()
	inventory_label.text = "SEED %s    WOOD %d    STONE %d    AXE %d" % [world_seed, inventory.get("wood", 0), inventory.get("stone", 0), inventory.get("axe", 0)]

func pay(recipe: String) -> bool:
	if infinite_resources:
		return true
	var cost: Dictionary = RECIPES.data[recipe]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			return false
	for item in cost:
		inventory[item] = int(inventory[item]) - int(cost[item])
	return true

func craft_axe() -> void:
	if int(inventory.get("axe", 0)) > 0:
		status.text = "Stone axe already crafted."
	elif can_add_stack("axe", {} if infinite_resources else RECIPES.data["axe"]) and pay("axe"):
		collect_stack("axe", 1)
		kit.set_equipped("axe")
		kit.view.action("craft")
		status.text = "Stone axe crafted. It doubles wood collected from logs."
		update_inventory()
	else:
		status.text = "Stone axe needs 2 wood, 2 stone and a free slot after crafting."

func build_fire(hit: Dictionary) -> void:
	if hit.is_empty() or hit.collider.get_parent().get_parent() != world or hit.normal.y < 0.8 or hit.position.y < 0.25 or hit.position.distance_to(player.position) < 1.4:
		status.text = "Aim at dry, level ground within reach."
		return
	var at: Vector3 = hit.position
	for placed in fires:
		if at.distance_to(array_to_vector(placed)) < 1.5:
			status.text = "Leave room around existing fires."
			return
	if not pay("campfire"):
		status.text = "Campfire needs 3 wood and 2 stone."
		return
	spawn_fire(at)
	status.text = "Campfire built."
	update_inventory()

func spawn_fire(at: Vector3) -> void:
	fires.append([at.x, at.y, at.z])
	var fire := Node3D.new()
	fire.position = at
	world.add_child(fire)
	for index in range(8):
		var angle := index * TAU / 8.0
		props.add_box(fire, Vector3(cos(angle) * 0.48, 0.12, sin(angle) * 0.48), Vector3(0.23, 0.23, 0.23), Color("#69706e"), false)
	props.add_box(fire, Vector3(0, 0.13, 0), Vector3(0.65, 0.2, 0.25), Color("#79462b"), false)
	props.add_box(fire, Vector3(0, 0.24, 0), Vector3(0.25, 0.17, 0.6), Color("#754a30"), false)
	var flame := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.22
	mesh.height = 0.66
	var glow := props.material(Color("#ff852e"))
	glow.emission_enabled = true
	glow.emission = Color("#ff7820")
	mesh.material = glow
	flame.mesh = mesh
	flame.position.y = 0.5
	fire.add_child(flame)
	var light := OmniLight3D.new()
	light.position.y = 0.8
	light.light_color = Color("#ff914c")
	light.omni_range = 6.0
	fire.add_child(light)

func _input(event: InputEvent) -> void:
	if player == null or menu.visible:
		return
	if event.is_action_pressed("admin_mode") or (admin.visible and event.is_action_pressed("ui_cancel")):
		set_admin_open(not admin.visible)
		get_viewport().set_input_as_handled()

func set_admin_open(opened: bool) -> void:
	admin.visible = opened
	if opened:
		kit.close_panels()
		kit.cancel_preview()
		admin.reset_feedback(vitals.god_mode)
		admin.debug.text = "Seed %d  ·  FPS %d" % [world_seed, Engine.get_frames_per_second()]
		prompt.text = ""
	player.playing = not opened and not menu.visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if opened else Input.MOUSE_MODE_CAPTURED

func consume_berries() -> void:
	if int(inventory.get("berries", 0)) <= 0:
		return
	if not vitals.eat():
		status.text = "You are not hungry."
		return
	inventory["berries"] -= 1
	kit.view.action("eat")
	update_inventory()
	update_survival_hud()
	status.text = "Ate wild berries."

func create_rain() -> void:
	rain = CPUParticles3D.new()
	rain.amount = 145
	rain.lifetime = 0.66
	rain.direction = Vector3(0.08,-1.0,0.12)
	rain.gravity = Vector3.DOWN * 16.0
	rain.initial_velocity_min = 6.0
	rain.initial_velocity_max = 10.0
	rain.spread = 4.0
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(6.7,2.0,6.7)
	rain.position.y = 5.2
	var drop := QuadMesh.new()
	drop.size = Vector2(0.017, 0.24)
	var material := StandardMaterial3D.new()
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.69,0.77,0.83,0.50)
	drop.material = material
	rain.mesh = drop
	rain.emitting = rainy
	player.add_child(rain)

func admin_command(command: String) -> void:
	if not admin.visible:
		return
	match command:
		"remove":
			if not kit.equipped.is_empty():
				inventory.erase(kit.equipped)
				update_inventory()
		"materials": infinite_resources = not infinite_resources
		"fly": player.flying = not player.flying
		"noclip":
			player.noclip = not player.noclip
			player.flying = player.flying or player.noclip
		"camp": player.position = spawn_point()
		"station":
			var p := Vector3(-13.0, 0.0, -9.0)
			p.y = world.height_at(p.x, p.z) + 1.1
			player.position = p
			player.rotation.y = 0.0
		"day": daylight = 0.12
		"night": daylight = 0.62
		"weather":
			rainy = not rainy
			rain.emitting = rainy
	if not player.flying:
		player.noclip = false
	player.velocity = Vector3.ZERO
	admin.feedback.text = "%s · Fly %s · No clip %s · Craft materials %s" % ["Rain" if rainy else "Clear", player.flying, player.noclip, infinite_resources]
	admin.debug.text = "Seed %d  ·  FPS %d  ·  %.1f, %.1f, %.1f" % [world_seed, Engine.get_frames_per_second(), player.position.x, player.position.y, player.position.z]

func admin_grant(id: String, count: int) -> void:
	if not admin.visible or not ITEMS.data.has(id):
		return
	if id not in ["wood", "stone", "berries"] and int(inventory.get(id, 0)) > 0:
		admin.feedback.text = "Already carrying " + ITEMS.data[id].name + "."
		return
	if not collect_stack(id, count):
		admin.feedback.text = "Four slots full. Close this panel and drop a stack with %s." % kit.key_for("drop_stack")
		return
	update_inventory()
	admin.feedback.text = "Added %d × %s." % [count, ITEMS.data[id].name]

func set_god_mode(enabled: bool) -> void:
	vitals.god_mode = enabled
	if enabled:
		vitals.restore({})
		update_survival_hud()
	admin.reset_feedback(enabled)
	kit.refresh_bindings()

func _unhandled_input(event: InputEvent) -> void:
	if player == null or admin.visible:
		return
	if kit.read_input(event):
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel"):
		set_playing(menu.visible)
	elif event.is_action_pressed("save_world") and not menu.visible:
		save_world()
	elif not menu.visible and not kit.inventory_open and not kit.book_open and kit.pending.is_empty():
		for index in range(Hotbar.SIZE):
			if event.is_action_pressed("slot_%d" % (index + 1)):
				var id := hotbar.slots[index]
				kit.set_equipped("" if id == kit.equipped else id)
				return
		if event.is_action_pressed("drop_stack"):
			drop_equipped()

func _physics_process(_delta: float) -> void:
	if player == null or menu.visible or admin.visible:
		return
	if kit.book_open or kit.inventory_open:
		return
	var hit := looked_at()
	prompt.text = ""
	if not hit.is_empty():
		if hit.collider.has_meta("pickup"):
			prompt.text = "[E] Collect " + ITEMS.data[hit.collider.get_meta("pickup")].name
		elif hit.collider.has_meta("tree_id"):
			prompt.text = "[%s] Chop pine · Stone axe" % kit.key_for("primary")
		elif hit.collider.has_meta("fresh_water"):
			prompt.text = "[%s] Drink fresh water" % kit.key_for("interact")
		elif hit.collider.has_meta("clue"):
			prompt.text = "[E] Read station log"
		elif hit.collider.get_meta("build_id", "") == "campfire":
			var fire_state: Dictionary = hit.collider.get_meta("state")
			prompt.text = "[%s] Toggle fire   ·   [%s] Add wood   ·   %d s fuel" % [kit.key_for("interact"), kit.key_for("secondary"), roundi(fire_state.fuel)]
		elif hit.collider.has_meta("build_id"):
			prompt.text = "[%s] Interact   ·   [%s] Secondary" % [kit.key_for("interact"), kit.key_for("secondary")]
	if kit.pending.is_empty():
		if Input.is_action_just_pressed("interact"):
			interact(hit)
		if Input.is_action_just_pressed("craft"):
			craft_axe()
	kit.physics_update(hit, _delta)
	if player.position.y < -14.0:
		player.position = spawn_point()
		player.velocity = Vector3.ZERO

func _process(delta: float) -> void:
	kit.begin_frame(delta)
	if player == null or menu.visible or admin.visible:
		island_audio.set_active(false)
		return
	island_audio.set_active(true)
	daylight = fposmod(daylight + delta / 480.0, 1.0)
	var elevation := sin(TAU * daylight + 0.8)
	sun.rotation_degrees.x = -70.0 * elevation
	sun.light_energy = maxf(0.0, elevation)
	var ambient := get_world_3d().environment
	ambient.ambient_light_energy = lerpf(0.10, 0.62, maxf(0.0, elevation))
	ambient.fog_density = 0.010 if rainy else 0.0040
	ambient.fog_light_color = Color("#192844").lerp(Color("#9fb3bb"), smoothstep(-0.25, 0.40, elevation))
	sky_surface.set_shader_parameter("solar_elevation", elevation)
	sky_surface.set_shader_parameter("rainy", rainy)
	sky_surface.set_shader_parameter("sun_way", sun.global_basis.z)
	survival_tick += delta
	if survival_tick >= 0.25:
		advance_survival(survival_tick, elevation)
		survival_tick = 0.0
	island_audio.update_scene(player, maxf(fire_heat_at(player.position), 0.24 if kit.equipped == "torch" and kit.torch_on else 0.0), delta)
	if benchmark:
		record_benchmark()

func advance_survival(elapsed: float, elevation: float) -> void:
	kit.burn_fires(elapsed)
	vitals.step(elapsed, elevation, fire_heat_at(player.position), kit.shelter_at(player.position), player.playing and not player.flying and player.get_real_velocity().length() > 5.2, rainy)
	if vitals.stamina <= 1.0:
		player.can_sprint = false
	elif vitals.stamina >= 22.0:
		player.can_sprint = true
	if not vitals.god_mode and vitals.health <= 0.0:
		player.position = spawn_point()
		player.velocity = Vector3.ZERO
		vitals.restore({"health":50.0, "hydration":45.0, "temperature":36.5})
		status.text = "You collapsed and woke at the starting camp."
	update_survival_hud()

func fire_heat_at(at: Vector3) -> float:
	var heat := kit.heat_at(at)
	for location in fires:
		heat = maxf(heat, clampf(1.0 - at.distance_to(array_to_vector(location)) / 6.0, 0.0, 1.0))
	return heat

func record_benchmark() -> void:
	var now := Time.get_ticks_usec()
	player.rotation.y = (now - warmup_started) * 0.00000065
	player.camera.rotation.x = -0.13
	if measure_started == 0:
		if now - warmup_started >= 2000000:
			measure_started = now
		return
	measured_frames += 1
	var elapsed := (now - measure_started) / 1000000.0
	if elapsed < 15.0:
		return
	print("BENCHMARK fps=%.2f frames=%d seconds=%.2f" % [measured_frames / elapsed, measured_frames, elapsed])
	if "--screenshot" in OS.get_cmdline_user_args():
		get_viewport().get_texture().get_image().save_png("res://.tools/benchmark.png")
	get_tree().quit()
