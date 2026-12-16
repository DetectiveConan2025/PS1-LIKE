extends Node
## Strumenti di debug da riga di comando (non attivi nel gioco normale).
## Esempio:  godot res://scenes/rooms/p4_corridoio_cabine.tscn -- --shot=/tmp/a.png --cam=CamCentro --frames=40
##   --shot=<file>   salva uno screenshot e chiude il gioco
##   --cam=<nome>    attiva quella Camera3D prima dello scatto
##   --frames=<n>    frame da attendere prima dello scatto (default 30)
##   --aim           Elena mira (mostra il laser)
##   --pos=x,y,z     sposta Elena
##   --door=<nodo>   usa quella porta (prova il cambio stanza) prima dello scatto

var _args: Dictionary = {}


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		_args[kv[0]] = kv[1] if kv.size() > 1 else "true"
	if _args.has("shot"):
		_take_shot.call_deferred()


func _take_shot() -> void:
	var frames: int = int(_args.get("frames", "30"))
	for i: int in 3:
		await get_tree().process_frame
	var scene := get_tree().current_scene
	if _args.has("pos"):
		var p: PackedStringArray = (_args["pos"] as String).split(",")
		var player := get_tree().get_first_node_in_group("giocatore") as Node3D
		if player:
			player.global_position = Vector3(float(p[0]), float(p[1]), float(p[2]))
	if _args.has("yaw"):
		var player2 := get_tree().get_first_node_in_group("giocatore") as Node3D
		if player2:
			player2.rotation_degrees.y = float(_args["yaw"])
	if _args.has("aim"):
		Input.action_press("mira")
	for i: int in frames:
		await get_tree().process_frame
	if _args.has("door") and scene:
		var door := scene.get_node_or_null(_args["door"] as String)
		if door and door.has_method("interact"):
			door.interact(null)
			await get_tree().create_timer(3.0, true).timeout
			scene = get_tree().current_scene
	if _args.has("cam") and scene:
		var cam := scene.find_child(_args["cam"], true, false) as Camera3D
		if cam:
			CameraManager.activate(cam)
		for i: int in 8:
			await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(_args["shot"])
	print("Screenshot salvato: ", _args["shot"])
	get_tree().quit()
