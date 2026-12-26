extends Node

const PATH := "user://game.save"

var best_score := 0

# --- Public methods ---

func save_game():
	var save_file := FileAccess.open(PATH, FileAccess.WRITE)
	if save_file == null:
		push_warning("SaveManager Error: failed to open save file - ", 
			error_string(FileAccess.get_open_error()))
		return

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
		push_warning("JSON Parse Error: ", json.get_error_message(), " in ", json_string)
		return
	
	if json.data is not Dictionary:
		push_warning("SaveManager Error: parsed data is not a Dictionary")
		return
	
	_parse_save_data(json.data)

# --- Private methods ---

func _get_save_data() -> Dictionary[String, Variant]:
	return {
		"best_score": best_score
	}

func _parse_save_data(data: Dictionary):
	if data.has("best_score"):
		var value = data["best_score"]
		if value is float and value >= 0:
			best_score = value
		else:
			push_warning("SaveManager Error: \"best_score\" value is not a valid number")
	else:
		push_warning("SaveManager Error: \"best_score\" value is not present")
