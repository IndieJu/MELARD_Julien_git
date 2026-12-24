class_name Collectible
extends Area2D

## Emitted when the player collects this object.
signal collected(collectible: Collectible)

const PITCH_ADDED_PER_PICKUP: float = 0.1
const STREAK_DURATION_IN_MILLISECONDS: int = 1000

# Static var are depend to the class, not the instance
static var _pickup_streak: int = 0
static var _last_pickup_time: int = 0

@onready var _collected_sound: AudioStreamPlayer = $CollectedSound

func _ready() -> void:
	body_entered.connect(_on_body_entered)


# By default, the player can always collect the object, added for the child helath_potion to override
func _can_be_collected_by(_player: Player) -> bool:
	return true

func _update_pickup_streak() -> void:
	var current_time: int = Time.get_ticks_msec()
	if current_time - _last_pickup_time < STREAK_DURATION_IN_MILLISECONDS:
		_pickup_streak += 1
	else:
		_pickup_streak = 0
	_last_pickup_time = current_time
	
func _play_collected_sound() -> void:
	_collected_sound.pitch_scale = 1.0 + (_pickup_streak * PITCH_ADDED_PER_PICKUP)
	_collected_sound.play()

func _on_body_entered(body: Node2D) -> void:
	if body is Player and _can_be_collected_by(body as Player):
		collected.emit(self)
		hide()
		
		set_deferred("monitoring", false)
		
		_update_pickup_streak()
		_play_collected_sound()
		
		await _collected_sound.finished
		queue_free()
