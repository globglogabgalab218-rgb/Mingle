extends Node

@onready var music_bus := AudioServer.get_bus_index("Music")
@onready var sfx_bus := AudioServer.get_bus_index("SFX")

func _ready() -> void:
	if music_bus == -1:
		AudioServer.add_bus(1)
		music_bus = 1
		AudioServer.set_bus_name(music_bus, "Music")
	if sfx_bus == -1:
		AudioServer.add_bus(2)
		sfx_bus = 2
		AudioServer.set_bus_name(sfx_bus, "SFX")
	apply_settings()

func apply_settings() -> void:
	_set_bus_volume(AudioServer.get_bus_index("Master"), SaveManager.get_setting("master_volume", 0.8))
	_set_bus_volume(AudioServer.get_bus_index("Music"), SaveManager.get_setting("music_volume", 0.7))
	_set_bus_volume(AudioServer.get_bus_index("SFX"), SaveManager.get_setting("sfx_volume", 0.8))

func _set_bus_volume(bus: int, value: float) -> void:
	if bus >= 0:
		AudioServer.set_bus_volume_db(bus, linear_to_db(clamp(value, 0.0, 1.0)))
