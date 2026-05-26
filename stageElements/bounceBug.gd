extends CharacterBody2D


const SPEED = 500.0
const JUMP_VELOCITY = -400.0

signal bug_bounce_player()

var starting_pos
var rng = RandomNumberGenerator.new()
var time = 0
var old_direction
var direction

func _ready() -> void:
	starting_pos = position.x

func _physics_process(delta: float) -> void:
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	old_direction = direction
	if time < 1:
		direction = rng.randi_range(1, 0)
		
		if direction == 0:
			direction = -1
		
		if direction != old_direction:
			time = randi_range(100, 30)
		
		if abs(starting_pos) - abs(position.x) > 500:
			direction *= -1
			time = randi_range(100, 30)

	if direction < 0:
		$Sprite2D.flip_h = true
	else:
		$Sprite2D.flip_h = false
	
	velocity.x = (direction * SPEED) * rng.randi_range(1, 7)
	
	time -= 1
	move_and_slide()
	


func _on_area_2d_area_entered(area: Area2D) -> void:
	bug_bounce_player.emit()
