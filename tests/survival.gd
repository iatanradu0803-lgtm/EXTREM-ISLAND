extends SceneTree

const Game = preload("res://core/island.tscn")
const Store = preload("res://saves/store.gd")
const Vitals = preload("res://survival/vitals.gd")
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
	var model := Vitals.new()
	model.step(130.0, -0.5, 0.0, false, false)
	check(model.temperature < 35.0 and model.health < 100.0 and model.hydration < 100.0, "night cools player and cold damages health")
	var cold := model.temperature
	model.step(60.0, -0.5, 1.0, false, false)
	check(model.temperature > cold + 2.0, "campfire reverses cold")
	model.restore({"hydration":0.0})
	model.step(5.0, 0.7, 0.0, false, false)
	check(model.health < 100.0 and model.drink() and model.hydration == 100.0, "dehydration damage and drinking")
	model.restore({"temperature":33.0})
	model.step(90.0, -0.5, 0.0, true, false)
	check(model.temperature > 33.8, "shelter reduces cold exposure")

	var game = Game.instantiate()
	root.add_child(game)
	game.start_world(42, {})
	game.player.set_process_input(false)
	await ticks(30)
	check(game.survival_bars.size() == 3 and game.survival_labels[0].text.begins_with("Health"), "three survival HUD bars")
	var spring: StaticBody3D = game.forage.spring
	var mark := spring.global_position
	game.player.position = mark + Vector3(0, 0.94, 2.1)
	game.player.rotation.y = 0.0
	game.player.camera.rotation.x = -0.8
	await ticks(12)
	var hit: Dictionary = game.looked_at()
	check(hit.get("collider") == spring, "spring is targetable by the camera")
	game.vitals.hydration = 41.0
	game.interact(hit)
	check(game.vitals.hydration >= 99.0 and game.status.text.contains("drank"), "spring interaction restores hydration")

	var tree: StaticBody3D = game.forage.trees["0"]
	game.chop_tree(tree)
	check(game.forage.damage.is_empty() and not game.inventory.has("wood"), "tree requires equipped axe")
	game.inventory["axe"] = 1
	game.kit.set_equipped("axe")
	var tree_at := tree.position
	game.player.position = tree_at + Vector3(0, 0.95, 1.85)
	game.player.rotation.y = 0.0
	game.player.camera.rotation.x = 0.0
	await ticks(10)
	hit = game.looked_at()
	check(hit.get("collider") == tree, "pine trunk can be aimed at")
	for n in range(3):
		game.next_chop = 0.0
		Input.action_press("primary")
		await ticks(2)
		Input.action_release("primary")
		await ticks(2)
	check(int(game.forage.damage.get("0", 0)) == 3 and int(game.inventory.get("wood", 0)) == 6, "axe strikes fell pine and grant wood once")
	game.chop_tree(tree)
	check(int(game.inventory.get("wood", 0)) == 6, "felled tree cannot grant duplicate wood")
	check(game.island_audio.impact.stream == game.island_audio.tree_fall and game.island_audio.tree_fall.get_length() > 0.8, "tree fall triggers a valid audio stream")

	game.kit.spawn("campfire", Vector3(6,16,2), 0.0, {})
	var fire = game.kit.placed.back()
	game.player.position = fire.position + Vector3(0,1.0,1.0)
	check(game.fire_heat_at(game.player.position) > 0.85, "placed lit campfire provides nearby warmth")
	game.kit.burn_fires(200.0)
	check(not fire.get_meta("state").lit and game.fire_heat_at(game.player.position) == 0.0, "campfire burns down and stops providing heat")
	game.kit.interact(fire, true)
	game.kit.interact(fire)
	check(fire.get_meta("state").lit and int(game.inventory.get("wood", 0)) == 5, "wood refuels campfire and permits relighting")
	game.kit.spawn("shelter", Vector3(-6,16,2), 0.45, {})
	check(game.kit.shelter_at(Vector3(-6,17,2)) and not game.kit.shelter_at(Vector3(-6,19,2)), "roof coverage recognizes player height and location")
	check(game.island_audio.water.stream.get_length() > 3.9 and game.island_audio.fire.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and game.island_audio.grass_step.data != game.island_audio.sand_step.data, "spring and fire loops plus distinct surface footsteps")
	if DisplayServer.get_name() != "headless":
		await get_tree_timer(0.3)
		check(game.island_audio.water.playing and game.island_audio.fire.playing, "environment streams play in the graphical build")
		game.set_playing(false)
		await ticks(3)
		check(game.island_audio.water.stream_paused and not game.island_audio.fire.playing, "pause suspends the soundscape")
		game.set_playing(true)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.tools/survival-hud.png")

	game.vitals.restore({"health":67.0, "hydration":47.0, "temperature":35.6})
	var snapshot := {"version":Store.VERSION, "seed":"42", "generator":2, "position":[0,17,0], "inventory":game.inventory.duplicate(), "removed":[], "fires":[], "vitals":game.vitals.snapshot(), "trees":game.forage.damage.duplicate()}
	game.kit.serialize(snapshot)
	var path := "user://survival-acceptance.json"
	check(Store.write(snapshot, path) == OK, "survival state writes to disk")
	game.start_world(42, Store.read(path))
	check(is_equal_approx(game.vitals.health, 67.0) and is_equal_approx(game.vitals.hydration, 47.0) and is_equal_approx(game.vitals.temperature, 35.6), "health, hydration and temperature restored")
	check(not game.forage.trees["0"].has_node("Tree") and game.kit.placed[0].get_meta("state").lit, "stump and campfire state restored")
	game.start_world(42, {})
	check(game.vitals.health == 100.0 and game.vitals.temperature == 37.0 and game.forage.trees["0"].has_node("Tree"), "legacy world loads with fresh survival defaults")
	game.vitals.restore({"health":1.0, "hydration":0.0, "temperature":32.0})
	game.advance_survival(5.0, -0.5)
	check(game.vitals.health == 50.0 and game.player.position.is_equal_approx(game.spawn_point()), "collapse returns player to starting area")
	game.queue_free()
	await create_timer(0.25).timeout
	print("SURVIVAL failures=", failures)
	quit(int(failures > 0))

func get_tree_timer(seconds: float) -> Signal:
	return create_timer(seconds).timeout
