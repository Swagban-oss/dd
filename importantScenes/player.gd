extends CharacterBody2D


#speed used for the physics process. basically just the walking speed
const SPEED = 300.0
#how fast a dash move goes.
const DASH_SPEED = 700.0
#jump strength. idk why up is negative in godot, but just go with it.
const JUMP_VELOCITY = -900.0
#maximum run speed
const RUN_CAP = 2000.0
#for how long a dash occurs. here i guess its supposed to be 0.1 seconds but times arent really accurate, its longer than that.
const DASH_TIME = 0.1
#the cooldown before you can do another dash
const DASH_COOLDOWN = 0.1
#how long invincibility frames last
const I_FRAME_LENGTH = 1.0
#cooldown before you can do another attack
const ATTACK_COOLDOWN = 0.1

const BOOST_GRACE_LENGTH = 50

var wall_bounce_time = 0
var wall_bounced = 0
#reverses the direction the player is going in when wall bouncing
var starting_coords : Vector2
#the run value. is added to the base speed value, and is increased when holding the run button
var run: float
#the last recorded non-zero direction the player went
var last_direction = 1
#used to count the amount of time the player is on the floor and air respectively. utilized in timing boosts
var floor_time : int
var air_time : int
#gives a little grace period where a player can be slightly above the ground and still boost. cuz the boosting sucks otherwise
var boost_grace : int
#determines if the player can boost
var can_boost := false
var direction

var iframes = 0.0

#determines the player state for stuff like animations
var player_state = "idle"

func _ready() -> void:
	root_room.connect("load_check", load_check)
	

func _physics_process(delta: float) -> void:
	if not DISABLED:
		$Label.text = str(velocity.x)
		$Label2.text = str(run)
		if not is_on_floor():
			boost_grace -= 1
			floor_time = 0
			air_time += 1
			velocity += get_gravity() * delta
		else:
			air_time = 0
			floor_time += 1
		
		if air_time > 50:
			can_boost = true
		if floor_time > 15:
			can_boost = false
		# Handle jump.
		if Input.is_action_just_pressed("ui_up") and is_on_floor():
			player_state = "jump"
			velocity.y = JUMP_VELOCITY
		
		
		
		if is_on_wall():
			if is_on_floor():
				run = 0
			else:
				if run > 900:
					wall_bounced = last_direction * -1
				else:
					if Input.is_action_just_pressed("ui_up"):
						wall_bounced = last_direction * -1
		
		direction = Input.get_axis("ui_left", "ui_right")
		
		if is_on_floor():
			wall_bounced = 0
			wall_bounce_time = 0
		
		if wall_bounced != 0:
			if wall_bounce_time == 0:
				wall_bounce_time = 10
			
			wall_bounce_movement()
		else:
			normal_movement()
		print("last dir" + str(last_direction))
		print("bounce" + str(wall_bounced))
		if velocity.x == 0:
			run = 0
		if iframes > 0:
			iframes -= delta
		if not Input.is_anything_pressed() and run <= 0 and velocity == Vector2.ZERO:
			player_state = "idle"
		else:
			pass
		move_and_slide()

		
	else:
		position = starting_coords
		velocity = Vector2.ZERO

func is_near_wall():
	return $RayCast2D.is_colliding()
## ROOM LOADING STUFF

func normal_movement():
		if not direction == 0:
			if is_on_floor():
				last_direction = direction
			if Input.is_action_just_pressed("run"):
				
				if is_on_floor():
					if run > RUN_CAP:
						pass
						
					else:
						if can_boost:
							run += 600.0 
							velocity.x = direction * (SPEED + run)
							boost_grace = 0
						run += 100.0
						print("BOOOOST!!!!!!!!!!!!!!!!!!!!!!!")
				else:
					if air_time > 50:
						boost_grace = BOOST_GRACE_LENGTH
			
			if boost_grace > 0 and is_on_floor():
				boost_grace = 0
				run += 600.0
				floor_time = 51
				velocity.x = direction * (SPEED + run)
				print("BOOST!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
		
		
		if run > 0:
			run -= (0.5 * (run/100))
		
		#if youre on the floor...
		if is_on_floor():
			wall_bounced = 0
			#and youre not running...
			if run <= 0:
				#but you ARE moving...
				if abs(direction):
					#then youre walking.
					player_state = "walk"
					#velocity.x = direction * (SPEED + run)
					velocity.x = move_toward(velocity.x, direction * (SPEED + run), 10 )
				else:
					velocity.x = move_toward(velocity.x, 0, (SPEED + run))
			#but if run is greater than 0
			else:
				#then youre running.
				player_state = "run"
				velocity.x = move_toward(velocity.x, direction * (SPEED + run), (run / 3) / (run / 50))
				
		#if youre in the air...
		else:
			#and youre running...
			if run > 0:
				
				#then you cant turn in the air freely. you instead speed down in the direction youre holding
				#if the absolute value of velocity x plus SPEED and run TIMES the direction youre holding is within the value of speed + run...
				if abs(velocity.x + (direction * (SPEED + run))) < (SPEED + run):
					#then add speed + run divided by 30 to velocity x
					velocity.x += direction * (SPEED + run) / 30
			else:
				#otherwise, you can turn in the air freely.
				if direction:
					velocity.x = direction * (SPEED + run)
				else:
					velocity.x = move_toward(velocity.x, 0, (SPEED + run))
func wall_bounce_movement():
	print(wall_bounce_time)
	velocity.x = wall_bounced * (SPEED + run)
	wall_bounce_time -= 1

func animation():
		#i would say this is bad coding practice, but short of using an animation tree this is the best i could do.
		if player_state == "idle":
			if not $AnimatedSprite2D.is_playing():
				$AnimatedSprite2D.play("idle")
		elif player_state == "walk":
			if not $AnimatedSprite2D.is_playing():
				$AnimatedSprite2D.play("walk")
		elif player_state == "run":
			pass
		elif player_state == "jump":
			pass
		elif player_state == "punch":
			pass
		elif player_state == "swing_enemy":
			pass
		elif player_state == "grabbing":
			pass
		elif player_state == "throw":
			pass
		elif player_state == "dashing":
			pass
		elif player_state == "airdashing":
			pass
		elif player_state == "holding":
			pass
			
		
		























var DISABLED = false
@export var root_room : Node2D

func load_check(id, warp_num):
	if id == root_room.self_id:
		starting_coords = warp_num
		enable()
	else:
		disable()

func enable():
	$Camera2D.enabled = true
	position = starting_coords
	print("enabled")
	show()
	set_process(true)
	set_physics_process(true)
	DISABLED = false
	
	
	
	run = 0
	velocity = Vector2.ZERO
	
func disable():
	$Camera2D.enabled = false
	velocity.y = 0
	set_process(false)
	set_physics_process(false)
	DISABLED = true
	#position = starting_coords
	print("disabled")
