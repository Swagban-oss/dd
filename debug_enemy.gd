extends CharacterBody2D

const THROW_SPEED = 1000.0
const SPEED = 100.0
const JUMP_VELOCITY = -400.0
#base health
const HP_BASE = 1

@export var starting_position = Vector2.ZERO
@export var direction: int
var held := false
#functional health
var hp = HP_BASE
var dead := false
var thrown : bool
var throw_strength


func _ready() -> void:
	
	for playerNode in get_tree().get_nodes_in_group("player"):
		#playerNode.connect("grab_enemy", being_held)
		playerNode.connect("grab_position", grab_pos)
		playerNode.connect("throw", get_thrown)
	root_room.connect("load_check", load_check)
func _physics_process(delta: float) -> void:
	if not DISABLED:
		if thrown:
			
			velocity.x = THROW_SPEED * direction
			velocity += get_gravity() * delta
			move_and_slide()
			$CollisionShape2D.disabled = true
			$hurtbox/CollisionShape2D.disabled = true
			$throwbox/CollisionShape2D.disabled = false
		else:
			$throwbox/CollisionShape2D.disabled = true
			if not held:
				if not dead:
					
					if not is_on_floor():
						velocity += get_gravity() * delta
					
					
					
					if is_on_wall():
						direction = direction * -1
					
					
					
					if is_on_floor():
						if direction:
							velocity.x = direction * SPEED
						else:
							velocity.x = move_toward(velocity.x, 0, SPEED)
						
					
					if hp <= 0:
						$CollisionShape2D.disabled = true
						$hurtbox/CollisionShape2D.disabled = true
						
						velocity.y = -400
						velocity.x = 100
						dead = true
				else:
					
					velocity += get_gravity() * delta
				move_and_slide()
			else:
				pass
	else:
		velocity = Vector2.ZERO
		position = starting_position

func _on_hurtbox_area_entered(area: Area2D) -> void:
	if not DISABLED:
		if area.is_in_group("enemy_killers"):
			hp -= 1
			velocity.x = 100
		elif area.is_in_group("enemy_grabbers"):
			held = true
			print("AAAAAAAAAAAAA PUT ME DOWN FUCKER")


func grab_pos(x, y):
	if not DISABLED:
		if held and not dead:
			position.x = x
			position.y = y

func get_thrown(dir):
	if not DISABLED:
		if held:
			
			thrown = true
			held = false
			hp = 0
			direction = dir
			velocity.y = -400




## ROOM LOADING STUFF

signal load_room(id)
var DISABLED = false
@export var root_room : Node2D

func load_check(id, _warp_num):
	if id == root_room.self_id:
		enable()
	else:
		disable()

func enable():
	position = starting_position
	show()
	set_process(true)
	set_physics_process(true)
	DISABLED = false
	
func disable():
	
	hide()
	set_process(false)
	set_physics_process(false)
	DISABLED = true
