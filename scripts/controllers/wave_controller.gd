class_name WaveController
extends Node

@export var asteroid_controller: AsteroidSpawnController
@export var first_wave_asteroids := 4
@export var max_asteroid_count := 11

@onready var _timer: Timer = %Timer

var wave := 0

func reset() -> void:
	wave = 0

func stop() -> void:
	_timer.stop()

func next_wave():
	if wave == 0:
		_spawn_wave()
		return
	_timer.start()

func _ready() -> void:
	_timer.timeout.connect(_on_timer_timeout)

func _spawn_wave() -> void:
	wave += 1
	asteroid_controller.spawn_asteroids(
		mini(first_wave_asteroids + wave - 1, max_asteroid_count)
	)

func _on_timer_timeout() -> void:
	_spawn_wave()
