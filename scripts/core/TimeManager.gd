extends Node
class_name TimeManager

signal time_changed(hour_label: String, progress: float)
signal night_finished

const START_HOUR := 12
const END_HOUR := 6

@export var night_duration_seconds: float = 480.0

var elapsed: float = 0.0
var running: bool = false

func start_night(duration_override: float = -1.0) -> void:
	elapsed = 0.0
	running = true
	if duration_override > 0.0:
		night_duration_seconds = duration_override
	_emit_time()

func _process(delta: float) -> void:
	if not running:
		return
	elapsed += delta
	_emit_time()
	if elapsed >= night_duration_seconds:
		running = false
		night_finished.emit()

func _emit_time() -> void:
	var p := clamp(elapsed / night_duration_seconds, 0.0, 1.0)
	var hour_index := int(floor(p * 6.0))
	var hour := (START_HOUR + hour_index) % 12
	if hour == 0:
		hour = 12
	var suffix := "AM"
	time_changed.emit("%d:00 %s" % [hour, suffix], p)
