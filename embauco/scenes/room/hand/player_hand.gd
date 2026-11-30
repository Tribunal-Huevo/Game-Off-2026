class_name PlayerHand
extends Hand

var selected_cards: Array[Card]

# TODO Cambiar a play_cards(cards: Array[Card])
signal play_cards(card: Array[Card])
signal swap_top_card_requested(card: Card)
var _can_play : bool = true

func begin_player_step() -> void:
	for card: Card in get_children():
		var c_area := card.get_node("Area3D") as Area3D
		c_area.input_ray_pickable = true # Detecta el ratón
	selected_cards = []


func confirm_card_selection() -> bool:
	if !_can_play:
		return false
	if selected_cards.size() > 0:
		play_cards.emit(selected_cards)
		_end_player_step()
		selected_cards = []
		return true
	return false


func _end_player_step() -> void:
	for card: Card in get_children():
		var c_area := card.get_node("Area3D") as Area3D
		c_area.input_ray_pickable = false # No detecta el ratón


func _unhandled_key_input(event: InputEvent) -> void:
	if not _can_play:
		return
	if not event.is_action_pressed("swap_top_card") or selected_cards.size() != 1:
		return

	var card := selected_cards[0]
	if not is_instance_valid(card) or card.get_parent() != self:
		return
	var c_area := card.get_node("Area3D") as Area3D
	if not c_area.input_ray_pickable: 
		return
	
	# aquí se hace la trampa y se comprueba si mammon está distraido solo si no resolviendo está la animación porue ya le ha pillado
	swap_top_card_requested.emit(card)
	get_viewport().set_input_as_handled()


func _on_card_mouse_left_click(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int, card: Card) -> void:
	if not is_instance_valid(card):
		_clean_invalid_selected_cards()
		return
		
	if event.is_action_released("interact"):
		if card not in selected_cards and selected_cards.size() < 4:
			card.set_selected(true)
			selected_cards.append(card)
			# Después de añadir la carta, si resulta que ya había otra le quitamos que se pueda shiftear a la primera del array
			if selected_cards.size() > 1:
				selected_cards[0].set_can_shift(false)
		else:
			# Antes de quitar la carta, si resulta que es la última le quitamos que se pueda shiftear
			if selected_cards.size()  == 1:
				selected_cards[0].set_can_shift(false)
			card.set_selected(false)
			selected_cards.erase(card)
			
		# Si después de modificar el array solo queda 1 carta: se puede shiftear
		if selected_cards.size() == 1:
			selected_cards[0].set_can_shift(true)

func _clean_invalid_selected_cards() -> void:
	selected_cards = selected_cards.filter(func(c: Card) -> bool:
		return is_instance_valid(c) and c.get_parent() == self
	)

# Cuando el raton esta encima de una carta la marca como selected
func _on_card_mouse_entered(card: Card) -> void:
	if is_ancestor_of(card):
		_set_hover(card)


# Cuando el raton deja de estar encima de una carta la desmarca
func _on_card_mouse_exited(card: Card) -> void:
	if is_ancestor_of(card):
		_unset_hover(card)


# Saca la última carta del mazo y la añade como hija de la mano
func _new_card_on_hand(card: Card) -> void:
	var c_area := card.get_node("Area3D") as Area3D
	
	c_area.mouse_entered.connect(_on_card_mouse_entered.bind(card))
	c_area.mouse_exited.connect(_on_card_mouse_exited.bind(card))
	
	c_area.input_event.connect(_on_card_mouse_left_click.bind(card))
	
	c_area.input_ray_pickable = false # No detecta el ratón


func _set_hover(card: Card) -> void:
	var front := card.get_node("StandingModel") as Node3D
	front.position.y += HOVERY
	front.position.z += HOVERZ


func _unset_hover(card: Card) -> void:
	var front := card.get_node("StandingModel") as Node3D
	front.position.y -= HOVERY
	front.position.z -= HOVERZ


func _on_deck_card_drawn(card: Card, requester: Node) -> void:
	if requester == self and card != null:
		_new_card_on_hand(card)
		_organize_hand()


func _on_game_manager_table_setup() -> void:
	_discard_hand()
	selected_cards.clear()


func set_can_play(can_cheat : bool) -> void:
	_can_play = can_cheat


func _on_mammon_player_caught(caught: bool) -> void:
	set_can_play(!caught)


func _on_table_player_can_cheat() -> void:
	set_can_play(true)


func _on_game_manager_game_reset() -> void:
	reset_hand()
	selected_cards.clear()
	_can_play = true
