extends Node3D
class_name SoundEmitter

@export var godot_player_3d: AudioStreamPlayer3D
@export var godot_player_2d: AudioStreamPlayer





func play() -> void:
	if godot_player_3d and godot_player_3d.stream:
		godot_player_3d.play()
	elif godot_player_2d and godot_player_2d.stream:
		godot_player_2d.play()


func stop() -> void:
	if godot_player_3d and godot_player_3d.playing:
		godot_player_3d.stop()
	elif godot_player_2d and godot_player_2d.playing:
		godot_player_2d.stop()


func play_3d() -> void:
	if godot_player_3d and godot_player_3d.stream:
		godot_player_3d.play()


func stop_3d() -> void:
	if godot_player_3d and godot_player_3d.playing:
		godot_player_3d.stop()


func play_2d() -> void:
	if godot_player_2d and godot_player_2d.stream:
		godot_player_2d.play()


func stop_2d() -> void:
	if godot_player_2d and godot_player_2d.playing:
		godot_player_2d.stop()
