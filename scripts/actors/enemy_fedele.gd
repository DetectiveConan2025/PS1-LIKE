class_name EnemyFedele
extends CharacterBody3D
## Fedele della Confraternita: umano in tunica, attacca in mischia.
## Colpi alle gambe lo rallentano, alla testa sono critici.

enum State { IDLE, CHASE, ATTACK, STAGGER, DEAD }

@export var max_hp: int = 60
@export var walk_speed: float = 1.1
@export var detect_range: float = 9.0
@export var attack_range: float = 1.3
@export var attack_damage: int = 15
@export var attack_windup: float = 0.6
@export var attack_cooldown: float = 1.4
@export var stagger_time: float = 0.45
@export var leg_slow_factor: float = 0.45
@export var leg_slow_time: float = 4.0
## Animazioni del personaggio (idle, camminata, corsa...).
@export var animations: AnimationLibrary

@export var gravity: float = 18.0

var hp: int = 60
var state: State = State.IDLE
var _timer: float = 0.0
var _slow_timer: float = 0.0
var _player: Player = null

@onready var model: Node3D = $Modello
@onready var anim: AnimationPlayer = _find_anim_player(self)


func _ready() -> void:
	add_to_group("nemici")
	hp = max_hp
	PsxUtil.apply_psx_to_model(model)
	PsxUtil.install_animations(anim, animations)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	if _player == null:
		_player = get_tree().get_first_node_in_group("giocatore") as Player
	_slow_timer = maxf(_slow_timer - delta, 0.0)
	_timer -= delta
	match state:
		State.IDLE:
			velocity.x = 0.0
			velocity.z = 0.0
			if _player and global_position.distance_to(_player.global_position) < detect_range:
				state = State.CHASE
		State.CHASE:
			_chase(delta)
		State.ATTACK:
			velocity.x = 0.0
			velocity.z = 0.0
			if _timer <= 0.0:
				if _player and _distance_to_player() < attack_range + 0.3:
					_player.take_damage(attack_damage)
				state = State.STAGGER
				_timer = attack_cooldown - attack_windup
		State.STAGGER:
			velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
			if _timer <= 0.0:
				state = State.CHASE
		State.DEAD:
			velocity.x = 0.0
			velocity.z = 0.0
	move_and_slide()
	_update_animation()


func _chase(delta: float) -> void:
	if _player == null or _player.hp <= 0:
		state = State.IDLE
		return
	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var yaw := atan2(-to_player.x, -to_player.z)
	rotation.y = rotate_toward(rotation.y, yaw, deg_to_rad(240.0) * delta)
	if to_player.length() < attack_range:
		state = State.ATTACK
		_timer = attack_windup
		Sfx.play_at("fedele_attacco", global_position)
		return
	var speed := walk_speed * (leg_slow_factor if _slow_timer > 0.0 else 1.0)
	var dir := to_player.normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed


func _distance_to_player() -> float:
	return global_position.distance_to(_player.global_position)


func on_hit(damage: int, zone: String, _at: Vector3) -> void:
	if state == State.DEAD:
		return
	hp -= damage
	Sfx.play_at("colpo_carne", global_position)
	if zone == "gambe":
		_slow_timer = leg_slow_time
	if hp <= 0:
		_die()
		return
	state = State.STAGGER
	_timer = stagger_time
	var back := global_transform.basis.z * 1.5
	velocity.x = back.x
	velocity.z = back.z


func _die() -> void:
	state = State.DEAD
	collision_layer = 0
	for c: Node in get_children():
		if c is Hitbox:
			(c as Hitbox).set_deferred("monitorable", false)
	if anim == null or PsxUtil.find_animation(anim, "morte") == "":
		var t := create_tween()
		t.tween_property(model, "rotation:x", -PI * 0.5, 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(model, "position:y", 0.15, 0.6)


func _update_animation() -> void:
	if anim == null:
		return
	var wanted := "idle"
	match state:
		State.CHASE:
			wanted = "camminata"
		State.ATTACK:
			wanted = "attacco"
		State.DEAD:
			wanted = "morte"
	var real := PsxUtil.find_animation(anim, wanted)
	if real != "" and anim.current_animation != real:
		anim.play(real, 0.2)


func _find_anim_player(n: Node) -> AnimationPlayer:
	for c: Node in n.get_children():
		if c is AnimationPlayer:
			return c
		var r := _find_anim_player(c)
		if r:
			return r
	return null
