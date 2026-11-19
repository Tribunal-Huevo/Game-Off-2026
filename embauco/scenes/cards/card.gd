class_name Card
extends Node3D

@onready var animation_player: AnimationPlayer = $AnimationPlayer


enum Palos {
	OROS,
	COPAS,
	ESPADAS,
	BASTOS,
}

var palo: Palos
var value: int


var revealed: bool:
	set(value):
		revealed = value
		if !value:
			animation_player.play("rotate")
		else:
			animation_player.play_backwards("rotate")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("test_card_rotation"):
		revealed = !revealed
