extends Node
## Effetti sonori: cerca assets/audio/sfx/<nome>.wav|.ogg|.mp3. Se il file
## non esiste ancora non succede nulla, così si possono aggiungere i suoni dopo.

const FOLDER: String = "res://assets/audio/sfx/"
var _cache: Dictionary = {}


func _get_stream(sound: String) -> AudioStream:
	if _cache.has(sound):
		return _cache[sound]
	var stream: AudioStream = null
	for ext: String in ["wav", "ogg", "mp3"]:
		var path := FOLDER + sound + "." + ext
		if ResourceLoader.exists(path):
			stream = load(path)
			break
	_cache[sound] = stream
	return stream


func play_at(sound: String, position: Vector3, volume_db: float = 0.0) -> void:
	var stream := _get_stream(sound)
	if stream == null:
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.volume_db = volume_db
	p.unit_size = 4.0
	get_tree().current_scene.add_child(p)
	p.global_position = position
	p.play()
	p.finished.connect(p.queue_free)


func play(sound: String, volume_db: float = 0.0) -> void:
	var stream := _get_stream(sound)
	if stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = volume_db
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
