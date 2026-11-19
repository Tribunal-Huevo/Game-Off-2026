extends Node3D


const ORDEN_CARTAS: Array[int] = [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]
const SEPARACION_CARTAS: float = 0.08

# Cartas que hay actualmente en cada palo de la mesa.
var pilas: Dictionary = {
	Card.Palos.OROS: [],
	Card.Palos.COPAS: [],
	Card.Palos.ESPADAS: [],
	Card.Palos.BASTOS: [],
}


# Posición donde empieza cada pila.
@onready var marcadores: Dictionary = {
	Card.Palos.OROS: $Palos/Oros,
	Card.Palos.COPAS: $Palos/Copas,
	Card.Palos.ESPADAS: $Palos/Espadas,
	Card.Palos.BASTOS: $Palos/Bastos,
}


func _place_card(carta: Card) -> void:
	# Por tema de debugging esto se mantiene comentado ESTO SE TIENE QUE IR FUERA DE AQUI NO TIENE SENTIDO SI EL MALO O EL PLAYER COMPRUEBAN ANTES DE LANZAR
	# HABLAR A NONI POR SI NO LO HAS ENTENDIDO
	#if(!_rules_check(carta)): 
	#	return
	
	var palo = carta.palo
	var marcador: Marker3D = marcadores[palo]
	# Guardamos la carta en la pila de su palo.
	pilas[palo].append(carta)

	# La carta pasa a ser hija de la mesa.
	if carta.get_parent() != null:
		carta.reparent(marcador)
	else: # Si una carta no viene de una mano (si más adelante se nos ocurre alguna trampa o algo por parte del demonio pues eso)
		marcador.add_child(carta)

	# El marcador corresponde a la posición del 5.
	var indice = ORDEN_CARTAS.find(carta.value)
	var indice_cinco = ORDEN_CARTAS.find(5)


	var desplazamiento = (indice - indice_cinco) * SEPARACION_CARTAS
	carta.position = Vector3(0, 0, desplazamiento)
	# Dejamos la carta tumbada sobre la mesa, con el anverso hacia arriba.
	carta.rotation_degrees = Vector3(-90, 90, 0)
	carta.scale = Vector3.ONE * 2.0


func _rules_check(carta:Card) -> bool:
	var indice = ORDEN_CARTAS.find(carta.value)
	var pila: Array = pilas[carta.palo]

	# Si el palo aún no está abierto, solo se puede jugar el 5.
	if pila.is_empty():
		return carta.value == 5

	# Debe estar presente la carta anterior o la siguiente en el orden.
	for carta_en_mesa: Card in pila:
		var indice_en_mesa = ORDEN_CARTAS.find(carta_en_mesa.value)

		if abs(indice - indice_en_mesa) == 1:
			return true

	return false


func _on_player_hand_play_card(card: Card) -> void:
	_place_card(card)


func _on_mammon_hand_play_card(card: Card) -> void:
	_place_card(card)


func _on_d_4_roll_finished(value: Variant) -> void:
	print("Cara D4: ", str(value))
	

func _on_d_8_roll_finished(value: Variant) -> void:
	print("Cara D8: ", str(value))
