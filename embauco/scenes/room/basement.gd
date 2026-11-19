extends Node3D


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	SoundManager.set_global_tormenta(2.0)
	SoundManager.set_global_cobertura(0.0)
	#SoundManager.set_global_cobertura(1.0)
	SoundManager.play_ambiente()
