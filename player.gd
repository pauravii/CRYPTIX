extends CharacterBody2D

@export var speed: int = 200
@export var start_dir : Vector2 = Vector2(0,1)

@onready var animation_tree = $AnimationTree
@onready var state_machine = animation_tree.get("parameters/playback")

func _ready():
		update_anim_par(start_dir)
	
func _physics_process(_delta):
			
	self.velocity = Vector2.ZERO
	if Input.is_action_pressed("ui_right"):
		velocity.x += 1
	if Input.is_action_pressed("ui_left"):
		velocity.x -= 1
	if Input.is_action_pressed("ui_down"):
		velocity.y += 1
	if Input.is_action_pressed("ui_up"):
		velocity.y -= 1

	update_anim_par(velocity)
	# Normalize diagonal movement
	if velocity.length() > 0:
		velocity = velocity.normalized() * speed

	# Apply movement
	move_and_slide()
	#pick_new_state()
	
func update_anim_par(move_input : Vector2):
	if move_input != Vector2.ZERO:
		animation_tree.set("parameters/walk/blend_position", move_input)
		animation_tree.set("parameters/idle/blend_position", move_input)
		


func pick_new_state():
	if(self.velocity != Vector2.ZERO):
		state_machine.travel("walk")
	else:
		state_machine.travel("idle")


func _on_button_pressed() -> void:
	pass # Replace with function body.
