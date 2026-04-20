# PauseMenu.gd
extends CanvasLayer

signal resume_game
signal quit_to_main_menu

# Make sure these paths match your scene tree exactly!
@onready var resume_button = $VBoxContainer/ResumeButton
@onready var quit_button = $VBoxContainer/QuitButton

func _ready():
	hide()
	# Connect the signals from the buttons to the functions in this script.
	resume_button.pressed.connect(_on_resume_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)

func _on_resume_button_pressed():
	hide()
	resume_game.emit() # Tell the level to unpause.

func _on_quit_button_pressed():
	# Unpause before changing scenes to prevent issues.
	get_tree().paused = false
	quit_to_main_menu.emit() # Tell the level to go to the main menu.
