extends Node2D

@onready var _player: Player = $Player
@onready var _fall_zone: Area2D = $FallZone


func _ready() -> void:
	_fall_zone.body_entered.connect(_on_fall_zone_body_entered)

func _on_fall_zone_body_entered(body: Node2D) -> void:
	if body == _player:
		_player.return_to_start_position()
