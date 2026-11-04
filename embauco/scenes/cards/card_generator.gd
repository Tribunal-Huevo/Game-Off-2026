extends Node3D

const CARD_SCENE: Resource = preload("uid://b5yef0a0ojum1")


func _ready() -> void:
	var card: Card
	
	for i in range(40):
		card = CARD_SCENE.instantiate()
		add_child(card)
		
		var j: int = int(i / 10.0)
		
		card.palo = Card.Palos.oros
		card.value = 5
		#card.sprite = _create_material()
		card.position = Vector3(i % 10, j, 0)
		card.visible = true


func _create_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.GREEN

	return material
