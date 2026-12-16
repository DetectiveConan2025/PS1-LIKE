class_name Player
extends CharacterBody3D
## Elena. Movimento relativo alla telecamera fissa attiva, con blocco della
## direzione al cambio di inquadratura finché l'input non viene rilasciato.
## Mira a camera ferma con mouse o stick destro, mirino laser, giro rapido.

signal health_changed(hp: int, max_hp: int)
signal died

@export_group("Movimento")
@export var walk_speed: float = 1.7
@export var run_speed: float = 3.6
## Gradi al secondo di rotazione verso la direzione di marcia.
@export var turn_speed: float = 540.0
@export var quick_turn_time: float = 0.3
@export var gravity: float = 18.0

@export_group("Mira e sparo")
@export var aim_turn_speed: float = 150.0
@export var aim_pitch_speed: float = 90.0
@export var aim_pitch_limit: float = 50.0
@export var shot_damage: int = 18
@export var shot_cooldown: float = 0.55
@export var shot_range: float = 30.0
@export var ammo: int = 12

## Animazioni del personaggio (idle, camminata, corsa...).
@export var animations: AnimationLibrary

@export_group("Salute")
@export var max_hp: int = 100

var hp: int = 100
var is_aiming: bool = false
var _locked_basis: Basis = Basis.IDENTITY
var _input_locked: bool = false
var _quick_turning: bool = false
var _aim_pitch: float = 0.0
var _shot_timer: float = 0.0
var _mouse_aim: bool = false
var _nearby: Array[Node] = []
var _hurt_timer: float = 0.0

@onready var model: Node3D = $Modello
@onready var muzzle: Marker3D = $Modello/Canna
@onready var laser: MeshInstance3D = $Modello/Canna/Laser
@onready var laser_dot: MeshInstance3D = $PuntoLaser
@onready var interact_area: Area3D = $AreaInterazione
@onready var anim: AnimationPlayer = _find_anim_player(self)


func _ready() -> void:
	add_to_group("giocatore")
	hp = max_hp
	CameraManager.camera_changed.connect(_on_camera_changed)
	interact_area.area_entered.connect(func(a: Area3D) -> void: if a.is_in_group("interagibile"): _nearby.append(a))
	interact_area.area_exited.connect(func(a: Area3D) -> void: _nearby.erase(a))
	laser.visible = false
	laser_dot.visible = false
	PsxUtil.apply_psx_to_model(model)
	PsxUtil.install_animations(anim, animations)


func _physics_process(delta: float) -> void:
	_shot_timer = maxf(_shot_timer - delta, 0.0)
	_hurt_timer = maxf(_hurt_timer - delta, 0.0)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	if hp <= 0 or RoomLoader.is_busy():
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	is_aiming = Input.is_action_pressed("mira")
	if is_aiming:
		_process_aim(delta)
	else:
		_process_move(delta)
	_update_laser()
	move_and_slide()
	_update_animation()


func _process_move(delta: float) -> void:
	var input := Input.get_vector("muovi_sinistra", "muovi_destra", "muovi_avanti", "muovi_indietro")
	if input.length() < 0.15:
		# Input rilasciato: d'ora in poi vale la nuova telecamera.
		_input_locked = false
	if Input.is_action_just_pressed("giro_rapido") and not _quick_turning:
		_quick_turn()
	var dir := Vector3.ZERO
	if input.length() >= 0.15:
		var basis := _locked_basis if _input_locked else _camera_basis()
		var forward := -basis.z
		forward.y = 0.0
		forward = forward.normalized()
		var right := basis.x
		right.y = 0.0
		right = right.normalized()
		dir = (right * input.x - forward * input.y).normalized()
	var speed := run_speed if Input.is_action_pressed("corri") else walk_speed
	velocity.x = dir.x * speed * minf(input.length(), 1.0)
	velocity.z = dir.z * speed * minf(input.length(), 1.0)
	if dir != Vector3.ZERO and not _quick_turning:
		var target_yaw := atan2(-dir.x, -dir.z)
		rotation.y = rotate_toward(rotation.y, target_yaw, deg_to_rad(turn_speed) * delta)
	_aim_pitch = 0.0


func _process_aim(delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	var stick := Input.get_vector("mira_sinistra", "mira_destra", "mira_su", "mira_giu")
	var move := Input.get_vector("muovi_sinistra", "muovi_destra", "muovi_avanti", "muovi_indietro")
	if stick.length() > 0.1 or move.length() > 0.1:
		_mouse_aim = false
		var s := stick if stick.length() > 0.1 else move
		rotation.y -= deg_to_rad(aim_turn_speed) * s.x * delta
		_aim_pitch = clampf(_aim_pitch - aim_pitch_speed * s.y * delta, -aim_pitch_limit, aim_pitch_limit)
	elif _mouse_aim:
		_aim_at_mouse(delta)
	if Input.is_action_just_pressed("spara"):
		_shoot()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse_aim = true
	if event.is_action_pressed("interagisci") and not is_aiming and not MessageBox.is_open():
		get_viewport().set_input_as_handled()
		_interact()


func _aim_at_mouse(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var mouse := get_viewport().get_mouse_position()
	var from := cam.project_ray_origin(mouse)
	var to := from + cam.project_ray_normal(mouse) * 60.0
	var query := PhysicsRayQueryParameters3D.create(from, to, 1 | 4 | 8)
	query.exclude = [get_rid()]
	query.collide_with_areas = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var target: Vector3
	if hit.is_empty():
		var plane := Plane(Vector3.UP, muzzle.global_position.y)
		var p: Variant = plane.intersects_ray(from, cam.project_ray_normal(mouse))
		if p == null:
			return
		target = p
	else:
		target = hit.position
	var flat := target - global_position
	flat.y = 0.0
	if flat.length() > 0.3:
		var target_yaw := atan2(-flat.x, -flat.z)
		rotation.y = rotate_toward(rotation.y, target_yaw, deg_to_rad(aim_turn_speed * 3.0) * delta)
	var d := target - muzzle.global_position
	var horiz := Vector2(d.x, d.z).length()
	_aim_pitch = clampf(rad_to_deg(atan2(d.y, horiz)), -aim_pitch_limit, aim_pitch_limit)


func _aim_direction() -> Vector3:
	var fwd := -global_transform.basis.z
	return fwd.rotated(global_transform.basis.x, deg_to_rad(_aim_pitch)).normalized()


func _aim_ray() -> Dictionary:
	var from := muzzle.global_position
	var to := from + _aim_direction() * shot_range
	var query := PhysicsRayQueryParameters3D.create(from, to, 1 | 8)
	query.collide_with_areas = true
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)


func _update_laser() -> void:
	laser.visible = is_aiming
	laser_dot.visible = is_aiming
	if not is_aiming:
		return
	muzzle.rotation_degrees.x = _aim_pitch
	var hit := _aim_ray()
	var dist := shot_range
	if not hit.is_empty():
		dist = muzzle.global_position.distance_to(hit.position)
		laser_dot.global_position = hit.position
	else:
		laser_dot.visible = false
	laser.scale = Vector3(1.0, 1.0, dist)
	laser.position = Vector3(0.0, 0.0, -dist * 0.5)


func _shoot() -> void:
	if _shot_timer > 0.0:
		return
	_shot_timer = shot_cooldown
	if ammo <= 0:
		Sfx.play_at("click_vuoto", muzzle.global_position)
		return
	ammo -= 1
	Sfx.play_at("sparo", muzzle.global_position)
	_flash()
	var hit := _aim_ray()
	if hit.is_empty():
		return
	var collider: Object = hit.collider
	if collider is Hitbox:
		(collider as Hitbox).receive_hit(shot_damage, hit.position)


func _flash() -> void:
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.8, 0.5)
	light.light_energy = 4.0
	light.omni_range = 6.0
	muzzle.add_child(light)
	get_tree().create_timer(0.06).timeout.connect(light.queue_free)


func _quick_turn() -> void:
	_quick_turning = true
	var t := create_tween()
	t.tween_property(self, "rotation:y", rotation.y + PI, quick_turn_time).set_trans(Tween.TRANS_SINE)
	await t.finished
	rotation.y = wrapf(rotation.y, -PI, PI)
	_quick_turning = false


func _interact() -> void:
	var best: Node = null
	var best_d: float = INF
	for n: Node in _nearby:
		if not is_instance_valid(n):
			continue
		var d: float = (n as Node3D).global_position.distance_to(global_position)
		if d < best_d:
			best_d = d
			best = n
	if best and best.has_method("interact"):
		best.interact(self)


func take_damage(amount: int) -> void:
	if hp <= 0 or _hurt_timer > 0.0:
		return
	_hurt_timer = 0.5
	hp = maxi(hp - amount, 0)
	health_changed.emit(hp, max_hp)
	Sfx.play_at("colpo_subito", global_position)
	if hp <= 0:
		died.emit()


func _on_camera_changed(_camera: Camera3D) -> void:
	# Blocca la direzione con la camera precedente finché l'input resta premuto.
	var input := Input.get_vector("muovi_sinistra", "muovi_destra", "muovi_avanti", "muovi_indietro")
	if input.length() >= 0.15 and not _input_locked:
		_locked_basis = _previous_basis
		_input_locked = true


var _previous_basis: Basis = Basis.IDENTITY


func _camera_basis() -> Basis:
	var cam := CameraManager.active_camera
	if cam == null:
		cam = get_viewport().get_camera_3d()
	if cam == null:
		return Basis.IDENTITY
	_previous_basis = cam.global_transform.basis
	return _previous_basis


func _update_animation() -> void:
	if anim == null:
		return
	var horizontal := Vector2(velocity.x, velocity.z).length()
	var wanted := "idle"
	if is_aiming:
		wanted = "mira"
	elif horizontal > walk_speed + 0.3:
		wanted = "corsa"
	elif horizontal > 0.1:
		wanted = "camminata"
	var real := PsxUtil.find_animation(anim, wanted)
	if real == "":
		real = PsxUtil.find_animation(anim, "idle")
	if real != "" and anim.current_animation != real:
		anim.play(real, 0.15)


func _find_anim_player(n: Node) -> AnimationPlayer:
	for c: Node in n.get_children():
		if c is AnimationPlayer:
			return c
		var r := _find_anim_player(c)
		if r:
			return r
	return null
