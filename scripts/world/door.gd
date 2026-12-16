class_name Door
extends Area3D
## Porta verso un'altra stanza. Elena preme "interagisci" vicino alla porta.

@export_file("*.tscn") var target_scene: String = ""
@export var target_spawn: String = ""
@export var locked: bool = false
@export var key_flag: String = ""
@export_multiline var locked_message: String = "È chiusa a chiave."


func _ready() -> void:
	add_to_group("interagibile")
	collision_layer = 16
	collision_mask = 0
	monitorable = true


func interact(_player: Node) -> void:
	if locked and (key_flag == "" or not GameState.has_flag(key_flag)):
		Sfx.play_at("porta_chiusa", global_position)
		MessageBox.show_text(locked_message)
		return
	if target_scene == "":
		return
	Sfx.play("porta_apre")
	RoomLoader.change_room(target_scene, target_spawn)
