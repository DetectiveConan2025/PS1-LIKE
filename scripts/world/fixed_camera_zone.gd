@tool
class_name FixedCameraZone
extends Area3D
## Zona trigger: quando Elena entra, attiva la Camera3D collegata.

@export var camera: Camera3D


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	collision_layer = 16 # layer 5: trigger
	collision_mask = 2 # giocatore
	monitoring = true
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("giocatore"):
		CameraManager.activate(camera)


func contains_player() -> bool:
	for b: Node3D in get_overlapping_bodies():
		if b.is_in_group("giocatore"):
			return true
	return false
