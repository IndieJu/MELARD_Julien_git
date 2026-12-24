class_name Player
extends CharacterBody2D


## Emitted when the player has no hp left.
signal died

## Emitted when the number of health points changes.
signal health_points_changed(new_health_points: int)

enum State {
	IDLE,
	RUN,
	JUMP,
	FALL,
	ATTACK,
	DEAD,
}

## Speed of the player on the horizontal axis, in pixels per second.
@export var horizontal_movement_speed: float = 150.0
## Speed of the player at the start of a jump, in pixels per second.
@export var jump_speed: float = 250.0

## Health point at the start of the level.
@export var maximum_health_points: int = 3

var _current_state: State = State.IDLE
var _can_double_jump: bool = false
var _is_attacking: bool = false

@onready var _visual: PlayerVisual = $Visual
@onready var _sound: PlayerSound = $Sound

@onready var _current_health_points: int = maximum_health_points

@onready var _start_position: Vector2 = position

func _ready() -> void:
	_visual.foot_touched_ground.connect(_sound.play_random_footstep_sound)
	_visual.attack_finished.connect(_on_attack_finished)
	_visual.attack_swinged.connect(_sound.play_attack_sound)
	# The main scene connects this signal after the player is ready so I wait before we send the first value.
	health_points_changed.emit.call_deferred(_current_health_points)
	

	
func _physics_process(delta: float) -> void:
	_apply_gravity_to_velocity(delta) # Should still fall even if dead.
	if _is_alive():
		_start_attack_if_possible()
		if not _is_attacking:
			_start_jump_if_possible()
			_update_horizontal_velocity()
	
	move_and_slide()
	_update_current_state()
	_visual.update_sprite_direction(velocity)
	_visual.update_animation(_current_state, velocity)


func return_to_start_position() -> void:
	position = _start_position
	velocity = Vector2.ZERO
	
	
## Removes hp from the player.
func lose_health_points(lost_health_points: int) -> void:
	if not _is_alive():
		return
	assert(lost_health_points > 0, "Lost health points must be positive.")
	_current_health_points = maxi(_current_health_points - lost_health_points, 0)
	health_points_changed.emit(_current_health_points)
	if _current_health_points == 0:
		_sound.play_death_sound()
		died.emit()
	else:
		_sound.play_hurt_sound()

## Gives hp back to the player.
func restore_health_points(restored_health_points: int) -> void:
	if not _is_alive():
		return
	assert(restored_health_points > 0, "Restored health points must be positive.")  # Not used in the released game.
	_current_health_points = mini(
		_current_health_points + restored_health_points,
		maximum_health_points
	)
	health_points_changed.emit(_current_health_points)


## Returns true if the player can receive health points
func can_restore_health_points() -> bool:
	return _current_health_points < maximum_health_points and _is_alive()


func _apply_gravity_to_velocity(delta: float) -> void:
	# The floor already holds the player, so we add gravity only in the air.
	if not is_on_floor():
		velocity += get_gravity() * delta


func _start_jump_if_possible() -> void:
	if is_on_floor():
		_can_double_jump = true

	if not Input.is_action_just_pressed("jump"):
		return

	if is_on_floor():
		_start_jump()
	elif _can_double_jump:
		_can_double_jump = false
		_start_jump()
		_visual.play_double_jump_effect()


func _start_jump() -> void:
	velocity.y = -jump_speed
	_sound.play_jump_sound()


func _start_attack_if_possible() -> void:
	if not _is_attacking and is_on_floor() and Input.is_action_just_pressed("attack"):
		_is_attacking = true
		# Stop the player, no attack in motion animation.
		velocity.x = 0.0
	
	
func _update_horizontal_velocity() -> void:
	var horizontal_direction: float = signf(Input.get_axis("move_left", "move_right"))
	velocity.x = horizontal_direction * horizontal_movement_speed


func _is_alive() -> bool:
	return _current_health_points > 0

func _update_current_state() -> void:
	if not _is_alive():
		_current_state = State.DEAD
	elif _is_attacking:
		_current_state = State.ATTACK
	elif not is_on_floor():
		if velocity.y < 0.0:
			_current_state = State.JUMP
		else:
			_current_state = State.FALL
	elif velocity.x != 0.0:
		_current_state = State.RUN
	else:
		_current_state = State.IDLE

func _on_attack_finished() -> void:
	_is_attacking = false
