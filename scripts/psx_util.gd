class_name PsxUtil
extends RefCounted
## Funzioni di supporto per lo stile PSX.

const PSX_SHADER: Shader = preload("res://assets/shaders/psx_lit.gdshader")


## Sostituisce i materiali dei modelli importati (GLB di Meshy, ecc.) con lo
## shader PSX, mantenendo la texture originale ma con filtro nearest.
static func apply_psx_to_model(root: Node, snap: float = 1.0) -> void:
	for mi: MeshInstance3D in _all_meshes(root):
		if mi.mesh == null:
			continue
		for i: int in mi.mesh.get_surface_count():
			var src: Material = mi.get_active_material(i)
			if src is ShaderMaterial:
				continue
			var mat := ShaderMaterial.new()
			mat.shader = PSX_SHADER
			mat.set_shader_parameter("snap_strength", snap)
			mat.set_shader_parameter("affine_strength", 0.25)
			if src is BaseMaterial3D:
				var base := src as BaseMaterial3D
				mat.set_shader_parameter("albedo_color", base.albedo_color)
				if base.albedo_texture:
					mat.set_shader_parameter("albedo_texture", base.albedo_texture)
					mat.set_shader_parameter("use_texture", true)
				else:
					mat.set_shader_parameter("use_texture", false)
			else:
				mat.set_shader_parameter("use_texture", false)
			mi.set_surface_override_material(i, mat)


static func _all_meshes(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if n is MeshInstance3D:
		out.append(n)
	for c: Node in n.get_children():
		out.append_array(_all_meshes(c))
	return out


## Trova un'animazione per nome "logico" (idle, camminata, corsa...) anche se
## nel file importato si chiama in inglese o con prefissi (Armature|Walking).
static func find_animation(anim: AnimationPlayer, logical: String) -> String:
	var aliases: Dictionary = {
		"idle": ["idle", "stand", "breath"],
		"camminata": ["walk", "camminata"],
		"corsa": ["run", "corsa", "jog"],
		"mira": ["aim", "mira", "pistol"],
		"attacco": ["attack", "punch", "attacco", "swing"],
		"morte": ["death", "die", "dying", "morte"],
	}
	if anim.has_animation(logical):
		return logical
	var keys: Array = aliases.get(logical, [logical])
	for name: StringName in anim.get_animation_list():
		var low := String(name).to_lower()
		for k: String in keys:
			if low.contains(k):
				return name
	return ""


## Sostituisce la libreria di animazioni del modello importato con quella
## preparata da tools/build_anim_libraries.gd (idle, camminata, corsa...).
static func install_animations(anim: AnimationPlayer, library: AnimationLibrary) -> void:
	if anim == null or library == null:
		return
	if anim.has_animation_library(""):
		anim.remove_animation_library("")
	anim.add_animation_library("", library)
	if library.has_animation("idle"):
		anim.play("idle")
