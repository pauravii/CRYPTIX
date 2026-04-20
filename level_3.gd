extends Node2D
@export var pause_menu: CanvasLayer
@export var door: Area2D
@export var cipher_ui: CanvasLayer
@export var hint_item: Area2D
@onready var transition_label = $GameUI/TransitionLabel
@onready var hint_label = $GameUI/HintLabel

var source_phrases = [
	"topdowngame",
	"levelthree",
	"Apieceofcake",
	"field project",
	"SolveIT",
	"easypeasy",
	"EnterTheCode",
	"SecretMessage",
	"ThisIsAMaze",
	"PlayerOne"
]

# --- CHANGED: Using Rail Fence Cipher key ---
const RAIL_FENCE_KEY = 3

var current_cipher_question: String
var current_correct_answer: String
var next_level_path = "res://main_menu.tscn"

# --- NEW: Rail Fence encryption function ---
func _encrypt_rail_fence(text: String, rails: int) -> String:
	if rails <= 1:
		return text
	
	var fence = []
	for i in range(rails):
		fence.append("")

	var rail_index = 0
	var direction = 1

	for char in text:
		fence[rail_index] += char
		if rail_index == 0:
			direction = 1
		elif rail_index == rails - 1:
			direction = -1
		rail_index += direction
	
	return "".join(fence)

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
	# --- CHANGED: Call the new encryption function ---
	current_cipher_question = _encrypt_rail_fence(current_correct_answer, RAIL_FENCE_KEY)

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
	
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

	tween.tween_property(transition_label, "modulate:a", 1.0, 0.5)
	tween.tween_interval(1.0)
	tween.tween_property(transition_label, "modulate:a", 0.0, 0.5)
	
	await tween.finished
	
	get_tree().paused = false
	var error = get_tree().change_scene_to_file(next_level_path)
	if error != OK:
		print("ERROR: Could not load next level at path: ", next_level_path)

func _on_hint_collected(text_to_display: String):
	hint_label.text = text_to_display
	print("Hint collected: ", text_to_display)

func _unhandled_input(event):
	if event.is_action_pressed("pause"):
		get_tree().paused = not get_tree().paused
		if get_tree().paused:
			pause_menu.show()
		else:
			pause_menu.hide()
			
func _on_resume_game():
	get_tree().paused = false

func _on_quit_to_main_menu():
	var error = get_tree().change_scene_to_file("res://main_menu.tscn")
	if error != OK:
		print("Error changing to main menu scene.")
