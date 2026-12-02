extends "res://scripts/items/collectible_item.gd"

@export var light_energy: float = 2.0
@export var light_range: float = 15.0
@export var light_angle: float = 35.0
@export var is_on: bool = false
@export_range(0.0, 1.0, 0.01, "or_greater") var switch_sound_start_offset: float = 0.14


@onready var light: SpotLight3D = $SpotLight3D
@onready var switch_audio: AudioStreamPlayer3D = $SwitchAudio


func _ready() -> void:
	super()
	add_to_group("flashlight_items")
	light.light_energy = light_energy
	light.spot_range = light_range
	light.spot_angle = light_angle
	light.visible = false


func _process(delta: float) -> void:
	super(delta)
	light.visible = is_equipped() and is_on


func _use() -> void:
	is_on = not is_on
	play_switch_sound.rpc()


# O clique e um evento: sincronizar is_on nao deve reproduzir sons antigos.
@rpc("authority", "call_local", "reliable")
func play_switch_sound() -> void:
	if switch_audio.stream == null:
		return
	# O arquivo click.mp3 tem silencio no inicio; o ajuste fica no Inspector.
	var start_offset := maxf(0.0, switch_sound_start_offset)
	var duration := switch_audio.stream.get_length()
	if duration > 0.0 and start_offset >= duration:
		start_offset = 0.0
	switch_audio.play(start_offset)


func _on_released() -> void:
	is_on = false
