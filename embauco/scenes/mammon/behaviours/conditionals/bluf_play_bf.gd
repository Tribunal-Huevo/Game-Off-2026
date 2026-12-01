@tool
extends ConditionLeaf


func tick(actor: Node, _blackboard: Blackboard) -> int:
	if 50 > randi_range(0, 100) && actor.hand.get_child_count() > 1:
		return SUCCESS
	
	return FAILURE
