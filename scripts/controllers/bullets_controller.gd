class_name BulletsController
extends Node

@export var target: Node2D
@export var bullet_scene: PackedScene
@export var max_bullets := 4

func fire_bullet(from: Transform2D) -> void:
	if target.get_child_count() >= max_bullets:
		return
	var bullet := bullet_scene.instantiate() as Bullet
	bullet.launch(from)
	target.add_child(bullet)
	Sfx.play_shoot()

func clear() -> void:
	for child in target.get_children():
		child.queue_free()
