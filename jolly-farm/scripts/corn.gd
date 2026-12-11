extends Node3D

var watered=false
@onready var corn_small_single: Node3D = $Dirt/CornSmall_single
@onready var corn_middle_single: Node3D = $Dirt/CornMiddle_single
@onready var corn_big_single: Node3D = $Dirt/CornBig_single
@onready var stages=[corn_small_single,corn_middle_single,corn_big_single]
@onready var stage=-1

var touching=false
var farmer=null
func _ready() -> void:
	Global.new_day.connect(func():watered=false)

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is player:
		touching=true
		farmer=body

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body is player:
		touching=false
func _input(event: InputEvent) -> void:
	if touching and farmer.has_water and not watered and stage<2:
		#watered=true
		#farmer.has_water=false
		grow()
	elif touching and stage==2 and Global.player_holding=='sickle':
		Global.corns+=1
		for i in stages:
			i.visible=false
		stage=-1
		Global.harvest.emit()
		
func grow():
	stage+=1
	if stage==2:
		Global.grown_plants+=1
	if Global.grown_plants>24:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_tree().change_scene_to_file("res://scenes/victory.tscn")
	for i in stages:
		i.visible=false
	stages[stage].visible=true
	
	
