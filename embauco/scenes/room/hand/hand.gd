class_name Hand
extends Node3D

const HAND_WIDTH: float = 0.25	#Ancho maximo de mano
const HOVERY = 0.02 			#Movimiento del hover en y
const HOVERZ = 0.02				#Movimiento del hover en z
const REFERENCE_HAND = 10		#Tamaño de mano donde se alcanza el ancho maximo

@export var curve : Curve		#curva que organiza el abanico de cartas en horizontal

func reset_hand() -> void:
	_discard_hand()

# Descarta toda la mano
func _discard_hand() -> void:
	for card in get_children():
		remove_child(card)
		if is_instance_valid(card):
			card.queue_free()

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
