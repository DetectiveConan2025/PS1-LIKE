extends Node
## Applica lo stile PSX (shader, texture nearest) al modello importato fratello
## o al genitore. Utile per gli oggetti GLB generati con Meshy.

@export var snap_strength: float = 1.0


func _ready() -> void:
	PsxUtil.apply_psx_to_model(get_parent(), snap_strength)
