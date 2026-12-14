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
	if touching and farmer.water_left>0 and not watered and stage<2:
		#watered=true
		farmer.water_left-=1
		grow()
	elif touching and stage==2 and Global.player_holding=='sickle':
		Global.corns+=1
		for i in stages:
			i.visible=false
		stage=-1
		Global.harvest.emit()
		
func grow():
	stage+=1
	for i in stages:
		i.visible=false
	stages[stage].visible=true
	
	
