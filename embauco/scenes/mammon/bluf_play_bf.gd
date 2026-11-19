@tool
extends ConditionLeaf


func tick(actor: Node, _blackboard: Blackboard) -> int:
	if actor.MammonHand.get_child_count()>4:	#condición para que mamon haga un bluf
		return SUCCESS
	else:										#Mammon no hace el bluf
		return FAILURE
