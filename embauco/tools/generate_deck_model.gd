@tool
extends Node

const CARTA_PARA_MAZO: Resource = preload("uid://cew1x4yua7lxf")
@export_tool_button("Generate", "BoxMesh") var generate_action := generate

func generate():
	var undo_redo = EditorInterface.get_editor_undo_redo()
	undo_redo.create_action("Generate Cards For Deck")
	undo_redo.add_do_method(self, &"_generate_nodes")
	undo_redo.add_undo_method(self, &"_delete_nodes")
	undo_redo.commit_action()


func _generate_nodes():
	for card in get_children(): card.free()
	for i in range (40):
		var card := CARTA_PARA_MAZO.instantiate() as Node3D
		
		add_child(card)
		card.owner = get_tree().edited_scene_root
		
		card.name = "CardModel%s" % [i]
		card.position = Vector3(0, i * 0.001, 0)
 

func _delete_nodes(): for card in get_children(): card.free()
