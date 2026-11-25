extends Node3D

@export var hand: MammonHand
@export var animationPlayerRightHand: AnimationPlayer
@export var animationPlayerLeftHand: AnimationPlayer
@export var animationPlayerPepo: AnimationPlayer

signal step_ended(revealed_palo: Card.Palos)
signal mamon_play_card(card: Card, rev: bool)

const MAX_LIFE = 3
const MAX_CARDS = 8
const DAMPLIG = 0.9 #lo uso para reducir ciertas probabilidades

@onready var behaviour_tree: BeehaveTree = $BeehaveTree
@onready var mammon_life = MAX_LIFE
@onready var player_life = MAX_LIFE
@onready var acction:Action = Action.waiting
var  _referecePalo:Card.Palos = Card.Palos.OROS #por si acaso le he puesto un valor por defecto

enum Action{
	waiting,
	clueless,
	Action_bluf_play_bf,
	Action_Bluf_not_reveal,
	Action_Reveal_all_in,
	Action_Reveal_conservative,
	Action_Not_reveal_all_in,
	Action_Not_Reveal_conservative
}

func _ready():
	animationPlayerRightHand.play("RESET")
	animationPlayerLeftHand.play("RESET")
	animationPlayerPepo.play("RESET")
	deactivate_ai()


func _on_game_manager_mammon_step(die_result: Card.Palos) -> void:
	# TODO Añadir nodo de IA de mammón
	# El nodo recibe la referencia a la mano -> hand: MammonHand
	# Elige la carta a jugar
	# Se emite la señal de la mano play_card(card: Card, player: bool)
	# Modificar señal para mandar array de cartas en lugar de solo una
	# La mesa recibirá estas cartas boca abajo, y una posible girada
	# Especificar si se manda una carta revelada
	#_metodo_provisional()
	
	activate_ai()
	_referecePalo = die_result
	mammon_ya_ha_jugado_temp()
	
	


func _metodo_provisional():
	hand.play_card_temp()
	mammon_ya_ha_jugado_temp()


# HACK PROVISIONAL
func mammon_ya_ha_jugado_temp():
	var revealed_palo := Card.Palos.OROS
	step_ended.emit(revealed_palo)


func _on_thunder_thunder_start() -> void:
	# Se distrae solo si no está en proceso de colocar una carta
	# Deja de estar distraido al terminar su animación
	animationPlayerPepo.play("Looking_Thunder")


func _on_table_radio_start() -> void:
	# Se distrae solo si no está en proceso de colocar una carta y comienza su animación.
	# Deja de estar distraido al terminar su animación
	animationPlayerPepo.play("Looking_Radio")

#Activa la ejecución del behaviour tree todos los frames
func activate_ai() -> void:
	behaviour_tree.enabled = true

#Desactiva la ejecución del behaviour tree
func deactivate_ai() -> void:
	behaviour_tree.enabled = false
	
func _process(_delta: float) -> void:
	if (acction != Action.waiting) || (acction != Action.clueless):
		match acction:
			Action.Action_bluf_play_bf:
				print("Bluff play")
				play_bluf_reveal()
			Action.Action_Bluf_not_reveal:
				print("Bluff not reveal")
				play_bluf_not_reveal()
			Action.Action_Reveal_all_in:
				print("Action Reveal all in")
				play_reveal_all_in()
			Action.Action_Reveal_conservative:
				print("Action Reveal conservative")
				play_reveal_conservative()
			Action.Action_Not_reveal_all_in:
				print("Action Not reveal all in")
				play_not_reveal_all_in()
			Action.Action_Not_Reveal_conservative:
				print("Action Not Reveal conservative")
				play_not_Reveal_conservative()
				
func play_bluf_reveal() -> void:
	#TODO lo he pensado tarde, pero esta sección se puede cambiar por algoritmo Quickshort
	var index: Array[int] = []
	var children = hand.get_children()
	for i in range(children.size()):
		if i < 4:
			index.append(i)
		else:
			var minIndex = 0
			for x in range(index.size()):
				if children[index[x]].value > children[index[minIndex]].value:
					minIndex = x
			if children[i].value < children[index[minIndex]].value:
				index[minIndex] = i
	
	var count = [0, 0, 0 ,0]
	for i in range(index.size()):
		
		match children[index[i]].palo:
			Card.Palos.OROS:
				count[0]+=1
			Card.Palos.COPAS:
				count[1]+=1
			Card.Palos.ESPADAS:
				count[2]+=1
			Card.Palos.BASTOS:
				count[3]+=1
	var maxCount = 0
	var maxPalo = -1
	for i in range(4):
		if count[i] > maxCount:
			maxCount = count[i]
			maxPalo = i
	#error o todas las cartaas ya son del palo potenciado
	if maxPalo == _referecePalo || maxPalo == -1:
		for i in range(index.size()):
			hand.play_card_mammon(children[index[i]],false)
	else:
		var minCard = -1
		var minCardValue = 100
		
		for i in range(index.size()):
			if children[index[i]].palo == maxPalo && children[index[i]].value < minCardValue:
				minCard = i
				minCardValue = children[index[i]].value
		
		hand.play_card_mammon(children[index[minCard]], true)
		index.remove_at(minCard)
		
		for i in range(index.size()):
			hand.play_card_mammon(children[index[i]],false)

	acction = Action.waiting
	deactivate_ai()

func play_bluf_not_reveal() -> void:
	var index: Array[int] = []
	var children = hand.get_children()
	for i in range(children.size()):
		if i < 4:
			index.append(i)
		else:
			var minIndex = 0
			for x in range(index.size()):
				if children[index[x]].value > children[index[minIndex]].value:
					minIndex = x
			if children[i].value < children[index[minIndex]].value:
				index[minIndex] = i
				
	
	for i in range(index.size()):
		hand.play_card_mammon(children[index[i]],false)
	
	acction = Action.waiting
	deactivate_ai()
	
func play_reveal_all_in() -> void:
	var index: Array[int] = []
	var children = hand.get_children()
	for i in range(children.size()):
		if i < 4:
			index.append(i)
		else:
			var minIndex = 0
			for x in range(index.size()):
				if children[index[x]].value < children[index[minIndex]].value:
					minIndex = x
			if children[i].value > children[index[minIndex]].value:
				index[minIndex] = i
	
	
	var count = [0, 0, 0 ,0]
	for i in range(index.size()):
		
		match children[index[i]].palo:
			Card.Palos.OROS:
				count[0]+=1
			Card.Palos.COPAS:
				count[1]+=1
			Card.Palos.ESPADAS:
				count[2]+=1
			Card.Palos.BASTOS:
				count[3]+=1
	var maxCount = 0
	var maxPalo = -1
	for i in range(4):
		if count[i] > maxCount:
			maxCount = count[i]
			maxPalo = i
	if maxPalo == _referecePalo || maxPalo == -1:
		for i in range(index.size()):
			hand.play_card_mammon(children[index[i]],false)
	else:
		var minCard = -1
		var minCardValue = 100
		
		for i in range(index.size()):
			if children[index[i]].palo == maxPalo && children[index[i]].value < minCardValue:
				minCard = i
				minCardValue = children[index[i]].value
		#juega la carta revelada y la quita de la lista de indices a jugar
		hand.play_card_mammon(children[index[minCard]], true)
		index.remove_at(minCard)
		
		for i in range(index.size()):
			hand.play_card_mammon(children[index[i]],false)
	
	acction = Action.waiting
	deactivate_ai()
	
func play_reveal_conservative() -> void:
	var average = 0.0
	var index: Array[int] = []
	var difIndex: Array[int] = []
	
	var children = hand.get_children()
	var diference = 0.0
	for i in range(children.size()):
		average += children[i].value
	average = average / children.size()
	var amount = randi_range(2, 4)
	
	
	for i in range(children.size()):
		diference = 0.0
		if i < amount:
			index.append(i)
			diference = average - children[i].value
			diference *= diference
			difIndex.append(diference)
		else:
			var maxDif = 0
			diference = average - children[i].value
			diference *= diference
			for x in range(difIndex.size()):
				if difIndex[maxDif] < difIndex[x]:
					maxDif = x
			if difIndex[maxDif] < diference:
				difIndex[maxDif] = diference
				index[maxDif] = i
				
	var count = [0, 0, 0 ,0]
	for i in range(index.size()):
		
		match children[index[i]].palo:
			Card.Palos.OROS:
				count[0]+=1
			Card.Palos.COPAS:
				count[1]+=1
			Card.Palos.ESPADAS:
				count[2]+=1
			Card.Palos.BASTOS:
				count[3]+=1
	var maxCount = 0
	var maxPalo = -1
	for i in range(4):
		if count[i] > maxCount:
			maxCount = count[i]
			maxPalo = i
	if maxPalo == _referecePalo || maxPalo == -1:
		for i in range(index.size()):
			hand.play_card_mammon(children[index[i]], false)
	else:
		var minCard = -1
		var minCardValue = 100
		
		for i in range(index.size()):
			if children[index[i]].palo == maxPalo && children[index[i]].value < minCardValue:
				minCard = i
				minCardValue = children[index[i]].value
		#juega la carta revelada y la quita de la lista de indices a jugar
		hand.play_card_mammon(children[index[minCard]], true)
		index.remove_at(minCard)
		
		for i in range(index.size()):
			hand.play_card_mammon(children[index[i]],false)
	
	acction = Action.waiting
	deactivate_ai()
	
func play_not_reveal_all_in() -> void:
	var index: Array[int] = []
	var children = hand.get_children()
	for i in range(children.size()):
		if i < 4:
			index.append(i)
		else:
			var minIndex = 0
			for x in range(index.size()):
				#TODO sumar +1 a cartas de palo potenciado para el calculo
				if children[index[x]].value < children[index[minIndex]].value:
					minIndex = x
			if children[i].value > children[index[minIndex]].value:
				index[minIndex] = i
	
	for i in range(index.size()):
		hand.play_card_mammon(children[index[i]],false)
	
	acction = Action.waiting
	deactivate_ai()

func play_not_Reveal_conservative() -> void:
	var average = 0.0
	var index: Array[int] = []
	var difIndex: Array[int] = []
	
	var children = hand.get_children()
	var diference = 0.0
	for i in range(children.size()):
		average += children[i].value
	average = average / children.size()
	var amount = randi_range(2, 4)
	
	
	for i in range(children.size()):
		diference = 0.0
		if i < amount:
			index.append(i)
			diference = average - children[i].value
			diference *= diference
			difIndex.append(diference)
		else:
			var maxDif = 0
			diference = average - children[i].value
			diference *= diference
			for x in range(difIndex.size()):
				if difIndex[maxDif] < difIndex[x]:
					maxDif = x
			if difIndex[maxDif] < diference:
				difIndex[maxDif] = diference
				index[maxDif] = i
				
	for i in range(index.size()):
		hand.play_card_mammon(children[index[i]], false)
		
	acction = Action.waiting
	deactivate_ai()
	
