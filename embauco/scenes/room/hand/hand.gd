extends Node3D

const CARD_SCENE: PackedScene = preload("uid://b5yef0a0ojum1")
const HAND_WIDTH: float = 0.25	#Ancho maximo de mano
const HOVERY = 0.02 			#Movimiento del hovver en y
const HOVERZ = 0.02				#Movimiento del hover en z
const REFERENCE_HAND = 10		#Tamaño de mano donde se alcanza el ancho maximo

@export var curve : Curve		#curva que organiza el abanico de cartas en horizontal
@export var player = true		#Boolean que determina si la mano pertenece al jugador
@export var table: Node3D		#referencia a la mesa

var deck						#Referecia al deck, seguramente haya que acmbiarlo 


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().process_frame
	deck = get_tree().get_first_node_in_group("Deck")
	deck.draw_card.connect(_draw_card)


# llama a la función que controla al abanico cada frame
func _process(_delta: float) -> void:
	_organize_hand()	
	
	if Input.is_action_just_released("interact"):
		for card in get_children():
			if (card.is_card_selected() && table.can_place_card_player()):
				remove_child(card)
				table.place_card(card)
				
	pass


#funcion que se llama cuando se clicka el mazo para que solo el jugador robe
func _draw_card(_deck: Node) -> void:
	if(player):
		new_Card(_deck)


#Saca la última carta del mazo y la añade como hija de la mano
func new_Card(_deck: Node) -> void:
	var mazo = _deck
	
	if mazo.get_deck_size() > 0:
		var card = _deck.get_nex_card()
		add_child(card)
		
		if(player):
			card.get_node("Area3D").mouse_entered.connect(_on_card_mouse_entered.bind(card))
			card.get_node("Area3D").mouse_exited.connect(_on_card_mouse_exited.bind(card))


#Hace que las manos que no esten marcadas como de jugador roben una carta	
func _unhandled_key_input(event: InputEvent) -> void:
	if(!player):
		if event.is_action_pressed("new_card"):
			new_Card(deck)
			
#Hace que una mano robe una carta
func deal_Hand1(deckObj: Node) -> void:
	new_Card(deckObj)


#Cuando el raton esta encima de una carta la marca como selected
func _on_card_mouse_entered(card: Node) -> void:
	if is_ancestor_of(card):
		card.select_Card()
		set_hover(card)



#Cuando el raton deja de estar encima de una carta la desmarca
func _on_card_mouse_exited(card: Node) -> void:
	if is_ancestor_of(card):
		card.unselect_Card()
		unset_hover(card)



#organiza la mano y gestiona el hover (es lo del último if)
func _organize_hand() -> void:
	for card in get_children():
		var hand_ratio = 0.5
		var numHijos = get_child_count()
		
		if numHijos > 1:
			hand_ratio = float(card.get_index())/float(get_child_count()-1)
			
		var destination = global_transform
		var handSize:float = float(numHijos) / float(REFERENCE_HAND)
		handSize *= HAND_WIDTH
		
		if handSize > HAND_WIDTH:
			handSize = HAND_WIDTH
			
		destination.origin.z += curve.sample(hand_ratio) * handSize
		card.global_transform = destination

func set_hover(card: Node) ->void:
	var front = card.get_node("Front")
	front.position.y += HOVERY
	front.position.z += HOVERZ

func unset_hover(card: Node) ->void:
	var front = card.get_node("Front")
	front.position.y -= HOVERY
	front.position.z -= HOVERZ
	
