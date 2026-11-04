extends Node3D

class_name Card

@export var data: CardData:
	set(value):
		var card_template := $Front/SubViewport/CardTemplate
		data = value
		
		card_template.get_node("Sprite").texture = data.art
