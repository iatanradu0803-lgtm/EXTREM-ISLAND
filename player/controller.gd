extends CharacterBody3D

const FirstPersonBody = preload("res://player/first_person_body.gd")

var body := FirstPersonBody.new()
var camera := Camera3D.new()
var capsule := CapsuleShape3D.new()
var collider := CollisionShape3D.new()
var playing := false
var can_sprint := true
var flying := false
var noclip := false
var mouse_sway := Vector2.ZERO
var gait := 0.0
var crouched := false
var eye_height := 0.65

func _ready() -> void:
	floor_snap_length = 0.42
	floor_max_angle = deg_to_rad(49.0)
	floor_constant_speed = true
	capsule.height = 1.8
	capsule.radius = 0.35
	collider.shape = capsule
	add_child(collider)
	camera.position.y = eye_height
	camera.fov = 78.0
	add_child(camera)
	add_child(body)

func _input(event: InputEvent) -> void:
	if not playing or not event is InputEventMouseMotion:
		return
	if DisplayServer.get_name() != "headless" and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	rotate_y(-event.screen_relative.x * 0.002)
	camera.rotation.x = clampf(camera.rotation.x - event.screen_relative.y * 0.002, -1.5, 1.5)
	mouse_sway = (event.screen_relative * 0.002).limit_length(0.11)

func update_crouch(wanted: bool) -> void:
	if wanted == crouched:
		return
	if not wanted:
		var standing := CapsuleShape3D.new()
		standing.radius = capsule.radius - 0.025
		standing.height = 1.74
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = standing
		query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP * 0.035)
		query.exclude = [get_rid()]
		if not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
			return
	crouched = wanted
	capsule.height = 1.15 if crouched else 1.8
	collider.position.y = (capsule.height - 1.8) * 0.5

func _physics_process(delta: float) -> void:
	if not playing:
		return
	if flying:
		var axes := Input.get_vector("left", "right", "forward", "back")
		var rise := Input.get_action_strength("jump") - Input.get_action_strength("crouch")
		velocity = (global_basis * Vector3(axes.x, rise, axes.y)).limit_length(1.0) * 11.0
		if noclip:
			global_position += velocity * delta
		else:
			move_and_slide()
		return
	update_crouch(Input.is_action_pressed("crouch"))
	var direction := Input.get_vector("left", "right", "forward", "back")
	var movement := transform.basis * Vector3(direction.x, 0, direction.y)
	var speed := 8.0 if Input.is_action_pressed("sprint") and can_sprint else 4.6
	if crouched:
		speed = 2.25
	var grounded := is_on_floor()
	var acceleration := 24.0 if grounded else 9.0
	velocity.x = move_toward(velocity.x, movement.x * speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, movement.z * speed, acceleration * delta)
	if not grounded:
		velocity.y = maxf(velocity.y - 9.8 * delta, -24.0)
		if is_on_wall() and get_wall_normal().y > 0.15:
			var downhill := get_wall_normal()
			velocity.x += downhill.x * 6.0 * delta
			velocity.z += downhill.z * 6.0 * delta
	elif Input.is_action_just_pressed("jump") and not crouched:
		velocity.y = 4.7
	elif direction.length() > 0.1:
		try_step(Vector3(velocity.x, 0.0, velocity.z) * delta)
	move_and_slide()
	mouse_sway = mouse_sway.lerp(Vector2.ZERO, minf(delta * 11.0, 1.0))
	var walking := is_on_floor() and get_real_velocity().length() > 0.4
	if walking:
		gait += delta * (11.0 if speed > 5.0 else 8.0)
	eye_height = lerpf(eye_height, 0.05 if crouched else 0.65, minf(delta * 12.0, 1.0))
	var eye_bob := sin(gait * 2.0) * 0.014 if walking else 0.0
	camera.position.y = lerpf(camera.position.y, eye_height + eye_bob, minf(delta * 18.0, 1.0))

func _process(delta: float) -> void:
	body.synchronize(self, delta)

func try_step(motion: Vector3) -> void:
	var wall := KinematicCollision3D.new()
	if not test_move(global_transform, motion, wall) or wall.get_normal().y >= cos(floor_max_angle):
		return
	var foot := global_position - Vector3.UP * 0.9
	var ahead := foot + motion.normalized() * (capsule.radius + 0.12) + motion
	var ray := PhysicsRayQueryParameters3D.create(ahead + Vector3.UP * 0.39, ahead - Vector3.UP * 0.10, collision_mask)
	ray.exclude = [get_rid()]
	var tread := get_world_3d().direct_space_state.intersect_ray(ray)
	if tread.is_empty() or tread.normal.y < cos(floor_max_angle):
		return
	var rise: float = tread.position.y - foot.y
	if rise < 0.035 or rise > 0.38:
		return
	var lift := Vector3.UP * (rise + 0.025)
	if not test_move(global_transform, lift) and not test_move(global_transform.translated(lift), motion):
		global_position += lift
