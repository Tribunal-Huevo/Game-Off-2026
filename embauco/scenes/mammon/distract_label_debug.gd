extends Label3D

@export var mammon : Node3D

#func _process(delta: float) -> void:
	#visible = not mammon.get_distracted()
