class_name ScreenWrap
extends Node

@export var target: Node2D
@export var margin := 32.0

func _physics_process(_delta: float) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	target.position.x = wrapf(target.position.x, -margin, viewport_size.x + margin)
	target.position.y = wrapf(target.position.y, -margin, viewport_size.y + margin)
