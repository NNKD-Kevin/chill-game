extends Node2D
@onready var timer: Timer = $Timer
@onready var slap: AudioStreamPlayer2D = $Slap
@onready var label: Label = $Label
@onready var button: Button = $Button

var i=0
func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/map.tscn")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	Global.coins=0
	Global.corns=0
func _ready() -> void:
	timer.start()
	label.visible=false
	button.visible=false

func _on_timer_timeout() -> void:
	if i==0:
		slap.play()
		label.visible=true
		i+=1
	elif i==1:
		slap.play()
		button.visible=true
		i+=1
