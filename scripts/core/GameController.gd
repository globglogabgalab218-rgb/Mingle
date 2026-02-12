extends Node3D

const HUD_SCENE := preload("res://scenes/ui/HUD.tscn")
const GAME_OVER_SCENE := preload("res://scenes/ui/GameOver.tscn")
const NIGHT_COMPLETE_SCENE := preload("res://scenes/ui/NightComplete.tscn")

@onready var time_manager: TimeManager = $TimeManager
@onready var power_manager: PowerManager = $PowerManager
@onready var camera_controller: CameraController = $CameraController
@onready var office: Node3D = $Office
@onready var enemies_root: Node3D = $Enemies

var hud: HUDController
var night_data: Dictionary = {}
var enemy_nodes: Array[EnemyAI] = []

func setup_night(night: int, config: Dictionary, power_cfg: Dictionary) -> void:
	night_data = config
	power_manager.setup(power_cfg)
	power_manager.set_system_state("camera_active", true)
	camera_controller.glitch_chance = config.get("camera_glitch_chance", 0.03)
	time_manager.start_night(config.get("duration_seconds", 480.0))
	hud = HUD_SCENE.instantiate()
	add_child(hud)
	hud.set_night(night)
	_connect_signals()
	_spawn_enemies(config)

func _ready() -> void:
	if hud == null:
		hud = HUD_SCENE.instantiate()
		add_child(hud)
		_connect_signals()

func _process(_delta: float) -> void:
	if hud:
		var lines: Array[String] = []
		for enemy in enemy_nodes:
			lines.append("%s | %s | idx %d" % [enemy.enemy_name, enemy.state, enemy.current_index])
		hud.set_debug(lines)
	camera_controller.tick_glitch()

func _connect_signals() -> void:
	time_manager.time_changed.connect(_on_time_changed)
	time_manager.night_finished.connect(_on_night_finished)
	power_manager.power_changed.connect(_on_power_changed)
	power_manager.power_depleted.connect(_on_power_depleted)
	camera_controller.camera_changed.connect(hud.update_camera)
	hud.left_door_toggled.connect(_on_left_door)
	hud.right_door_toggled.connect(_on_right_door)
	hud.vent_toggled.connect(_on_vent_toggled)
	hud.reboot_pressed.connect(_on_reboot)
	hud.light_ping.connect(_on_light_ping)
	hud.camera_selected.connect(camera_controller.set_camera)
	hud.pause_requested.connect(_on_pause)

func _spawn_enemies(config: Dictionary) -> void:
	var waypoints := _collect_waypoints()
	var specs: Array = [
		{"scene": "res://scenes/enemies/NeonBunny.tscn", "cfg": config.get("neon_bunny", {})},
		{"scene": "res://scenes/enemies/ChefDoll.tscn", "cfg": config.get("chef_doll", {})},
		{"scene": "res://scenes/enemies/VentWorm.tscn", "cfg": config.get("vent_worm", {})}
	]
	for spec in specs:
		var enemy: EnemyAI = load(spec.scene).instantiate()
		enemies_root.add_child(enemy)
		enemy.setup(spec.cfg, waypoints)
		enemy.reached_office.connect(_on_enemy_reached_office)
		if enemy is ChefDollAI:
			enemy.noise_spike.connect(_on_noise_spike)
		enemy_nodes.append(enemy)

func _collect_waypoints() -> Dictionary:
	var map: Dictionary = {}
	for node in get_tree().get_nodes_in_group("waypoint"):
		map[node.name] = node
	return map

func _on_time_changed(hour: String, _progress: float) -> void:
	hud.update_time(hour)

func _on_power_changed(value: float, usage: int) -> void:
	hud.update_power(value, usage)

func _on_left_door(active: bool) -> void:
	power_manager.set_system_state("left_door", active)
	office.call("set_left_door", active)

func _on_right_door(active: bool) -> void:
	power_manager.set_system_state("right_door", active)
	office.call("set_right_door", active)

func _on_vent_toggled(active: bool) -> void:
	power_manager.set_system_state("vent_seal", active)
	office.call("set_vent_seal", active)
	for e in enemy_nodes:
		if e is VentWormAI:
			e.set_vent_seal(active)

func _on_light_ping(_side: String) -> void:
	power_manager.set_system_state("left_light", true)
	power_manager.set_system_state("right_light", true)
	await get_tree().create_timer(0.35).timeout
	power_manager.set_system_state("left_light", false)
	power_manager.set_system_state("right_light", false)
	for e in enemy_nodes:
		if e is NeonBunnyAI:
			e.register_light_ping()

func _on_reboot() -> void:
	power_manager.set_system_state("camera_active", false)
	for e in enemy_nodes:
		if e is ChefDollAI:
			e.reboot_forced()
	await get_tree().create_timer(3.5).timeout
	power_manager.set_system_state("camera_active", true)

func _on_noise_spike(active: bool) -> void:
	power_manager.set_system_state("noise_penalty", active)

func _on_power_depleted() -> void:
	office.call("power_outage")
	for e in enemy_nodes:
		e.move_chance = min(0.98, e.move_chance + 0.2)

func _on_enemy_reached_office(enemy_name: String) -> void:
	if enemy_name == "Neon Bunny":
		if office.call("is_blocked", "door"):
			return
	if enemy_name == "Worm-in-Vent":
		if office.call("is_blocked", "vent"):
			return
	_trigger_jumpscare(enemy_name)

func _trigger_jumpscare(enemy_name: String) -> void:
	GameManager.lose_night(enemy_name)
	var over := GAME_OVER_SCENE.instantiate()
	over.call("set_enemy", enemy_name)
	add_child(over)
	get_tree().paused = true

func _on_night_finished() -> void:
	GameManager.complete_night()
	var complete := NIGHT_COMPLETE_SCENE.instantiate()
	complete.call("set_night", GameManager.current_night)
	add_child(complete)
	get_tree().paused = true

func _on_pause() -> void:
	get_tree().paused = not get_tree().paused
