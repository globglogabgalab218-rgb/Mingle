extends Control

@onready var start_button: Button = %StartButton
@onready var continue_button: Button = %ContinueButton
@onready var settings_button: Button = %SettingsButton
@onready var quit_button: Button = %QuitButton

func _ready() -> void:
	continue_button.disabled = SaveManager.data.highest_night_completed <= 0
	start_button.pressed.connect(_on_start_button_pressed)
	continue_button.pressed.connect(_on_continue_button_pressed)
	settings_button.pressed.connect(_on_settings_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)

func _on_start_button_pressed() -> void:
	GameManager.start_game(1)
	queue_free()

func _on_continue_button_pressed() -> void:
	GameManager.start_game(SaveManager.get_continue_night())
	queue_free()

func _on_settings_button_pressed() -> void:
	var settings := load("res://scenes/ui/Settings.tscn").instantiate()
	add_child(settings)

func _on_quit_button_pressed() -> void:
	get_tree().quit()
