extends CharacterBody3D
class_name Player

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const MOUSE_SENS: float = 0.01

@onready var neck: Node3D = $Neck

# The chair controls the seated state; the player only gates movement and look.
var current_chair: StaticBody3D = null

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if current_chair == null:
			rotate_y(-(event.relative.x * MOUSE_SENS))
		neck.rotate_x(-event.relative.y * MOUSE_SENS)
		neck.rotation.x = deg_to_rad(clamp(rad_to_deg(neck.rotation.x), -90, 50))

func _physics_process(delta: float) -> void:
	if current_chair != null:
		velocity = Vector3.ZERO
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("left", "right", "forward", "backwards")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
