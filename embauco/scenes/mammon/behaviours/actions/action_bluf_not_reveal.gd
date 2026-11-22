extends ActionLeaf


func tick(actor: Node, blackboard: Blackboard) -> int:
	actor.acction = actor.Action.Action_Bluf_not_reveal
	return SUCCESS
