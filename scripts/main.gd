extends Node2D

enum GameState { READY, PLAYING, GAME_OVER }

const START_LIVES := 3

@export_group("Bullets")
@export var bullet_scene: PackedScene
@export var max_bullets := 5

@export_group("Asteroids")
@export var asteroid_scene: PackedScene
@export var asteroid_initial_size: AsteroidSize
@export var asteroid_safe_distance := 200.0

@export_group("Waves")
@export var first_wave_asteroids := 4
@export var max_asteroid_count := 11

@export_group("Ufo")
@export var ufo_scene: PackedScene
@export var min_spawn_time := 8.0
@export var max_spawn_time := 16.0

@onready var _ship: Ship = %Ship
@onready var _bullets: Node2D = %Bullets
@onready var _asteroids: Node2D = %Asteroids
@onready var _wave_timer: Timer = %WaveTimer
@onready var _hud: Hud = %HUD
@onready var _pause_controller: PauseController = %PauseController
@onready var _ufo_timer: Timer = %UfoTimer

var _score := 0:
	set(value):
		if _score == value:
			return
		_score = value
		_hud.set_score(_score)
var _best_score := 0:
	set(value):
		if _best_score == value:
			return
		_best_score = value
		_hud.set_best_score(_best_score)
var _state := GameState.READY
var _wave := 0
var _asteroid_count := 0
var _lives := 0:
	set(value):
		if _lives == value:
			return
		_lives = value
		_hud.set_lives(_lives)

# --- Lifecycle ---

func _ready() -> void:
	SaveManager.load_game()
	_best_score = SaveManager.best_score
	_ship.bullet_fired.connect(_on_ship_bullet_fired)
	_ship.crashed.connect(_on_ship_crashed)
	_wave_timer.timeout.connect(_next_wave)
	_pause_controller.pause_changed.connect(_on_pause_changed)
	_ufo_timer.timeout.connect(_on_ufo_timer_timeout)
	_reset()
	_change_state(GameState.READY)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("start") and _state != GameState.PLAYING:
		_change_state(GameState.PLAYING)

# --- Helpers ---

func _reset() -> void:
	for container: Node2D in [_bullets, _asteroids]:
		for child in container.get_children():
			child.queue_free()
	_score = 0
	_wave = 0
	_asteroid_count = 0
	_lives = START_LIVES
	_spawn_ship()

func _spawn_asteroids(count: int) -> void:
	_asteroid_count += count
	for i in count:
		_spawn_asteroid(asteroid_initial_size, _random_position())

func _spawn_asteroid(size: AsteroidSize, at: Vector2) -> void:
	var asteroid := asteroid_scene.instantiate() as Asteroid
	asteroid.destroyed.connect(_on_asteroid_destroyed)
	asteroid.setup(size, at)
	_asteroids.add_child(asteroid)

func _random_position() -> Vector2:
	var size := get_viewport_rect().size
	var spot := _ship.position
	while (spot - _ship.position).length() < asteroid_safe_distance:
		spot = Vector2(randf() * size.x, randf() * size.y)
	return spot

func _next_wave() -> void:
	_wave += 1
	_spawn_asteroids(mini(first_wave_asteroids + _wave - 1, max_asteroid_count))

func _spawn_ship() -> void:
	_ship.spawn(get_viewport_rect().size / 2.0)

func _spawn_ufo() -> void:
	var size := get_viewport_rect().size
	var ufo := ufo_scene.instantiate() as Ufo
	var length := ufo.ufo_length
	var wobble_height := ufo.wobble_height
	var pos_x := [-length, size.x + length].pick_random() as float
	var pos_y := randf() * (size.y - wobble_height) + wobble_height
	var dir := 1.0 if pos_x < 0 else -1.0
	ufo.spawn(Vector2(pos_x, pos_y), dir)
	ufo.exited.connect(_on_ufo_exited)
	ufo.destroyed.connect(_on_ufo_destoyed)
	add_child(ufo)

func _start_ufo_timer() -> void:
	_ufo_timer.start(randf_range(min_spawn_time, max_spawn_time))

#  -- State management ---

func _change_state(new_state: GameState) -> void:
	_state = new_state
	_pause_controller.can_pause = _state == GameState.PLAYING
	match _state:
		GameState.READY:
			_on_ready()
		GameState.PLAYING:
			_on_playing()
		GameState.GAME_OVER:
			_on_game_over()

func _on_ready() -> void:
	_ship.remove()
	_spawn_asteroids(first_wave_asteroids)
	_hud.set_message("Press Enter to start")

func _on_playing() -> void:
	_hud.clear_message()
	_reset()
	_next_wave()
	_start_ufo_timer()

func _on_game_over() -> void:
	_wave_timer.stop()
	_best_score = maxi(_score, _best_score)
	SaveManager.best_score = _best_score
	SaveManager.save_game()
	_hud.set_message("Game over\nPress Enter to restart")

# --- Connections ---

func _on_ship_bullet_fired(from: Transform2D) -> void:
	if _bullets.get_child_count() >= max_bullets:
		return
	var bullet := bullet_scene.instantiate() as Bullet
	bullet.launch(from)
	_bullets.add_child(bullet)

func _on_asteroid_destroyed(asteroid: Asteroid) -> void:
	var size := asteroid.size
	_asteroid_count -= 1
	if size.piece != null:
		_asteroid_count += asteroid.size.piece_count
		for i in asteroid.size.piece_count:
			_spawn_asteroid.call_deferred(asteroid.size.piece, asteroid.position)
	
	if _state != GameState.PLAYING:
		return
	
	_score += size.score
	if _asteroid_count == 0:
		_wave_timer.start()

func _on_ship_crashed() -> void:
	_lives -= 1
	if _lives <= 0:
		_change_state.call_deferred(GameState.GAME_OVER)
		return
	_spawn_ship()

func _on_pause_changed(paused: bool) -> void:
	if paused:
		_hud.set_message("Paused")
	else:
		_hud.clear_message()

func _on_ufo_exited() -> void:
	_start_ufo_timer()

func _on_ufo_timer_timeout() -> void:
	_spawn_ufo()

func _on_ufo_destoyed(ufo: Ufo) -> void:
	_score += ufo.score
	_start_ufo_timer()
