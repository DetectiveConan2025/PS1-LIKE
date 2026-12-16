extends SceneTree
## Estrae le animazioni dai GLB di Meshy (una clip per file) e le salva in una
## AnimationLibrary per personaggio, con nomi logici in italiano.
## Uso: godot --headless --script res://tools/build_anim_libraries.gd

const SRC := "res://assets/models/characters/_anim_src/"
const SETS := {
	"res://assets/models/characters/elena_animazioni.res": {
		"idle": ["elena_idle", true], "camminata": ["elena_camminata", true], "corsa": ["elena_corsa", true],
	},
	"res://assets/models/characters/fedele_animazioni.res": {
		"idle": ["fedele_idle", true], "camminata": ["fedele_camminata", true],
		"attacco": ["fedele_attacco", false], "morte": ["fedele_morte", false],
	},
}


func _initialize() -> void:
	for out: String in SETS:
		var lib := AnimationLibrary.new()
		var entries: Dictionary = SETS[out]
		for logical: String in entries:
			var file: String = entries[logical][0]
			var looped: bool = entries[logical][1]
			var scene := (load(SRC + file + ".glb") as PackedScene).instantiate()
			var ap := scene.find_child("AnimationPlayer", true, false) as AnimationPlayer
			var src_name: StringName = ap.get_animation_list()[0]
			var anim := ap.get_animation(src_name).duplicate(true) as Animation
			anim.loop_mode = Animation.LOOP_LINEAR if looped else Animation.LOOP_NONE
			lib.add_animation(logical, anim)
			print(out.get_file(), ": ", logical, " <- ", src_name, " (", anim.length, " s)")
			scene.free()
		ResourceSaver.save(lib, out)
	quit()
