extends Node3D

const Models = preload("res://building/models.gd")

var trees: Dictionary = {}
var damage: Dictionary = {}
var spring: StaticBody3D

func populate(terrain: Node3D, world_seed: int, state: Dictionary) -> void:
	damage = state.duplicate()
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed
	for index in range(18):
		var angle := 0.37 + index * TAU / 18.0
		var distance := rng.randf_range(24.5, 37.0)
		var x := sin(angle) * distance
		var z := -cos(angle) * distance
		var at := Vector3(x, terrain.height_at(x, z), z)
		spawn_tree(str(index), at)
	spring = StaticBody3D.new()
	spring.collision_layer = 2
	spring.position = Vector3(12, terrain.height_at(12, -9), -9)
	spring.set_meta("fresh_water", true)
	add_child(spring)
	var pool := CylinderMesh.new()
	pool.top_radius = 1.05
	pool.bottom_radius = 1.0
	pool.height = 0.16
	pool.radial_segments = 12
	Models.model(spring, pool, Vector3.UP * 0.10, Color("#369492"))
	for index in range(9):
		var angle := index * TAU / 9.0
		var rock := SphereMesh.new()
		rock.radial_segments = 6
		rock.rings = 2
		rock.radius = 0.30
		rock.height = 0.36
		Models.model(spring, rock, Vector3(cos(angle) * 1.02, 0.12, sin(angle) * 1.02), Color("#5e726c"))
	var detection := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 1.04
	shape.height = 0.36
	detection.shape = shape
	detection.position.y = 0.18
	spring.add_child(detection)
	var marker := Label3D.new()
	marker.text = "FRESHWATER SPRING"
	marker.font_size = 34
	marker.pixel_size = 0.005
	marker.position.y = 0.77
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	spring.add_child(marker)

func spawn_tree(id: String, at: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = at
	body.collision_layer = 2
	body.set_meta("tree_id", id)
	add_child(body)
	trees[id] = body
	var stump := Models.limb(body, Vector3.UP * 0.18, 0.22, 0.36, Color("#73543c"))
	stump.name = "Stump"
	if int(damage.get(id, 0)) >= 3:
		return
	var trunk := Node3D.new()
	trunk.name = "Tree"
	body.add_child(trunk)
	Models.limb(trunk, Vector3.UP * 1.50, 0.23, 3.0, Color("#69503b"))
	for index in range(3):
		var canopy := CylinderMesh.new()
		canopy.top_radius = 0.05
		canopy.bottom_radius = 1.43 - 0.28 * index
		canopy.height = 2.15
		canopy.radial_segments = 7
		Models.model(trunk, canopy, Vector3.UP * (2.95 + index * 0.72), Color("#315b42").lightened(index * 0.035))
	var collider := CollisionShape3D.new()
	collider.name = "TrunkCollision"
	var shape := CylinderShape3D.new()
	shape.radius = 0.25
	shape.height = 2.95
	collider.shape = shape
	collider.position.y = 1.475
	body.add_child(collider)

func chop(body: StaticBody3D, from: Vector3) -> int:
	var id: String = body.get_meta("tree_id")
	var strikes := int(damage.get(id, 0))
	if strikes >= 3:
		return 0
	strikes += 1
	damage[id] = strikes
	var tree: Node3D = body.get_node("Tree")
	if strikes < 3:
		var sway := create_tween().bind_node(tree)
		sway.tween_property(tree, "rotation:z", 0.035, 0.07)
		sway.tween_property(tree, "rotation:z", 0.0, 0.12)
		return strikes
	body.get_node("TrunkCollision").disabled = true
	var direction := body.global_position - from
	var axis := Vector3(direction.z, 0.0, -direction.x).normalized()
	if axis.is_zero_approx():
		axis = Vector3.RIGHT
	var fall := create_tween().bind_node(tree).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_method(func(angle: float): tree.quaternion = Quaternion(axis, angle), 0.0, PI * 0.49, 0.95)
	fall.tween_callback(tree.queue_free)
	return strikes
