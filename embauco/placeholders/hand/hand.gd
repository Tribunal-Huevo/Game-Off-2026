extends Node3D

const CARD_SCENE: PackedScene = preload("uid://b5yef0a0ojum1")
const HAND_WIDTH: float = 0.25
@export var curve : Curve
@export var player = true
var deck
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().process_frame
	deck = get_tree().get_first_node_in_group("Deck")
	deck.draw_card.connect(_draw_card)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#print("------------------------------------------------------------------------------------", get_child_count())
	for card in get_children():
		var hand_ratio = 0.5
		
		if get_child_count() > 1:
			hand_ratio = float(card.get_index())/float(get_child_count()-1)
			
		var destination = global_transform
		destination.origin.z += curve.sample(hand_ratio) * HAND_WIDTH
		
		card.global_transform = destination
		#print("Hay una carta en x", destination.x, " y ", destination.y, " z ", destination.z)
		

func _draw_card(deck: Node) -> void:
	if(player):
		new_Card(deck)

func new_Card(deck: Node) -> void:
	#var new_card = CARD_SCENE.instantiate()
	#add_child(new_card)
	var mazo = deck
	print("Tamaño mazo: " , mazo.get_deck_size())
	if mazo.get_deck_size() > 0:
		add_child(mazo.get_nex_card())
		print("Se esta mete un hijo ")
	
	
func _unhandled_key_input(event: InputEvent) -> void:
	if(!player):
		if event.is_action_pressed("New_card"):
			new_Card(deck)
