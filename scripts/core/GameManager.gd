extends Node

signal night_started(night: int)
signal night_won(night: int)
signal player_lost(enemy_name: String)

const NIGHTS_PATH := "res://data/nights.json"
const POWER_PATH := "res://data/power.json"

var night_config: Dictionary = {}
var power_config: Dictionary = {}
var current_night: int = 1
var game_scene: Node

func _ready() -> void:
	night_config = _load_json(NIGHTS_PATH)
	power_config = _load_json(POWER_PATH)

func start_game(night: int) -> void:
	current_night = clamp(night, 1, 5)
	if game_scene:
		game_scene.queue_free()
	game_scene = load("res://scenes/game/Game.tscn").instantiate()
	get_tree().root.add_child(game_scene)
	if game_scene.has_method("setup_night"):
		game_scene.setup_night(current_night, get_night_data(current_night), power_config)
	night_started.emit(current_night)

func return_to_menu() -> void:
	if game_scene:
		game_scene.queue_free()
	game_scene = null
	get_tree().change_scene_to_file("res://scenes/menu/Menu.tscn")

func complete_night() -> void:
	SaveManager.unlock_night(current_night)
	night_won.emit(current_night)

func lose_night(enemy_name: String) -> void:
	player_lost.emit(enemy_name)

func get_night_data(night: int) -> Dictionary:
	return night_config.get("nights", {}).get(str(night), {})

func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary else {}
