class_name Player
extends CharacterBody2D


## Emitted when the player has no hp left.
signal died

## Emitted when the number of health points changes.
signal health_points_changed(new_health_points: int, maximum_health_points: int)


## Speed of the player on the horizontal axis, in pixels per second.
@export var horizontal_movement_speed: float = 300.0
## Speed of the player at the start of a jump, in pixels per second.
@export var jump_speed: float = 500.0

## Health point at the start of the level.
@export var maximum_health_points: int = 3

@onready var _current_health_points: int = maximum_health_points

@onready var _start_position: Vector2 = position

func _ready() -> void:
	# The main scene connects this signal after the player is ready so i wait before we send the first value.
	health_points_changed.emit.call_deferred(_current_health_points, maximum_health_points)
	
func _physics_process(delta: float) -> void:
	_apply_gravity_to_velocity(delta)
	_start_jump_if_possible()
	_update_horizontal_velocity()
	move_and_slide()


func return_to_start_position() -> void:
	position = _start_position
	velocity = Vector2.ZERO
	
	
## Removes hp from the player.
func lose_health_points(lost_health_points: int) -> void:
	if not _is_alive():
		return
	assert(lost_health_points > 0, "Lost health points must be positive.") # Not used in released game
	_current_health_points = maxi(_current_health_points - lost_health_points, 0)
	health_points_changed.emit(_current_health_points, maximum_health_points)
	if _current_health_points == 0:
		died.emit()
	


## Gives hp back to the player.
func restore_health_points(restored_health_points: int) -> void:
	if not _is_alive():
		return
	assert(restored_health_points > 0, "Restored health points must be positive.")  # Not used in released game
	_current_health_points = mini(
		_current_health_points + restored_health_points,
		maximum_health_points
	)
	health_points_changed.emit(_current_health_points, maximum_health_points)


## Returns true if the player can receive health points
func can_restore_health_points() -> bool:
	return _current_health_points < maximum_health_points and _is_alive()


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


func _is_alive() -> bool:
	return _current_health_points > 0
