extends DirectionalLight3D

var first_born=false
var wolf=preload("res://scenes/wolf.tscn")
var animal=null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	rotation.x+=delta*0.02
	var a=range(180)
	if int(rad_to_deg(rotation.x))%360 in a:
		light_energy=0
		if first_born:
			animal=wolf.instantiate()
			animal.global_position=Vector3(Global.player_x+5,0.8,Global.player_z+5)
			get_parent().add_child(animal)
			first_born=false
			print('new night')
	else: 
		light_energy=1
		if not first_born:
			Global.new_day.emit()
			first_born=true
			
