extends Node2D
@export var pause_menu: CanvasLayer
@export var door: Area2D
@export var cipher_ui: CanvasLayer
@export var hint_item: Area2D
@onready var transition_label = $GameUI/TransitionLabel
@onready var hint_label = $GameUI/HintLabel

var source_phrases = [
	"Hello World",
	"The Quick Brown Fox",
	"Small Game",
	"Solve The Secret",
	"Beginners",
	"lemonade",
	"Good Luck",
	"The Great Gamble",
	"Once Upon a Time",
	"You did it"
]


var current_cipher_question: String
var current_correct_answer: String

var next_level_path = "res://Levels/Level3.tscn" 


func _encrypt_atbash(text: String) -> String:
	var encrypted_text = ""
	for char in text:
		var char_code = char.unicode_at(0)
		# Check for uppercase letters (A-Z)
		if char_code >= 65 and char_code <= 90:
			char_code = (90 - (char_code - 65))
		# Check for lowercase letters (a-z)
		elif char_code >= 97 and char_code <= 122:
			char_code = (122 - (char_code - 97))
		# Non-alphabetic characters are not changed.
		encrypted_text += String.chr(char_code)
	return encrypted_text

func _ready():
	
	_select_random_cipher()

	if not door or not cipher_ui:
		print("ERROR: Door or CipherUI not assigned in the inspector!")
		return
	
	door.body_entered.connect(_on_door_body_entered)
	cipher_ui.answer_correct.connect(_on_cipher_correct)
	cipher_ui.cancelled.connect(_on_cipher_cancelled)

	if hint_item:
		hint_item.hint_collected.connect(_on_hint_collected)
	
	pause_menu.resume_game.connect(_on_resume_game)
	pause_menu.quit_to_main_menu.connect(_on_quit_to_main_menu)


func _select_random_cipher():
	randomize()
	
	current_correct_answer = source_phrases.pick_random()
	
	current_cipher_question = _encrypt_atbash(current_correct_answer)


func _on_door_body_entered(body):
	if body.is_in_group("player"):
		
		get_tree().paused = true
		cipher_ui.setup_cipher(current_cipher_question, current_correct_answer)
		cipher_ui.show()


func _on_cipher_cancelled():
	get_tree().paused = false

func _on_cipher_correct():
	cipher_ui.hide()
	print("Correct! Loading next level...")
	
	# Create a new tween for a sequence of animations.
	var tween = create_tween()
	
	# --- THIS IS THE CORRECTED LINE FOR GODOT 4 ---
	# This tells the tween to run even when the game is paused.
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

	# 1. Fade the text IN (from transparent to visible) over 0.5 seconds.
	tween.tween_property(transition_label, "modulate:a", 1.0, 0.5)
	
	# 2. Wait for 1 second while the text is visible.
	tween.tween_interval(1.0)
	
	# 3. Fade the text OUT (from visible to transparent) over 0.5 seconds.
	tween.tween_property(transition_label, "modulate:a", 0.0, 0.5)
	
	# Wait for the entire animation sequence to finish before continuing.
	await tween.finished
	
	# The rest of the function runs after the animation is done.
	get_tree().paused = false
	var error = get_tree().change_scene_to_file(next_level_path)
	if error != OK:
		print("ERROR: Could not load next level at path: ", next_level_path)

func _on_hint_collected(text_to_display: String):
	
	hint_label.text = text_to_display
	print("Hint collected: ", text_to_display)
	

func _unhandled_input(event):
	print("Input event received!")
	if event.is_action_pressed("pause"):
		print("'pause' action was pressed!")
		get_tree().paused = not get_tree().paused
		if get_tree().paused:
			pause_menu.show()
		else:
			pause_menu.hide()
			

func _on_resume_game():
	get_tree().paused = false
	
func _on_quit_to_main_menu():
	# This function is called when you click "Quit" in the pause menu.
	# Make sure the path points to your new main menu scene.
	var error = get_tree().change_scene_to_file("res://main_menu.tscn")
	if error != OK:
		print("Error changing to main menu scene.")
