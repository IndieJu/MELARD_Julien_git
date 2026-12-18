extends CharacterBody2D

## Speed of the player on the horizontal axis, in pixels per second.
@export var horizontal_movement_speed: float = 300.0


func _physics_process(_delta: float) -> void:
	_velocity_horizontal()
	
	move_and_slide()


func _velocity_horizontal() -> void:
	
	var horizontal_direction: float = Input.get_axis("move_left", "move_right")
	velocity.x = horizontal_direction * horizontal_movement_speed
