@tool
extends ConditionLeaf


func tick(actor: Node, _blackboard: Blackboard) -> int:
	#Igual que el bluff pero las con la condición invertyida y las probabilidades ponderadas invertidas
	if actor.mammon_life <= 1:
		return SUCCESS
		
	var pon_hand = actor.MAX_CARDS - actor.hand.get_child_count()
	var pon_life = actor.mammon_life - actor.player_life
	
	var prv1 = 100 - (pon_hand / actor.MAX_CARDS) * 100 #puede dar a una división entre 0 
	var prv2 =  (pon_life / actor.MAX_LIFE) * 100	#puede dar a una división entre 0 
	#la división de 0 / x deberia dar 0 en godot
	
	var provavility = (prv1 + prv2) / 2
	provavility *= actor.DAMPLIG
	
	if provavility > randi_range(0, 100):
		return SUCCESS
		
	return FAILURE
