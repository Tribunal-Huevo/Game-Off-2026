extends Node3D

const CARD_SCENE: PackedScene = preload("uid://b5yef0a0ojum1")
const HAND_WIDTH: float = 0.5
@export var curve : Curve
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	for card in get_children():
		var hand_ratio = 0.5
		
		if get_child_count() > 1:
			hand_ratio = float(card.get_index())/float(get_child_count()-1)
			
		var destination = global_transform
		destination.origin.x += curve.sample(hand_ratio) * HAND_WIDTH
		
		card.global_transform = destination
		

func new_Card() -> void:
	#var new_card = CARD_SCENE.instantiate()
	#add_child(new_card)
	var mazo = get_parent()
	print("Tamaño mazo: " , mazo._cards.size())
	if mazo._cards.size() > 0:
		add_child(mazo.get_nex_card())
	
	
func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("New_card"):
		new_Card()
