extends SceneTree

const Game = preload("res://core/island.tscn")
var failed := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	failed += int(not condition)

func press(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	key = key.duplicate()
	key.pressed = false
	Input.parse_input_event(key)
	Input.flush_buffered_events()

func run() -> void:
	var game = Game.instantiate()
	root.add_child(game)
	game.start_world(42, {"inventory":{"axe":1,"wood":8,"stone":7,"spear":1},"equipped":"axe"})
	check(game.hotbar.cells.size() == 4 and game.hotbar.slots.size() == 4, "four visible hotbar cells")
	check(game.hotbar.names[0].text == "Stone Axe" and game.hotbar.counts[0].text.contains("In hand"), "equipped item highlighted")
	press(KEY_2)
	check(game.kit.equipped == "wood" and game.kit.view.tool.get_child_count() == 1, "2 equips and displays wood")
	press(KEY_2)
	check(game.kit.equipped.is_empty(), "same hotkey empties hands")
	check(game.collect_stack("wood", 2) and game.inventory.wood == 10, "same type stacks when full")
	check(not game.collect_stack("torch", 1) and not game.inventory.has("torch"), "fifth type rejected")
	check(game.can_add_stack("torch", {"wood":10}), "recipe can free a slot by consuming a stack")
	press(KEY_4)
	press(KEY_G)
	check(not game.inventory.has("spear") and game.hotbar.slots[3].is_empty() and game.dropped.size() == 1, "G drops stack and frees its slot")
	var id: String = game.dropped.keys()[0]
	game.interact({"collider":game.props.resources[id]})
	check(game.inventory.get("spear",0) == 1 and game.dropped.is_empty() and game.hotbar.slots[3] == "spear", "dropped stack picked up with exact count")
	press(KEY_4)
	press(KEY_G)
	var snapshot := {"inventory":game.inventory.duplicate(),"equipped":game.kit.equipped}
	game.write_inventory_state(snapshot)
	game.start_world(42, snapshot)
	check(game.dropped.size() == 1 and game.hotbar.slots[3].is_empty() and not game.inventory.has("spear"), "dropped stack and slot state restore")
	game.start_world(42, {"inventory":{"axe":1,"wood":8,"stone":7,"spear":1,"torch":1},"equipped":"torch"})
	check(game.inventory.size() == 4 and game.inventory.has("torch") and game.dropped.size() == 1, "legacy overflow is recoverable and active tool is kept")
	if DisplayServer.get_name() != "headless":
		await create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.tools/hotbar.png")
	game.queue_free()
	await create_timer(0.20).timeout
	print("HOTBAR failures=", failed)
	quit(int(failed > 0))
