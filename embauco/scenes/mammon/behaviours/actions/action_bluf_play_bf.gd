extends ActionLeaf


func tick(actor: Node, blackboard: Blackboard) -> int:
	actor.acction = actor.Action.Action_bluf_play_bf
	return RUNNING
