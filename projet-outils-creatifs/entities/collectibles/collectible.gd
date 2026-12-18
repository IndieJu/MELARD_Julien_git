class_name Collectible
extends Area2D

## Emitted when the player touches the collectible
signal collected(collectible: Collectible)


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		collected.emit(self)
		queue_free()
