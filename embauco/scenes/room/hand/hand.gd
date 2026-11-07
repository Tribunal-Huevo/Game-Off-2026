extends Node3D

const CARD_SCENE: PackedScene = preload("uid://b5yef0a0ojum1")
const HAND_WIDTH: float = 0.25
const HOVERY = 0.02

@export var curve : Curve
@export var player = true
@export var table: Node3D
var deck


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
			if (card.is_card_selected()):
				#card.queue_free()
				remove_child(card)
				table.place_card(card)
				
	pass


#funcion que se llama cuando se clicka el mazo para que solo el jugador robe
func _draw_card(_deck: Node) -> void:
	if(player):
		new_Card(deck)


#Saca la última carta del mazo y la añade como hija de la mano
func new_Card(_deck: Node) -> void:
	var mazo = deck
	#print("Tamaño mazo: " , mazo.get_deck_size())
	if mazo.get_deck_size() > 0:
		var card = deck.get_nex_card(self)
		#add_child(card)
		if(player):
			card.get_node("Area3D").mouse_entered.connect(_on_card_mouse_entered.bind(card))
			card.get_node("Area3D").mouse_exited.connect(_on_card_mouse_exited.bind(card))
		#print("Se esta mete un hijo ")
	#_organize_hand()


#Hace que las manos que no esten marcadas como de jugador roben una carta	
func _unhandled_key_input(event: InputEvent) -> void:
	if(!player):
		if event.is_action_pressed("new_card"):
			new_Card(deck)


#Cuando el raton esta encima de una carta la marca como selected
func _on_card_mouse_entered(card: Node) -> void:
	#print("si funca el hover")
	card.select_Card()
	#TODO Arreglar la escena de las cartas para que al pasar el ratón encima se mueva solo el modelo, no la escena entera
	#card.position.y = position.y + HOVERY;


#Cuando el raton deja de estar encima de una carta la desmarca
func _on_card_mouse_exited(card: Node) -> void:
	#print("Se sale del hover")
	card.unselect_Card()
	#card.position.y = position.y - HOVERY;


#organiza la mano y gestiona el hover (es lo del último if)
func _organize_hand() -> void:
	for card in get_children():
		var hand_ratio = 0.5
		
		if get_child_count() > 1:
			hand_ratio = float(card.get_index())/float(get_child_count()-1)
			
		var destination = global_transform
		destination.origin.z += curve.sample(hand_ratio) * HAND_WIDTH
		
		card.global_transform = destination
		if (card.is_card_selected()):
			card.global_transform.origin.y = card.global_transform.origin.y + HOVERY
