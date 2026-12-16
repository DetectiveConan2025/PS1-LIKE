extends SceneTree
## Generatore delle scene del prototipo M1 (ponte 4).
## Uso:  godot --headless --script res://tools/build_scenes.gd
## Crea materiali, Elena, il Fedele, il corridoio del ponte 4 e la cabina di Elena.
## ATTENZIONE: rigenerare sovrascrive le scene. Dopo che Michael le modifica
## nell'editor, si lavora direttamente sulle .tscn e non si rilancia più.

const PSX := preload("res://assets/shaders/psx_lit.gdshader")
const TEX := "res://assets/textures/env/"
const MAT := "res://assets/materials/"

var mats: Dictionary = {}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(MAT))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://scenes/props"))
	_build_materials()
	_save(_build_environment(), "res://assets/ambiente_nave.tres")
	_save_scene(_build_player(), "res://scenes/actors/elena.tscn")
	_save_scene(_build_fedele(), "res://scenes/actors/fedele.tscn")
	_save_scene(_build_corridor(), "res://scenes/rooms/p4_corridoio_cabine.tscn")
	_save_scene(_build_cabin(), "res://scenes/rooms/p4_cabina_elena.tscn")
	print("Scene generate.")
	quit()


# ---------------------------------------------------------------- materiali

func _psx_mat(file: String, tex: String, tile: float, color: Color = Color.WHITE, triplanar: bool = true) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = PSX
	m.set_shader_parameter("albedo_color", color)
	if tex != "":
		m.set_shader_parameter("albedo_texture", load(TEX + tex))
		m.set_shader_parameter("use_texture", true)
	else:
		m.set_shader_parameter("use_texture", false)
	m.set_shader_parameter("triplanar", triplanar)
	m.set_shader_parameter("triplanar_tile_meters", tile)
	_save(m, MAT + file + ".tres")
	return load(MAT + file + ".tres")


func _build_materials() -> void:
	mats["parete"] = _psx_mat("parete_bianco_sporco", "parete_bianco_sporco.png", 1.6)
	mats["pavimento"] = _psx_mat("pavimento_linoleum", "pavimento_linoleum_verde.png", 2.0)
	mats["soffitto"] = _psx_mat("soffitto_pannelli", "soffitto_pannelli.png", 1.2)
	mats["ruggine"] = _psx_mat("metallo_ruggine", "metallo_ruggine.png", 1.0)
	mats["legno"] = _psx_mat("legno_cabina", "legno_cabina.png", 1.0)
	mats["porta"] = _psx_mat("porta_cabina", "porta_cabina.png", 1.0, Color.WHITE, false)
	mats["porta_rossa"] = _psx_mat("porta_paratia", "porta_cabina.png", 1.0, Color(0.75, 0.42, 0.38), false)
	mats["tubi"] = _psx_mat("tubi", "metallo_ruggine.png", 0.6, Color(0.7, 0.68, 0.62))
	mats["materasso"] = _psx_mat("materasso", "", 1.0, Color(0.62, 0.63, 0.58))
	mats["coperta"] = _psx_mat("coperta", "", 1.0, Color(0.22, 0.33, 0.36))
	mats["valigia"] = _psx_mat("valigia", "", 1.0, Color(0.33, 0.2, 0.12))
	mats["estintore"] = _psx_mat("estintore", "", 1.0, Color(0.6, 0.06, 0.05))
	mats["ottone"] = _psx_mat("ottone", "", 1.0, Color(0.62, 0.48, 0.22))
	mats["carta"] = _psx_mat("carta", "", 1.0, Color(0.8, 0.78, 0.7))

	var neon := ShaderMaterial.new()
	neon.shader = PSX
	neon.set_shader_parameter("use_texture", false)
	neon.set_shader_parameter("albedo_color", Color(0.9, 1.0, 0.92))
	neon.set_shader_parameter("emission_color", Color(0.85, 1.0, 0.9))
	neon.set_shader_parameter("emission_energy", 3.0)
	_save(neon, MAT + "neon.tres")
	mats["neon"] = load(MAT + "neon.tres")

	var red := StandardMaterial3D.new()
	red.albedo_color = Color(1, 0.1, 0.05)
	red.emission_enabled = true
	red.emission = Color(1, 0.08, 0.04)
	red.emission_energy_multiplier = 4.0
	_save(red, MAT + "lampeggiante.tres")
	mats["lampeggiante"] = load(MAT + "lampeggiante.tres")

	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.05, 0.08, 0.16)
	glass.emission_enabled = true
	glass.emission = Color(0.25, 0.35, 0.6)
	glass.emission_energy_multiplier = 0.6
	glass.roughness = 0.1
	glass.metallic_specular = 1.0
	_save(glass, MAT + "vetro_oblo.tres")
	mats["vetro"] = load(MAT + "vetro_oblo.tres")

	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.02, 0.03, 0.03, 0.9)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.roughness = 0.02
	water.metallic = 0.3
	water.metallic_specular = 1.0
	_save(water, MAT + "acqua_pozza.tres")
	mats["acqua"] = load(MAT + "acqua_pozza.tres")

	var laser := StandardMaterial3D.new()
	laser.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	laser.albedo_color = Color(1, 0.05, 0.05)
	_save(laser, MAT + "laser.tres")
	mats["laser"] = load(MAT + "laser.tres")


func _build_environment() -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color.BLACK
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.3, 0.4, 0.38)
	e.ambient_light_energy = 0.2
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 1.1
	e.fog_enabled = true
	e.fog_light_color = Color(0.03, 0.045, 0.045)
	e.fog_density = 0.07
	e.fog_sky_affect = 0.0
	e.volumetric_fog_enabled = true
	e.volumetric_fog_density = 0.03
	e.volumetric_fog_albedo = Color(0.8, 0.85, 0.85)
	e.volumetric_fog_length = 20.0
	e.volumetric_fog_ambient_inject = 0.1
	e.glow_enabled = true
	e.glow_intensity = 0.7
	e.glow_bloom = 0.04
	e.glow_hdr_threshold = 0.9
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.12
	e.adjustment_saturation = 0.85
	return e


# ---------------------------------------------------------------- utilità

func _save(res: Resource, path: String) -> void:
	var err := ResourceSaver.save(res, path)
	if err != OK:
		push_error("Salvataggio fallito: %s (%d)" % [path, err])


func _save_scene(root: Node, path: String) -> void:
	_set_owner(root, root)
	var packed := PackedScene.new()
	packed.pack(root)
	_save(packed, path)
	root.free()


func _set_owner(n: Node, owner: Node) -> void:
	for c: Node in n.get_children():
		c.owner = owner
		if c.scene_file_path == "":
			_set_owner(c, owner)


func _add(parent: Node, child: Node, name: String) -> Node:
	child.name = name
	parent.add_child(child)
	return child


func _box(parent: Node, name: String, pos: Vector3, size: Vector3, mat: Material, collide: bool = true) -> CSGBox3D:
	var b := CSGBox3D.new()
	b.size = size
	b.position = pos
	b.material = mat
	b.use_collision = collide
	b.collision_layer = 1
	b.collision_mask = 0
	_add(parent, b, name)
	return b


func _cyl(parent: Node, name: String, pos: Vector3, radius: float, height: float, mat: Material, rot: Vector3 = Vector3.ZERO, sides: int = 8) -> CSGCylinder3D:
	var c := CSGCylinder3D.new()
	c.radius = radius
	c.height = height
	c.sides = sides
	c.position = pos
	c.rotation_degrees = rot
	c.material = mat
	_add(parent, c, name)
	return c


func _quad(parent: Node, name: String, pos: Vector3, size: Vector2, mat: Material, rot_y: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees.y = rot_y
	_add(parent, mi, name)
	return mi


func _camera(parent: Node, name: String, pos: Vector3, look: Vector3, fov: float = 58.0) -> Camera3D:
	var cam := Camera3D.new()
	cam.fov = fov
	cam.near = 0.05
	cam.far = 40.0
	_add(parent, cam, name)
	cam.position = pos
	cam.look_at_from_position(pos, look, Vector3.UP)
	return cam


func _zone(parent: Node, name: String, center: Vector3, size: Vector3, cam: Camera3D) -> Area3D:
	var a := Area3D.new()
	a.set_script(load("res://scripts/world/fixed_camera_zone.gd"))
	a.position = center
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	_add(parent, a, name)
	_add(a, cs, "Forma")
	a.set("camera", cam)
	return a


func _interact_area(parent: Node, name: String, script_path: String, pos: Vector3, size: Vector3) -> Area3D:
	var a := Area3D.new()
	a.set_script(load(script_path))
	a.position = pos
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	_add(parent, a, name)
	_add(a, cs, "Forma")
	return a


func _marker(parent: Node, name: String, pos: Vector3, yaw_deg: float) -> Marker3D:
	var m := Marker3D.new()
	m.position = pos
	m.rotation_degrees.y = yaw_deg
	_add(parent, m, name)
	return m


func _omni(parent: Node, name: String, pos: Vector3, color: Color, energy: float, radius: float, shadow: bool) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = radius
	l.omni_attenuation = 1.4
	l.shadow_enabled = shadow
	l.shadow_bias = 0.05
	l.light_volumetric_fog_energy = 1.5
	_add(parent, l, name)
	return l


func _neon_fixture(parent: Node, name: String, pos: Vector3, shadow: bool, flicker: bool) -> void:
	var root := Node3D.new()
	root.position = pos
	_add(parent, root, name)
	_box(root, "Plafoniera", Vector3(0, 0.03, 0), Vector3(0.32, 0.06, 1.25), mats["tubi"], false)
	var tube := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.12, 0.04, 1.15)
	tube.mesh = bm
	tube.material_override = (mats["neon"] as ShaderMaterial).duplicate()
	tube.position = Vector3(0, -0.02, 0)
	_add(root, tube, "Tubo")
	var l := _omni(root, "Luce", Vector3(0, -0.25, 0), Color(0.82, 1.0, 0.88), 1.25, 4.6, shadow)
	if flicker:
		var f := Node.new()
		f.set_script(load("res://scripts/world/flicker_light.gd"))
		_add(l, f, "Tremolio")
		f.set("emissive_mesh", tube)


func _blob_shadow(parent: Node) -> void:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.75))
	g.set_color(1, Color(0, 0, 0, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	gt.width = 32
	gt.height = 32
	var d := Decal.new()
	d.texture_albedo = gt
	d.size = Vector3(0.8, 0.6, 0.8)
	d.position = Vector3(0, 0.25, 0)
	d.cull_mask = 1
	_add(parent, d, "OmbraBlob")


## Istanzia un GLB generato (Meshy) scalandolo all'altezza voluta e girandolo
## verso -Z. Se il file non esiste ancora usa un segnaposto a capsula.
func _character_model(parent: Node, glb: String, height: float, color: Color) -> Node3D:
	var model := Node3D.new()
	_add(parent, model, "Modello")
	if ResourceLoader.exists(glb):
		var inst := (load(glb) as PackedScene).instantiate() as Node3D
		_add(model, inst, "Mesh")
		var aabb := _aabb(inst, Transform3D.IDENTITY)
		var s: float = height / maxf(aabb.size.y, 0.001)
		inst.scale = Vector3.ONE * s
		inst.position = Vector3(-(aabb.position.x + aabb.size.x * 0.5) * s, -aabb.position.y * s, -(aabb.position.z + aabb.size.z * 0.5) * s)
		inst.rotation_degrees.y = 180.0
		inst.position = inst.position.rotated(Vector3.UP, PI)
	else:
		var body := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.25
		cap.height = height
		body.mesh = cap
		body.position.y = height * 0.5
		var m := _psx_mat("segnaposto_" + glb.get_file().get_basename(), "", 1.0, color)
		body.material_override = m
		_add(model, body, "Segnaposto")
		var nose := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.12, 0.08, 0.2)
		nose.mesh = bm
		nose.position = Vector3(0, height * 0.88, -0.25)
		nose.material_override = m
		_add(model, nose, "Naso")
	return model


func _aabb(n: Node, xform: Transform3D) -> AABB:
	var result := AABB()
	var first := true
	var t := xform
	if n is Node3D:
		t = xform * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh:
		var mi := n as MeshInstance3D
		# Le mesh con scheletro (Meshy) sono già in metri: la scala 0.01
		# dell'Armature viene compensata dalle ossa, quindi va ignorata.
		var skinned := mi.skin != null or String(mi.skeleton) != ""
		result = (Transform3D.IDENTITY if skinned else t) * mi.mesh.get_aabb()
		first = false
	for c: Node in n.get_children():
		var r := _aabb(c, t)
		if r.size != Vector3.ZERO:
			result = r if first else result.merge(r)
			first = false
	return result


# ---------------------------------------------------------------- attori

func _build_player() -> Node:
	var p := CharacterBody3D.new()
	p.name = "Elena"
	p.set_script(load("res://scripts/actors/player.gd"))
	p.collision_layer = 2
	p.collision_mask = 1 | 4
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.28
	cap.height = 1.65
	cs.shape = cap
	cs.position.y = 0.825
	_add(p, cs, "Collisione")
	var model := _character_model(p, "res://assets/models/characters/elena.glb", 1.66, Color(0.35, 0.42, 0.28))
	if ResourceLoader.exists("res://assets/models/characters/elena_animazioni.res"):
		p.set("animations", load("res://assets/models/characters/elena_animazioni.res"))
	var muzzle := Marker3D.new()
	muzzle.position = Vector3(0.12, 1.28, -0.4)
	_add(model, muzzle, "Canna")
	var laser := MeshInstance3D.new()
	var lb := BoxMesh.new()
	lb.size = Vector3(0.022, 0.022, 1.0)
	laser.mesh = lb
	laser.material_override = mats["laser"]
	laser.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add(muzzle, laser, "Laser")
	var dot := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.04
	sm.height = 0.08
	sm.radial_segments = 6
	sm.rings = 3
	dot.mesh = sm
	dot.material_override = mats["laser"]
	dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dot.top_level = true
	_add(p, dot, "PuntoLaser")
	var ia := Area3D.new()
	ia.collision_layer = 0
	ia.collision_mask = 16
	ia.monitorable = false
	var ics := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.75
	ics.shape = sph
	ics.position = Vector3(0, 0.9, -0.45)
	_add(p, ia, "AreaInterazione")
	_add(ia, ics, "Forma")
	_blob_shadow(p)
	return p


func _hitbox(parent: Node, name: String, zone: String, mult: float, pos: Vector3, size: Vector3) -> void:
	var a := Area3D.new()
	a.set_script(load("res://scripts/actors/hitbox.gd"))
	a.set("zone", zone)
	a.set("damage_multiplier", mult)
	a.position = pos
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	_add(parent, a, name)
	_add(a, cs, "Forma")


func _build_fedele() -> Node:
	var e := CharacterBody3D.new()
	e.name = "Fedele"
	e.set_script(load("res://scripts/actors/enemy_fedele.gd"))
	e.collision_layer = 4
	e.collision_mask = 1 | 2 | 4
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.875
	_add(e, cs, "Collisione")
	_character_model(e, "res://assets/models/characters/fedele.glb", 1.78, Color(0.4, 0.05, 0.05))
	if ResourceLoader.exists("res://assets/models/characters/fedele_animazioni.res"):
		e.set("animations", load("res://assets/models/characters/fedele_animazioni.res"))
	_hitbox(e, "HitTesta", "testa", 2.5, Vector3(0, 1.6, 0), Vector3(0.32, 0.32, 0.32))
	_hitbox(e, "HitCorpo", "corpo", 1.0, Vector3(0, 1.1, 0), Vector3(0.55, 0.62, 0.38))
	_hitbox(e, "HitGambe", "gambe", 0.7, Vector3(0, 0.42, 0), Vector3(0.5, 0.84, 0.34))
	_blob_shadow(e)
	return e


func _prop_model(parent: Node, name: String, glb: String, pos: Vector3, size_y: float, yaw: float, fallback_size: Vector3, fallback_mat: Material) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees.y = yaw
	_add(parent, root, name)
	if ResourceLoader.exists(glb):
		var inst := (load(glb) as PackedScene).instantiate() as Node3D
		_add(root, inst, "Mesh")
		var aabb := _aabb(inst, Transform3D.IDENTITY)
		var s: float = size_y / maxf(aabb.size.y, 0.001)
		inst.scale = Vector3.ONE * s
		inst.position = Vector3(-(aabb.position.x + aabb.size.x * 0.5) * s, -aabb.position.y * s, -(aabb.position.z + aabb.size.z * 0.5) * s)
		var psx := Node.new()
		psx.set_script(load("res://scripts/world/psx_model.gd"))
		_add(root, psx, "StilePSX")
	else:
		_box(root, "Segnaposto", Vector3(0, fallback_size.y * 0.5, 0), fallback_size, fallback_mat, false)
	return root


# ---------------------------------------------------------------- stanze

func _room_root(name: String) -> Node3D:
	var r := Node3D.new()
	r.name = name
	r.set_script(load("res://scripts/world/room.gd"))
	var we := WorldEnvironment.new()
	we.environment = load("res://assets/ambiente_nave.tres")
	_add(r, we, "Ambiente")
	if ResourceLoader.exists("res://assets/audio/sfx/ambiente_nave.mp3"):
		r.set("ambience", load("res://assets/audio/sfx/ambiente_nave.mp3"))
	return r


func _build_corridor() -> Node:
	var r := _room_root("P4CorridoioCabine")
	var geo := Node3D.new()
	_add(r, geo, "Geometria")
	var L := 18.0
	var W := 2.4
	var H := 2.5
	var zc := -L * 0.5
	_box(geo, "Pavimento", Vector3(0, -0.1, zc), Vector3(W + 0.4, 0.2, L + 0.4), mats["pavimento"])
	_box(geo, "Soffitto", Vector3(0, H + 0.1, zc), Vector3(W + 0.4, 0.2, L + 0.4), mats["soffitto"])
	_box(geo, "PareteSinistra", Vector3(-W * 0.5 - 0.1, H * 0.5, zc), Vector3(0.2, H, L + 0.4), mats["parete"])
	_box(geo, "PareteDestra", Vector3(W * 0.5 + 0.1, H * 0.5, zc), Vector3(0.2, H, L + 0.4), mats["parete"])
	_box(geo, "PareteInizio", Vector3(0, H * 0.5, 0.1), Vector3(W, H, 0.2), mats["parete"])
	_box(geo, "PareteFondo", Vector3(0, H * 0.5, -L - 0.1), Vector3(W, H, 0.2), mats["ruggine"])
	# zoccolo in metallo lungo le pareti
	_box(geo, "ZoccoloSx", Vector3(-W * 0.5 + 0.01, 0.12, zc), Vector3(0.04, 0.24, L), mats["ruggine"], false)
	_box(geo, "ZoccoloDx", Vector3(W * 0.5 - 0.01, 0.12, zc), Vector3(0.04, 0.24, L), mats["ruggine"], false)
	# tubi sul soffitto
	_cyl(geo, "Tubo1", Vector3(0.38, H - 0.1, zc), 0.07, L, mats["tubi"], Vector3(90, 0, 0))
	_cyl(geo, "Tubo2", Vector3(0.55, H - 0.08, zc), 0.045, L, mats["tubi"], Vector3(90, 0, 0))
	_cyl(geo, "Tubo3", Vector3(-0.42, H - 0.08, zc), 0.05, L, mats["ruggine"], Vector3(90, 0, 0))
	# costole strutturali ogni 3 metri
	for i: int in range(1, 6):
		var z := -i * 3.0
		_box(geo, "CostolaSx%d" % i, Vector3(-W * 0.5 + 0.04, H * 0.5, z), Vector3(0.08, H, 0.14), mats["parete"], false)
		_box(geo, "CostolaDx%d" % i, Vector3(W * 0.5 - 0.04, H * 0.5, z), Vector3(0.08, H, 0.14), mats["parete"], false)
		_box(geo, "CostolaSoffitto%d" % i, Vector3(0, H - 0.04, z), Vector3(W, 0.08, 0.14), mats["parete"], false)

	# porte delle cabine
	var doors := Node3D.new()
	_add(r, doors, "Porte")
	var numbers_left: Array[int] = [412, 410, 408, 406]
	var numbers_right: Array[int] = [411, 409, 407, 405]
	for i: int in 4:
		var zl := -1.5 - i * 4.0
		var zr := -3.5 - i * 4.0
		_cabin_door(doors, numbers_left[i], Vector3(-W * 0.5 + 0.005, 0, zl), 90.0)
		_cabin_door(doors, numbers_right[i], Vector3(W * 0.5 - 0.005, 0, zr), -90.0)
	# porta stagna di fondo, chiusa
	_quad(doors, "PortaStagna", Vector3(0, 1.0, -L + 0.005), Vector2(1.0, 2.0), mats["porta_rossa"], 0.0)
	var stagna := _interact_area(doors, "PortaStagnaArea", "res://scripts/world/door.gd", Vector3(0, 1.0, -L + 0.5), Vector3(1.2, 2.0, 0.8))
	stagna.set("locked", true)
	stagna.set("locked_message", "La porta stagna è bloccata da un volantino arrugginito. Qualcuno l'ha chiusa dall'altra parte.")
	var scale_door := _interact_area(doors, "ScaleArea", "res://scripts/world/door.gd", Vector3(0, 1.0, -0.4), Vector3(1.2, 2.0, 0.8))
	_quad(doors, "PortaScale", Vector3(0, 1.0, -0.005), Vector2(1.0, 2.0), mats["porta"], 180.0)
	scale_door.set("locked", true)
	scale_door.set("locked_message", "Le scale verso il ponte 5. Qualcosa di pesante blocca la porta dall'altra parte.")

	# luci
	var lights := Node3D.new()
	_add(r, lights, "Luci")
	_neon_fixture(lights, "Neon1", Vector3(0, H - 0.02, -2.5), true, false)
	_neon_fixture(lights, "Neon2", Vector3(0, H - 0.02, -7.5), true, true)
	_neon_fixture(lights, "Neon3", Vector3(0, H - 0.02, -12.5), false, true)
	(lights.get_node("Neon3/Luce") as OmniLight3D).light_energy = 0.5
	# il neon in fondo è spento: solo il lampeggiante rosso
	var alarm := Node3D.new()
	alarm.set_script(load("res://scripts/world/alarm_light.gd"))
	alarm.position = Vector3(0, H - 0.25, -L + 0.35)
	_add(lights, alarm, "Lampeggiante")
	_cyl(lights, "LampeggianteCorpo", Vector3(0, H - 0.2, -L + 0.35), 0.09, 0.16, mats["lampeggiante"])
	for k: int in 2:
		var s := SpotLight3D.new()
		s.light_color = Color(1.0, 0.12, 0.05)
		s.light_energy = 6.0
		s.spot_range = 9.0
		s.spot_angle = 28.0
		s.shadow_enabled = k == 0
		s.light_volumetric_fog_energy = 3.0
		s.rotation_degrees = Vector3(-12, k * 180.0, 0)
		_add(alarm, s, "Fascio%d" % k)
	_omni(lights, "BagliorRosso", Vector3(0, H - 0.4, -L + 0.6), Color(1, 0.1, 0.05), 0.6, 4.0, false)

	# oggetti di scena
	var props := Node3D.new()
	_add(r, props, "Oggetti")
	var suitcase := _box(props, "Valigia", Vector3(0.5, 0.13, -9.2), Vector3(0.7, 0.26, 0.45), mats["valigia"])
	suitcase.rotation_degrees.y = 23.0
	_box(props, "ManigliaValigia", Vector3(0.45, 0.28, -9.0), Vector3(0.2, 0.04, 0.04), mats["ottone"], false).rotation_degrees.y = 23.0
	var puddle := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.75
	pm.bottom_radius = 0.75
	pm.height = 0.005
	pm.radial_segments = 10
	puddle.mesh = pm
	puddle.material_override = mats["acqua"]
	puddle.position = Vector3(-0.3, 0.004, -10.4)
	puddle.scale = Vector3(1.2, 1, 0.8)
	_add(props, puddle, "Pozza")
	_cyl(props, "Estintore", Vector3(1.05, 0.35, -5.4), 0.08, 0.6, mats["estintore"])
	_box(props, "FoglioA", Vector3(-0.6, 0.003, -6.3), Vector3(0.21, 0.004, 0.3), mats["carta"], false).rotation_degrees.y = 40.0
	_box(props, "FoglioB", Vector3(-0.4, 0.003, -6.7), Vector3(0.21, 0.004, 0.3), mats["carta"], false).rotation_degrees.y = -15.0
	var film := _interact_area(props, "Rullino", "res://scripts/world/pickup.gd", Vector3(0.3, 0.3, -8.8), Vector3(0.8, 0.6, 0.8))
	film.set("item_id", "rullino_1")
	film.set("item_name", "Rullino fotografico (24 pose)")
	film.set("description", "Era nella valigia aperta. Qualcuno è scappato in fretta.")
	_box(film, "Modello", Vector3(0, -0.24, 0), Vector3(0.05, 0.06, 0.05), mats["ottone"], false)
	var sheet := _interact_area(props, "Foglio", "res://scripts/world/pickup.gd", Vector3(-0.5, 0.3, -6.5), Vector3(0.8, 0.6, 0.8))
	sheet.set("collectable", false)
	sheet.set("description", "Un volantino bagnato: \"CONFRATERNITA DEL FONDALE – Pellegrinaggio d'ottobre. La Madre attende sotto le acque.\"")

	# attori
	var player := (load("res://scenes/actors/elena.tscn") as PackedScene).instantiate()
	_add(r, player, "Elena")
	(player as Node3D).position = Vector3(-0.5, 0, -1.5)
	var enemy := (load("res://scenes/actors/fedele.tscn") as PackedScene).instantiate()
	_add(r, enemy, "Fedele")
	(enemy as Node3D).position = Vector3(0.2, 0, -15.5)

	# punti di arrivo
	var spawns := Node3D.new()
	_add(r, spawns, "Arrivi")
	_marker(spawns, "Arrivo_Default", Vector3(-0.4, 0, -1.5), -90.0)
	_marker(spawns, "Arrivo_DaCabina", Vector3(-0.55, 0, -1.5), -90.0)

	# telecamere fisse e zone
	var cams := Node3D.new()
	_add(r, cams, "Telecamere")
	var cam_a := _camera(cams, "CamIngresso", Vector3(0.9, 2.12, -0.3), Vector3(-0.25, 0.6, -5.0), 66.0)
	var cam_b := _camera(cams, "CamCentro", Vector3(-0.95, 2.1, -12.7), Vector3(0.3, 0.5, -7.2), 62.0)
	var cam_c := _camera(cams, "CamFondo", Vector3(0.95, 2.1, -7.7), Vector3(-0.25, 0.5, -16.5), 58.0)
	_zone(cams, "ZonaIngresso", Vector3(0, 1.2, -3.0), Vector3(W, 2.4, 6.2), cam_a)
	_zone(cams, "ZonaCentro", Vector3(0, 1.2, -9.0), Vector3(W, 2.4, 6.0), cam_b)
	_zone(cams, "ZonaFondo", Vector3(0, 1.2, -15.1), Vector3(W, 2.4, 6.2), cam_c)
	r.set("default_camera", cam_a)
	return r


func _cabin_door(parent: Node, number: int, pos: Vector3, yaw: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees.y = yaw
	_add(parent, root, "Cabina%d" % number)
	_quad(root, "Porta", Vector3(0, 1.0, 0.0), Vector2(0.9, 2.0), mats["porta"], 0.0)
	_box(root, "Telaio", Vector3(0, 2.05, 0.01), Vector3(1.05, 0.1, 0.04), mats["ruggine"], false)
	_box(root, "Targhetta", Vector3(0, 1.75, 0.02), Vector3(0.18, 0.07, 0.01), mats["ottone"], false)
	var area := _interact_area(root, "Interazione", "res://scripts/world/door.gd", Vector3(0, 1.0, 0.45), Vector3(1.0, 2.0, 0.8))
	if number == 412:
		area.set("target_scene", "res://scenes/rooms/p4_cabina_elena.tscn")
		area.set("target_spawn", "Arrivo_DaCorridoio")
	else:
		area.set("locked", true)
		area.set("locked_message", "Cabina %d. È chiusa a chiave. Dall'interno non arriva nessun rumore." % number)


func _build_cabin() -> Node:
	var r := _room_root("P4CabinaElena")
	var geo := Node3D.new()
	_add(r, geo, "Geometria")
	var W := 3.0
	var D := 4.0
	var H := 2.3
	_box(geo, "Pavimento", Vector3(0, -0.1, -D * 0.5), Vector3(W + 0.4, 0.2, D + 0.4), mats["pavimento"])
	_box(geo, "Soffitto", Vector3(0, H + 0.1, -D * 0.5), Vector3(W + 0.4, 0.2, D + 0.4), mats["soffitto"])
	_box(geo, "PareteSinistra", Vector3(-W * 0.5 - 0.1, H * 0.5, -D * 0.5), Vector3(0.2, H, D + 0.4), mats["legno"])
	_box(geo, "PareteDestra", Vector3(W * 0.5 + 0.1, H * 0.5, -D * 0.5), Vector3(0.2, H, D + 0.4), mats["legno"])
	_box(geo, "PareteIngresso", Vector3(0, H * 0.5, 0.1), Vector3(W, H, 0.2), mats["parete"])
	# parete dell'oblò con foro circolare
	var wall := CSGCombiner3D.new()
	wall.use_collision = true
	_add(geo, wall, "PareteOblo")
	var wb := CSGBox3D.new()
	wb.size = Vector3(W, H, 0.2)
	wb.position = Vector3(0, H * 0.5, -D - 0.1)
	wb.material = mats["parete"]
	_add(wall, wb, "Muro")
	var hole := CSGCylinder3D.new()
	hole.radius = 0.24
	hole.height = 0.5
	hole.sides = 10
	hole.operation = CSGShape3D.OPERATION_SUBTRACTION
	hole.position = Vector3(0.4, 1.45, -D - 0.1)
	hole.rotation_degrees.x = 90.0
	_add(wall, hole, "Foro")
	var ring := CSGTorus3D.new()
	ring.inner_radius = 0.23
	ring.outer_radius = 0.31
	ring.sides = 10
	ring.ring_sides = 4
	ring.material = mats["ottone"]
	ring.position = Vector3(0.4, 1.45, -D + 0.01)
	ring.rotation_degrees.x = 90.0
	_add(geo, ring, "CornicePorto")
	var glass := MeshInstance3D.new()
	var gm := CylinderMesh.new()
	gm.top_radius = 0.25
	gm.bottom_radius = 0.25
	gm.height = 0.01
	gm.radial_segments = 10
	glass.mesh = gm
	glass.material_override = mats["vetro"]
	glass.position = Vector3(0.4, 1.45, -D - 0.15)
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glass.rotation_degrees.x = 90.0
	_add(geo, glass, "Vetro")
	# letto a castello
	var bed := Node3D.new()
	_add(r, bed, "LettoCastello")
	_box(bed, "Base", Vector3(-1.0, 0.2, -1.6), Vector3(0.9, 0.4, 2.0), mats["legno"])
	_box(bed, "Materasso", Vector3(-1.0, 0.47, -1.6), Vector3(0.82, 0.14, 1.9), mats["materasso"], false)
	_box(bed, "Coperta", Vector3(-0.98, 0.56, -1.95), Vector3(0.86, 0.06, 1.2), mats["coperta"], false)
	_box(bed, "Cuscino", Vector3(-1.0, 0.6, -0.85), Vector3(0.5, 0.1, 0.32), mats["materasso"], false)
	_box(bed, "Superiore", Vector3(-1.0, 1.35, -1.6), Vector3(0.9, 0.12, 2.0), mats["legno"])
	_box(bed, "MaterassoSup", Vector3(-1.0, 1.47, -1.6), Vector3(0.82, 0.12, 1.9), mats["materasso"], false)
	_box(bed, "Montante1", Vector3(-0.58, 0.85, -0.62), Vector3(0.06, 1.7, 0.06), mats["tubi"])
	_box(bed, "Montante2", Vector3(-0.58, 0.85, -2.58), Vector3(0.06, 1.7, 0.06), mats["tubi"])
	# tavolino sotto l'oblò e registratore
	var desk := Node3D.new()
	_add(r, desk, "Tavolino")
	_box(desk, "Piano", Vector3(0.4, 0.72, -3.65), Vector3(1.1, 0.05, 0.6), mats["legno"])
	_box(desk, "Gamba", Vector3(0.4, 0.36, -3.75), Vector3(0.08, 0.72, 0.08), mats["tubi"])
	_prop_model(desk, "Registratore", "res://assets/models/props/registratore.glb", Vector3(0.6, 0.745, -3.6), 0.14, -15.0, Vector3(0.3, 0.14, 0.1), mats["ruggine"])
	var rec := _interact_area(desk, "RegistratoreArea", "res://scripts/world/pickup.gd", Vector3(0.5, 0.9, -3.2), Vector3(1.0, 1.0, 0.8))
	rec.set("collectable", false)
	rec.set("description", "Il mio registratore a cassette. Potrei incidere un nastro con quello che ho visto finora...\n(Il salvataggio arriverà in M2.)")
	var knife := _interact_area(desk, "Coltello", "res://scripts/world/pickup.gd", Vector3(0.15, 0.9, -3.5), Vector3(0.5, 0.6, 0.6))
	knife.set("item_id", "coltello_sub")
	knife.set("item_name", "Coltello da sub")
	knife.set("description", "Il coltello che porto sempre con me nei servizi in mare. Meglio di niente.")
	_box(knife, "Modello", Vector3(0, -0.15, 0), Vector3(0.24, 0.02, 0.04), mats["tubi"], false)
	# valigia aperta per terra
	_box(r, "ValigiaElena", Vector3(0.6, 0.12, -1.2), Vector3(0.6, 0.24, 0.42), mats["valigia"]).rotation_degrees.y = -12.0
	# porta
	var door_root := Node3D.new()
	door_root.position = Vector3(0.9, 0, -0.005)
	door_root.rotation_degrees.y = 180.0
	_add(r, door_root, "Porta")
	_quad(door_root, "Anta", Vector3(0, 1.0, 0), Vector2(0.9, 2.0), mats["porta"], 0.0)
	var door := _interact_area(door_root, "Interazione", "res://scripts/world/door.gd", Vector3(0, 1.0, 0.45), Vector3(1.0, 2.0, 0.8))
	door.set("target_scene", "res://scenes/rooms/p4_corridoio_cabine.tscn")
	door.set("target_spawn", "Arrivo_DaCabina")

	# luci: luna dall'oblò e lampada sul comodino
	var lights := Node3D.new()
	_add(r, lights, "Luci")
	var moon := SpotLight3D.new()
	moon.light_color = Color(0.45, 0.6, 1.0)
	moon.light_energy = 5.0
	moon.spot_range = 7.0
	moon.spot_angle = 22.0
	moon.shadow_enabled = true
	moon.light_volumetric_fog_energy = 4.0
	_add(lights, moon, "LunaOblo")
	moon.look_at_from_position(Vector3(0.6, 1.9, -4.6), Vector3(-0.3, 0.0, -1.8), Vector3.UP)
	var lamp := _omni(lights, "LampadaComodino", Vector3(-0.2, 1.05, -3.55), Color(1.0, 0.7, 0.4), 1.4, 3.6, true)
	var fl := Node.new()
	fl.set_script(load("res://scripts/world/flicker_light.gd"))
	fl.set("flicker_chance", 0.015)
	_add(lamp, fl, "Tremolio")
	_cyl(lights, "Paralume", Vector3(-0.2, 0.88, -3.55), 0.09, 0.14, mats["carta"])
	_omni(lights, "Riempimento", Vector3(0.6, 2.0, -1.0), Color(0.5, 0.6, 0.6), 0.25, 4.0, false)

	# attori e arrivi
	var player := (load("res://scenes/actors/elena.tscn") as PackedScene).instantiate()
	_add(r, player, "Elena")
	(player as Node3D).position = Vector3(0.0, 0, -1.8)
	var spawns := Node3D.new()
	_add(r, spawns, "Arrivi")
	_marker(spawns, "Arrivo_Default", Vector3(-0.1, 0, -2.0), 90.0)
	_marker(spawns, "Arrivo_DaCorridoio", Vector3(0.9, 0, -0.7), 0.0)

	# telecamere
	var cams := Node3D.new()
	_add(r, cams, "Telecamere")
	var cam_a := _camera(cams, "CamAngoloPorta", Vector3(1.38, 2.18, -0.2), Vector3(-0.4, 0.45, -2.6), 66.0)
	var cam_b := _camera(cams, "CamOblo", Vector3(1.35, 2.1, -3.85), Vector3(-0.5, 0.6, -0.9), 64.0)
	_zone(cams, "ZonaPorta", Vector3(0, 1.1, -1.0), Vector3(W, 2.2, 2.0), cam_a)
	_zone(cams, "ZonaOblo", Vector3(0, 1.1, -3.0), Vector3(W, 2.2, 2.0), cam_b)
	r.set("default_camera", cam_a)
	return r
