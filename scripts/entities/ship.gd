class_name Ship
extends Area2D

signal bullet_fired(from: Transform2D)
signal crashed

@export_group("Render")
@export_range(1.0, 5.0, 0.5) var line_width := 2.0
@export_range(10.0, 30.0, 1.0) var ship_length := 30.0
@export_color_no_alpha var ship_color := Color.WHITE
@export_range(5.0, 20.0, 1.0) var flame_length := 15.0
@export_color_no_alpha var flame_color := Color.RED
@export_range(0.1, 1.0, 0.1) var blink_duration := 0.4

@export_group("Movement")
@export_range(0.5, 3.0, 0.1) var seconds_per_turn := 1.5
@export_range(100.0, 1000.0, 10.0) var max_speed := 450.0
@export_range(80, 900, 10.0) var acceleration := 420.0
@export_range(0.0, 4.0, 0.05) var drag := 0.5

@onready var _muzzle: Marker2D = %Muzzle
@onready var _shoot_cooldown: Timer = %ShootCooldown
@onready var _collision_shape: CollisionPolygon2D = %CollisionPolygon2D
@onready var _respawn_area: Area2D = %RespawnArea
@onready var _shield_timer: Timer = %ShieldTimer
@onready var _respawn_timer: Timer = %RespawnTimer

var velocity := Vector2.ZERO

var _points: PackedVector2Array
var _is_alive := false
var _is_thrusting := false:
	set(value):
		if value == _is_thrusting:
			return
		_is_thrusting = value
		queue_redraw()
var _start_rotation := 0.0
var _blink: Tween

# --- Static methods ---

static func generate_points(length: float) -> PackedVector2Array:
	var half_length := length / 2.0
	var quarter_length := length / 4.0
	return [
		Vector2(-half_length, half_length), Vector2(half_length, 0),
		Vector2(-half_length, -half_length), Vector2(-quarter_length, 0),
		Vector2(-half_length, half_length)
	]

# --- Public methods ---

func spawn(at: Vector2) -> void:
	position = at
	rotation = _start_rotation
	velocity = Vector2.ZERO
	_respawn_timer.start()

func remove() -> void:
	_set_is_alive(false)

func hit() -> void:
	_crash()

func get_is_alive() -> bool:
	return _is_alive

# --- Lifecycle ---

func _ready() -> void:
	_start_rotation = rotation
	_points = generate_points(ship_length)
	_setup_collision_shape()
	area_entered.connect(_on_area_entered)
	_shield_timer.timeout.connect(_on_shield_timer_timeout)
	_respawn_timer.timeout.connect(_on_respawn_timer_timeout)

func _draw() -> void:
	if _is_thrusting:
		_draw_flame()
	_draw_ship()

func _physics_process(delta: float) -> void:
	_process_rotation(delta)
	_process_movement(delta)
	_process_shooting()

# --- Helpers ---

func _draw_ship() -> void:
	draw_polyline(_points, ship_color, line_width)

func _draw_flame() -> void:
	var base := -ship_length / 3
	var offset_y := ship_length / 4
	var points := [
		Vector2(base, offset_y),
		Vector2(base - flame_length, 0),
		Vector2(base, -offset_y),
	]
	draw_polyline(points, flame_color, line_width)

func _process_rotation(delta: float) -> void:
	var input := Input.get_axis("left", "right")
	var speed := TAU / seconds_per_turn 
	rotation += input * speed * delta

func _process_movement(delta: float) -> void:
	_is_thrusting = Input.is_action_pressed("thrust")
	
	if _is_thrusting:
		velocity += transform.x * acceleration * delta
		
	velocity *= exp(-drag * delta)
	velocity = velocity.limit_length(max_speed)
	
	position += velocity * delta

func _process_shooting() -> void:
	if Input.is_action_pressed("shoot") and _shoot_cooldown.is_stopped():
		_shoot_cooldown.start()
		bullet_fired.emit(_muzzle.global_transform)

func _setup_collision_shape() -> void:
	_collision_shape.polygon = _points.slice(0, -1)

func _set_is_alive(value: bool) -> void:
	_is_alive = value
	_is_thrusting = false
	visible = value
	set_physics_process(value)
	if value:
		_start_blinking()
		_respawn_timer.stop()
		_shield_timer.start()
	else:
		_stop_blinking()
		_shield_timer.stop()
		set_deferred("monitoring", false)
		set_deferred("monitorable", false)

func _try_set_alive() -> void:
	if _respawn_area.has_overlapping_areas():
		_respawn_timer.start()
		return
	_set_is_alive(true)

func _stop_blinking() -> void:
	if _blink:
		_blink.kill()
	modulate.a = 1.0

func _start_blinking() -> void:
	_stop_blinking()
	_blink = create_tween().set_loops()
	_blink.tween_property(self, "modulate:a", 0.0, blink_duration)
	_blink.tween_property(self, "modulate:a", 1.0, blink_duration)

func _crash() -> void:
	if not _is_alive:
		return
	_set_is_alive(false)
	crashed.emit()
	Sfx.play_explosion()

# --- Connections ---

func _on_area_entered(_area: Area2D) -> void:
	_crash()

func _on_respawn_timer_timeout() -> void:
	_try_set_alive()

func _on_shield_timer_timeout() -> void:
	_stop_blinking()
	set_deferred("monitoring", true)
	set_deferred("monitorable", true)
