extends Node2D

@export var root_level : Node2D
@export var self_id : int
@export var warp_position_list : Array[Vector2]
var warp_destination
var cutscenes : Array
var DISABLED = false
signal load_check(room_id, _warp_num)
signal pass_load_info(id, warp_num)
signal cutscene(cutscene_id)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if root_level != null:
		pass_load_info.connect(root_level.room_load_check)
		#root_level.connect("load_check", room_check)
		root_level.connect("load_check", room_check)
		cutscenes.append(0)
		cutscenes.append(0)



#load pass passes the id up to the root level node so it can be sent back down to all rooms
func load_pass(id, warp_num):
	pass_load_info.emit(id, warp_num)

func room_check(id, warp_num):
	warp_destination = warp_position_list[warp_num]
	if id == self_id:
		DISABLED = false
		$TileMapLayer.enabled = true
		show()
		load_check.emit(id, warp_destination)
		if self_id == 0:
			cutscenes[0] = 1
			cutscene.emit(0)
			print("sent")
	else:
		DISABLED = true
		$TileMapLayer.enabled = false
		hide()
		load_check.emit(id, warp_destination)
