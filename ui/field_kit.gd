extends Node

const BackpackSlot = preload("res://ui/backpack_slot.gd")
const Hotbar = preload("res://ui/hotbar.gd")
const Catalog = preload("res://crafting/book.json")
const Models = preload("res://building/models.gd")
const Viewmodel = preload("res://player/viewmodel.gd")

const CONTROLS := [
	[["forward","left","back","right"], "Movement"],
	[["jump"], "Jump"], [["sprint"], "Sprint"], [["crouch"], "Crouch"],
	[["interact"], "Interact"], [["inventory"], "Inventory"],
	[["build"], "Survival Book"], [["primary"], "Use / Attack"],
	[["secondary"], "Secondary Action"], [["ui_cancel"], "Pause"],
	[["slot_1","slot_2","slot_3","slot_4"], "Equip slot"], [["drop_stack"], "Drop stack"]
]

var game: Node3D
var view: Viewmodel
var controls := Label.new()
var admin_hint := Label.new()
var inventory_panel := Label.new()
var inventory_items := VBoxContainer.new()
var impact_delay := -1.0
var attack_cooldown := 0.0
var swing_item := ""
var cursor := 0
var book_open := false
var inventory_open := false
var equipped := ""
var torch_on := true
var torch_light: OmniLight3D
var placed: Array = []
var pending := ""
var ghost: Node3D
var ghost_material := StandardMaterial3D.new()
var placement: Dictionary = {}
var yaw := 0.0
var placement_armed := false
var rotate_requested := false
var confirm_requested := false
var last_bindings := ""
var book_keys := ""
var page_cards: Array[PanelContainer] = []
var page_keys: Array[Label] = []

func setup(owner_game: Node3D, ui: CanvasLayer) -> void:
	game = owner_game
	view = Viewmodel.new()
	add_child(view)
	ui.layer = 3
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.085, 0.07, 0.77)
	style.set_corner_radius_all(7)
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		style.set_content_margin(side, 11)
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	panel.offset_left = 16
	panel.offset_top = -126
	controls.add_theme_font_size_override("font_size", 15)
	controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var control_column := VBoxContainer.new()
	control_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(control_column)
	control_column.add_child(controls)
	admin_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	admin_hint.add_theme_font_size_override("font_size", 13)
	admin_hint.add_theme_color_override("font_color", Color("#b6dafe"))
	control_column.add_child(admin_hint)
	var inventory_box := PanelContainer.new()
	inventory_box.add_theme_stylebox_override("panel", style)
	inventory_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(inventory_box)
	inventory_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	inventory_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	inventory_box.grow_vertical = Control.GROW_DIRECTION_BOTH
	var inventory_layout := VBoxContainer.new()
	inventory_box.add_child(inventory_layout)
	inventory_layout.add_child(inventory_panel)
	inventory_layout.add_child(inventory_items)
	inventory_panel.hide()
	inventory_box.hide()
	create_page_card(ui, 0.215, "Previous page")
	create_page_card(ui, 0.785, "Next page")
	refresh_bindings()

func create_page_card(ui: CanvasLayer, horizontal: float, caption: String) -> void:
	var card := PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#132f56f2")
	style.border_color = Color("#80b4df")
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		style.set_content_margin(side, 6)
	card.add_theme_stylebox_override("panel", style)
	ui.add_child(card)
	card.anchor_left = horizontal
	card.anchor_right = horizontal
	card.anchor_top = 0.50
	card.anchor_bottom = 0.50
	card.offset_left = -45
	card.offset_right = 45
	card.offset_top = -27
	card.offset_bottom = 27
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 1)
	card.add_child(column)
	var key := Label.new()
	key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key.add_theme_font_size_override("font_size", 19)
	column.add_child(key)
	var description := Label.new()
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.add_theme_font_size_override("font_size", 11)
	description.text = caption
	column.add_child(description)
	page_keys.append(key)
	page_cards.append(card)
	card.hide()

func key_for(action: StringName) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var code: Key = event.physical_keycode if event.physical_keycode else event.keycode
			return "ESC" if code == KEY_ESCAPE else OS.get_keycode_string(code).to_upper()
		if event is InputEventMouseButton:
			match event.button_index:
				MOUSE_BUTTON_LEFT: return "LMB"
				MOUSE_BUTTON_RIGHT: return "RMB"
				MOUSE_BUTTON_MIDDLE: return "MMB"
	return "—"

func refresh_bindings() -> void:
	var admin_text := "%s  Admin Mode\n     Add items · God Mode%s" % [key_for("admin_mode"), " ON" if game.vitals.god_mode else ""]
	if admin_hint.text != admin_text:
		admin_hint.text = admin_text
	var rows: Array[String] = []
	for row in CONTROLS:
		var keys: Array[String] = []
		for action in row[0]:
			keys.append(key_for(action))
		rows.append("%s   %s" % ["".join(keys) if row[1] == "Movement" and "".join(keys).length() == keys.size() else " / ".join(keys), row[1]])
	var text := "\n".join(rows)
	page_keys[0].text = "←  " + key_for("page_previous")
	page_keys[1].text = key_for("page_next") + "  →"
	var new_book_keys := "%s Select" % key_for("primary")
	if text != last_bindings:
		last_bindings = text
		controls.text = text
		game.refresh_hotbar()
	if new_book_keys != book_keys:
		book_keys = new_book_keys
		if book_open:
			refresh_book(false)

func reset(data: Dictionary) -> void:
	close_panels()
	cancel_preview()
	view.player = game.player
	placed.clear()
	equipped = str(data.get("equipped", ""))
	if not data.has("equipped") and int(game.inventory.get("axe", 0)) > 0:
		equipped = "axe"
	if int(game.inventory.get(equipped, 0)) <= 0:
		equipped = ""
	view.equip(equipped)
	attack_cooldown = 0.0
	torch_on = bool(data.get("torch_on", true))
	torch_light = OmniLight3D.new()
	torch_light.omni_range = 7.0
	torch_light.light_color = Color("#ffb76a")
	torch_light.light_energy = 0.88
	torch_light.position = Vector3(0.34, -0.02, -0.53)
	game.player.camera.add_child(torch_light)
	update_torch()
	for item in data.get("buildings", []):
		if item is Dictionary and item.get("position") is Array and item.position.size() == 3:
			spawn(str(item.get("id", "")), game.array_to_vector(item.position), float(item.get("yaw", 0)), item.get("state", {}).duplicate())

func serialize(snapshot: Dictionary) -> void:
	var result := []
	for body in placed:
		var p: Vector3 = body.position
		result.append({"id": body.get_meta("build_id"), "position":[p.x,p.y,p.z], "yaw":body.rotation.y, "state":body.get_meta("state")})
	snapshot["buildings"] = result
	snapshot["equipped"] = equipped
	snapshot["torch_on"] = torch_on

func close_panels() -> void:
	impact_delay = -1.0
	book_open = false
	inventory_open = false
	for card in page_cards:
		card.hide()
	if view != null:
		view.open = false
		view.pack_open = false
	if inventory_panel.get_parent() != null:
		inventory_panel.get_parent().get_parent().hide()

func sync_movement() -> void:
	game.player.playing = not game.menu.visible and not book_open and not inventory_open
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if inventory_open else Input.MOUSE_MODE_CAPTURED

func read_input(event: InputEvent) -> bool:
	if event.is_action_pressed("ui_cancel") and (book_open or inventory_open or not pending.is_empty()):
		close_panels()
		cancel_preview()
		sync_movement()
		return true
	if game.menu.visible:
		return false
	if event.is_action_pressed("build"):
		var opening := not book_open
		close_panels()
		cancel_preview()
		book_open = opening
		view.open = opening
		if opening:
			for card in page_cards:
				card.show()
			refresh_book(false)
		sync_movement()
		return true
	if event.is_action_pressed("inventory"):
		var opening := not inventory_open
		close_panels()
		cancel_preview()
		inventory_open = opening
		view.pack_open = opening
		inventory_panel.get_parent().get_parent().visible = opening
		refresh_inventory()
		sync_movement()
		return true
	if book_open:
		if event.is_action_pressed("page_next") or event.is_action_pressed("page_previous") or event.is_action_pressed("secondary"):
			cursor = posmod(cursor + (-1 if event.is_action_pressed("page_previous") else 1), Catalog.data.size())
			refresh_book(true)
		elif event.is_action_pressed("primary") or event.is_action_pressed("ui_accept"):
			select_recipe(Catalog.data[cursor])
		return event is InputEventMouseButton or event is InputEventKey
	if not pending.is_empty():
		if event.is_action_pressed("secondary") or event.is_action_pressed("rotate_blueprint"):
			rotate_requested = true
			return true
		if event.is_action_pressed("primary"):
			confirm_requested = placement_armed
			return true
	if inventory_open and event is InputEventMouseButton:
		return true
	return false

func refresh_book(turn: bool) -> void:
	var recipe: Dictionary = Catalog.data[cursor]
	view.show_recipe(recipe, game.inventory, cursor, Catalog.data.size(), book_keys, affordable(recipe), turn)
	game.prompt.text = ""

func affordable(recipe: Dictionary) -> bool:
	if not game.infinite_resources:
		for item in recipe.cost:
			if int(game.inventory.get(item, 0)) < int(recipe.cost[item]):
				return false
	return recipe.kind == "build" or (int(game.inventory.get(recipe.id, 0)) == 0 and game.can_add_stack(recipe.id, {} if game.infinite_resources else recipe.cost))

func spend(recipe: Dictionary) -> void:
	if game.infinite_resources:
		return
	for item in recipe.cost:
		game.inventory[item] = int(game.inventory.get(item, 0)) - int(recipe.cost[item])
	game.update_inventory()

func select_recipe(recipe: Dictionary) -> void:
	if not affordable(recipe):
		game.status.text = "Already crafted, missing materials or no free slot."
		return
	if recipe.kind == "build":
		close_panels()
		start_preview(recipe.id)
		sync_movement()
		return
	spend(recipe)
	game.collect_stack(recipe.id, 1)
	set_equipped(recipe.id)
	game.update_inventory()
	view.action("craft")
	game.status.text = recipe.name + " crafted."
	refresh_book(false)

func refresh_inventory() -> void:
	inventory_panel.show()
	if not inventory_open:
		return
	inventory_panel.text = "Backpack  ·  " + ("Empty hands" if equipped.is_empty() else equipped.capitalize())
	for child in inventory_items.get_children():
		inventory_items.remove_child(child)
		child.queue_free()
	for index in range(game.hotbar.slots.size()):
		var id: String = game.hotbar.slots[index]
		if id.is_empty():
			continue
		var row := HBoxContainer.new()
		inventory_items.add_child(row)
		var count := int(game.inventory[id])
		var item := BackpackSlot.new()
		item.slot_index = index
		item.slot_swapped.connect(reorder_pack)
		item.icon = Hotbar.ICONS.get(id)
		item.add_theme_constant_override("icon_max_width", 32)
		item.text = "%s  ×%d" % [game.ITEMS.data[id].name, count]
		item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item.pressed.connect(set_equipped.bind(id))
		row.add_child(item)
		if id == "berries":
			var eat := Button.new()
			eat.text = "Eat"
			eat.pressed.connect(func(): game.consume_berries(); refresh_inventory())
			row.add_child(eat)
		var drop := Button.new()
		drop.text = "Drop 1"
		drop.pressed.connect(drop_from_pack.bind(id))
		row.add_child(drop)
	var recipes := HBoxContainer.new()
	inventory_items.add_child(recipes)
	for recipe: Dictionary in Catalog.data:
		if recipe.kind != "craft":
			continue
		var craft_item := Button.new()
		craft_item.text = "Craft " + recipe.name
		craft_item.disabled = not affordable(recipe)
		craft_item.tooltip_text = str(recipe.cost)
		craft_item.pressed.connect(select_recipe.bind(recipe))
		recipes.add_child(craft_item)
	var empty := Button.new()
	empty.text = "Empty hands"
	empty.pressed.connect(set_equipped.bind(""))
	inventory_items.add_child(empty)

func reorder_pack(from: int, to: int) -> void:
	if from < 0 or to < 0 or from >= game.hotbar.slots.size() or to >= game.hotbar.slots.size():
		return
	var item: String = game.hotbar.slots[from]
	game.hotbar.slots[from] = game.hotbar.slots[to]
	game.hotbar.slots[to] = item
	game.refresh_hotbar()
	refresh_inventory()

func drop_from_pack(id: String) -> void:
	game.drop_stack(id, 1)
	refresh_inventory()

func set_equipped(id: String) -> void:
	if id != equipped:
		impact_delay = -1.0
	equipped = id
	view.equip(id)
	update_torch()
	refresh_inventory()
	game.refresh_hotbar()

func update_torch() -> void:
	view.fire_on = torch_on
	if is_instance_valid(torch_light):
		torch_light.visible = equipped == "torch" and torch_on and not book_open and not inventory_open

func begin_frame(delta: float) -> void:
	if is_instance_valid(torch_light) and torch_light.visible:
		var t := Time.get_ticks_msec() * 0.001
		torch_light.light_energy = 0.77 + sin(t * 17.0) * 0.11 + sin(t * 28.0) * 0.07
	refresh_bindings()
	update_torch()
	if not is_instance_valid(game.player):
		view.hide()
		return
	game.crosshair.visible = not book_open and not inventory_open
	view.visible = not game.menu.visible
	view.viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if view.visible else SubViewport.UPDATE_DISABLED
	var obstruction := 0.0
	var hit: Dictionary = game.looked_at(0.82)
	if not hit.is_empty():
		obstruction = 1.0 - clampf(game.player.camera.global_position.distance_to(hit.position) / 0.82, 0.0, 1.0)
	view.update_pose(delta, obstruction)

func start_preview(id: String) -> void:
	cancel_preview()
	pending = id
	yaw = 0.0
	placement_armed = not Input.is_action_pressed("primary")
	ghost = Node3D.new()
	game.world.add_child(ghost)
	Models.populate(ghost, id)
	ghost_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for item in ghost.get_children():
		if item is MeshInstance3D:
			item.material_override = ghost_material
	ghost.hide()

func cancel_preview() -> void:
	pending = ""
	confirm_requested = false
	rotate_requested = false
	placement.clear()
	if is_instance_valid(ghost):
		ghost.hide()
		ghost.queue_free()
	ghost = null

func preview_at(hit: Dictionary) -> Dictionary:
	if hit.is_empty():
		return {}
	var at: Vector3 = hit.position
	var valid: bool = hit.collider.has_meta("ground") and hit.normal.y >= 0.88 and at.y > 0.25 and at.distance_to(game.player.global_position) > 1.5
	var half := Models.footprint(pending)
	var orientation := Basis(Vector3.UP, yaw)
	var space: PhysicsDirectSpaceState3D = game.world.get_world_3d().direct_space_state
	for offset in [Vector3(half.x,0,half.y), Vector3(-half.x,0,half.y), Vector3(half.x,0,-half.y), Vector3(-half.x,0,-half.y)]:
		var sample: Vector3 = at + orientation * offset
		var ground := space.intersect_ray(PhysicsRayQueryParameters3D.create(sample + Vector3.UP, sample + Vector3.DOWN, 1))
		if ground.is_empty() or absf(ground.position.y - at.y) > 0.30:
			valid = false
	var box := BoxShape3D.new()
	box.size = Vector3(half.x * 2.0, 2.1 if pending == "shelter" else 1.1, half.y * 2.0)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	query.collision_mask = 6
	query.transform = Transform3D(orientation, at + Vector3.UP * (box.size.y * 0.5 + 0.04))
	valid = valid and space.intersect_shape(query, 1).is_empty()
	for fire in game.fires:
		if at.distance_to(game.array_to_vector(fire)) < maxf(half.x, half.y) + 0.65:
			valid = false
	return {"position":at, "valid":valid}

func confirm_preview() -> bool:
	if not placement.get("valid", false):
		game.status.text = "Choose clear, level ground."
		return false
	for recipe in Catalog.data:
		if recipe.id != pending or not affordable(recipe):
			continue
		spend(recipe)
		spawn(pending, placement.position, yaw, {})
		game.status.text = recipe.name + " built."
		cancel_preview()
		view.action("use")
		return true
	return false

func spawn(id: String, at: Vector3, angle: float, state: Dictionary) -> void:
	if id not in ["shelter", "campfire", "cache", "wall", "alarm"]:
		return
	var body := StaticBody3D.new()
	body.collision_layer = 2
	body.position = at
	body.rotation.y = angle
	body.set_meta("build_id", id)
	body.set_meta("state", state)
	game.world.add_child(body)
	Models.populate(body, id, true)
	placed.append(body)
	if id == "campfire":
		var light := OmniLight3D.new()
		light.name = "FireLight"
		light.position.y = 0.72
		light.omni_range = 7.0
		light.light_color = Color("#ff9454")
		body.add_child(light)
		state["fuel"] = clampf(float(state.get("fuel", 125.0)), 0.0, 240.0)
		set_fire(body, bool(state.get("lit", true)) and state.fuel > 0.0)

func set_fire(body: Node3D, lit: bool) -> void:
	body.get_meta("state")["lit"] = lit
	body.get_node("FireLight").visible = lit
	for child in body.get_children():
		if child is MeshInstance3D and is_equal_approx(child.position.y, 0.36):
			child.visible = lit
			child.material_override.emission_enabled = lit
			child.material_override.emission = Color("#ff7f2b")

func interact(body: Node3D, secondary: bool = false) -> bool:
	if not body.has_meta("build_id"):
		return false
	var state: Dictionary = body.get_meta("state")
	match body.get_meta("build_id"):
		"campfire":
			if secondary:
				var wood := int(game.inventory.get("wood", 0))
				if wood > 0 and state.fuel <= 155.0:
					game.inventory["wood"] = wood - 1
					state["fuel"] += 85.0
					game.update_inventory()
					game.status.text = "Added 1 wood · %d s of fuel" % roundi(state.fuel)
				else:
					game.status.text = "No wood to add." if wood <= 0 else "The fire already has enough fuel."
			elif state.fuel > 0.0:
				set_fire(body, not state.get("lit", true))
				game.status.text = "Campfire lit." if state.lit else "Campfire extinguished."
			else:
				game.status.text = "No fuel. Use Secondary Action to add wood."
		"cache":
			var stored := int(state.get("wood", 0))
			var carried := int(game.inventory.get("wood", 0))
			if secondary and stored > 0:
				if not game.collect_stack("wood", 1):
					game.status.text = "All four slots are full."
					return true
				state["wood"] = stored - 1
			elif not secondary and carried > 0:
				state["wood"] = stored + 1
				game.inventory["wood"] = carried - 1
			game.update_inventory()
			game.status.text = "Cache: %d wood" % int(state.get("wood", 0))
		"alarm":
			state["tripped"] = false
			game.status.text = "Trip alarm reset."
		_:
			return false
	view.action("use")
	return true

func burn_fires(delta: float) -> void:
	for body in placed:
		if body.get_meta("build_id") != "campfire":
			continue
		var state: Dictionary = body.get_meta("state")
		if state.get("lit", false):
			state["fuel"] = maxf(0.0, float(state.fuel) - delta)
			if state.fuel <= 0.0:
				set_fire(body, false)

func heat_at(at: Vector3) -> float:
	var heat := 0.0
	for body in placed:
		if body.get_meta("build_id") == "campfire" and body.get_meta("state").get("lit", false):
			var distance: float = body.position.distance_to(at)
			heat = maxf(heat, clampf((7.0 - distance) / 5.0, 0.0, 1.0))
	return heat

func shelter_at(at: Vector3) -> bool:
	for body in placed:
		if body.get_meta("build_id") == "shelter":
			var local: Vector3 = body.to_local(at)
			if absf(local.x) < 1.15 and absf(local.z) < 0.95 and local.y > 0.0 and local.y < 1.84:
				return true
	return false

func physics_update(hit: Dictionary, delta: float = 0.0) -> void:
	if book_open or inventory_open:
		return
	for body in placed:
		if body.get_meta("build_id") == "alarm" and game.player.position.distance_to(body.position) < 1.15:
			var state: Dictionary = body.get_meta("state")
			if not state.get("tripped", false):
				state["tripped"] = true
				game.status.text = "Trip alarm triggered."
	if not pending.is_empty():
		if rotate_requested:
			yaw = fposmod(yaw + PI / 4.0, TAU)
			rotate_requested = false
		placement = preview_at(hit)
		game.prompt.text = "%s Place  ·  %s Rotate  ·  %s Cancel" % [key_for("primary"), key_for("secondary"), key_for("ui_cancel")]
		ghost.show()
		ghost.position = placement.get("position", game.player.camera.global_position - game.player.camera.global_basis.z * 3.4)
		ghost.rotation.y = yaw
		ghost_material.albedo_color = Color(0.24,0.87,0.45,0.53) if placement.get("valid", false) else Color(0.93,0.19,0.15,0.58)
		if not Input.is_action_pressed("primary"):
			placement_armed = true
		if confirm_requested:
			confirm_requested = false
			confirm_preview()
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if impact_delay >= 0.0:
		impact_delay -= delta
		if impact_delay <= 0.0:
			impact_delay = -1.0
			if swing_item == equipped:
				apply_impact(hit, swing_item)
	if Input.is_action_just_pressed("primary") and attack_cooldown <= 0.0:
		swing_item = equipped
		if equipped == "berries":
			game.consume_berries()
			attack_cooldown = 0.55
		elif equipped == "torch":
			torch_on = not torch_on
			update_torch()
			view.action("use")
			attack_cooldown = 0.32
		else:
			var timings := attack_timings(equipped)
			impact_delay = timings.x
			attack_cooldown = timings.y
			view.attack(equipped, timings)
	if Input.is_action_just_pressed("secondary") and not hit.is_empty():
		if hit.collider.get_meta("build_id", "") in ["cache", "campfire"]:
			interact(hit.collider, true)

func attack_timings(item: String) -> Vector2:
	match item:
		"axe": return Vector2(0.19, 0.58)
		"spear": return Vector2(0.14, 0.45)
	return Vector2(0.12, 0.36)

func apply_impact(hit: Dictionary, item: String) -> void:
	if hit.is_empty() or game.player.camera.global_position.distance_to(hit.position) > (3.4 if item == "spear" else 2.4):
		return
	if hit.collider.get_meta("build_id", "") == "alarm":
		hit.collider.get_meta("state")["tripped"] = true
		game.status.text = "Trip alarm triggered."
	elif hit.collider.has_meta("tree_id"):
		game.chop_tree(hit.collider)
	elif hit.collider.has_meta("pickup"):
		game.interact(hit)
