class_name Hand
extends Node3D

@export var hand: Node3D


func choose_card(table) -> Card:
	for card in hand.get_children():
		if table.rules_check(card):
			return card
	return null
	
	
func play_turn(table,deck)->void:
	var card := choose_card(table)
	if card != null:
		table.place_card(card)
		return
	hand.newCard(deck)
	

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
