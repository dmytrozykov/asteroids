class_name Hud
extends Control

@onready var _score_label: Label = %ScoreLabel
@onready var _lives_indicator: LivesIndicator = %LivesIndicator
@onready var _message_label: Label = %MessageLabel

# --- Public methods ---

func set_score(value: int):
	_score_label.text = "%d" % value

func set_lives(value: int):
	_lives_indicator.lives = value

func set_message(text: String) -> void:
	_message_label.text = text

func clear_message() -> void:
	_message_label.text = ""
