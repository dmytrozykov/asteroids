class_name Ship
extends Area2D

@export_group("Shape")
@export_range(10.0, 30.0, 1.0) var length := 30.0
@export_range(1.0, 5.0, 0.5) var line_width := 2.0
@export_color_no_alpha var line_color := Color.WHITE

@export_group("Movement")
@export_range(0.5, 3.0, 0.1) var seconds_per_turn := 1.5

func _draw() -> void:
	draw_polyline(_get_points(), line_color, line_width)

func _get_points() -> PackedVector2Array:
	var half_length := length / 2.0
	var quarter_length := length / 4.0
	return [
		Vector2(-half_length, half_length), Vector2(half_length, 0),
		Vector2(-half_length, -half_length), Vector2(-quarter_length, 0),
		Vector2(-half_length, half_length)
	]

func _physics_process(delta: float) -> void:
	var rotation_speed := TAU / seconds_per_turn 
	var input := Input.get_axis("left", "right")
	rotation += input * rotation_speed * delta
