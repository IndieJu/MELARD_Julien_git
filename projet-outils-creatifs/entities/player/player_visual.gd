class_name PlayerVisual
extends Node2D

signal foot_touched_ground
signal attack_finished
signal attack_swinged

## Manual chek of the animation needed to see in which frame the foot touch the ground
const FOOTSTEP_FRAMES: Array[int] = [0, 4]

## Frame whith the white slash.
const SWORD_SWING_FRAME: int = 3

@export var jump_transition_speed: float = 125.0

@onready var _animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _double_jump_effect: AnimatedSprite2D = $DoubleJumpEffect


func _ready() -> void:
	_animated_sprite.frame_changed.connect(_on_sprite_frame_changed)
	_animated_sprite.animation_finished.connect(_on_sprite_animation_finished)


func play_double_jump_effect() -> void:
	# The effect stays where the jump starts, so we move it only once.
	_double_jump_effect.global_position = global_position
	_double_jump_effect.show()
	_double_jump_effect.play()
	await _double_jump_effect.animation_finished
	_double_jump_effect.hide()


func update_sprite_direction(velocity: Vector2) -> void:
	if velocity.x != 0.0:
		_animated_sprite.flip_h = velocity.x < 0.0


func update_animation(current_state: Player.State, velocity: Vector2) -> void:
	var animation_name: StringName = _get_animation_name(current_state, velocity)
	if _animated_sprite.animation != animation_name:
		_animated_sprite.play(animation_name)


func _get_animation_name(current_state: Player.State, velocity: Vector2) -> StringName:
	match current_state:
		Player.State.RUN:
			return &"run"
		Player.State.JUMP:
			if velocity.y < -jump_transition_speed:
				return &"jump_start"
			return &"jump_transition"
		Player.State.FALL:
			return &"fall"
		Player.State.ATTACK:
			return &"attack"
		Player.State.DEAD:
			return &"dead"
		_:
			return &"idle"


func _on_sprite_frame_changed() -> void:
	if _animated_sprite.animation == &"run" and _animated_sprite.frame in FOOTSTEP_FRAMES:
		foot_touched_ground.emit()
	elif _animated_sprite.animation == &"attack" and _animated_sprite.frame == SWORD_SWING_FRAME:
		attack_swinged.emit()
		
func _on_sprite_animation_finished() -> void:
	if _animated_sprite.animation == &"attack":
		attack_finished.emit()
