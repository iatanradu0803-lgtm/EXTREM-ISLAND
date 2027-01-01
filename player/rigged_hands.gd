extends Node3D

const SOURCE := preload("res://assets/hands/fps-hands.fbx")
const SIDE_NAMES := ["L", "R"]
const DIGITS := ["f_index", "f_middle", "f_ring", "f_pinky", "thumb"]

var skeleton: Skeleton3D
var skeleton_to_rig: Transform3D
var rig_to_skeleton: Transform3D
var wrists: Array[Vector3] = []
var rest_frames: Array[Basis] = []
var roots: Array[PackedInt32Array] = []
var fingers: Array[Dictionary] = []

func _ready() -> void:
	var model := SOURCE.instantiate()
	add_child(model)
	skeleton = model.find_child("Skeleton3D", true, false) as Skeleton3D
	skeleton_to_rig = global_transform.affine_inverse() * skeleton.global_transform
	rig_to_skeleton = skeleton_to_rig.affine_inverse()
	for mesh in model.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.custom_aabb = AABB(Vector3(-0.02, -0.02, -0.02), Vector3(0.04, 0.04, 0.04))
	for side in SIDE_NAMES:
		var wrist := point("hand." + side)
		wrists.append(wrist)
		var heading := point("f_middle.03." + side) - wrist
		var lateral := point("f_index.01." + side) - point("f_pinky.01." + side)
		rest_frames.append(frame(heading, lateral))
		roots.append(PackedInt32Array([skeleton.find_bone("clavicle." + side), skeleton.find_bone("forearm." + side + ".001")]))
		var joints := {}
		for digit in DIGITS:
			for joint in range(1, 4):
				var name := "%s.%02d.%s" % [digit, joint, side]
				var bone := skeleton.find_bone(name)
				if bone >= 0:
					joints[bone] = Vector2(joint, 1.0 if digit == "thumb" else 0.0)
		fingers.append(joints)

func point(bone_name: String) -> Vector3:
	return skeleton_to_rig * skeleton.get_bone_global_rest(skeleton.find_bone(bone_name)).origin

func frame(heading: Vector3, lateral: Vector3) -> Basis:
	var forward := heading.normalized()
	var normal := lateral.cross(forward).normalized()
	return Basis(forward.cross(normal).normalized(), forward, normal)

func pose(side: int, wrist_at: Vector3, heading: Vector3, roll: float, grip: float) -> void:
	var lateral := Vector3.RIGHT if side == 0 else Vector3.LEFT
	lateral = lateral.rotated(heading.normalized(), roll)
	var rotation := frame(heading, lateral) * rest_frames[side].inverse()
	var in_rig := Transform3D(rotation, wrist_at - rotation * wrists[side])
	var in_skeleton := rig_to_skeleton * in_rig * skeleton_to_rig
	for root_bone in roots[side]:
		skeleton.set_bone_pose(root_bone, in_skeleton * skeleton.get_bone_rest(root_bone))
	var bend_axis := (rig_to_skeleton.basis * rest_frames[side].x).normalized()
	for bone in fingers[side]:
		var data: Vector2 = fingers[side][bone]
		var point_basis := skeleton.get_bone_global_rest(bone).basis.orthonormalized()
		var base_rotation := skeleton.get_bone_rest(bone).basis.get_rotation_quaternion()
		var angle := grip * (0.35 if data.y > 0 else (0.82 if data.x < 3 else 0.57))
		var direction := -1.0 if side == 0 else 1.0
		var axis := point_basis.inverse() * bend_axis * direction
		skeleton.set_bone_pose_rotation(bone, base_rotation * Quaternion(axis.normalized(), angle))
