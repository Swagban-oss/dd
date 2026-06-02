extends Area2D

signal megabounce(x, y)



func _on_area_2d_area_entered(area: Area2D) -> void:
	megabounce.emit(0, -6000)
