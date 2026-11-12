extends Node3D

const CARD_SCENE: PackedScene = preload("uid://b5yef0a0ojum1")
const HAND_WIDTH: float = 0.25	#Ancho maximo de mano
const HOVERY = 0.02 			#Movimiento del hover en y
const HOVERZ = 0.02				#Movimiento del hover en z
const REFERENCE_HAND = 10		#Tamaño de mano donde se alcanza el ancho maximo

@export var curve : Curve		#curva que organiza el abanico de cartas en horizontal
@export var player = true		#Boolean que determina si la mano pertenece al jugador

var focused_card: Card = null	# Carta seleccionada por el ratón

signal play_card(card: Card, player: bool)


func _input(event: InputEvent) -> void:
	if event.is_action_released("interact") and player:
		# TODO Quizá comprobar que se está jugando (opcional)
		for card in get_children():
			if (card == focused_card):
				remove_child(card)
				play_card.emit(card, player)


func _on_deck_card_drawn(card: Card, requester: Node) -> void:
	if requester == self:
		_new_card_on_hand(card)


#Cuando el raton esta encima de una carta la marca como selected
func _on_card_mouse_entered(card: Card) -> void:
	if is_ancestor_of(card):
		focused_card = card
		_set_hover(focused_card)


#Cuando el raton deja de estar encima de una carta la desmarca
func _on_card_mouse_exited(card: Card) -> void:
	if is_ancestor_of(card):
		focused_card = null
		_unset_hover(card)


#Saca la última carta del mazo y la añade como hija de la mano
func _new_card_on_hand(card: Card) -> void:
	if player and card != null:
		var c_area := card.get_node("Area3D") as Area3D
		c_area.mouse_entered.connect(_on_card_mouse_entered.bind(card))
		c_area.mouse_exited.connect(_on_card_mouse_exited.bind(card))
	
	_organize_hand()


#organiza la mano y gestiona el hover (es lo del último if)
func _organize_hand() -> void:
	for card in get_children():
		var hand_ratio = 0.5
		var num_hijos = get_child_count()
		
		if num_hijos > 1:
			hand_ratio = float(card.get_index())/float(get_child_count()-1)
			
		var destination = global_transform
		var handSize:float = float(num_hijos) / float(REFERENCE_HAND)
		handSize *= HAND_WIDTH
		
		if handSize > HAND_WIDTH:
			handSize = HAND_WIDTH
			
		destination.origin.z += curve.sample(hand_ratio) * handSize
		card.global_transform = destination


func _set_hover(card: Card) -> void:
	var front = card.get_node("Front")
	front.position.y += HOVERY
	front.position.z += HOVERZ


func _unset_hover(card: Card) -> void:
	var front = card.get_node("Front")
	front.position.y -= HOVERY
	front.position.z -= HOVERZ
