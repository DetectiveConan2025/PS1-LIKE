class_name AlarmLight
extends Node3D
## Lampeggiante d'emergenza rotante (luce dinamica).

@export var speed_deg: float = 220.0


func _process(delta: float) -> void:
	rotate_y(deg_to_rad(speed_deg) * delta)
