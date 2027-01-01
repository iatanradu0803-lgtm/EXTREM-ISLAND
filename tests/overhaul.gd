extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	failures += int(not condition)

func ticks(count: int) -> void:
	for index in range(count):
		await physics_frame

func run() -> void:
	var game = load("res://core/island.tscn").instantiate()
	root.add_child(game)
	game.start_world(1725657818, {"inventory":{"axe":1,"spear":1,"berries":4}, "equipped":"axe"})
	game.player.set_process_input(false)
	await ticks(30)
	var player = game.player
	player.camera.rotation.x = -1.35
	await process_frame
	await process_frame
	check(player.body.visible and player.body.skeleton.get_bone_count() > 45 and player.body.tree.active, "look down reveals rigged lower body")
	player.camera.rotation.x = 0.0
	Input.action_press("forward")
	await ticks(22)
	Input.action_release("forward")
	check(player.body.state == "walk" and not player.body.visible, "walking selects locomotion animation")
	Input.action_press("primary")
	await ticks(3)
	Input.action_release("primary")
	check(game.kit.equipped == "axe" and game.kit.impact_delay > 0.0, "LMB keeps item and reserves a later impact")
	Input.action_press("secondary")
	await ticks(4)
	Input.action_release("secondary")
	check(game.kit.equipped == "axe", "RMB does not cycle equipment")

	var key := InputEventKey.new()
	key.physical_keycode = KEY_I
	key.pressed = true
	game.kit.read_input(key)
	Input.action_press("primary")
	await ticks(3)
	Input.action_release("primary")
	check(game.kit.inventory_open and game.kit.equipped == "axe" and game.kit.impact_delay < 0.0, "inventory blocks world attacks")
	game.kit.reorder_pack(0, 1)
	check(game.hotbar.slots[0] == "spear" and game.hotbar.slots[1] == "axe", "drag reorder updates hotbar")
	game.kit.drop_from_pack("berries")
	check(int(game.inventory.berries) == 3 and game.dropped.size() == 1, "drop one splits a resource stack")
	game.vitals.food = 34.0
	game.consume_berries()
	check(is_equal_approx(game.vitals.food, 62.0) and int(game.inventory.berries) == 2, "berries are edible")
	game.set_admin_open(true)
	game.admin_command("weather")
	game.admin_command("station")
	game.admin_command("noclip")
	check(game.rainy and game.rain.emitting and player.position.distance_to(Vector3(-13.0, 17.1, -9.0)) < 0.1 and player.flying and player.noclip, "admin weather teleport and no clip")
	game.admin_command("materials")
	check(game.infinite_resources and game.pay("campfire"), "infinite resources bypass material spend")
	game.set_god_mode(true)
	game.advance_survival(2000.0, -1.0)
	check(game.vitals.food == 100.0 and game.vitals.stamina == 100.0 and game.vitals.health == 100.0, "God Mode shields new survival stats")
	game.start_world(1725657818, {"rainy":true,"vitals":{"food":21.0,"stamina":58.0}})
	check(game.rainy and game.vitals.food == 21.0 and game.vitals.stamina == 58.0 and not game.vitals.god_mode, "new save fields load without persisting God Mode")
	game.queue_free()
	await create_timer(0.25).timeout
	print("OVERHAUL failures=", failures)
	quit(failures)
