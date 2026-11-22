class_name Card
extends Node3D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var revealed_sound_event: FmodEventEmitter3D = $RevealedEvent
@onready var standing_model: Node3D = $StandingModel
@onready var laying_model: Node3D = $LayingModel


enum Palos {
	OROS,
	COPAS,
	ESPADAS,
	BASTOS,
}

enum States {
	ON_HAND,
	REVEALED,
	UNREVEALED,
}

var palo: Palos
var value: int
var state: States:
	set(s): 
		state = s
		_card_played(s)


func flip_card() -> void:
	if revealed_sound_event and revealed_sound_event.has_method("play"):
			revealed_sound_event.play()
	
	if state == States.UNREVEALED:
		animation_player.play("flip")
		state = States.REVEALED
	else:
		animation_player.play_backwards("flip")
		state = States.UNREVEALED


func _card_played(s: States):
	match(s):
		States.ON_HAND:
			standing_model.visible = true
			laying_model.visible = false
		States.REVEALED:
			standing_model.visible = false
			laying_model.visible = true
			laying_model.rotation = Vector3(0, 0, 0)
		States.UNREVEALED:
			standing_model.visible = false
			laying_model.visible = true
			laying_model.rotation = Vector3(0, 0, -PI)
