extends EnemyAI
class_name VentWormAI

var seal_open: bool = true

func setup(config: Dictionary, waypoint_nodes: Dictionary) -> void:
	enemy_name = "Worm-in-Vent"
	super.setup(config, waypoint_nodes)

func set_vent_seal(active: bool) -> void:
	seal_open = not active
	if active and current_index >= waypoints.size() - 2:
		block()

func _on_tick() -> void:
	if seal_open and rng.randf() < move_chance:
		current_index += 1
		update_position()
	if current_index >= waypoints.size() - 1 and seal_open:
		reached_office.emit(enemy_name)
