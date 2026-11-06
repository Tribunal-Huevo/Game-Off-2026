extends CharacterBody3D
class_name Player

const SPEED = 5.0
const MOUSE_SENS: float = 0.01

@onready var neck: Node3D = $Neck

# The chair manages the seated state and horizontal look while seated.
var current_chair: StaticBody3D = null


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if current_chair != null:
			_sitting_camera(event)
		else:
			_walking_camera(event)


func _physics_process(delta: float) -> void:
	if current_chair != null:
		_playing_cards()
	else:
		_walking(delta)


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
		deg_to_rad(-15.0),
		deg_to_rad(15.0)
	)

	# Inclinación vertical.
	neck.rotate_x(-event.relative.y * sensibilidad_sentado)
	neck.rotation.x = clampf(
		neck.rotation.x,
		deg_to_rad(-30.0),
		deg_to_rad(5.0)
	)


func _walking_camera(event: InputEventMouseMotion) -> void:
	rotate_y(-event.relative.x * MOUSE_SENS)
	_look_vertical(event)


func _look_vertical(event: InputEventMouseMotion) -> void:
	neck.rotate_x(-event.relative.y * MOUSE_SENS)
	neck.rotation.x = deg_to_rad(clamp(rad_to_deg(neck.rotation.x), -90, 50))


func _walking(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("MoveLeft", "MoveRight", "MoveForward", "MoveBackwards")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
