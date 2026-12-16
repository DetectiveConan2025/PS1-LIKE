extends CanvasLayer
## Livello di post-processing PSX sopra la scena 3D. F2 lo attiva/disattiva
## per confrontare l'immagine con e senza effetto.

@onready var _rect: ColorRect = $Filtro


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_shader"):
		var mat := _rect.material as ShaderMaterial
		mat.set_shader_parameter("enabled", not mat.get_shader_parameter("enabled"))
