class_name HealthPotion
extends Collectible

## Hp that the player gets back.
@export var restored_health_points: int = 1


func _can_be_collected_by(player: Player) -> bool:
	return player.can_restore_health_points()
