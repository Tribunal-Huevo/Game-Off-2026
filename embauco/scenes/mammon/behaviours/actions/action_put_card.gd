extends ActionLeaf

@export var left_hand_animator : AnimationPlayer
@export var right_hand_animator : AnimationPlayer
@export var pepo_animator : AnimationPlayer

var playing_animation : bool = false
var animation_finished : bool = false

func before_run(actor: Node, blackboard: Blackboard) -> void:
	right_hand_animator.play("PutCard")
	left_hand_animator.play("PutCard")
	pepo_animator.play("Idle")
	playing_animation = true

func tick(actor: Node, _blackboard: Blackboard) -> int:
	if playing_animation :
		if animation_finished :
			playing_animation = false
			animation_finished = false
			return SUCCESS
		else :
			return RUNNING
	return FAILURE

func _on_animation_player_right_hand_animation_finished(anim_name: StringName) -> void:
	if playing_animation:
		if(anim_name == "PutCard") :
			animation_finished = true
