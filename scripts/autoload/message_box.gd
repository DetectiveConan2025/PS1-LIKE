extends CanvasLayer
## Riquadro di testo in basso (stile RE1): descrizioni, porte chiuse, oggetti.
## Si chiude con "interagisci". Mette in pausa il gioco mentre è aperto.

var _panel: PanelContainer
var _label: Label
var _open: bool = false
var _opened_frame: int = -1


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.06
	_panel.anchor_right = 0.94
	_panel.anchor_top = 0.74
	_panel.anchor_bottom = 0.95
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.78)
	style.border_color = Color(0.55, 0.5, 0.42)
	style.set_border_width_all(1)
	style.set_content_margin_all(10)
	_panel.add_theme_stylebox_override("panel", style)
	_label = Label.new()
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_color_override("font_color", Color(0.92, 0.9, 0.82))
	_label.add_theme_font_size_override("font_size", 16)
	_panel.add_child(_label)
	add_child(_panel)
	_panel.visible = false


func show_text(text: String) -> void:
	_label.text = text
	_panel.visible = true
	_open = true
	_opened_frame = Engine.get_process_frames()
	get_tree().paused = true


func is_open() -> bool:
	return _open


func _unhandled_input(event: InputEvent) -> void:
	if _open and event.is_action_pressed("interagisci") and Engine.get_process_frames() != _opened_frame:
		get_viewport().set_input_as_handled()
		_panel.visible = false
		_open = false
		get_tree().paused = false
