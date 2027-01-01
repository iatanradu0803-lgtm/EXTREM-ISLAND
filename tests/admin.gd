extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	failures += int(not condition)

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	var release := event.duplicate() as InputEventKey
	release.pressed = false
	Input.parse_input_event(release)
	Input.flush_buffered_events()

func run() -> void:
	var game = load("res://core/island.tscn").instantiate()
	root.add_child(game)
	game.start_world(42, {})
	check(game.kit.admin_hint.text.contains("F10") and game.kit.admin_hint.text.contains("Add items"), "left panel explains Admin Mode")
	key(KEY_F10)
	check(game.admin.visible and not game.player.playing, "F10 opens the panel and releases player controls")
	for button in game.admin.find_children("*", "Button", true, false):
		if button.text in ["Add 10 wood", "Add 10 stone", "Add stone axe", "Add wooden spear", "Add hand torch"]:
			button.pressed.emit()
	check(game.inventory.get("wood") == 10 and game.inventory.get("stone") == 10, "resource buttons deliver stacks")
	check(game.inventory.get("axe") == 1 and game.inventory.get("spear") == 1 and not game.inventory.has("torch"), "tools obey four-slot inventory")
	check(game.admin.feedback.text.contains("Four slots full"), "full inventory feedback is clear")
	game.inventory.erase("spear")
	game.update_inventory()
	game.admin.grant_requested.emit("torch", 1)
	check(game.inventory.get("torch") == 1 and game.hotbar.slots.has("torch"), "torch grants when a slot is available")
	game.admin.protection.button_pressed = true
	check(game.vitals.god_mode and game.kit.admin_hint.text.contains("God Mode ON"), "checkbox enables protection and HUD status")
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.tools/admin-mode.png")
	key(KEY_F10)
	check(not game.admin.visible and game.player.playing, "F10 closes and restores control")
	game.advance_survival(2000.0, -1.0)
	check(game.vitals.health == 100.0 and game.vitals.hydration == 100.0 and game.vitals.temperature == 37.0, "God Mode blocks hunger-independent cold and dehydration simulation")
	key(KEY_F10)
	game.admin.protection.button_pressed = false
	key(KEY_ESCAPE)
	game.vitals.restore({"health":10.0,"hydration":0.0,"temperature":33.0})
	game.advance_survival(1.0, -1.0)
	check(not game.admin.visible and not game.vitals.god_mode and game.vitals.health < 10.0, "Escape closes and disabling restores normal damage")
	game.set_god_mode(true)
	game.start_world(42, {})
	check(not game.vitals.god_mode and not game.admin.visible, "protection does not carry into another world")
	game.queue_free()
	await create_timer(0.25).timeout
	print("ADMIN failures=", failures)
	quit(failures)
