extends Node

@export var player: Node3D
@export var mammon: Node3D
@export var table: Node3D
@export var deck: Node3D
@export var playerHand: Node3D

enum Turn {
	PLAYER,
	MAMMON
}


# Prueba que está comentada pero todo guay al parecer
#func test_mammon() -> void:
	## Prueba temporal: Mammón juega las 40 cartas en orden válido.
	#var cartas_mazo: Array = deck.get("_cards")
	#var palos = [Card.Palos.oros, Card.Palos.copas, Card.Palos.espadas, Card.Palos.bastos]
	#var marcadores = ["Oros", "Copas", "Espadas", "Bastos"]
	#var orden_prueba = [5, 4, 6, 3, 7, 2, 10, 1, 11, 12]
	#var cartas_jugadas := 0
	#var datos: CardData = null
#
	#for valor in orden_prueba:
		#for palo_index in range(palos.size()):
			#var indice_carta := -1
			#for i in range(cartas_mazo.size()):
				#datos = cartas_mazo[i]
				#if datos.palo == palos[palo_index] and datos.value == valor:
					#indice_carta = i
					#break
#
			#if indice_carta == -1:
				#print("PRUEBA FALLIDA: no se ha encontrado el ", valor, " de ", marcadores[palo_index])
				#return
#
			#datos = cartas_mazo[indice_carta]
			#cartas_mazo.remove_at(indice_carta)
			#var carta: Card = Card.new_card(datos)
			#mammon.get_node("Hand").add_child(carta)
			#mammon_turn()
#
			#if carta.get_parent() != table.get_node("Palos/" + marcadores[palo_index]):
				#print("PRUEBA FALLIDA: el ", valor, " de ", marcadores[palo_index], " no está en su pila")
				#return
			#cartas_jugadas += 1
			#print("PRUEBA: Mammón ha lanzado el ", valor, " de ", marcadores[palo_index])
#
	#print("PRUEBA SUPERADA: Mammón ha lanzado ", cartas_jugadas, " cartas")

var current_turn: Turn


func _ready() -> void:
	await get_tree().process_frame
	#main()

	#call_deferred("test_mammon")


func main() -> void:
	# Más adelante: preparar y repartir las cartas.
	var mamoHand = mammon.get_node("Hand")
	for i in range(10):
		
		mamoHand.deal_Hand1(deck)
		playerHand.deal_Hand1(deck)
		
	player_turn()


func player_turn() -> void:
	current_turn = Turn.PLAYER
	print("Turno del jugador")


func mammon_turn() -> void:
	current_turn = Turn.MAMMON
	print("Turno de Mammón")

	mammon.play_turn(table, deck)

	player_turn()


func _on_player_turn_finished() -> void:
	if current_turn != Turn.PLAYER:
		return

	mammon_turn()
