extends Node3D
class_name EnemyAI

signal reached_office(enemy_name: String)
signal state_changed(enemy_name: String, state: String)

@export var enemy_name: String = "Enemy"
@export var waypoints: PackedStringArray

const STATE_IDLE := "Idle"
const STATE_MOVE := "Move"
const STATE_ATTACK := "Attack"
const STATE_RETREAT := "Retreat"
const STATE_BLOCKED := "Blocked"
const STATE_GLITCH := "Glitch"

var state: String = STATE_IDLE
var current_index: int = 0
var tick_interval: float = 4.0
var move_chance: float = 0.5
var rng := RandomNumberGenerator.new()
var node_map: Dictionary = {}

func setup(config: Dictionary, waypoint_nodes: Dictionary) -> void:
	tick_interval = config.get("tick_interval", 4.0)
	move_chance = config.get("move_chance", 0.5)
	node_map = waypoint_nodes
	rng.randomize()
	_state(STATE_IDLE)
	_start_tick()

func _start_tick() -> void:
	var timer := Timer.new()
	timer.wait_time = tick_interval
	timer.one_shot = false
	timer.timeout.connect(_on_tick)
	add_child(timer)
	timer.start()

func _on_tick() -> void:
	if state == STATE_BLOCKED:
		_state(STATE_RETREAT)
		current_index = max(current_index - 1, 0)
		update_position()
		return
	if rng.randf() < move_chance:
		current_index += 1
		update_position()
		_state(STATE_MOVE)
	if current_index >= waypoints.size() - 1:
		_state(STATE_ATTACK)
		reached_office.emit(enemy_name)

func update_position() -> void:
	if current_index < 0 or current_index >= waypoints.size():
		return
	var key := waypoints[current_index]
	if node_map.has(key):
		global_position = node_map[key].global_position

func block() -> void:
	_state(STATE_BLOCKED)

func _state(next_state: String) -> void:
	state = next_state
	state_changed.emit(enemy_name, state)
