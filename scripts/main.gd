extends Node2D

@export_group("Bullets")
@export var bullet_scene: PackedScene
@export var max_bullets := 5
@export_group("Asteroids")
@export var asteroid_scene: PackedScene
@export var asteroid_count := 6
@export var asteroid_speed := 70.0

@onready var _ship: Ship = %Ship
@onready var _bullets: Node2D = %Bullets
@onready var _asteroids: Node2D = %Asteroids

var _score := 0

func _ready() -> void:
	_ship.bullet_fired.connect(_on_ship_bullet_fired)
	_ship.crashed.connect(_on_ship_crashed)
	for i in asteroid_count:
		_spawn_asteroid(_random_postion())

func _spawn_asteroid(at: Vector2) -> void:
	var asteroid := asteroid_scene.instantiate() as Asteroid
	asteroid.destroyed.connect(_on_asteroid_destroyed)
	asteroid.launch(at, Vector2.from_angle(TAU * randf()) * asteroid_speed)
	_asteroids.add_child(asteroid)

func _random_postion() -> Vector2:
	var size := get_viewport_rect().size
	return Vector2(randf() * size.x, randf() * size.y)

func _on_ship_bullet_fired(from: Transform2D) -> void:
	if _bullets.get_child_count() >= max_bullets:
		return
	var bullet := bullet_scene.instantiate() as Bullet
	bullet.launch(from)
	_bullets.add_child(bullet)

func _on_asteroid_destroyed(_asteroid: Asteroid) -> void:
	_score += 1
	print("Score: ", _score)

func _on_ship_crashed() -> void:
	print("Ship crashed")
