extends Node2D

## Health points that the player loses after a fall.
@export var health_points_lost_after_fall: int = 1

var _collected_coin_count: int = 0


@onready var _hud: Hud = $Hud
@onready var _player: Player = $Player
@onready var _fall_zone: Area2D = $FallZone
@onready var _collectibles: Node2D = $CollectiblesInLevel


func _ready() -> void:
	_player.died.connect(_on_player_died)
	_player.health_points_changed.connect(_hud.update_health_points)
	_fall_zone.body_entered.connect(_on_fall_zone_body_entered)
	for collectible: Collectible in _collectibles.get_children():
		collectible.collected.connect(_on_collectible_collected)
	
	_hud.update_coin_count(_collected_coin_count)
	# The hud update for the health points is managed in the player script

func _on_player_died() -> void:
	print("You died. *dark souls sound*")


func _on_fall_zone_body_entered(body: Node2D) -> void:
	if body == _player:
		_player.return_to_start_position()
		_player.lose_health_points(health_points_lost_after_fall)


func _on_collectible_collected(collectible: Collectible) -> void:
	if collectible is Coin:
		_collected_coin_count += 1
		_hud.update_coin_count(_collected_coin_count)
	elif collectible is HealthPotion:
		var health_potion: HealthPotion = collectible as HealthPotion
		_player.restore_health_points(health_potion.restored_health_points)
