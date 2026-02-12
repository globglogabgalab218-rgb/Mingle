extends Control

@onready var label: Label = %InfoLabel
@onready var next_button: Button = %NextButton
@onready var menu_button: Button = %MenuButton

func _ready() -> void:
	next_button.pressed.connect(_on_next_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)

func set_night(night: int) -> void:
	label.text = "Night %d Complete" % night

func _on_next_button_pressed() -> void:
	get_tree().paused = false
	GameManager.start_game(min(GameManager.current_night + 1, 5))
	queue_free()

func _on_menu_button_pressed() -> void:
	get_tree().paused = false
	GameManager.return_to_menu()
