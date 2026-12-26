extends Node

const PATH := "user://game.save"

var best_score: int

# --- Public methods ---

func save_game():
	var save_file := FileAccess.open(PATH, FileAccess.WRITE)
	var data := _get_save_data()
	var json_string := JSON.stringify(data)
	save_file.store_line(json_string)

func load_game():
	if not FileAccess.file_exists(PATH):
		return
	
	var save_file := FileAccess.open(PATH, FileAccess.READ)
	var json_string := save_file.get_line()
	
	var json := JSON.new()
	var parse_result := json.parse(json_string)
	if not parse_result == OK:
		print("JSON Parse Error: ", json.get_error_message(), " in ", json_string)
		return
	
	_parse_save_data(json.data)

# --- Private methods ---

func _get_save_data() -> Dictionary[String, Variant]:
	return {
		"best_score": best_score
	}

func _parse_save_data(data: Dictionary):
	best_score = data.get("best_score") if data.has("best_score") else 0
