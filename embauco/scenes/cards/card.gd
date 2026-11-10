class_name Card
extends Node3D


enum Palos {
	oros,
	copas,
	espadas,
	bastos,
}
const CARD = preload("uid://b5yef0a0ojum1")

var palo: Palos
var value: int
var selected = false;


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
