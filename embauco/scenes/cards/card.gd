class_name Card
extends Node3D


enum Palos {
	oros,
	copas,
	espadas,
	bastos,
}
const CARD = preload("uid://b5yef0a0ojum1")

@onready var _front: MeshInstance3D = $Front

var palo: Palos
var value: int
var selected = false;
var sprite: Material:
	set(value):
		_front.material_override = value
		print("Material cambiado")


static func new_card(data: CardData) -> Card:
	var c = CARD.instantiate()
	c.palo = data.palo
	c.value = data.value
#   c.sprite = _get_sprite_material(data.id)
	return c


func select_Card() -> void:
	selected = true


func unselect_Card() -> void:
	selected = false


func is_card_selected() -> bool:
	return selected


#func _get_sprite_material(id: int):
	# TODO Add logic to get the card images and uncomment c.sprite line
	# TODO Recuerda, no se puede añadir a un nodo huérfano, así que habrá que mover el constructor al deck
	#pass
