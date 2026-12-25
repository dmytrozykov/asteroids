extends Node2D

@export var bullet_scene: PackedScene
@export var max_bullets := 4

@onready var _ship: Ship = %Ship
@onready var _bullets: Node2D = %Bullets

func _ready() -> void:
	_ship.bullet_fired.connect(_on_ship_bullet_fired)

func _on_ship_bullet_fired(from: Transform2D) -> void:
	if _bullets.get_child_count() >= max_bullets:
		return
	var bullet := bullet_scene.instantiate() as Bullet
	bullet.launch(from)
	_bullets.add_child(bullet)
