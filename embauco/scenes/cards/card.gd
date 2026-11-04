class_name Card
extends Node3D


enum Palos {
	oros,
	copas,
	espadas,
	bastos,
}

@onready var _front: MeshInstance3D = $Front

var palo: Palos
var value: int
var sprite: Material:
	set(value):
		_front.material_override = value
		print("Material cambiado")
