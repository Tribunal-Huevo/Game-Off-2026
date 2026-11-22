extends ConditionLeaf


func tick(actor: Node, blackboard: Blackboard) -> int:
	if 50 > randi_range(0, 100):
		return SUCCESS
	
	return FAILURE
