extends Node3D

func _ready() -> void:
	reset_basement()

func reset_basement()-> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	SoundManager.set_global_tormenta(2.0) # 0 - 3
	SoundManager.set_global_cobertura(1.0) # 0 - 1
	SoundManager.play_ambiente()


func _on_game_manager_game_reset() -> void:
	reset_basement()
