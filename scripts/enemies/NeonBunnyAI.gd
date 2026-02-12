extends EnemyAI
class_name NeonBunnyAI

var aggression: float = 0.0

func setup(config: Dictionary, waypoint_nodes: Dictionary) -> void:
	enemy_name = "Neon Bunny"
	aggression = config.get("aggression", 0.15)
	super.setup(config, waypoint_nodes)

func register_light_ping() -> void:
	aggression = min(0.95, aggression + 0.08)
	move_chance = clamp(move_chance + aggression * 0.05, 0.2, 0.95)

func on_door_closed_too_long() -> void:
	move_chance = min(0.98, move_chance + 0.05)
