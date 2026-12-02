extends CanvasLayer

@export var start_enabled: bool = true

@onready var player: CharacterBody3D = get_parent() as CharacterBody3D
@onready var overlay: ColorRect = $Overlay


func _ready() -> void:
	if not player.is_multiplayer_authority():
		hide()
		return

	overlay.material = overlay.material.duplicate() as ShaderMaterial
	set_effect_enabled(start_enabled)


func set_effect_enabled(enabled: bool) -> void:
	if not player.is_multiplayer_authority():
		return

	visible = enabled
