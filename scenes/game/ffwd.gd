extends Area3D

var was_forward := false
var mouseIsHovering: bool = false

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
	var sfx = GlobalAudio.get_child(1)
	
	var is_ffwding: bool = (
		((mouseIsHovering && Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) or Input.is_action_pressed("ffwd")) and GlobalVars.current_time < GlobalVars.unlocked_end - 0.01) and not GlobalVars.cancel_move
		
	if is_ffwding:
		GlobalVars.time_mod = 1
		was_forward = true
		$"../../SubViewport/ColorRect".material.set_shader_parameter("roll_speed", 64)
		
		if sfx.stream_paused:
			sfx.stream_paused = false
		elif not sfx.playing:
			sfx.play()
		GlobalAudio.get_child(1).play()
		if GlobalVars.current_time + GlobalVars.time_step * delta <= GlobalVars.unlocked_end:
			GlobalVars.current_time += GlobalVars.time_step * delta
		else:
			GlobalVars.current_time = GlobalVars.unlocked_end
		if is_equal_approx(GlobalVars.current_time, GlobalVars.unlocked_end):
			GlobalAudio.get_child(1).play()
	else:
		if sfx.playing:
			sfx.stream_paused = true
	if was_forward:
		GlobalVars.time_mod = 0
		was_forward = false
		$"../../SubViewport/ColorRect".material.set_shader_parameter("roll_speed", 8)
		
	
