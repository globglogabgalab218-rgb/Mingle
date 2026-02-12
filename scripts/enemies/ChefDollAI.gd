extends EnemyAI
class_name ChefDollAI

signal noise_spike(active: bool)

var noise_active: bool = false

func setup(config: Dictionary, waypoint_nodes: Dictionary) -> void:
	enemy_name = "Chef Doll"
	super.setup(config, waypoint_nodes)

func _on_tick() -> void:
	if rng.randf() < 0.45:
		noise_active = true
		noise_spike.emit(true)
	if rng.randf() < move_chance:
		current_index += 1
		update_position()
	if current_index >= waypoints.size() - 1:
		reached_office.emit(enemy_name)

func reboot_forced() -> void:
	noise_active = false
	_state(STATE_GLITCH)
	noise_spike.emit(false)
	current_index = max(current_index - 1, 0)
	update_position()
