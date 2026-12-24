class_name PlayerSound
extends Node

@export var footstep_sounds: Array[AudioStream] = []
## Lower pitch of the footsteps.
@export var minimum_footstep_pitch: float = 0.95
## Highest pitch of the footsteps
@export var maximum_footstep_pitch: float = 1.05

@onready var _attack_sound: AudioStreamPlayer = $AttackSound
@onready var _jump_sound: AudioStreamPlayer = $JumpSound
@onready var _hurt_sound: AudioStreamPlayer = $HurtSound
@onready var _death_sound: AudioStreamPlayer = $DeathSound
@onready var _footstep_sound: AudioStreamPlayer = $FootstepSound


func play_jump_sound() -> void:
	_jump_sound.play()


func play_hurt_sound() -> void:
	_hurt_sound.play()


func play_death_sound() -> void:
	_death_sound.play()

func play_attack_sound() -> void:
	_attack_sound.play()

func play_random_footstep_sound() -> void:
	_footstep_sound.stream = footstep_sounds.pick_random()
	_footstep_sound.pitch_scale = randf_range(minimum_footstep_pitch, maximum_footstep_pitch)
	_footstep_sound.play()
