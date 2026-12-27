extends Node

const PITCH_MAX_OFFSET := 0.2

@onready var _shoot: AudioStreamPlayer = %Shoot
@onready var _explosion: AudioStreamPlayer = %Explosion

func play_shoot() -> void:
	_play_stream(_shoot)

func play_explosion() -> void:
	_play_stream(_explosion)

func _play_stream(player: AudioStreamPlayer) -> void:
	player.pitch_scale = 1.0 + randf_range(-PITCH_MAX_OFFSET, PITCH_MAX_OFFSET)
	player.play()
