extends SceneTree
const Models = preload("res://building/models.gd")
const Forest = preload("res://world/forest_mesh.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(128, 128)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var camera := Camera3D.new()
	camera.position.z = 2.0
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 0.83
	viewport.add_child(camera)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-28, -38, 0)
	key.light_energy = 1.55
	viewport.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(15, 137, 0)
	fill.light_energy = 0.85
	viewport.add_child(fill)
	for id in ["wood","stone","axe","spear","torch","berries"]:
		var item := Node3D.new()
		viewport.add_child(item)
		item.rotation = Vector3(0.25, -0.35, -0.65)
		if id == "stone":
			var stone := SphereMesh.new()
			stone.radius = 0.22
			stone.height = 0.31
			stone.radial_segments = 6
			stone.rings = 2
			Models.model(item, stone, Vector3.ZERO, Models.STEEL).material_override = Forest.stone_material()
		else:
			Models.populate(item, id)
			if id == "wood":
				item.rotation.z = 1.03
				item.scale = Vector3.ONE * 1.45
				item.get_child(0).material_override = Forest.bark_material()
			elif id == "berries":
				item.scale = Vector3.ONE * 2.2
			elif id == "spear":
				item.scale = Vector3.ONE * 0.63
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		if viewport.get_texture().get_image().save_png("res://assets/item-icons/" + id + ".png") != OK:
			quit(1)
			return
		item.queue_free()
		await process_frame
	quit()
