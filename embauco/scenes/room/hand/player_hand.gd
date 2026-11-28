class_name PlayerHand
extends Hand

var focused_card: Card = null	# Carta seleccionada por el ratón

# TODO Cambiar a play_cards(cards: Array[Card])
signal play_card(card: Card)


func begin_player_step():
	for card: Card in get_children():
		var c_area := card.get_node("Area3D") as Area3D
		c_area.input_ray_pickable = true # Detecta el ratón


func end_player_step():
	for card: Card in get_children():
		var c_area := card.get_node("Area3D") as Area3D
		c_area.input_ray_pickable = false # No detecta el ratón


# FIXME Cambiar a jugar varias cartas y hacer que el jugar las cartas sea por UI
func _input(event: InputEvent) -> void:
	if event.is_action_released("interact"):
		for card: Card in get_children():
			if (card == focused_card):
				play_card.emit(card)
				_organize_hand()


# Cuando el raton esta encima de una carta la marca como selected
func _on_card_mouse_entered(card: Card) -> void:
	if is_ancestor_of(card):
		focused_card = card
		_set_hover(focused_card)


# Cuando el raton deja de estar encima de una carta la desmarca
func _on_card_mouse_exited(card: Card) -> void:
	if is_ancestor_of(card):
		focused_card = null
		_unset_hover(card)


# Saca la última carta del mazo y la añade como hija de la mano
func _new_card_on_hand(card: Card) -> void:
	var c_area := card.get_node("Area3D") as Area3D
	c_area.mouse_entered.connect(_on_card_mouse_entered.bind(card))
	c_area.mouse_exited.connect(_on_card_mouse_exited.bind(card))
	c_area.input_ray_pickable = false # No detecta el ratón


func _set_hover(card: Card) -> void:
	var front = card.get_node("StandingModel/Front")
	front.position.y += HOVERY
	front.position.z += HOVERZ


func _unset_hover(card: Card) -> void:
	var front = card.get_node("StandingModel/Front")
	front.position.y -= HOVERY
	front.position.z -= HOVERZ


func _on_deck_card_drawn(card: Card, requester: Node) -> void:
	if requester == self and card != null:
		_new_card_on_hand(card)
		_organize_hand()


func _on_game_manager_table_setup() -> void:
	_discard_hand()
