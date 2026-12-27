class_name Explosion
extends CPUParticles2D

func _ready() -> void:
	one_shot = true
	finished.connect(queue_free)
	emitting = true
