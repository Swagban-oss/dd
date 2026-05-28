extends Node2D

signal load_check(room_id, warp_num)
@export var first_room : Node2D
@export var entrance : int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_check.emit(first_room.self_id, entrance)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func room_load_check(id, warp_num):
	load_check.emit(id, warp_num)


func debug_teleport() -> void:
	#debug manual room warp, cuz i dont wanna take that many trips.
	var a = int($Debug/LineEdit.text)
	var b = int($Debug/LineEdit2.text)
	
	if a == null or b == null:
		print("one or both values null")
	else:
		load_check.emit(a, b)
