class_name Collectible
extends Area2D

## Emitted when the player collects this object.
signal collected(collectible: Collectible)


func _ready() -> void:
	body_entered.connect(_on_body_entered)


# By default, the player can always collect the object, added for the child helath_potion to override
func _can_be_collected_by(_player: Player) -> bool:
	return true


func _on_body_entered(body: Node2D) -> void:
	if body is Player and _can_be_collected_by(body as Player):
		collected.emit(self)
		queue_free()
