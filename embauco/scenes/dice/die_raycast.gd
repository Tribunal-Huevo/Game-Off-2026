extends RayCast3D

@export var target_value: Card.Palos

func _ready() -> void:
	add_exception(owner)
