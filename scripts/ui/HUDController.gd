extends CanvasLayer
class_name HUDController

signal left_door_toggled(active: bool)
signal right_door_toggled(active: bool)
signal vent_toggled(active: bool)
signal reboot_pressed
signal light_ping(side: String)
signal camera_selected(index: int)
signal pause_requested

@onready var lbl_time: Label = %TimeLabel
@onready var lbl_night: Label = %NightLabel
@onready var lbl_power: Label = %PowerLabel
@onready var lbl_usage: Label = %UsageLabel
@onready var lbl_camera: Label = %CameraLabel
@onready var debug_panel: PanelContainer = %DebugPanel
@onready var debug_text: RichTextLabel = %DebugText

var left_door: bool = false
var right_door: bool = false
var vent_seal: bool = false

func _ready() -> void:
	debug_panel.visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("open_left_door"):
		left_door = not left_door
		left_door_toggled.emit(left_door)
	if event.is_action_pressed("open_right_door"):
		right_door = not right_door
		right_door_toggled.emit(right_door)
	if event.is_action_pressed("vent_seal"):
		vent_seal = not vent_seal
		vent_toggled.emit(vent_seal)
	if event.is_action_pressed("reboot_panel"):
		reboot_pressed.emit()
	if event.is_action_pressed("flashlight"):
		light_ping.emit("active")
	if event.is_action_pressed("pause_menu"):
		pause_requested.emit()
	if event.is_action_pressed("debug_overlay"):
		debug_panel.visible = not debug_panel.visible
	for i: int in range(8):
		if event.is_action_pressed("cam_%d" % (i + 1)):
			camera_selected.emit(i)

func set_night(night: int) -> void:
	lbl_night.text = "Night %d" % night

func update_time(text_value: String) -> void:
	lbl_time.text = text_value

func update_power(power: float, usage: int) -> void:
	lbl_power.text = "Power: %d%%" % int(power)
	lbl_usage.text = "Usage: %s" % "|".repeat(usage)

func update_camera(index: int, zone: String) -> void:
	lbl_camera.text = "CAM %d - %s" % [index, zone]

func set_debug(lines: Array[String]) -> void:
	debug_text.text = "\n".join(lines)
