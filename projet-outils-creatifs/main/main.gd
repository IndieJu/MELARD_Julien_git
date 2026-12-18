extends Node2D

var _collected_coin_count: int = 0
var _collected_health_potion_count: int = 0

@onready var _player: Player = $Player
@onready var _fall_zone: Area2D = $FallZone
@onready var _collectibles: Node2D = $CollectiblesInLevel


func _ready() -> void:
	_fall_zone.body_entered.connect(_on_fall_zone_body_entered)
	for collectible: Collectible in _collectibles.get_children():
		collectible.collected.connect(_on_collectible_collected)


func _on_fall_zone_body_entered(body: Node2D) -> void:
	if body == _player:
		_player.return_to_start_position()


func _on_collectible_collected(collectible: Collectible) -> void:
	if collectible is Coin:
		_collected_coin_count += 1
		print("Collected coins: ", _collected_coin_count)
	elif collectible is HealthPotion:
		_collected_health_potion_count += 1
		print("Collected health potions: ", _collected_health_potion_count)
