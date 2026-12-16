extends CanvasLayer
## Cambio stanza con transizione "porta": schermo nero, rumore della porta,
## caricamento in background della nuova scena, poi dissolvenza in entrata.
## In M2 il nero verrà sostituito dall'animazione 3D della porta (stile RE1).

@export var fade_time: float = 0.35
## Durata minima della transizione, così il caricamento non si "vede" mai.
@export var door_time: float = 1.2

var _rect: ColorRect
var _busy: bool = false


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.color = Color.BLACK
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.modulate.a = 0.0
	add_child(_rect)


func is_busy() -> bool:
	return _busy


func change_room(scene_path: String, spawn_point: String) -> void:
	if _busy:
		return
	_busy = true
	get_tree().paused = true
	var t := create_tween()
	t.tween_property(_rect, "modulate:a", 1.0, fade_time)
	await t.finished

	ResourceLoader.load_threaded_request(scene_path)
	var start: int = Time.get_ticks_msec()
	while ResourceLoader.load_threaded_get_status(scene_path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	var packed := ResourceLoader.load_threaded_get(scene_path) as PackedScene
	var elapsed: float = (Time.get_ticks_msec() - start) / 1000.0
	if elapsed < door_time:
		await get_tree().create_timer(door_time - elapsed, true).timeout

	GameState.spawn_point = spawn_point
	CameraManager.reset()
	get_tree().paused = false
	if packed:
		get_tree().change_scene_to_packed(packed)
	else:
		push_error("RoomLoader: impossibile caricare " + scene_path)
	await get_tree().process_frame
	await get_tree().process_frame
	var t2 := create_tween()
	t2.tween_property(_rect, "modulate:a", 0.0, fade_time)
	await t2.finished
	_busy = false
