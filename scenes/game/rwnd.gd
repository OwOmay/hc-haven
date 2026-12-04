extends Area3D

var mouseIsHovering: bool = false
var was_rewinding := false
var RWND_sfx = GlobalAudio.get_child(2)

func _on_mouse_entered() -> void:
	mouseIsHovering = true
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)

func _on_mouse_exited() -> void:
	mouseIsHovering = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	RWND_sfx.volume_db = -80.0
	RWND_sfx.play()

func _process(delta: float) -> void:
	var is_RWNDing: bool = (((mouseIsHovering && Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) or Input.is_action_pressed("rwnd")) and GlobalVars.current_time > GlobalVars.unlocked_start) and not GlobalVars.cancel_move
	if is_RWNDing:
		GlobalVars.time_mod = -1
		was_rewinding = true
		$"../../SubViewport/ColorRect".material.set_shader_parameter("roll_speed", -64)
		RWND_sfx.volume_db = 0.0
		#elif not RWND_sfx.playing:
			#RWND_sfx.play()
		if GlobalVars.current_time - GlobalVars.time_step * delta >= GlobalVars.unlocked_start:
			GlobalVars.current_time -= GlobalVars.time_step * delta
		else:
			GlobalVars.current_time = GlobalVars.unlocked_start
		if is_equal_approx(GlobalVars.current_time, GlobalVars.unlocked_start):
			GlobalAudio.get_child(6).play()
	else:
		
		RWND_sfx.volume_db = -80.0
		if was_rewinding:
			GlobalVars.time_mod = 0
			was_rewinding = false
			$"../../SubViewport/ColorRect".material.set_shader_parameter("roll_speed", 8)
