extends StaticBody3D

@export var interaction_area: Area3D
@export var _sit_position:Marker3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		body.nearby_chair = self


func _on_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D:
		if body.nearby_chair == self:
			body.nearby_chair = null
			
func get_sit_position():
	return _sit_position.global_position
