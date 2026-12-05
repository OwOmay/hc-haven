extends Area3D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var body: RigidBody3D = $"../RigidBody3D2"

@onready var entry_point: Marker3D = $EntryPoint
@onready var insert_sfx: AudioStreamPlayer = $InsertSFX
@onready var audioMenu: AudioStreamPlayer = $"../AudioStreamPlayer"
@onready var beginSFX: AudioStreamPlayer = $"../Enter"
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var game: CanvasItem = $"../SubViewport/Game"
@onready var menu: CanvasItem = $"../SubViewport/Menu"
var mouseIsHovering: bool = false
var current_transform: Transform3D

var _has_switched: bool = false
var triggered := false

var original_transform: Transform3D
var original_parent: Node
var is_ejecting := false



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	body_entered.connect(_on_body_entered) # Replace with function body.



func _on_body_entered(body: Node3D) -> void:
	if _has_switched or is_ejecting:
		return
		
		
	if body.name == "RigidBody3D2":
		original_parent = body.get_parent()
		current_transform = body.global_transform
		original_transform = body.global_transform
		print("Level Selected!")
		#beginSFX.stream = load("res://assets/SFX & Music/Injustice Parables.ogg")
		
		
		_has_switched = true
		
		body.freeze = true
		insert_sfx.play()
		beginSFX.play()
		audioMenu.stop()
		await get_tree().create_timer(.1).timeout
		body.reparent(self, true)
		var tweens := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tweens.tween_property(body, "global_transform", entry_point.global_transform, .75)
		anim_player.play("Insert tape")
		#body.hide()
	
		
	
		await get_tree().create_timer(2).timeout
		
		_show(game, menu)
		anim_player.play("Sticky-Note")
		
		
		#get_tree().call_deferred("change_scene_to_file", "res://scenes/game/game_view.tscn")
		print("selected Anim")
	
func _show(on_node: CanvasItem, off_node: CanvasItem) -> void:
	on_node.visible = true
	on_node.process_mode = PROCESS_MODE_INHERIT
	off_node.visible = false
	off_node.process_mode = PROCESS_MODE_DISABLED

func _on_mouse_entered() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
func _on_input_event(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if not _has_switched or is_ejecting:
		return
		print("test")
	if event is InputEventMouseButton:
		print("Input")
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			collision_shape.set_deferred("disabled", true)
			
			var tween := create_tween()
			tween.set_trans(Tween.TRANS_CUBIC)
			tween.set_ease(Tween.EASE_OUT)
			
			tween.tween_property(body, "global_transform", original_transform, 1.0)
			await tween.finished
			body.reparent(original_parent, true)
			body.global_transform = original_transform
			await get_tree().physics_frame
			if is_ejecting:
				return
				
			is_ejecting = true
			
			var tweent := create_tween()
			tweent.set_trans(Tween.TRANS_CUBIC)
			tweent.set_ease(Tween.EASE_OUT)
			tweent.tween_property(body, "position", Vector3(01.35, -.32, .12), .25)
			await tweent.finished
			
			while get_overlapping_bodies().has(body):
				await get_tree().physics_frame
				
			collision_shape.set_deferred("disabled", false)
			_has_switched = false
			is_ejecting = false
			body.freeze = false
			body.sleeping = false
			
			_show(menu, game)
			anim_player.play_backwards("Sticky-Note")
			beginSFX.stop()
			audioMenu.play()
			
				
func _on_mouse_exited() -> void:
			Input.set_default_cursor_shape(Input.CURSOR_ARROW)
			
