class_name Card
extends Node3D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@export var revealed_sound_event: Node3D
@onready var standing_model: Node3D = $StandingModel
@onready var laying_model: Node3D = $LayingModel
@onready var front_quad: MeshInstance3D = $StandingModel/Front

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

var card_data: CardData
var palo: Palos
var value: int
var state: States:
	set(s): 
		state = s
		_card_played(s)


func flip_card() -> void:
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
			
func set_selected(selected: bool) -> void:
	var overlay := front_quad.material_overlay as ShaderMaterial
	if overlay != null:
		overlay.set_shader_parameter("enabled", selected)
		
	if overlay.next_pass is ShaderMaterial:
		var overlay_next_pass := overlay.next_pass as ShaderMaterial
		overlay_next_pass.set_shader_parameter("enabled", selected)
		
