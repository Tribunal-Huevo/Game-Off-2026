extends Node3D
class_name SoundEmitter

@export var fmod_event_node: Node
@export var godot_player_3d: AudioStreamPlayer3D
@export var godot_player_2d: AudioStreamPlayer


func _ready() -> void:
	# Si se excluyó el addon de FMOD en la build Web, limpiamos referencias inválidas
	if not Engine.has_singleton("FmodServer"):
		fmod_event_node = null


func play() -> void:
	if _use_fmod():
		if fmod_event_node and fmod_event_node.has_method("play"):
			fmod_event_node.play()
		return

	if godot_player_3d and godot_player_3d.stream:
		godot_player_3d.play()
	elif godot_player_2d and godot_player_2d.stream:
		godot_player_2d.play()


func stop() -> void:
	if _use_fmod():
		if fmod_event_node and fmod_event_node.has_method("stop"):
			fmod_event_node.stop()
		return

	if godot_player_3d and godot_player_3d.playing:
		godot_player_3d.stop()
	elif godot_player_2d and godot_player_2d.playing:
		godot_player_2d.stop()


func play_3d() -> void:
	if _use_fmod():
		if fmod_event_node and fmod_event_node.has_method("play"):
			fmod_event_node.play()
		return

	if godot_player_3d and godot_player_3d.stream:
		godot_player_3d.play()


func stop_3d() -> void:
	if _use_fmod():
		if fmod_event_node and fmod_event_node.has_method("stop"):
			fmod_event_node.stop()
		return

	if godot_player_3d and godot_player_3d.playing:
		godot_player_3d.stop()


func play_2d() -> void:
	if _use_fmod():
		if fmod_event_node and fmod_event_node.has_method("play"):
			fmod_event_node.play()
		return

	if godot_player_2d and godot_player_2d.stream:
		godot_player_2d.play()


func stop_2d() -> void:
	if _use_fmod():
		if fmod_event_node and fmod_event_node.has_method("stop"):
			fmod_event_node.stop()
		return

	if godot_player_2d and godot_player_2d.playing:
		godot_player_2d.stop()


func _use_fmod() -> bool:
	return (not OS.has_feature("web")) and Engine.has_singleton("FmodServer") and fmod_event_node != null
