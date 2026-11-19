extends RayCast3D

@export var target_value: int

func _ready() -> void:
	add_exception(owner)
