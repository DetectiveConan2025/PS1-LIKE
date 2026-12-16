extends Node
## Gestisce la telecamera fissa attiva. Le zone (FixedCameraZone) chiedono
## il cambio; il giocatore ascolta il segnale per bloccare la direzione di input.

signal camera_changed(camera: Camera3D)

var active_camera: Camera3D = null


func activate(camera: Camera3D) -> void:
	if camera == null or camera == active_camera:
		return
	active_camera = camera
	camera.make_current()
	camera_changed.emit(camera)


## Chiamato al cambio stanza: la nuova stanza attiverà la sua camera.
func reset() -> void:
	active_camera = null
