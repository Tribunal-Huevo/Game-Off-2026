extends Node3D

@export var hand: MammonHand
@export var animationPlayerRightHand: AnimationPlayer
@export var animationPlayerLeftHand: AnimationPlayer
@export var animationPlayerPepo: AnimationPlayer

signal step_ended(revealed_palo: Card.Palos)


func _ready():
	animationPlayerRightHand.play("RightHand")
	animationPlayerLeftHand.play("LeftHand")
	animationPlayerPepo.play("Idle")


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


func _on_thunder_thunder_start() -> void:
	# Se distrae solo si no está en proceso de colocar una carta
	# Deja de estar distraido al terminar su animación
	animationPlayerPepo.play("Looking_Thunder")


func _on_table_radio_start() -> void:
	# Se distrae solo si no está en proceso de colocar una carta y comienza su animación.
	# Deja de estar distraido al terminar su animación
	animationPlayerPepo.play("Looking_Radio")
