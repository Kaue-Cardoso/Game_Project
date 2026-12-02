extends Node3D

@export var samples: Array[AudioStream] = []
@export_range(0.2, 4.0, 0.1) var step_distance: float = 1.0
@export_range(0.0, 2.0, 0.01) var sample_start_offset: float = 0.12

@onready var player: CharacterBody3D = get_parent() as CharacterBody3D
@onready var audio: AudioStreamPlayer3D = $StepAudio

var distance_since_step: float = 0.0
var last_sample: int = -1


func update_footsteps(delta: float, wants_to_move: bool) -> void:
	if not player.is_multiplayer_authority():
		return

	if (
		not wants_to_move
		or not player.is_round_active()
		or not player.is_on_floor()
		or samples.is_empty()
	):
		distance_since_step = 0.0
		return

	var motion: Vector3 = player.get_position_delta()
	motion.y = 0.0
	var traveled: float = motion.length()

	if traveled / maxf(delta, 0.0001) < 0.15:
		distance_since_step = 0.0
		return

	distance_since_step += traveled
	if distance_since_step < step_distance:
		return

	distance_since_step = fmod(distance_since_step, step_distance)

	var index: int = randi_range(0, samples.size() - 1)
	if samples.size() > 1 and index == last_sample:
		index = (index + 1) % samples.size()
	last_sample = index

	play_step.rpc(index, randf_range(0.94, 1.06))


@rpc("authority", "call_local", "unreliable")
func play_step(index: int, pitch: float) -> void:
	if not player.is_round_active():
		return
	if index < 0 or index >= samples.size() or samples[index] == null:
		return

	var step_stream: AudioStream = samples[index]

	if audio.stream != step_stream:
		audio.stream = step_stream

	audio.pitch_scale = clampf(pitch, 0.8, 1.2)

	var start_offset: float = maxf(0.0, sample_start_offset)
	var duration: float = step_stream.get_length()
	# Um áudio substituído pode ser mais curto que o offset salvo no Inspector.
	# Nesse caso, tocar desde o início preserva a pisada em vez de cortar sua cauda.
	if duration > 0.0 and start_offset >= duration - 0.03:
		start_offset = 0.0
	audio.play(start_offset)


func reset_for_round() -> void:
	distance_since_step = 0.0
	last_sample = -1
	audio.stop()
