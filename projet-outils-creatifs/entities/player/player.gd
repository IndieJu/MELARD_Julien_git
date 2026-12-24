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
	DEAD,
}

## Manual chek of the animation needed to see in which frame the foot touch the ground
const FOOTSTEP_FRAMES: Array[int] = [0, 4]

## Speed of the player on the horizontal axis, in pixels per second.
@export var horizontal_movement_speed: float = 150.0
## Speed of the player at the start of a jump, in pixels per second.
@export var jump_speed: float = 250.0
@export var jump_transition_speed: float = 125.0

## Health point at the start of the level.
@export var maximum_health_points: int = 3
@export var footstep_sounds: Array[AudioStream] = []

var _current_state: State = State.IDLE
var _can_double_jump: bool = false

@onready var _animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _double_jump_effect: AnimatedSprite2D = $DoubleJumpEffect

@onready var _current_health_points: int = maximum_health_points

@onready var _start_position: Vector2 = position

@onready var _jump_sound: AudioStreamPlayer = $JumpSound
@onready var _hurt_sound: AudioStreamPlayer = $HurtSound
@onready var _death_sound: AudioStreamPlayer = $DeathSound

@onready var _footstep_sound: AudioStreamPlayer = $FootstepSound
## Lower pitch of the footsteps.
@export var minimum_footstep_pitch: float = 0.95
## Highest pitch of the footsteps
@export var maximum_footstep_pitch: float = 1.05

func _ready() -> void:
	_animated_sprite.frame_changed.connect(_on_sprite_frame_changed)
	
	# The main scene connects this signal after the player is ready so I wait before we send the first value.
	health_points_changed.emit.call_deferred(_current_health_points)
	

	
func _physics_process(delta: float) -> void:
	_apply_gravity_to_velocity(delta) # Should still fall even if dead
	if _is_alive():
		_start_jump_if_possible()
		_update_horizontal_velocity()
	
	move_and_slide()
	_update_current_state()
	_update_sprite_direction()
	_update_animation()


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
		_death_sound.play()
		died.emit()
	else:
		_hurt_sound.play()

## Gives hp back to the player.
func restore_health_points(restored_health_points: int) -> void:
	if not _is_alive():
		return
	assert(restored_health_points > 0, "Restored health points must be positive.")  # Not used in released game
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
		_play_double_jump_effect()


func _start_jump() -> void:
	velocity.y = -jump_speed
	_jump_sound.play()
	
	
func _play_double_jump_effect() -> void:
	# The effect stays where the jump starts, so we move it only once.
	_double_jump_effect.global_position = global_position
	_double_jump_effect.show()
	_double_jump_effect.play()
	await _double_jump_effect.animation_finished
	_double_jump_effect.hide()


func _update_horizontal_velocity() -> void:
	var horizontal_direction: float = signf(Input.get_axis("move_left", "move_right"))
	velocity.x = horizontal_direction * horizontal_movement_speed


func _is_alive() -> bool:
	return _current_health_points > 0

func _update_current_state() -> void:
	if not _is_alive():
		_current_state = State.DEAD
	elif not is_on_floor():
		if velocity.y < 0.0:
			_current_state = State.JUMP
		else:
			_current_state = State.FALL
	elif velocity.x != 0.0:
		_current_state = State.RUN
	else:
		_current_state = State.IDLE
		
func _update_sprite_direction() -> void:
	if velocity.x != 0.0:
		_animated_sprite.flip_h = velocity.x < 0.0


func _update_animation() -> void:
	var animation_name: StringName = _get_animation_name()
	if _animated_sprite.animation != animation_name:
		_animated_sprite.play(animation_name)


func _get_animation_name() -> StringName:
	match _current_state:
		State.RUN:
			return &"run"
		State.JUMP:
			if velocity.y < -jump_transition_speed:
				return &"jump_start"
			return &"jump_transition"
		State.FALL:
			return &"fall"
		State.DEAD:
			return &"dead"
		_:
			return &"idle"


func _play_random_footstep_sound() -> void:
	_footstep_sound.stream = footstep_sounds.pick_random()
	_footstep_sound.pitch_scale = randf_range(minimum_footstep_pitch, maximum_footstep_pitch)
	_footstep_sound.play()
	

func _on_sprite_frame_changed() -> void:
	if _animated_sprite.animation == &"run" and _animated_sprite.frame in FOOTSTEP_FRAMES:
		_play_random_footstep_sound()
