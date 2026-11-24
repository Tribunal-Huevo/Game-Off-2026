@tool
extends ActionLeaf


func tick(actor: Node, _blackboard: Blackboard) -> int:
	actor.acction = actor.Action.Action_Reveal_conservative
	return SUCCESS
