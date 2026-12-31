extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, label: String) -> void:
	print(("PASS " if condition else "FAIL ") + label)
	failures += int(not condition)

func capture(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/hands-" + name + ".png")

func run() -> void:
	var game = load("res://core/island.tscn").instantiate()
	root.add_child(game)
	game.start_world(42, {})
	game.player.set_process_input(false)
	await create_timer(0.35).timeout
	var view = game.kit.view
	var skeleton: Skeleton3D = view.hands.skeleton
	var index := skeleton.find_bone("f_index.02.R")
	var idle := skeleton.get_bone_pose_rotation(index)
	check(skeleton.get_bone_count() == 62 and index >= 0 and skeleton.find_bone("thumb.03.L") >= 0, "source rig and finger chains")
	check(view.hands.find_children("*", "MeshInstance3D", true, false).size() == 1, "single original skinned mesh")
	await capture("idle")
	for item in ["axe","spear","torch","wood","stone"]:
		game.inventory[item] = 1
		game.kit.set_equipped(item)
		await create_timer(0.3).timeout
		check(view.tool.visible and view.tool.get_child_count() > 0 and not idle.is_equal_approx(skeleton.get_bone_pose_rotation(index)), item + " uses its grip")
		await capture(item)
	for action in ["attack","collect","craft"]:
		view.action(action)
		await create_timer(0.10).timeout
		check(view.action_kind == action and view.action_time > 0.0, action + " animation")
	view.pack_open = true
	await create_timer(0.28).timeout
	check(view.pack_mix > 0.9 and not view.tool.visible and view.pack.visible and view.pack_flap.rotation.x < -1.2, "inventory opening shifts both hands and holsters item")
	await capture("inventory")
	game.queue_free()
	await create_timer(0.20).timeout
	print("RIG failures=", failures)
	quit(failures)
