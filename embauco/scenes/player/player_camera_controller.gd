extends Camera3D

@onready var player := $"../.."
@export var camera_animator : AnimationPlayer
# Animaciones actuales:
# 	- hand_to_general_view
# 	- hand_to_die_view
# 	- die_to_general_view

var _current_camera_state: CameraStates = CameraStates.HAND

enum CameraStates {
	HAND = 1,
	GENERAL = 2,
	DIE = 3,
	#BELL,
}

func _ready() -> void:
	_resetCamera()

func _resetCamera() -> void:
	camera_animator.play("RESET")
	_current_camera_state = CameraStates.HAND

func _input(event):
	if(!player.is_sitting):
		return
	if event.is_action_pressed("forward") && _current_camera_state != CameraStates.GENERAL: # W, to GENERAL
		match _current_camera_state:
			# HAND to GENERAL
			CameraStates.HAND:
				camera_animator.play("hand_to_general_view")
			# DIE to GENERAL 	?
			CameraStates.DIE:
				camera_animator.play("die_to_general_view")
			# ¿BELL? to GENERAL	?
		_current_camera_state = CameraStates.GENERAL
		player.reset_seated_view()
		
	elif event.is_action_pressed("backwards") && _current_camera_state != CameraStates.HAND: # S, to HAND
		match _current_camera_state:
		# GENERAL to HAND
			CameraStates.GENERAL:
				camera_animator.play_backwards("hand_to_general_view")
		# DIE to HAND		?
			CameraStates.DIE:
				camera_animator.play_backwards("hand_to_die_view")
		# ¿BELL? to HAND	?
			#CameraStates.BELL:
				#camera_animator.play("hand_to_bell_view")
		_current_camera_state = CameraStates.HAND
		player.reset_seated_view()
		
	elif event.is_action_pressed("left") && _current_camera_state != CameraStates.DIE: # A, to DIE
		match _current_camera_state:
		# HAND to DIE
			CameraStates.HAND:
				camera_animator.play("hand_to_die_view")
				_current_camera_state = CameraStates.DIE
		# GENERAL to DIE
			CameraStates.GENERAL:
				camera_animator.play_backwards("die_to_general_view")
				_current_camera_state = CameraStates.DIE
		# ¿BELL? to HAND	?
			#CameraStates.BELL:
				#camera_animator.play_backwards("hand_to_bell_view")
				#_current_camera_state = CameraStates.HAND
		player.reset_seated_view()
		
	elif event.is_action_pressed("right") && _current_camera_state != CameraStates.HAND: # D, to ¿BELL?
		match _current_camera_state:
		# DIE to HAND
			CameraStates.DIE:
				camera_animator.play_backwards("hand_to_die_view")
				_current_camera_state = CameraStates.HAND
		# GENERAL to ¿BELL?	?
			#CameraStates.GENERAL:
				#camera_animator.play_backwards("bell_to_general_view")
				#_current_camera_state = CameraStates.BELL
		# HAND to ¿BELL?	?
			#CameraStates.HAND:
				#camera_animator.play("hand_to_bell_view")
				#_current_camera_state = CameraStates.BELL
		player.reset_seated_view()

func get_current_camera_state() -> CameraStates :
	return _current_camera_state

func _on_player_chair_interact(sit_down: bool) -> void:
	_resetCamera()

func reset_camera_state() -> void:
	_resetCamera()

func _on_game_manager_game_reset() -> void:
	reset_camera_state()
