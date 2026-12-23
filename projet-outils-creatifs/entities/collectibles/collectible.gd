class_name Collectible
extends Area2D

## Emitted when the player collects this object.
signal collected(collectible: Collectible)

@onready var _collected_sound: AudioStreamPlayer = $CollectedSound

func _ready() -> void:
	body_entered.connect(_on_body_entered)


# By default, the player can always collect the object, added for the child helath_potion to override
func _can_be_collected_by(_player: Player) -> bool:
	return true


func _on_body_entered(body: Node2D) -> void:
	if body is Player and _can_be_collected_by(body as Player):
		collected.emit(self)
		hide()
		
		set_deferred("monitoring", false)
		_collected_sound.play()
		
		await _collected_sound.finished
		queue_free()
