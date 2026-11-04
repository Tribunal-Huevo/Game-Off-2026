extends Resource

class_name  CardData

enum Palos {
	oros,
	copas,
	espadas,
	bastos,
}

@export var palo: Palos
@export var value: int
@export var sprite: Texture
