extends Node
@onready var clock_outline: Panel = $Clock_Outline
@onready var clock_hand: Panel = $Clock_Hand
@onready var sun: DirectionalLight3D = $"../../DirectionalLight3D"


func set_panel_color(new_color: Color) -> void:
	var stylebox := clock_hand.get_theme_stylebox("panel").duplicate()
	var stylebox2 := clock_outline.get_theme_stylebox("panel").duplicate()
	if stylebox is StyleBoxFlat:
		stylebox2.border_color = new_color
		stylebox.bg_color=new_color
		clock_hand.add_theme_stylebox_override("panel", stylebox)
		clock_outline.add_theme_stylebox_override("panel",stylebox2)
func _ready() -> void:
	clock_hand.rotation=0
func _process(delta: float) -> void:
	clock_hand.rotation=sun.rotation.x+90/TAU
	if int(rad_to_deg(sun.rotation.x))%360 in range(180):
		set_panel_color(Color.PURPLE)
	else:
		set_panel_color(Color.YELLOW)
