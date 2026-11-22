extends ActionLeaf


func tick(actor: Node, blackboard: Blackboard) -> int:
	actor.acction = actor.Action.Action_Reveal_conservative
	return SUCCESS
