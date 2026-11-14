extends Node3D

@export var hand: MammonHand
@export var rightHandAnimation: AnimatedSprite3D
@export var leftHandAnimation: AnimatedSprite3D
@export var animationPlayerRightHand: AnimationPlayer
@export var animationPlayerLeftHand: AnimationPlayer

signal step_ended(revealed_palo: Card.Palos)


func _ready():
	animationPlayerRightHand.play("RightHand")
	animationPlayerLeftHand.play("LeftHand")
	#rightHandAnimation.play()
	#leftHandAnimation.play()
	# print("Right hand - Is playing: ", rightHandAnimation.is_playing(), " | Anim: ", rightHandAnimation.animation)
	# print("Left hand - Is playing: ", leftHandAnimation.is_playing(), " | Anim: ", leftHandAnimation.animation)


func _on_game_manager_mammon_step(die_result: Card.Palos) -> void:
	# TODO Añadir nodo de IA de mammón
	# El nodo recibe la referencia a la mano -> hand: MammonHand
	# Elige la carta a jugar
	# Se emite la señal de la mano play_card(card: Card, player: bool)
	# Modificar señal para mandar array de cartas en lugar de solo una
	# La mesa recibirá estas cartas boca abajo, y una posible girada
	# Especificar si se manda una carta revelada
	pass


# HACK PROVISIONAL
func mammon_ya_ha_jugado():
	var revealed_palo = "temp"
	step_ended.emit(revealed_palo)
