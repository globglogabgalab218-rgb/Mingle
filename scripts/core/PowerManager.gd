extends Node
class_name PowerManager

signal power_changed(value: float, usage_bars: int)
signal power_depleted

const MAX_POWER := 100.0

var power: float = MAX_POWER
var config: Dictionary = {}
var systems: Dictionary = {
	"left_door": false,
	"right_door": false,
	"left_light": false,
	"right_light": false,
	"vent_seal": false,
	"camera_active": false,
	"camera_flash": false,
	"noise_penalty": false
}

func setup(config_data: Dictionary) -> void:
	config = config_data
	power = MAX_POWER
	_emit_state()

func set_system_state(key: String, active: bool) -> void:
	if not systems.has(key):
		return
	systems[key] = active

func _process(delta: float) -> void:
	if power <= 0.0:
		return
	var drain: float = config.get("base_drain_per_second", 0.03)
	for key: String in systems.keys():
		if systems[key]:
			drain += config.get("drain_%s" % key, 0.0)
	power = max(0.0, power - drain * delta)
	_emit_state()
	if is_zero_approx(power):
		power_depleted.emit()

func _emit_state() -> void:
	var usage: int = 1
	for key: String in systems.keys():
		if systems[key]:
			usage += 1
	usage = clamp(usage, 1, 5)
	power_changed.emit(power, usage)

func is_out() -> bool:
	return power <= 0.0
