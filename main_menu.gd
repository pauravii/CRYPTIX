# MainMenu.gd
extends Control

@onready var play_button = $VBoxContainer/PlayButton
@onready var quit_button = $VBoxContainer/QuitButton

func _ready():
	# Connect the button's "pressed" signal to our functions.
	play_button.pressed.connect(_on_play_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)

func _on_play_button_pressed():
	# Change this path to your first level's scene file.
	var error = get_tree().change_scene_to_file("res://Levels/Level1.tscn")
	if error != OK:
		print("Error: Could not load Level 1.")

func _on_quit_button_pressed():
	# This safely closes the game application.
	get_tree().quit()
