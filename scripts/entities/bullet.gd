class_name Bullet
extends Area2D

@export_group("Behavior")
@export var speed := 800
@export var lifetime := 0.9

@export_group("Render")
@export_color_no_alpha var color := Color.WHITE
@export var radius := 2.0

var velocity := Vector2.ZERO

func launch(from: Transform2D) -> void:
	global_transform = from
	velocity = from.x * speed

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	get_tree().create_timer(lifetime, false).timeout.connect(queue_free)

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)

func _physics_process(delta: float) -> void:
	position += velocity * delta

func _on_area_entered(area: Area2D) -> void:
	if is_queued_for_deletion():
		return
	if area is Asteroid:
		(area as Asteroid).hit()
		queue_free()
