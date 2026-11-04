extends Node3D

class_name Card

@export var data: CardData:
	set(value):
		var card_template := $Front/SubViewport/CardTemplate
		card_template.get_node("Sprite").texture = value.art
