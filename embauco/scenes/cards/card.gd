class_name Card
extends Node3D

@export var shift_label: Label3D
@export var color_can_shift: Color
@export var border_base_can_shift: float = 0.055
@export var noise_strength_can_shift: float = 0.08
var initial_border_color: Color
var initial_base_can_shift: float = 0.036
var initial_strength_can_shift: float = 0.033
var _can_shift: bool = false

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@export var revealed_sound_event: Node3D
@onready var standing_model: Node3D = $StandingModel
@onready var laying_model: Node3D = $LayingModel
@onready var front_quad: MeshInstance3D = $StandingModel/Front

signal can_shift_signal(can_shift: bool)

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
		
var hovering := false
var selectable := false

signal cursor_interaction(card: Card)
signal cursor_hovering(card: Card)
signal cursor_unhovering(card: Card)

func _ready() -> void:
	var overlay := front_quad.material_overlay as ShaderMaterial
	_reset_shader_parameters(overlay, false)
	shift_label.visible = false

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
			if _can_shift:
				set_can_shift(false)
		States.UNREVEALED:
			standing_model.visible = false
			laying_model.visible = true
			laying_model.rotation = Vector3(0, 0, -PI)
			
func set_selected(selected: bool) -> void:
	var overlay := front_quad.material_overlay as ShaderMaterial
	if _reset_shader_parameters(overlay, selected):
		overlay.set_shader_parameter("enabled", selected)

func set_can_shift(can_shift: bool) -> void:
	_can_shift = can_shift
	var overlay := front_quad.material_overlay as ShaderMaterial
	_set_can_shift_shader_parameters(overlay, can_shift)
	# TODO Habilitar interfaz visual sobre la carta "SHIFT" y sobre el mazo "SHIFT"
	shift_label.visible = can_shift
	can_shift_signal.emit(can_shift)

func _set_can_shift_shader_parameters(overlay: ShaderMaterial, can_shift: bool) -> void:
	if overlay.next_pass is ShaderMaterial:
		var overlay_next_pass := overlay.next_pass as ShaderMaterial
		if can_shift:
			initial_border_color = overlay_next_pass.get_shader_parameter("border_color")
			initial_base_can_shift = overlay_next_pass.get_shader_parameter("border_base")
			initial_strength_can_shift = overlay_next_pass.get_shader_parameter("noise_strength")
			overlay_next_pass.set_shader_parameter("border_color", color_can_shift)
			overlay_next_pass.set_shader_parameter("border_base", border_base_can_shift)
			overlay_next_pass.set_shader_parameter("noise_strength", noise_strength_can_shift)
		else:
			overlay_next_pass.set_shader_parameter("border_color", initial_border_color)
			overlay_next_pass.set_shader_parameter("border_base", initial_base_can_shift)
			overlay_next_pass.set_shader_parameter("noise_strength", initial_strength_can_shift)

	
func _reset_shader_parameters(overlay: ShaderMaterial, selected: bool) -> bool:
	if overlay != null && overlay.next_pass is ShaderMaterial:
		var overlay_next_pass := overlay.next_pass as ShaderMaterial
		overlay_next_pass.set_shader_parameter("border_color", initial_border_color)
		overlay_next_pass.set_shader_parameter("border_base", initial_base_can_shift)
		overlay_next_pass.set_shader_parameter("noise_strength", initial_strength_can_shift)
		overlay_next_pass.set_shader_parameter("enabled", selected)
		return true
	return false

func interact():
	if selectable:
		cursor_interaction.emit(self)


func cursor_hover():
	if not hovering and selectable:
		cursor_hovering.emit(self)
		hovering = true


func cursor_unhover():
	if hovering and selectable:
		cursor_unhovering.emit(self)
		hovering = false
