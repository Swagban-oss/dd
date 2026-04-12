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
