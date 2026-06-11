extends Area2D

var bounce_timer = 0
signal bounce_player(x,y,z)

@export var x_speed : int
@export var y_speed : int
@export var z_direction : int
@export var auto : bool

func _process(delta: float) -> void:
	
	if auto:
		$CollisionShape2D.disabled = true
		$StaticBody2D/CollisionShape2D.disabled = false
	else:
		if bounce_timer < 0:
			$CollisionShape2D.disabled = true
			$StaticBody2D/CollisionShape2D.disabled = false
		
		if Input.is_action_just_pressed("ui_up"):
			$CollisionShape2D.disabled = false
			$StaticBody2D/CollisionShape2D.disabled = true
			bounce_timer = 15
		
		bounce_timer -= 1
		


func _on_area_entered(area: Area2D) -> void:
	bounce_player.emit(x_speed, y_speed, z_direction)
