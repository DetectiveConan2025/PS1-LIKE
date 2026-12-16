class_name Room
extends Node3D
## Radice di ogni stanza. Posiziona Elena sul punto di arrivo e sceglie
## la telecamera iniziale in base alla zona in cui si trova.

@export var default_spawn: String = "Arrivo_Default"
@export var default_camera: Camera3D
## Musica/ambiente della stanza (facoltativo).
@export var ambience: AudioStream


func _ready() -> void:
	var player := get_tree().get_first_node_in_group("giocatore") as Node3D
	if player == null:
		player = find_child("Elena", true, false) as Node3D
	var spawn_name := GameState.spawn_point if GameState.spawn_point != "" else default_spawn
	var spawn := find_child(spawn_name, true, false) as Node3D
	if player and spawn:
		player.global_transform = spawn.global_transform
	GameState.spawn_point = ""
	if default_camera:
		CameraManager.activate(default_camera)
	if ambience:
		var a := AudioStreamPlayer.new()
		var stream := ambience.duplicate() as AudioStream
		if stream is AudioStreamMP3:
			(stream as AudioStreamMP3).loop = true
		elif stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = true
		a.stream = stream
		a.autoplay = true
		a.volume_db = -8.0
		add_child(a)
	await get_tree().physics_frame
	await get_tree().physics_frame
	for zone: Node in find_children("*", "FixedCameraZone", true, false):
		if (zone as FixedCameraZone).contains_player():
			CameraManager.activate((zone as FixedCameraZone).camera)
			break
