extends CharacterBody2D

## Speed of the player on the horizontal axis, in pixels per second.
@export var horizontal_movement_speed: float = 300.0


func _physics_process(delta: float) -> void:
	_apply_gravity_to_velocity(delta)
	_update_horizontal_velocity()
	move_and_slide()


func _apply_gravity_to_velocity(delta: float) -> void:
	# The floor already holds the player, so we add gravity only in the air.
	if not is_on_floor():
		velocity += get_gravity() * delta

func _update_horizontal_velocity() -> void:
	
	var horizontal_direction: float = Input.get_axis("move_left", "move_right")
	velocity.x = horizontal_direction * horizontal_movement_speed
