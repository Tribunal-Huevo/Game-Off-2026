@tool
extends ConditionLeaf


func tick(_actor: Node, _blackboard: Blackboard) -> int:
	if 50 > randi_range(0, 100):
		return SUCCESS
	
	return FAILURE
