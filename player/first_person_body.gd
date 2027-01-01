extends Node3D

const MODEL = preload("res://assets/body/survivor.glb")
const CLOTH = preload("res://player/body_cloth.gdshader")
const CLIPS := {
	"idle":"Idle_Loop", "walk":"Walk_Loop", "run":"Sprint_Loop",
	"crouch":"Crouch_Idle_Loop", "creep":"Crouch_Fwd_Loop",
	"jump":"Jump_Start", "air":"Jump_Loop", "land":"Jump_Land"
}
var source: Node3D
var skeleton: Skeleton3D
var tree: AnimationTree
var playback: AnimationNodeStateMachinePlayback
var state := ""
var was_grounded := false
var air_time := 0.0
var landing_time := 0.0

func _ready() -> void:
	source = MODEL.instantiate()
	add_child(source)
	position = Vector3(0.0, -0.90, 0.17)
	source.rotation.y = PI
	skeleton = source.find_children("*", "Skeleton3D", true, false)[0]
	for mesh in source.find_children("*", "MeshInstance3D", true, false):
		var material := ShaderMaterial.new()
		material.shader = CLOTH
		mesh.material_override = material
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var animator := source.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var machine := AnimationNodeStateMachine.new()
	var index := 0
	for key in CLIPS:
		var clip := AnimationNodeAnimation.new()
		clip.animation = CLIPS[key]
		var node: AnimationNode = clip
		if key in ["walk", "run", "creep"]:
			var paced := AnimationNodeBlendTree.new()
			paced.add_node("Clip", clip)
			paced.add_node("Speed", AnimationNodeTimeScale.new())
			paced.connect_node("Speed", 0, "Clip")
			paced.connect_node("output", 0, "Speed")
			node = paced
		machine.add_node(key, node, Vector2(index % 4, floori(index / 4.0)) * Vector2(188, 100))
		index += 1
	for from in CLIPS:
		for to in CLIPS:
			if from == to:
				continue
			var transition := AnimationNodeStateMachineTransition.new()
			transition.xfade_time = 0.13
			machine.add_transition(from, to, transition)
	tree = AnimationTree.new()
	add_child(tree)
	tree.anim_player = tree.get_path_to(animator)
	tree.tree_root = machine
	tree.active = true
	playback = tree.get("parameters/playback")
	playback.start("idle")
	state = "idle"

func synchronize(player: CharacterBody3D, delta: float) -> void:
	visible = player.camera.rotation.x < -0.48
	var grounded := player.is_on_floor()
	var speed := Vector2(player.get_real_velocity().x, player.get_real_velocity().z).length()
	var goal := "idle"
	if grounded:
		if not was_grounded and air_time > 0.16:
			landing_time = 0.23
		air_time = 0.0
		landing_time = maxf(landing_time - delta, 0.0)
		if landing_time > 0.0:
			goal = "land"
		elif player.crouched:
			goal = "creep" if speed > 0.25 else "crouch"
		elif speed > 0.25:
			goal = "run" if speed > 5.2 else "walk"
	else:
		air_time += delta
		goal = "jump" if player.velocity.y > 0.0 and air_time < 0.18 else "air"
	was_grounded = grounded
	if goal in ["walk", "run", "creep"]:
		var reference := 8.0 if goal == "run" else (2.25 if goal == "creep" else 4.6)
		tree.set("parameters/%s/Speed/scale" % goal, clampf(speed / reference, 0.3, 1.3))
	if goal != state:
		playback.travel(goal)
		state = goal
	if grounded and speed > 0.25 and player.playing:
		var forward := -player.global_basis.z
		var movement := player.get_real_velocity()
		var angle := atan2(player.global_basis.x.dot(movement), forward.dot(movement))
		source.rotation.y = lerp_angle(source.rotation.y, PI - clampf(angle, -0.62, 0.62), minf(delta * 8.0, 1.0))
	else:
		source.rotation.y = lerp_angle(source.rotation.y, PI, minf(delta * 8.0, 1.0))
