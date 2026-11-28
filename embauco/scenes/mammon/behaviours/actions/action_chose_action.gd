extends ActionLeaf

@export var left_hand_animator : AnimationPlayer
@export var right_hand_animator : AnimationPlayer
@export var pepo_animator : AnimationPlayer

func before_run(actor: Node, blackboard: Blackboard) -> void:
	right_hand_animator.play("Start")
	left_hand_animator.play("Start")
	pepo_animator.play("Idle")

func tick(actor: Node, _blackboard: Blackboard) -> int:
	return SUCCESS
