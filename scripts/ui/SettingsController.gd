extends Control

@onready var master_slider: HSlider = %MasterSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var brightness_slider: HSlider = %BrightnessSlider
@onready var sensitivity_slider: HSlider = %SensitivitySlider
@onready var fullscreen_check: CheckBox = %FullscreenCheck
@onready var apply_button: Button = %ApplyButton
@onready var cancel_button: Button = %CancelButton

func _ready() -> void:
	master_slider.value = SaveManager.get_setting("master_volume", 0.8)
	music_slider.value = SaveManager.get_setting("music_volume", 0.7)
	sfx_slider.value = SaveManager.get_setting("sfx_volume", 0.8)
	brightness_slider.value = SaveManager.get_setting("brightness", 1.0)
	sensitivity_slider.value = SaveManager.get_setting("mouse_sensitivity", 0.6)
	fullscreen_check.button_pressed = SaveManager.get_setting("fullscreen", false)
	apply_button.pressed.connect(_on_apply_button_pressed)
	cancel_button.pressed.connect(_on_cancel_button_pressed)

func _on_apply_button_pressed() -> void:
	SaveManager.set_setting("master_volume", float(master_slider.value))
	SaveManager.set_setting("music_volume", float(music_slider.value))
	SaveManager.set_setting("sfx_volume", float(sfx_slider.value))
	SaveManager.set_setting("brightness", float(brightness_slider.value))
	SaveManager.set_setting("mouse_sensitivity", float(sensitivity_slider.value))
	SaveManager.set_setting("fullscreen", fullscreen_check.button_pressed)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen_check.button_pressed else DisplayServer.WINDOW_MODE_WINDOWED)
	AudioManager.apply_settings()
	queue_free()

func _on_cancel_button_pressed() -> void:
	queue_free()
