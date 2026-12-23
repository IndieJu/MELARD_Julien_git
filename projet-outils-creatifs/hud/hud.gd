class_name Hud
extends CanvasLayer

@onready var _hearts: Node2D = %Hearts
@onready var _diamond_count_label: Label = %DiamondCountLabel



## Shows one heart for each hp
func update_health_points(current_health_points: int) -> void:
	for heart_index: int in _hearts.get_child_count():
		var heart: AnimatedSprite2D = _hearts.get_child(heart_index)
		heart.visible = heart_index < current_health_points


## Shows the number of collected diamonds
func update_diamond_count(diamond_count: int) -> void:
	_diamond_count_label.text = str(diamond_count)
