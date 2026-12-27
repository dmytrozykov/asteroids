class_name EffectsController
extends Node

@export var container: Node2D
@export var explosion_scene: PackedScene

func clear() -> void:
	for child in container.get_children():
		child.queue_free()

func spawn_explosion_effect(at: Vector2, particles: int = 30):
	var explosion := explosion_scene.instantiate() as Explosion
	explosion.amount = particles
	explosion.position = at
	container.add_child(explosion)
