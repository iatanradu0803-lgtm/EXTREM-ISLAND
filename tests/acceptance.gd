extends SceneTree

const GAME = preload("res://core/island.tscn")
const Store = preload("res://saves/store.gd")
const SAVE := "user://acceptance-island.json"
var failed := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, description: String) -> void:
	if condition:
		print("PASS ", description)
	else:
		failed += 1
		push_error("FAIL " + description)

func run() -> void:
	var game = GAME.instantiate()
	root.add_child(game)
	check(game.menu.visible, "main menu")
	var heights: Array[float] = []
	for chosen in [11, 42, 1847, 42]:
		game.start_world(chosen, {})
		for tick in range(40):
			await physics_frame
		heights.append(game.world.height_at(25, 30))
		check(game.player.is_on_floor(), "terrain collision and safe spawn for seed %d" % chosen)
		check(is_instance_valid(game.props.outpost), "outpost for seed %d" % chosen)
	check(heights[1] == heights[3] and heights[0] != heights[1], "seed reproducibility and variation")
	var mouse := InputEventMouseMotion.new()
	mouse.screen_relative = Vector2(40, -25)
	var previous_yaw: float = game.player.rotation.y
	var previous_pitch: float = game.player.camera.rotation.x
	Input.parse_input_event(mouse)
	Input.flush_buffered_events()
	await process_frame
	check(game.player.rotation.y < previous_yaw and game.player.camera.rotation.x > previous_pitch, "mouse input rotates first-person camera")
	game.player.rotation.y = previous_yaw
	game.player.camera.rotation.x = previous_pitch
	var prior: Vector3 = game.player.position
	Input.action_press("forward")
	for tick in range(12):
		await physics_frame
	Input.action_release("forward")
	check(game.player.position.distance_to(prior) > 0.4, "first-person WASD movement")
	for index in range(12):
		var id := "start_%d" % index
		game.interact({"collider": game.props.resources[id]})
	check(game.inventory.get("wood") == 6 and game.inventory.get("stone") == 6, "collection and resource removal")
	game.craft_axe()
	check(game.inventory.get("axe") == 1 and game.inventory.get("wood") == 4, "crafting costs")
	var ground_at := Vector3(3, game.world.height_at(3, 0), 0)
	var ray := PhysicsRayQueryParameters3D.create(ground_at + Vector3.UP * 5, ground_at - Vector3.UP * 4)
	var hit: Dictionary = game.world.get_world_3d().direct_space_state.intersect_ray(ray)
	game.build_fire(hit)
	check(game.fires.size() == 1 and game.inventory.get("wood") == 1, "campfire placement and costs")
	game.build_fire(hit)
	check(game.fires.size() == 1, "duplicate placement rejected")
	game.interact({"collider": game.props.outpost})
	check(game.clue_found, "outpost clue")
	var p: Vector3 = game.player.position
	var snapshot := {"version": Store.VERSION, "seed": "42", "position": [p.x, p.y, p.z], "inventory": game.inventory, "removed": game.removed, "fires": game.fires, "clue": game.clue_found}
	check(Store.write(snapshot, SAVE) == OK, "save")
	check(Store.write(snapshot, SAVE) == OK, "replace save")
	var reload := Store.read(SAVE)
	check(not reload.is_empty(), "reload save")
	if not reload.is_empty():
		game.start_world(reload.seed.to_int(), reload)
		check(game.inventory.get("axe") == 1 and game.fires.size() == 1 and game.clue_found and not game.props.resources.has("start_0"), "persistent inventory, campfire, clue and depletion")
	var broken := FileAccess.open(SAVE, FileAccess.WRITE)
	if broken != null:
		broken.store_string("invalid save")
		broken.close()
	check(not Store.read(SAVE).is_empty(), "backup recovery")
	game.queue_free()
	await process_frame
	await process_frame
	print("ACCEPTANCE failures=", failed)
	quit(0 if failed == 0 else 1)
