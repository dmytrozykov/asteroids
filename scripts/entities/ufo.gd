class_name Ufo
extends Area2D

signal exited
signal destroyed(ufo: Ufo)
signal bullet_fired(from: Transform2D)

@export_group("Render")
@export_range(20.0, 50.0, 1.0) var ufo_length := 40.0
@export_range(1.0, 5.0, 0.5) var line_width := 2.0
@export_color_no_alpha var color := Color.WHITE

@export_group("Movement")
@export_range(50, 300, 10.0) var speed := 150.0
@export var wobble_height := 70.0
@export var wobble_factor := 0.01

@export_group("Gameplay")
@export var score := 200
@export_range(0.0, 45.0, 1.0, "radians_as_degrees") var shooting_error_margin := deg_to_rad(10.0)

@onready var _collision_polygon: CollisionPolygon2D = %CollisionPolygon2D
@onready var _fire_timer: Timer = %FireTimer

var h_velocity := 0.0
var ship: Ship

var _points: PackedVector2Array = []
var _start_pos_y := 0.0

# --- Static methods ---

static func generate_points(length: float) -> PackedVector2Array:
	var center := Vector2(length * 0.5, length * 0.125)
	var bottom := Vector2(length * 0.25, length * 0.5)
	var upper := Vector2(length * 0.25, -length * 0.15)
	var top := Vector2(length * 0.2, -length * 0.3)
	
	return [
		Vector2(-center.x, center.y), Vector2(-upper.x, upper.y),
		Vector2(-top.x, top.y), Vector2(top.x, top.y),
		Vector2(upper.x, upper.y), Vector2(center.x, center.y),
		Vector2(bottom.x, bottom.y), Vector2(-bottom.x, bottom.y),
		Vector2(-center.x, center.y), Vector2(center.x, center.y), 
	]

# --- Public methods ---

func spawn(at: Vector2, h_direction: float) -> void:
	position = at
	_start_pos_y = at.y
	h_velocity = h_direction * speed

func hit() -> void:
	if is_queued_for_deletion():
		return
	_fire_timer.stop()
	queue_free()
	destroyed.emit(self)
	Sfx.play_explosion()

# --- Lifecycle ---

func _ready() -> void:
	_points = generate_points(ufo_length)
	_setup_collision_polygon()
	_fire_timer.timeout.connect(_on_fire_timer_timeout)

func _draw() -> void:
	draw_polyline(_points, color, line_width)

func _physics_process(delta: float) -> void:
	position.x += h_velocity * delta
	position.y = _start_pos_y + sin(position.x * wobble_factor) * wobble_height
	_handle_bounds()

# --- Private methods ---

func _setup_collision_polygon() -> void:
	_collision_polygon.polygon = _points.slice(0, -2)

func _handle_bounds() -> void:
	var left_bound := -ufo_length
	var right_bound := get_viewport_rect().size.x + ufo_length
	if (position.x < left_bound and h_velocity < 0) or \
		(position.x > right_bound and h_velocity > 0):
		queue_free()
		exited.emit()

# --- Connections ---

func _on_fire_timer_timeout() -> void:
	if not ship.get_is_alive():
		return
	var angle := global_position.angle_to_point(ship.global_position) +\
		randf_range(-shooting_error_margin, shooting_error_margin)
	bullet_fired.emit(global_transform.rotated_local(angle))
