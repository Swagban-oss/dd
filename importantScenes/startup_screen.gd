extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$watermark/AnimationPlayer.play_backwards("fadein")
	
	await get_tree().create_timer(3.0).timeout
	
	$watermark/AnimationPlayer.play("fadein")
	
	await get_tree().create_timer(3.0).timeout
	
	$Sprite2D/AnimationPlayer.play_backwards("fadein")
	$Sprite2D.show()
	
	await get_tree().create_timer(3.0).timeout
	
	$Sprite2D/AnimationPlayer.play("fadein")
	
	await get_tree().create_timer(2.0).timeout
	
	get_tree().change_scene_to_file("res://importantScenes/main_menu.tscn")
