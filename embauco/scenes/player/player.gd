extends CharacterBody3D
class_name Player

const SPEED = 5.0
const MOUSE_SENS: float = 0.01

@onready var neck: Node3D = $Neck
@onready var camera_player: Camera3D = $Neck/Camera3D
@onready var raycast: RayCast3D = $Neck/Camera3D/RayCast3D


@export var game_finished_menu: Control
@export var pause_menu : Control 

@export var anim_player : AnimationPlayer 
@export var hand: PlayerHand


# The chair manages the seated state and horizontal look while seated.
var current_chair: StaticBody3D = null
var is_sitting: bool = false
var hovered_card: Card = null
var _initial_transform: Transform3D
var _initial_neck_position: Vector3
var _initial_neck_rotation: Vector3

signal step_ended
signal fade_black_reached
signal chair_interact(sit_down : bool) # propagar la señal para quien lo necesite: la cámara

func _ready() -> void:	
	_initial_transform = global_transform
	_initial_neck_position = neck.position
	_initial_neck_rotation = neck.rotation
	reset_player_state()
	anim_player.play("in_transition")

func reset_player_state() -> void:
	global_transform = _initial_transform
	neck.position = _initial_neck_position
	neck.rotation = _initial_neck_rotation
	velocity = Vector3.ZERO
	current_chair = null
	is_sitting = false

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if current_chair != null:
			# Bloquea el movimiento con el ratón si la vista no es HAND
			if camera_player.get_current_camera_state() != camera_player.CameraStates.HAND:
				return
			_sitting_camera(event)
		else:
			_walking_camera(event)
		
		if raycast.is_colliding():
			var area = raycast.get_collider()
			if area != null:
				var card = area.get_parent()
				
				if card is Card:
					if hovered_card != null and hovered_card != card:
						hovered_card.cursor_unhover()
					hovered_card = card
					card.cursor_hover()
				elif hovered_card != null:
					hovered_card.cursor_unhover()
					hovered_card = null
		elif not raycast.is_colliding() and hovered_card != null:
			hovered_card.cursor_unhover()
			hovered_card = null
		
	elif event.is_action_pressed("interact") and raycast.is_colliding():
		var area = raycast.get_collider()
		
		if area is Area3D:
			area.get_parent().interact()


func _physics_process(_delta: float) -> void:
	if current_chair != null:
		_playing_cards()
	#else:
		#_walking(delta)


func _playing_cards() -> void:
	velocity = Vector3.ZERO


func _sitting_camera(event: InputEventMouseMotion) -> void:
	var sensibilidad_sentado := MOUSE_SENS * 0.3

	# Giro horizontal respecto a la orientación de la silla.
	rotate_y(-event.relative.x * sensibilidad_sentado)

	var giro_relativo := wrapf(
		global_rotation.y - current_chair.global_rotation.y,
		-PI,
		PI
	)

	global_rotation.y = current_chair.global_rotation.y + clampf(
		giro_relativo,
		deg_to_rad(-45.0),
		deg_to_rad(45.0)
	)

	# Inclinación vertical.
	neck.rotate_x(-event.relative.y * sensibilidad_sentado)
	neck.rotation.x = clampf(
		neck.rotation.x,
		deg_to_rad(-60.0),
		deg_to_rad(35.0)
	)


func _walking_camera(event: InputEventMouseMotion) -> void:
	rotate_y(-event.relative.x * MOUSE_SENS)
	_look_vertical(event)


func _look_vertical(event: InputEventMouseMotion) -> void:
	neck.rotate_x(-event.relative.y * MOUSE_SENS)
	neck.rotation.x = deg_to_rad(clamp(rad_to_deg(neck.rotation.x), -90, 50))


func _on_game_manager_player_step() -> void:
	hand.begin_player_step()
	#play_cards_button.visible = true


func _on_play_cards_button_pressed() -> void:
	play_current_cards()

func play_current_cards() -> bool:
	if hand.confirm_card_selection():
		#play_cards_button.visible = false
		step_ended.emit()
		return true
	return false

func start_room_transition() -> void:
	anim_player.play("room_transition")

func start_end_transition() -> void:
	anim_player.play("end_transition")

func start_in_transition() -> void:
	anim_player.play("in_transition")
	
# Llamado desde el Call Method Track del AnimationPlayer en el momento de negro total
func _emit_fade_black_reached() -> void:
	fade_black_reached.emit()


func _on_game_manager_game_finished(player_won : bool) -> void:
	# TODO. poner animación/video/transición correspondiente, esta es provisional
	start_end_transition()
	if player_won:
		game_finished_menu.set_tittle("Victory")
	else:
		game_finished_menu.set_tittle("Game Over")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "end_transition":
		if game_finished_menu:
			game_finished_menu.visible = true
		if is_instance_valid(pause_menu) and pause_menu.has_method("set_game_finished_locked"):
			pause_menu.set_game_finished_locked(true)


func _on_chair_chair_interact(sit_down: bool) -> void:
	is_sitting = sit_down
	chair_interact.emit(is_sitting)
	
func reset_seated_view() -> void:
	if current_chair == null:
		return
	if current_chair.has_method("get_seated_global_y"):
		global_rotation.y = current_chair.get_seated_global_y()
	if current_chair.has_method("get_seated_neck_y"):
		neck.position.y = current_chair.get_seated_neck_y()
	if current_chair.has_method("get_seated_neck_pitch"):
		neck.rotation = Vector3(current_chair.get_seated_neck_pitch(), 0.0, 0.0)
