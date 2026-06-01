extends CharacterBody2D


const SPEED = 500.0
const JUMP_VELOCITY = -400.0

signal bug_bounce_player(x, y)

var starting_pos
var rng = RandomNumberGenerator.new()
var time = 0
var old_direction
var direction

func _ready() -> void:
	starting_pos = position.x
	root_room = get_parent().get_parent()

func _physics_process(delta: float) -> void:
	
	if root_room.DISABLED:
		DISABLED = true
	else:
		DISABLED = false
	
	if not DISABLED:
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
	bug_bounce_player.emit(100, -1200.0)





## ROOM LOADING STUFF





var DISABLED = false
@export var root_room : Node2D


func enable():
	show()
	set_process(true)
	set_physics_process(true)
	DISABLED = false
	
	velocity = Vector2.ZERO
	
func disable():
	velocity.y = 0
	set_process(false)
	set_physics_process(false)
	DISABLED = true
	position = starting_pos
	print("disabled")
