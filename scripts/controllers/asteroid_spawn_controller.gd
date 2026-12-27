class_name AsteroidSpawnController
extends Node

signal asteroid_destroyed(count: int, score: int)

@export var target: Node2D
@export var ship: Node2D
@export var asteroid_scene: PackedScene
@export var asteroid_initial_size: AsteroidSize
@export var asteroid_safe_distance := 200.0

var count := 0

func spawn_asteroids(n: int) -> void:
	count += n
	for i in n:
		_spawn_asteroid(asteroid_initial_size, _random_position())

func clear() -> void:
	count = 0
	for child in target.get_children():
		child.queue_free()

func _spawn_asteroid(size: AsteroidSize, at: Vector2) -> Asteroid:
	var asteroid := asteroid_scene.instantiate() as Asteroid
	asteroid.destroyed.connect(_on_asteroid_destroyed)
	asteroid.setup(size, at)
	target.add_child(asteroid)
	return asteroid

func _random_position() -> Vector2:
	var size := get_viewport().get_visible_rect().size
	var spot := ship.position
	while (spot - ship.position).length() < asteroid_safe_distance:
		spot = Vector2(randf() * size.x, randf() * size.y)
	return spot

func _on_asteroid_destroyed(asteroid: Asteroid) -> void:
	var size := asteroid.size
	count -= 1
	if size.piece != null:
		count += asteroid.size.piece_count
		for i in asteroid.size.piece_count:
			_spawn_asteroid.call_deferred(asteroid.size.piece, asteroid.position)
	asteroid_destroyed.emit(count, size.score)
