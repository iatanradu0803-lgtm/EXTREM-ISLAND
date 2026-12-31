extends CharacterBody3D

var camera := Camera3D.new()
var playing := false

func _ready() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.8
	capsule.radius = 0.35
	collider.shape = capsule
	add_child(collider)
	camera.position.y = 0.65
	camera.fov = 78.0
	add_child(camera)

func _input(event: InputEvent) -> void:
	if not playing or not event is InputEventMouseMotion:
		return
	if DisplayServer.get_name() != "headless" and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	rotate_y(-event.screen_relative.x * 0.002)
	camera.rotation.x = clampf(camera.rotation.x - event.screen_relative.y * 0.002, -1.5, 1.5)

func _physics_process(delta: float) -> void:
	if not playing:
		return
	var direction := Input.get_vector("left", "right", "forward", "back")
	var movement := transform.basis * Vector3(direction.x, 0, direction.y)
	var speed := 8.0 if Input.is_action_pressed("sprint") else 4.6
	velocity.x = movement.x * speed
	velocity.z = movement.z * speed
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = 4.7
	move_and_slide()
