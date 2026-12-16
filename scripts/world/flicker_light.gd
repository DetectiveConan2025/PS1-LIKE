class_name FlickerLight
extends Node
## Fa tremolare una luce (neon guasto) e, se presente, il materiale emissivo
## del tubo. Aggiungilo come figlio di una Light3D.

@export var base_energy: float = 1.0
@export var flicker_chance: float = 0.04
@export var off_time_range: Vector2 = Vector2(0.03, 0.18)
@export var emissive_mesh: MeshInstance3D

var _light: Light3D
var _off_timer: float = 0.0


func _ready() -> void:
	_light = get_parent() as Light3D
	if _light:
		base_energy = _light.light_energy


func _process(delta: float) -> void:
	if _light == null:
		return
	if _off_timer > 0.0:
		_off_timer -= delta
		if _off_timer <= 0.0:
			_set_on(true)
	elif randf() < flicker_chance:
		_off_timer = randf_range(off_time_range.x, off_time_range.y)
		_set_on(false)


func _set_on(on: bool) -> void:
	_light.light_energy = base_energy if on else base_energy * 0.08
	if emissive_mesh and emissive_mesh.material_override is ShaderMaterial:
		(emissive_mesh.material_override as ShaderMaterial).set_shader_parameter("emission_energy", 3.0 if on else 0.2)
