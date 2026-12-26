extends Node2D

@export_group("Bullets")
@export var bullet_scene: PackedScene
@export var max_bullets := 5
@export_group("Asteroids")
@export var asteroid_scene: PackedScene
@export var asteroid_count := 6
@export var asteroid_initial_size: AsteroidSize

@onready var _ship: Ship = %Ship
@onready var _bullets: Node2D = %Bullets
@onready var _asteroids: Node2D = %Asteroids

var _score := 0

func _ready() -> void:
	_ship.bullet_fired.connect(_on_ship_bullet_fired)
	_ship.crashed.connect(_on_ship_crashed)
	for i in asteroid_count:
		_spawn_asteroid(asteroid_initial_size, _random_position())

func _spawn_asteroid(size: AsteroidSize, at: Vector2) -> void:
	var asteroid := asteroid_scene.instantiate() as Asteroid
	asteroid.destroyed.connect(_on_asteroid_destroyed)
	asteroid.setup(size, at)
	_asteroids.add_child(asteroid)

func _random_position() -> Vector2:
	var size := get_viewport_rect().size
	return Vector2(randf() * size.x, randf() * size.y)

func _on_ship_bullet_fired(from: Transform2D) -> void:
	if _bullets.get_child_count() >= max_bullets:
		return
	var bullet := bullet_scene.instantiate() as Bullet
	bullet.launch(from)
	_bullets.add_child(bullet)

func _on_asteroid_destroyed(asteroid: Asteroid) -> void:
	_score += asteroid.size.score
	print("Score: ", _score)
	if asteroid.size.piece == null:
		return
	for i in asteroid.size.piece_count:
		_spawn_asteroid.call_deferred(asteroid.size.piece, asteroid.position)

func _on_ship_crashed() -> void:
	print("Ship crashed")
