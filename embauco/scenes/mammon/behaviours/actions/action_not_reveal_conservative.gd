extends ActionLeaf


func tick(actor: Node, blackboard: Blackboard) -> int:
	actor.acction = actor.Action.Action_Not_Reveal_conservative
	return SUCCESS
