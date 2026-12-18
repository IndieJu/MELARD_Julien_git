class_name Hud
extends CanvasLayer

@onready var _health_points_label: Label = $MarginContainer/HealthPointsLabel
@onready var _coin_count_label: Label = $MarginContainer/CoinCountLabel


## Shows the health points of the player.
func update_health_points(current_health_points: int, maximum_health_points: int) -> void:
	_health_points_label.text = "Health: %d / %d" % [current_health_points, maximum_health_points]


## Shows the number of collected coins.
func update_coin_count(coin_count: int) -> void:
	_coin_count_label.text = "Coins: %d" % coin_count
