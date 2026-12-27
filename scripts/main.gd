extends Node2D

enum GameState { READY, PLAYING, GAME_OVER }

const START_LIVES := 3

@onready var _ship: Ship = %Ship
@onready var _hud: Hud = %HUD
@onready var _pause_controller: PauseController = %PauseController
@onready var _bullets_controller: BulletsController = %BulletsController
@onready var _enemy_bullets_controller: BulletsController = %EnemyBulletsController
@onready var _asteroid_spawn_controller: AsteroidSpawnController = %AsteroidSpawnController
@onready var _ufo_spawn_controller: UfoSpawnController = %UfoSpawnController
@onready var _wave_controller: WaveController = %WaveController
@onready var _effects_controller: EffectsController = %EffectsController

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
	_ship.bullet_fired.connect(_bullets_controller.fire_bullet)
	_ship.crashed.connect(_on_ship_crashed)
	_pause_controller.pause_changed.connect(_on_pause_changed)
	_asteroid_spawn_controller.asteroid_destroyed.connect(_on_asteroid_destroyed)
	_ufo_spawn_controller.ufo_destroyed.connect(_on_ufo_destoyed)
	_reset()
	_change_state(GameState.READY)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("start") and _state != GameState.PLAYING:
		_change_state(GameState.PLAYING)

# --- Helpers ---

func _reset() -> void:
	_asteroid_spawn_controller.clear()
	_bullets_controller.clear()
	_enemy_bullets_controller.clear()
	_ufo_spawn_controller.clear()
	_wave_controller.reset()
	_effects_controller.clear()
	_score = 0
	_lives = START_LIVES

func _spawn_ship() -> void:
	_ship.spawn(get_viewport_rect().size / 2.0)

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
	_wave_controller.next_wave()
	_hud.set_message("Press Enter to start")

func _on_playing() -> void:
	_spawn_ship()
	_hud.clear_message()
	_reset()
	_wave_controller.next_wave()
	_ufo_spawn_controller.start_spawning()

func _on_game_over() -> void:
	_ufo_spawn_controller.stop_spawning()
	_wave_controller.stop()
	_best_score = maxi(_score, _best_score)
	SaveManager.best_score = _best_score
	SaveManager.save_game()
	_hud.set_message("Game over\nPress Enter to restart")

# --- Connections ---

func _on_asteroid_destroyed(count: int, asteroid: Asteroid) -> void:
	_effects_controller.spawn_explosion_effect(asteroid.position, 
		int(asteroid.size.radius))
	if _state != GameState.PLAYING:
		return
	
	_score += asteroid.size.score
	if count == 0:
		_wave_controller.next_wave()

func _on_ship_crashed() -> void:
	_effects_controller.spawn_explosion_effect(_ship.position)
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

func _on_ufo_destoyed(score: int, at: Vector2) -> void:
	_effects_controller.spawn_explosion_effect(at)
	_score += score
