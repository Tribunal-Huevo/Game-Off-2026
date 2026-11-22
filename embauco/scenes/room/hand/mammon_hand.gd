class_name MammonHand
extends Hand

# TODO Cambiar a play_cards(cards: Array[Card], revealed: bool)
# Si el bool es true, se revela la primera carta del Array
signal play_card(card: Card, rev: bool)


func play_card_mammon(card: Card) -> void:
	play_card.emit(card,true)
	
func play_card_mammon_rev(card: Card) -> void:
	play_card.emit(card,false)

func _on_deck_card_drawn(card: Card, requester: Node) -> void:
	if requester == self and card != null:
		_organize_hand()
