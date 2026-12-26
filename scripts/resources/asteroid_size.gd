class_name AsteroidSize
extends Resource

@export var radius := 48.0
@export var score := 20
@export var min_speed := 40.0
@export var max_speed := 80.0
@export var piece: AsteroidSize
@export_range(0, 4) var piece_count := 2

func random_velocity() -> Vector2:
	return Vector2.from_angle(TAU * randf()) * randf_range(min_speed, max_speed)
