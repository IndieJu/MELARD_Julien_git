class_name Player
extends CharacterBody2D

## Speed of the player on the horizontal axis, in pixels per second.
@export var horizontal_movement_speed: float = 300.0
## Speed of the player at the start of a jump, in pixels per second.
@export var jump_speed: float = 500.0

@onready var _start_position: Vector2 = position


func _physics_process(delta: float) -> void:
	_apply_gravity_to_velocity(delta)
	_start_jump_if_possible()
	_update_horizontal_velocity()
	move_and_slide()


func return_to_start_position() -> void:
	position = _start_position
	velocity = Vector2.ZERO


func _apply_gravity_to_velocity(delta: float) -> void:
	# The floor already holds the player, so we add gravity only in the air.
	if not is_on_floor():
		velocity += get_gravity() * delta


func _start_jump_if_possible() -> void:
	if is_on_floor() and Input.is_action_just_pressed("jump"): # the Y axis goes down
		velocity.y = -jump_speed


func _update_horizontal_velocity() -> void:
	var horizontal_direction: float = Input.get_axis("move_left", "move_right")
	velocity.x = horizontal_direction * horizontal_movement_speed
