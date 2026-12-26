class_name Asteroid
extends Area2D

signal destroyed(asteroid: Asteroid)

@export_group("Render")
@export_color_no_alpha var color := Color.WHITE
@export var line_width := 2.0

@export_group("Shape")
@export_range(3, 24) var corners := 12
@export_range(0.1, 0.95, 0.05) var max_dent := 0.4
@export_range(0.5, 2.0, 0.05) var max_spin := 1.5

@onready var _collision_shape: CollisionPolygon2D = %CollisionPolygon2D
@onready var _screen_wrap: ScreenWrap = %ScreenWrap

var velocity := Vector2.ZERO
var size: AsteroidSize

var _points: PackedVector2Array
var _spin: float

func setup(new_size: AsteroidSize, at: Vector2) -> void:
	size = new_size
	position = at
	velocity = size.random_velocity()

func hit() -> void:
	if is_queued_for_deletion():
		return
	queue_free()
	destroyed.emit(self)

func _ready() -> void:
	_points = _make_points()
	_spin = randf_range(-max_spin, max_spin)
	_collision_shape.polygon = _points
	_screen_wrap.margin = size.radius

func _make_points() -> PackedVector2Array:
	var points: PackedVector2Array = []
	for i in corners:
		var angle := TAU * i / float(corners)
		var point := Vector2.from_angle(angle) * size.radius * randf_range(1.0 - max_dent, 1.0)
		points.push_back(point)
	return points

func _physics_process(delta: float) -> void:
	position += velocity * delta
	rotation += _spin * delta

func _draw() -> void:
	draw_polyline(_points, color, line_width)
	draw_line(_points[-1], _points[0], color, line_width)
