class_name Hand
extends Node3D

@export var hand: Node3D
@export var rightHandAnimation: AnimatedSprite3D
@export var leftHandAnimation: AnimatedSprite3D
@export var animationPlayerRightHand: AnimationPlayer
@export var animationPlayerLeftHand: AnimationPlayer

signal draw_requested(hand: Node3D)

# TODO Provisional para probar, se borrará
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("mammon_draws"):
		draw_card()

func _ready():
	animationPlayerRightHand.play("RightHand")
	animationPlayerLeftHand.play("LeftHand")
	#rightHandAnimation.play()
	#leftHandAnimation.play()
	# print("Right hand - Is playing: ", rightHandAnimation.is_playing(), " | Anim: ", rightHandAnimation.animation)
	# print("Left hand - Is playing: ", leftHandAnimation.is_playing(), " | Anim: ", leftHandAnimation.animation)

func choose_card(table) -> Card:
	for card in hand.get_children():
		if table.rules_check(card):
			return card
	return null


func play_turn(table,deck)->void:
	var card := choose_card(table)
	if card != null:
		table.place_card(card)
		return
	hand.newCard(deck)


func draw_card():
	draw_requested.emit(hand)
