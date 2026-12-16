extends Node
## Stato globale della partita: punto di arrivo dopo un cambio stanza,
## flag della storia, oggetti raccolti. Il salvataggio vero arriverà in M2.

## Nome del Marker3D in cui far comparire Elena nella prossima stanza.
var spawn_point: String = ""
## Flag della storia (porte aperte, oggetti raccolti, eventi visti).
var flags: Dictionary = {}


func set_flag(flag: String, value: bool = true) -> void:
	flags[flag] = value


func has_flag(flag: String) -> bool:
	return flags.get(flag, false)
