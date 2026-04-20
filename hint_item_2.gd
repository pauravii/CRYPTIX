# HintItem.gd
extends Area2D

# A signal to tell the level that this item was collected.
# It will also send the hint text along with the signal.
signal hint_collected(hint_text)

# You can set the hint for each item directly in the Godot editor!
@export var hint: String = "Caesar Cipher Key = 3"

func _ready():
	# Connect the "body_entered" signal from this Area2D to a function in this script.
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	# Check if the body that entered is the player.
	if body.is_in_group("player"):
		# If it is the player, emit our custom signal and pass the hint text.
		hint_collected.emit(hint)
		# Destroy the collectible item.
		queue_free()
