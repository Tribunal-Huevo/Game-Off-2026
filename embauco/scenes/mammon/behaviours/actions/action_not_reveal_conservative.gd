@tool
extends ActionLeaf


func tick(actor: Node, _blackboard: Blackboard) -> int:
	actor.acction = actor.Action.Action_Not_Reveal_conservative
	return SUCCESS
