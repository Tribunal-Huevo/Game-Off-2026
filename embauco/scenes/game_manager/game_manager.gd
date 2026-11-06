extends Node

@export var player: Node3D
@export var mammon: Node3D
@export var table: Node3D
@export var deck: Node3D

enum Turn {
	PLAYER,
	MAMMON
}

var current_turn: Turn


func _ready() -> void:
	main()


func main() -> void:
	# Más adelante: preparar y repartir las cartas.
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
