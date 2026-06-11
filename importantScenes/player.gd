extends CharacterBody2D




#speed used for the physics process. basically just the walking speed
const SPEED = 300.0
#how fast a dash move goes.
const DASH_SPEED = 700.0
#jump strength. idk why up is negative in godot, but just go with it.
const JUMP_VELOCITY = -1100.0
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

const BOOST_GRACE_LENGTH = 35

var wall_bounce_time = 0
var wall_bounce_grace = 0
var wall_bounced = 0
#reverses the direction the player is going in when wall bouncing
var starting_coords : Vector2
#the run value. is added to the base speed value, and is increased when holding the run button
var run: float
var run_increase = 0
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
var jump_higher = 0
var jumps = 0
var cutscene = 0

var iframes = 0.0

#determines the player state for stuff like animations
var player_state = "idle"


func _ready() -> void:
	root_room.connect("load_check", load_check)
	
func _process(delta: float) -> void:
	velocity += get_gravity() * delta
	move_and_slide()
	if cutscene == 0:
		if is_on_floor():
			can_boost = true
			run = 600.0
			
			set_physics_process(true)
			set_process(false)



func _physics_process(delta: float) -> void:
	set_process(false)
	
	print(player_state)
	if not DISABLED:
		
		if player_state == "set_bouncing":
			set_bouncing_movement(delta)
			
		else:
			normal_input(delta)
		
		
		move_and_slide()
		
		wall_bounce_grace -= 1
		camera_set()
		
	else:
		position = starting_coords
		velocity = Vector2.ZERO



func normal_input(del):
		$Label.text = str(velocity.x + run)
		$Label2.text = str(velocity.y)
		if not is_on_floor():
			boost_grace -= 1
			floor_time = 0
			air_time += 1

			#if youre pressing the jump button and youre not double jumping, youre jumping higher

			if Input.is_action_pressed("ui_up") and jumps < 2:
				jump_higher += 1
				if jump_higher < 10:
					velocity.y = JUMP_VELOCITY
				else:
					velocity += get_gravity() * del
			#otherwise, just double jump
			else:
				velocity += get_gravity() * del
				jump_higher = 0
		else:
			air_time = 0
			floor_time += 1
			wall_bounced = 0
			wall_bounce_grace = 0
			wall_bounce_time = 0
			jumps = 0


#says when the player can boost, so if theyre in the air enough they can, and if theyre on the floor
#for too long they cant anymore.
		if air_time > 40:
			can_boost = true
		if floor_time > 15:
			can_boost = false




		# Handle jump.
		if Input.is_action_just_pressed("ui_up"):
			if is_on_floor():
				player_state = "jump"
				velocity.y = JUMP_VELOCITY
			jumps += 1





		#handle wall bounce
		if Input.is_action_pressed("primary"):
			wall_bounce_grace = 15
		#also handle wall bounce
		if is_on_wall():
			if is_on_floor():
				run = 0
			else:
				if wall_bounce_grace > 0:
					
					wall_bounced = last_direction * -1
					if wall_bounce_time == 0:
						wall_bounce_time = 15
						velocity.y = JUMP_VELOCITY







		direction = Input.get_axis("ui_left", "ui_right")
		if wall_bounced != 0 and wall_bounce_time > 0:
			wall_bounce_movement()
		else:
			normal_movement()

		if velocity.x == 0:
			run = 0
		if iframes > 0:
			iframes -= del
		if not Input.is_anything_pressed() and run <= 0 and velocity == Vector2.ZERO:
			player_state = "idle"
		else:
			pass

func normal_movement():
		if not direction == 0:
			last_direction = direction
			if Input.is_action_just_pressed("run"):
				if run == 0:
					run_increase = 100
				else: 
					if run_increase < 500:
						run_increase += 5
				if is_on_floor():
					if (run + run_increase) > RUN_CAP:
						run = RUN_CAP
					else:
						if can_boost:
							#run += 600.0
							run = lerp(run, run + (900 - (run * 0.5)), 1)
							velocity.x = direction * (SPEED + run)
							boost_grace = 0
						else:
							run += run_increase
				else:
					if air_time > 50:
						boost_grace = BOOST_GRACE_LENGTH
			
			if boost_grace > 0 and is_on_floor():
				boost_grace = 0
				run = lerp(run, run + (900 - (run * 0.5)), 1)
				floor_time = 51
				velocity.x = direction * (SPEED + run)
		
		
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
					velocity.x = move_toward(velocity.x, direction * (SPEED + run), 10)
				else:
					velocity.x = move_toward(velocity.x, 0, (SPEED + run))
			#but if run is greater than 0
			else:
				#then youre running.
				player_state = "run"
				velocity.x = move_toward(velocity.x, direction * (SPEED + run), (run / 3) / (run / 200))
				
		#if youre in the air...
		else:
			##and youre running...
			#if run > 0:
				#
				##then you cant turn in the air freely. you instead speed down in the direction youre holding
				##if the absolute value of velocity x plus SPEED and run TIMES the direction youre holding is within the value of speed + run...
				#if abs(velocity.x + (direction * (SPEED + run))) < (SPEED + run):
					##then add speed + run divided by 30 to velocity x
					#velocity.x += direction * (SPEED + run) / 30
			#else:
				##otherwise, you can turn in the air freely.
				#if direction:
					#velocity.x = direction * (SPEED + run)
				#else:
					#velocity.x = move_toward(velocity.x, 0, (SPEED + run))
			velocity.x = move_toward(velocity.x, direction * (SPEED + run), 40)

func wall_bounce_movement():
	
	if wall_bounce_time > 0:
		velocity.x = wall_bounced * (SPEED + run)
		wall_bounce_grace = 0
	else:
		wall_bounced = 0
	wall_bounce_time -= 1

func camera_set():
	$Camera2D.zoom.x = lerp($Camera2D.zoom.x, 1.1 - (run/3000), 0.1)
	$Camera2D.zoom.y = lerp($Camera2D.zoom.y, 1.1 - (run/3000), 0.1)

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


func play_cutscene(cutscene):
	set_process(false)
	set_physics_process(false)
	if cutscene == 0:
		set_process(false)
		await get_tree().create_timer(3).timeout
		set_process(true)
		velocity.y = -800
		velocity.x = 1000.0
	


func bug_bounce(x, y) -> void:
	print("bounce")
	run += x
	velocity.y = y

func set_bouncing_movement(del):
	velocity += get_gravity() * del
	move_and_slide()
	$Camera2D.zoom.x = lerp($Camera2D.zoom.x, 0.3, 0.1)
	$Camera2D.zoom.y = lerp($Camera2D.zoom.y, 0.3, 0.1)
	if is_on_floor():
		run = velocity.x - SPEED
		player_state = "i can just name this whatever. suck my dick and balls im working for nasa"

func set_speed_bounce(x, y, z):
	player_state = "set_bouncing"
	run = 0
	velocity.x = x * z
	velocity.y = y









## ROOM LOADING STUFF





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
	velocity.y = -100
	
func disable():
	$Camera2D.enabled = false
	velocity.y = 0
	set_process(false)
	set_physics_process(false)
	DISABLED = true
	#position = starting_coords
	print("disabled")
