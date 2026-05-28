extends Area2D

#warp_zone represents which room youre warping to.
@export var warp_zone : int
#warp_number represents which warp in the warpzone youre going to.
@export var warp_number : int
#which number warp this is
@export var self_number : int
var can_warp := false


func _ready() -> void:
	if root_room != null:
		root_room.connect("load_check", load_check)
		load_room.connect(root_room.load_pass)
	else:
		print("root room for door" + str(self_number) + ("isnt set!"))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if can_warp:
		print("room loaded")
		load_room.emit(warp_zone, warp_number)
		can_warp = false




func _on_body_entered(body: Node2D) -> void:
	print("HELOOO?")
	if not disabled:
		if body.is_in_group("player"):
			
			can_warp = true

func _on_body_exited(body: Node2D) -> void:
	if not disabled:
		if body.is_in_group("player"):
			can_warp = false


signal load_room(id, warp_number)
var disabled = false
@export var root_room : Node2D

func load_check(id, _warp_num):
	if id == root_room.self_id:
		enable()
	else:
		disable()

func enable():
	print("ENABLED")
	show()
	set_process(true)
	set_physics_process(true)
	disabled = false
	
func disable():
	print("DISABLED")
	hide()
	set_process(false)
	set_physics_process(false)
	disabled = true
