@tool
extends ActionLeaf


func tick(actor: Node, _blackboard: Blackboard) -> int:
	actor.acction = actor.Action.Action_Not_reveal_all_in
	return SUCCESS
