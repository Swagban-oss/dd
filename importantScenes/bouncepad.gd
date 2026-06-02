extends Area2D


@export var velocity_x : float
@export var velocity_y : float

signal bounce_player(x, y)

func _on_area_entered(area: Area2D) -> void:
	
	bounce_player.emit(velocity_x, velocity_y)
