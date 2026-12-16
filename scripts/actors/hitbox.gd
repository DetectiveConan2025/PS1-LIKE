class_name Hitbox
extends Area3D
## Zona colpibile di un nemico. Inoltra il colpo al nemico con la zona colpita.
## testa = critico, gambe = rallenta (vedi enemy_fedele.gd).

@export_enum("testa", "corpo", "gambe") var zone: String = "corpo"
@export var damage_multiplier: float = 1.0


func _ready() -> void:
	collision_layer = 8 # layer 4: hitbox
	collision_mask = 0
	monitoring = false
	monitorable = true


func receive_hit(damage: int, at: Vector3) -> void:
	var target := owner
	if target and target.has_method("on_hit"):
		target.on_hit(int(round(damage * damage_multiplier)), zone, at)
