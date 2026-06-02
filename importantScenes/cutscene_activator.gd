extends Area2D

@export var cutscene : int
@export var root_room : Node2D
#if type 0 then insta deletes after sending a cutscene. if type 1 then can replay a cutscene
@export var type : int

var cutscenes : Array
var disable_ = 0

signal start_cutscene(cutscene_id)


func _ready() -> void:
	$Label.text = str(cutscene)
	cutscenes.append(0)
	cutscenes.append(0)



func _on_area_entered(area: Area2D) -> void:
	if disable_ == 0:
		start_cutscene.emit(cutscene)
		if type == 0:
			queue_free()
		else:
			disable_ = 1


func _on_area_exited(area: Area2D) -> void:
	disable_ = 0
