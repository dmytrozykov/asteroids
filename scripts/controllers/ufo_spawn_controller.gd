class_name UfoSpawnController
extends Node

signal ufo_destroyed(score: int, at: Vector2)

@export var target: Node2D
@export var bullets_controller: BulletsController
@export var ship: Ship
@export var ufo_scene: PackedScene
@export var min_spawn_time := 8.0
@export var max_spawn_time := 16.0

@onready var _timer: Timer = %Timer

var _should_spawn := false
var _has_ufo := false

func start_spawning() -> void:
	_should_spawn = true
	_start_timer()

func stop_spawning() -> void:
	_should_spawn = false
	_timer.stop()

func _ready() -> void:
	_timer.timeout.connect(_spawn_ufo)

func _exit_tree() -> void:
	stop_spawning()

func clear() -> void:
	stop_spawning()
	for child in target.get_children():
		child.queue_free()
	_has_ufo = false

func _start_timer() -> void:
	_timer.start(randf_range(min_spawn_time, max_spawn_time))

func _spawn_ufo() -> void:
	if _has_ufo:
		_start_timer()
		return
	var size := get_viewport().get_visible_rect().size
	var ufo := ufo_scene.instantiate() as Ufo
	var length := ufo.ufo_length
	var wobble_height := ufo.wobble_height
	var pos_x := [-length, size.x + length].pick_random() as float
	var pos_y := randf() * (size.y - wobble_height * 2) + wobble_height
	var dir := 1.0 if pos_x < 0 else -1.0
	ufo.spawn(Vector2(pos_x, pos_y), dir)
	ufo.ship = ship
	ufo.exited.connect(_on_ufo_exited)
	ufo.destroyed.connect(_on_ufo_destroyed)
	ufo.bullet_fired.connect(bullets_controller.fire_bullet)
	target.add_child(ufo)
	_has_ufo = true

func _on_ufo_exited() -> void:
	_has_ufo = false
	
	if not _should_spawn:
		return
		
	_start_timer()

func _on_ufo_destroyed(ufo: Ufo) -> void:
	_has_ufo = false
	
	if not _should_spawn:
		return
		
	_start_timer()
	ufo_destroyed.emit(ufo.score, ufo.position)
