extends Node

const RATE := 22050
var steps := AudioStreamPlayer.new()
var impact := AudioStreamPlayer.new()
var fire := AudioStreamPlayer.new()
var water: AudioStreamPlayer3D
var grass_step: AudioStreamWAV
var sand_step: AudioStreamWAV
var axe_hit: AudioStreamWAV
var tree_fall: AudioStreamWAV
var step_distance := 0.0
var active := false

func _ready() -> void:
	for source in [steps, impact, fire]:
		add_child(source)
	steps.volume_db = -15.0
	impact.volume_db = -13.0
	fire.stream = make_clip("fire", 4.0)
	fire.volume_db = -38.0
	grass_step = make_clip("grass", 0.23)
	sand_step = make_clip("sand", 0.19)
	axe_hit = make_clip("axe", 0.24)
	tree_fall = make_clip("fall", 0.96)

func connect_spring(spring: Node3D) -> void:
	if is_instance_valid(water):
		water.stop()
	water = AudioStreamPlayer3D.new()
	water.stream = make_clip("water", 4.0)
	water.volume_db = -17.0
	water.unit_size = 2.0
	water.max_distance = 15.0
	spring.add_child(water)
	water.position.y = 0.4
	if DisplayServer.get_name() != "headless":
		water.play()
		water.stream_paused = not active
	step_distance = 0.0

func _exit_tree() -> void:
	for source in [steps, impact, fire, water]:
		if is_instance_valid(source):
			source.stop()

func set_active(enabled: bool) -> void:
	if active == enabled:
		return
	active = enabled
	if DisplayServer.get_name() == "headless":
		return
	if is_instance_valid(water):
		water.stream_paused = not enabled
	if enabled:
		fire.play()
	else:
		fire.stop()
		steps.stop()
		impact.stop()

func update_scene(player: CharacterBody3D, heat: float, delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var sound_level := -60.0 if heat <= 0.0 else lerpf(-39.0, -18.0, heat)
	fire.volume_db = move_toward(fire.volume_db, sound_level, delta * 80.0)
	var speed := Vector2(player.get_real_velocity().x, player.get_real_velocity().z).length()
	if not player.playing or not player.is_on_floor() or speed < 0.7:
		step_distance = 0.0
		return
	step_distance += speed * delta
	var interval := 2.0 if speed > 5.2 else 1.48
	if step_distance >= interval:
		step_distance = fmod(step_distance, interval)
		steps.stream = sand_step if player.position.y < 4.0 else grass_step
		steps.pitch_scale = randf_range(0.90, 1.10)
		steps.play()

func chop(felled: bool) -> void:
	impact.stream = tree_fall if felled else axe_hit
	if DisplayServer.get_name() != "headless":
		impact.play()

func make_clip(kind: String, seconds: float) -> AudioStreamWAV:
	var count := roundi(seconds * RATE)
	var loop := kind in ["fire", "water"]
	var pcm := PackedByteArray()
	pcm.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = kind.hash()
	var filtered := 0.0
	var slow := 0.0
	var pulse := 0.0
	for index in range(count):
		var time := float(index) / RATE
		var noise := rng.randf_range(-1.0, 1.0)
		filtered = lerpf(filtered, noise, 0.10)
		slow = lerpf(slow, noise, 0.016)
		var sample := 0.0
		match kind:
			"water":
				sample = (filtered * 0.24 + (noise - filtered) * 0.025) * (0.72 + sin(TAU * time * 1.75) * 0.16)
			"fire":
				if rng.randf() < 0.0026:
					pulse = rng.randf_range(0.05, 0.23)
				pulse *= 0.986
				sample = slow * 0.35 + noise * (0.018 + pulse)
			"grass", "sand":
				var crunch := 0.5 + 0.5 * sin(TAU * time * (39.0 if kind == "sand" else 25.0))
				sample = (filtered * 0.38 + noise * (0.22 if kind == "sand" else 0.11)) * (0.55 + crunch * 0.45) * exp(-time * 17.0)
			"axe":
				sample = (noise * 0.24 + sin(TAU * time * 176.0) * 0.46 + filtered * 0.27) * exp(-time * 23.0)
			"fall":
				sample = noise * 0.24 * exp(-time * 6.0) + (slow * 0.72 + sin(TAU * time * 53.0) * 0.23) * exp(-pow((time - 0.62) * 9.0, 2.0))
		var envelope := minf(1.0, minf(time, seconds - time) / (0.065 if loop else 0.009))
		pcm.encode_s16(index * 2, roundi(clampf(sample * envelope, -1.0, 1.0) * 32767.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = pcm
	if loop:
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
		clip.loop_end = count
	return clip
