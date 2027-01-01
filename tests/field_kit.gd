extends SceneTree

const Game = preload("res://core/island.tscn")
const Catalog = preload("res://crafting/book.json")
const Terrain = preload("res://world/terrain.gd")
const Models = preload("res://building/models.gd")
const Store = preload("res://saves/store.gd")

var game
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	failures += int(not condition)

func ticks(count: int) -> void:
	for index in range(count):
		await physics_frame

func press(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func mouse(button: MouseButton, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func ground(at: Vector3) -> Dictionary:
	return game.world.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 5, at - Vector3.UP * 5, 1))

func measure_slopes() -> void:
	for seed_value in [11, 42, 1847, 98765]:
		var terrain := Terrain.new()
		terrain.noise.seed = seed_value
		terrain.noise.frequency = 0.007
		terrain.noise.fractal_octaves = 2
		var peak := 0.0
		for z in range(-150, 150, 5):
			for x in range(-150, 150, 5):
				var center := terrain.height_at(x,z)
				if center > 1:
					var slope := rad_to_deg(atan(Vector2(terrain.height_at(x+5,z)-center, terrain.height_at(x,z+5)-center).length()/5.0))
					peak = maxf(peak, slope)
		check(peak < 45.0 and terrain.height_at(0,0) - terrain.height_at(245,245) > 10, "seed %d max sampled grade %.1f° preserves relief" % [seed_value, peak])
		terrain.free()

func viewport_capture(file: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(file)

func run() -> void:
	measure_slopes()
	game = Game.instantiate()
	root.add_child(game)
	game.start_world(42, {})
	if DisplayServer.get_name() != "headless":
		game.player.set_process_input(false)
	await ticks(32)
	var kit = game.kit
	check(kit.controls.text.contains("WASD") and kit.controls.text.contains("LMB"), "HUD reads available bindings")
	var alternate := InputEventKey.new()
	alternate.physical_keycode = KEY_U
	var previous := InputMap.action_get_events("interact")
	InputMap.action_erase_events("interact")
	InputMap.action_add_event("interact", alternate)
	await process_frame
	await process_frame
	check(kit.controls.text.contains("U   Interact"), "HUD refreshes after runtime rebinding")
	InputMap.action_erase_events("interact")
	for event in previous:
		InputMap.action_add_event("interact", event)

	check(kit.view.hands.skeleton.get_bone_count() == 62 and kit.view.viewport.own_world_3d and kit.equipped.is_empty(), "visible empty hands in isolated viewmodel")
	await viewport_capture("res://.tools/field-hands.png")
	Input.action_press("crouch")
	await ticks(28)
	check(game.player.crouched and game.player.camera.position.y < 0.18 and game.player.capsule.height < 1.2, "crouch changes collider and view height")
	Input.action_release("crouch")
	await ticks(30)
	check(not game.player.crouched and game.player.camera.position.y > 0.55, "stand restores eye height")
	var step := StaticBody3D.new()
	step.collision_layer = 2
	step.position = Vector3(0, 16.0, -2.0)
	game.world.add_child(step)
	Models.block(step, Vector3(0,0.12,0), Vector3(1.7,0.24,2.4), Color.GRAY, true)
	await ticks(3)
	Input.action_press("forward")
	await ticks(32)
	Input.action_release("forward")
	check(game.player.position.z < -1.3 and game.player.position.y > 17.08, "automatic step-up without jump at %s" % game.player.position)
	step.queue_free()

	var direction := Vector3.ZERO
	var from := Vector3.ZERO
	for index in range(24):
		var angle := index * TAU / 24.0
		var radial := Vector3(cos(angle), 0, sin(angle))
		var low := radial * 70.0
		var high := radial * 51.0
		if game.world.height_at(high.x,high.z) - game.world.height_at(low.x,low.z) > 2.8:
			direction = -radial
			from = low
			break
	check(direction != Vector3.ZERO, "selected natural uphill route")
	if direction != Vector3.ZERO:
		game.player.position = Vector3(from.x, game.world.height_at(from.x,from.z) + 1.05,from.z)
		game.player.rotation.y = atan2(-direction.x, -direction.z)
		game.player.velocity = Vector3.ZERO
		await ticks(20)
		var before: Vector3 = game.player.position
		Input.action_press("forward")
		await ticks(114)
		Input.action_release("forward")
		check(game.player.position.y > before.y + 0.7 and game.player.position.distance_to(before) > 7.0 and game.player.is_on_floor(), "walks uphill continuously without Space")

	game.player.position = game.spawn_point()
	game.player.rotation.y = 0
	game.player.camera.rotation.x = 0
	game.player.velocity = Vector3.ZERO
	game.inventory = {"wood": 25, "stone": 15}
	await ticks(25)
	press(KEY_B)
	await ticks(25)
	check(kit.book_open and kit.view.book.visible and not game.player.playing, "B opens animated held 3D book")
	check(kit.page_cards[0].visible and kit.page_cards[1].visible and kit.page_keys[0].text == "←  Q" and kit.page_keys[1].text == "R  →", "book displays separate previous and next bindings")
	await viewport_capture("res://.tools/field-book.png")
	var previous_page: int = kit.cursor
	press(KEY_R)
	check(kit.cursor == previous_page + 1 and kit.view.page_motion > 0 and kit.view.illustration.get_child_count() == 1, "page turn animation and recipe model")
	press(KEY_Q)
	mouse(MOUSE_BUTTON_LEFT, true)
	mouse(MOUSE_BUTTON_LEFT, false)
	check(kit.equipped == "axe" and int(game.inventory.get("wood")) == 23 and kit.view.tool.get_child_count() > 0, "LMB crafts and equips axe with real costs")
	press(KEY_B)
	await ticks(20)
	check(not kit.view.book.visible and game.player.playing and not kit.page_cards[0].visible and not kit.page_cards[1].visible, "book closes, hides navigation and restores movement")
	press(KEY_I)
	check(kit.inventory_open and kit.inventory_panel.text.to_lower().contains("axe"), "inventory shows current tools")
	mouse(MOUSE_BUTTON_RIGHT, true)
	mouse(MOUSE_BUTTON_RIGHT, false)
	check(kit.equipped == "axe", "inventory click does not cycle equipment")
	kit.inventory_items.get_child(kit.inventory_items.get_child_count()-1).pressed.emit()
	check(kit.equipped.is_empty(), "unequip via explicit backpack button")
	press(KEY_I)

	press(KEY_B)
	kit.cursor = 3
	kit.refresh_book(true)
	mouse(MOUSE_BUTTON_LEFT, true)
	await ticks(3)
	check(kit.pending == "campfire" and kit.placed.is_empty(), "holding recipe-selection click never places")
	mouse(MOUSE_BUTTON_LEFT, false)
	await ticks(2)
	var candidate := ground(Vector3(0,16,-3.3))
	kit.placement = kit.preview_at(candidate)
	check(kit.placement.get("valid",false), "campfire blueprint valid on flat terrain")
	kit.placement = {"valid":false}
	check(not kit.confirm_preview() and int(game.inventory.get("wood")) == 23, "invalid placement does not spend")
	game.player.camera.rotation.x = -0.5
	mouse(MOUSE_BUTTON_RIGHT, true)
	await ticks(2)
	mouse(MOUSE_BUTTON_RIGHT, false)
	check(is_equal_approx(kit.yaw, PI / 4.0), "secondary action rotates blueprint")
	await viewport_capture("res://.tools/field-placement.png")
	kit.placement = kit.preview_at(candidate)
	check(kit.confirm_preview() and int(game.inventory.get("wood")) == 20, "confirms rotated campfire and spends resources")
	var campfire = kit.placed.back()
	kit.interact(campfire)
	check(not campfire.get_node("FireLight").visible, "campfire toggles light")
	kit.start_preview("wall")
	await ticks(2)
	check(not kit.preview_at(candidate).get("valid",false), "occupied footprint cannot overlap")
	kit.cancel_preview()
	kit.spawn("cache", Vector3(6,16,-4), 0, {})
	var cache = kit.placed.back()
	kit.interact(cache)
	kit.interact(cache, true)
	check(cache.get_meta("state").wood == 0 and int(game.inventory.get("wood")) == 20, "cache deposits and withdraws")
	kit.spawn("alarm", Vector3(0,16,0), 0, {})
	var alarm = kit.placed.back()
	kit.physics_update({})
	check(alarm.get_meta("state").tripped, "alarm trips on approach")
	kit.interact(alarm)
	check(not alarm.get_meta("state").tripped, "alarm resets")
	kit.select_recipe(Catalog.data[1])
	check(kit.equipped == "spear" and int(game.inventory.get("spear", 0)) == 1, "spear recipe spends and equips")
	check(not kit.affordable(Catalog.data[7]), "fifth item type requires a free slot")
	game.drop_equipped()
	kit.select_recipe(Catalog.data[7])
	check(kit.equipped == "torch" and kit.torch_light.visible, "crafted torch equips and illuminates")
	for index in [2, 5]:
		var recipe: Dictionary = Catalog.data[index]
		kit.select_recipe(recipe)
		kit.placement = kit.preview_at(ground(Vector3(-7 if index == 2 else 8,16,2)))
		check(kit.confirm_preview(), recipe.name + " builds with valid ground and real costs")
	var snapshot := {"version":Store.VERSION, "seed":"42", "position":[0,17,0], "inventory":game.inventory.duplicate(), "generator":2, "removed":[], "fires":[]}
	kit.serialize(snapshot)
	var path := "user://field-kit-acceptance.json"
	check(Store.write(snapshot, path) == OK, "new build state writes to disk")
	game.start_world(42, Store.read(path))
	check(kit.placed.size() == 5 and kit.equipped == "torch" and not kit.placed[0].get_node("FireLight").visible, "buildings, equipment, and state restored")
	var old_height: float = game.world.legacy_height(78, -8)
	var old_save := {"position":[78,old_height + 1,-8], "inventory":{"axe":1}, "fires":[[79,old_height,-8]], "removed":["start_0"]}
	game.start_world(42, old_save)
	var expected_height: float = game.world.height_at(78,-8)
	check(absf(game.player.position.y - expected_height - 1.0) < 0.02 and kit.equipped == "axe" and game.fires.size() == 1 and not game.props.resources.has("start_0"), "legacy save migrates terrain height and keeps game state")
	game.queue_free()
	await process_frame
	await process_frame
	print("FIELD KIT failures=", failures)
	quit(int(failures > 0))
