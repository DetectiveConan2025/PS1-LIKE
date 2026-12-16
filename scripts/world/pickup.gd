class_name Pickup
extends Area3D
## Oggetto raccoglibile o esaminabile. In M2 finirà nell'inventario a 8 slot.

@export var item_id: String = ""
@export var item_name: String = "Oggetto"
@export_multiline var description: String = ""
@export var collectable: bool = true


func _ready() -> void:
	add_to_group("interagibile")
	collision_layer = 16
	collision_mask = 0
	monitorable = true
	if collectable and GameState.has_flag("preso_" + item_id):
		queue_free()


func interact(_player: Node) -> void:
	if collectable:
		GameState.set_flag("preso_" + item_id)
		Sfx.play("oggetto_preso")
		MessageBox.show_text("Hai preso: %s.\n%s" % [item_name, description])
		queue_free()
	else:
		MessageBox.show_text(description)
