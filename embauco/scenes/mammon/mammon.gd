extends Node3D

@export var hand: MammonHand
@export var animationPlayerRightHand: AnimationPlayer
@export var animationPlayerLeftHand: AnimationPlayer
@export var animationPlayerPepo: AnimationPlayer

signal step_ended(revealed_palo: Card.Palos)

const MAX_LIFE = 3
const MAX_CARDS = 8
const DAMPLIG = 0.9 #lo uso para reducir ciertas probabilidades

@onready var behaviour_tree: BeehaveTree = $BeehaveTree
@onready var mammon_life = MAX_LIFE
@onready var player_life = MAX_LIFE
@onready var acction:Action = Action.waiting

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
	animationPlayerRightHand.play("RightHand")
	animationPlayerLeftHand.play("LeftHand")
	animationPlayerPepo.play("Idle")
	deactivate_ai()


func _on_game_manager_mammon_step(die_result: Card.Palos) -> void:
	# TODO Añadir nodo de IA de mammón
	# El nodo recibe la referencia a la mano -> hand: MammonHand
	# Elige la carta a jugar
	# Se emite la señal de la mano play_card(card: Card, player: bool)
	# Modificar señal para mandar array de cartas en lugar de solo una
	# La mesa recibirá estas cartas boca abajo, y una posible girada
	# Especificar si se manda una carta revelada
	_metodo_provisional()


func _metodo_provisional():
	hand.play_card_temp()
	mammon_ya_ha_jugado_temp()


# HACK PROVISIONAL
func mammon_ya_ha_jugado_temp():
	var revealed_palo := Card.Palos.OROS
	step_ended.emit(revealed_palo)

#Activa la ejecución del behaviour tree todos los frames
func activate_ai() -> void:
	behaviour_tree.enabled = true

#Desactiva la ejecución del behaviour tree
func deactivate_ai() -> void:
	behaviour_tree.enabled = false
	
func _process(delta: float) -> void:
	if acction != Action.waiting || acction != Action.clueless:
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
				
	var random = randi_range(0, 3)
	#TODO si la carta correspondiente a este indice es del palo potenciado, seleccionar otra
	#TODO si todas las cartas son del palo potenciado NO revela ninguna
	
	#for i in range(index.size()):
		#jugar la carta de cada index
	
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
				
	
	#for i in range(index.size()):
		#jugar la carta de cada index
	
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
	#TODO deteminar carta potenciada, en base a la carta más baja del palo más comun
	#TODO si todas las cartas son del palo potenciado NO revela ninguna
	#for i in range(index.size()):
		#jugar la carta de cada index
	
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
				index = maxDif
				
	var random = randi_range(0, amount)
	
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
	
	#for i in range(index.size()):
		#jugar la carta de cada index
	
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
				index = maxDif
				
	
	acction = Action.waiting
	deactivate_ai()
	
