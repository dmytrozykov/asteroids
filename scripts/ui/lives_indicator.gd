@tool
class_name LivesIndicator
extends Control

const GAP := 4.0

@export var lives: int:
	set(value):
		if lives == value:
			return
		lives = value
		queue_redraw()
@export_range(0.5, 2.0, 0.1) var line_width := 1.0
@export_range(5.0, 32.0, 1.0) var length := 16.0
@export_color_no_alpha var color := Color.WHITE

var _points: PackedVector2Array = []

# --- Lifecycle ---

func _draw() -> void:
	if _points.is_empty():
		_points = Ship.generate_points(length)
	for i in lives:
		draw_set_transform(Vector2((length + GAP) * i + length / 2, length / 2.0), -PI / 2.0)
		draw_polyline(_points, color, line_width)

func _get_minimum_size() -> Vector2:
	return Vector2((length + GAP) * lives, length)
