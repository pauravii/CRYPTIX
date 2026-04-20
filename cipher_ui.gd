# CipherUI.gd
extends CanvasLayer

signal answer_correct
signal cancelled # <-- ADD THIS NEW SIGNAL

@onready var answer_input = $Panel/AnswerInput
@onready var submit_button = $Panel/SubmitButton
@onready var cancel_button = $Panel/CancelButton # <-- ADD REFERENCE TO THE NEW BUTTON
@onready var question_label = $Panel/QuestionLabel
@onready var feedback_label = $Panel/FeedbackLabel

var _correct_answer: String

func _ready():
	submit_button.pressed.connect(check_answer)
	cancel_button.pressed.connect(_on_cancel_pressed) # <-- CONNECT THE NEW BUTTON'S SIGNAL
	hide()

# NEW FUNCTION to handle the cancel button press
func _on_cancel_pressed():
	hide() # Immediately hide the UI.
	cancelled.emit() # Let the level know we've cancelled.

func setup_cipher(question: String, answer: String):
	# Make sure the controls are re-enabled in case they were disabled before.
	answer_input.editable = true
	submit_button.disabled = false
	
	question_label.text = question
	_correct_answer = answer.to_lower()
	answer_input.text = ""
	feedback_label.text = ""
	answer_input.grab_focus()

func check_answer():
	var player_input = answer_input.text.strip_edges().to_lower()
	
	if player_input == _correct_answer:
		feedback_label.text = "Correct! Unlocking..."
		answer_input.editable = false
		submit_button.disabled = true
		answer_correct.emit()
	else:
		feedback_label.text = "Incorrect. Try again."
		answer_input.text = ""
		answer_input.grab_focus()
