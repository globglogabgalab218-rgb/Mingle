extends Node3D

@onready var left_door_mesh: MeshInstance3D = $OfficeGeo/LeftDoor
@onready var right_door_mesh: MeshInstance3D = $OfficeGeo/RightDoor
@onready var vent_mesh: MeshInstance3D = $OfficeGeo/VentSeal

var left_closed: bool = false
var right_closed: bool = false
var vent_closed: bool = false

func set_left_door(active: bool) -> void:
	left_closed = active
	left_door_mesh.position.y = 0.0 if active else 2.3

func set_right_door(active: bool) -> void:
	right_closed = active
	right_door_mesh.position.y = 0.0 if active else 2.3

func set_vent_seal(active: bool) -> void:
	vent_closed = active
	vent_mesh.visible = active

func power_outage() -> void:
	set_left_door(false)
	set_right_door(false)
	set_vent_seal(false)

func is_blocked(kind: String) -> bool:
	if kind == "door":
		return left_closed or right_closed
	if kind == "vent":
		return vent_closed
	return false
