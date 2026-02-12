extends Control

@onready var label: Label = %InfoLabel
@onready var retry_button: Button = %RetryButton
@onready var menu_button: Button = %MenuButton

func _ready() -> void:
	retry_button.pressed.connect(_on_retry_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)

func set_enemy(enemy_name: String) -> void:
	label.text = "Caught by %s" % enemy_name

func _on_retry_button_pressed() -> void:
	get_tree().paused = false
	GameManager.start_game(GameManager.current_night)
	queue_free()

func _on_menu_button_pressed() -> void:
	get_tree().paused = false
	GameManager.return_to_menu()
