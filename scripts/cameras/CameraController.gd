extends Node
class_name CameraController

signal camera_changed(index: int, zone: String)
signal camera_glitch(active: bool)

@export var camera_names: PackedStringArray = [
	"Office",
	"Hall Left",
	"Hall Right",
	"Main Diner",
	"Kitchen",
	"Storage",
	"Vent Junction",
	"Back Door"
]

var current_camera: int = 0
var glitch_chance: float = 0.03
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	set_camera(0)

func set_camera(index: int) -> void:
	current_camera = clamp(index, 0, camera_names.size() - 1)
	camera_changed.emit(current_camera + 1, camera_names[current_camera])

func tick_glitch() -> void:
	if rng.randf() < glitch_chance:
		camera_glitch.emit(true)
		await get_tree().create_timer(0.8).timeout
		camera_glitch.emit(false)

func get_label() -> String:
	return camera_names[current_camera]
