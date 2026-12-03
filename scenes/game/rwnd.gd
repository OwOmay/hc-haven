extends Area3D

var mouseIsHovering: bool = false
var was_rewinding := false

func _on_mouse_entered() -> void:
	mouseIsHovering = true
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)

func _on_mouse_exited() -> void:
	mouseIsHovering = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _process(delta: float) -> void:
	if (((mouseIsHovering && Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) or Input.is_action_pressed("rwnd")) and GlobalVars.current_time > GlobalVars.unlocked_start) and not GlobalVars.cancel_move:
		GlobalVars.time_mod = -1
		was_rewinding = true
		$"../../SubViewport/ColorRect".material.set_shader_parameter("roll_speed", -64)
		if GlobalVars.current_time - GlobalVars.time_step * delta >= GlobalVars.unlocked_start:
			GlobalVars.current_time -= GlobalVars.time_step * delta
		else:
			GlobalVars.current_time = GlobalVars.unlocked_start
		if is_equal_approx(GlobalVars.current_time, GlobalVars.unlocked_start):
			GlobalAudio.get_node("RWND").play()
	elif was_rewinding:
		GlobalVars.time_mod = 0
		was_rewinding = false
		$"../../SubViewport/ColorRect".material.set_shader_parameter("roll_speed", 8)
	


func _on_area_3d_4_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	pass # Replace with function body.
