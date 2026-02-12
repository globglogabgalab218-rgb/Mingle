extends Node

const SAVE_PATH := "user://save_data.json"

var data: Dictionary = {
	"highest_night_completed": 0,
	"settings": {
		"master_volume": 0.8,
		"music_volume": 0.7,
		"sfx_volume": 0.8,
		"brightness": 1.0,
		"mouse_sensitivity": 0.6,
		"fullscreen": false,
		"bindings": {}
	}
}

func _ready() -> void:
	load_data()

func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		save_data()
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		data.merge(parsed, true)

func save_data() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Unable to write save file.")
		return
	file.store_string(JSON.stringify(data, "\t"))

func get_setting(key: String, fallback: Variant) -> Variant:
	return data.settings.get(key, fallback)

func set_setting(key: String, value: Variant) -> void:
	data.settings[key] = value
	save_data()

func unlock_night(night: int) -> void:
	data.highest_night_completed = max(data.highest_night_completed, night)
	save_data()

func get_continue_night() -> int:
	return clamp(data.highest_night_completed + 1, 1, 5)
