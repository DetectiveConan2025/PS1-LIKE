extends Node
## Crea le azioni di input all'avvio, così funzionano con tastiera, mouse e pad
## senza dover configurare a mano la mappa nelle impostazioni del progetto.
## Se un'azione esiste già (definita da Michael nell'editor) non viene toccata.

const DEADZONE: float = 0.25


func _enter_tree() -> void:
	_add("muovi_avanti", [_key(KEY_W), _key(KEY_UP), _axis(JOY_AXIS_LEFT_Y, -1.0)])
	_add("muovi_indietro", [_key(KEY_S), _key(KEY_DOWN), _axis(JOY_AXIS_LEFT_Y, 1.0)])
	_add("muovi_sinistra", [_key(KEY_A), _key(KEY_LEFT), _axis(JOY_AXIS_LEFT_X, -1.0)])
	_add("muovi_destra", [_key(KEY_D), _key(KEY_RIGHT), _axis(JOY_AXIS_LEFT_X, 1.0)])
	_add("mira_sinistra", [_axis(JOY_AXIS_RIGHT_X, -1.0)])
	_add("mira_destra", [_axis(JOY_AXIS_RIGHT_X, 1.0)])
	_add("mira_su", [_axis(JOY_AXIS_RIGHT_Y, -1.0)])
	_add("mira_giu", [_axis(JOY_AXIS_RIGHT_Y, 1.0)])
	_add("corri", [_key(KEY_SHIFT), _button(JOY_BUTTON_B)])
	_add("mira", [_mouse(MOUSE_BUTTON_RIGHT), _axis(JOY_AXIS_TRIGGER_LEFT, 1.0)])
	_add("spara", [_mouse(MOUSE_BUTTON_LEFT), _axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)])
	_add("interagisci", [_key(KEY_E), _key(KEY_ENTER), _button(JOY_BUTTON_A)])
	_add("giro_rapido", [_key(KEY_Q), _button(JOY_BUTTON_Y)])
	_add("inventario", [_key(KEY_TAB), _button(JOY_BUTTON_BACK)])
	_add("pausa", [_key(KEY_ESCAPE), _button(JOY_BUTTON_START)])
	_add("debug_shader", [_key(KEY_F2)])


func _add(action: String, events: Array[InputEvent]) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, DEADZONE)
	for ev: InputEvent in events:
		InputMap.action_add_event(action, ev)


func _key(code: Key) -> InputEvent:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	return ev


func _mouse(button: MouseButton) -> InputEvent:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	return ev


func _button(button: JoyButton) -> InputEvent:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	return ev


func _axis(axis: JoyAxis, value: float) -> InputEvent:
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = value
	return ev
