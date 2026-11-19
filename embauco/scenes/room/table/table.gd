extends Node3D
const OFSET_CENTER = 0.25			#Que tanto se distancian las cartas del centro de la mesa, aumentarlo las pone más cerca 
const RELATIVEZ = 0.25				#A mas alto más a la izquierda se ponen las cartas, la medida es respecto al centro de la mesa
const PADING = 1.3					#Multiplicador para hacer el pading entre las cartas situadas en la mesa
const MAX_CARDS = 4					#Maxima cantidad de cartas jugables por lado

var _cardsPlayer: Array[Card] = []	#Array con las cartas jugadas por el jugador
var _cardsMammon: Array[Card] = []	#Array con las cartas jugadas por mammon

var _playerPoints = 0				#Puntos en mesa del jugador
var _mammonPoints = 0				#Puntos en mesa de mammon

#Coloca la carta que se le pasa en el lado del jugador y contabiliza sus puntos
func _place_card(carta: Card) -> void:
	#Comprueba que la carta que se le pasa no tenga padre y que no se halla superado el tamaño de mano maxima
	if carta.get_parent() == null && _cardsPlayer.size()<MAX_CARDS:
		#Altura para posicionar las cartas
		var altura = _table_heigth()
		
		#Añade la carta como hija de la mesa
		add_child(carta)
		
		#Añade la carta al array de cartas del jugador
		_cardsPlayer.append(carta)
		
		#Calculo de escala, posición y rotación de las cartas del jugador
		var rigthOfset = 0.0
		var collision = carta.get_node("Area3D/CollisionShape3D")
		rigthOfset = (collision.shape.size.x * _cardsPlayer.size() * PADING)-RELATIVEZ
		carta.global_position = to_global(Vector3(OFSET_CENTER, altura, -rigthOfset))
		carta.rotation_degrees = Vector3(-90, 90, 0)
		carta.scale = Vector3.ONE * 1.5
		
		#Suma la puntuación de la carta al total del jugador
		_playerPoints+=carta.value
		
#Coloca la carta que se le pasa en el lado de mammon y contabiliza sus puntos
func place_card_mammon(carta: Card) -> void:
	#Comprueba que la carta que se le pasa no tenga padre y que no se halla superado el tamaño de mano maxima
	if carta.get_parent() == null && _cardsMammon.size()<MAX_CARDS:
		#altura para posicionar las cartas
		var altura = _table_heigth()
		
		#Añade la carta como hija de la mesa
		add_child(carta)
		
		#Añade la carta al array de cartas de mammon
		_cardsMammon.append(carta)
		
		#Calculo de escala, posición y rotación de las cartas de mammon
		var rigthOfset = 0.0
		var collision = carta.get_node("Area3D/CollisionShape3D")
		rigthOfset = (collision.shape.size.x * _cardsPlayer.size() * PADING)-RELATIVEZ
		carta.global_position = to_global(Vector3(-OFSET_CENTER, altura, -rigthOfset))
		carta.rotation_degrees = Vector3(-90, 90, 0)
		carta.scale = Vector3.ONE * 1.5
		
		#Suma la puntuación de la carta al total de mammon
		_mammonPoints+=carta.value
		

#Calcula la altura de la mesa, basandose en la hitbox
func _table_heigth() -> float:
	var hitbox = $StaticBody3D/CollisionShape3D
	var caja = hitbox.shape as BoxShape3D
	return hitbox.position.y + caja.size.y / 2.0

#devuelve true si hay menos de MAX_CARDS cartas en el lado del jugador
func can_place_card_player() ->bool:
	return _cardsPlayer.size()<MAX_CARDS

#devuelve true si hay menos de MAX_CARDS cartas en el lado de mammon
func can_place_card_mammon() ->bool:
	return _cardsMammon.size()<MAX_CARDS

func _on_player_hand_play_card(card: Card) -> void:
	_place_card(card)


func _on_mammon_hand_play_card(card: Card) -> void:
	_place_card(card)
