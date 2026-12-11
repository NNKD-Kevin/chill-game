extends DirectionalLight3D

var first_born=false
var wolf=preload("res://scenes/wolf.tscn")
var animal=null
var acceleration=0.02
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rotation.x=180/TAU


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	rotation.x+=delta*acceleration
	#acceleration+=delta*0.5
	var a=range(180)
	if int(rad_to_deg(rotation.x))%360 in a:
		light_energy=0
		if first_born:
			animal=wolf.instantiate()
			animal.global_position=Vector3(Global.player_x+randi_range(5,10),0.8,Global.player_z+randi_range(5,10))
			get_parent().add_child(animal)
			first_born=false
			Global.new_night.emit()
	else: 
		light_energy=1
		if not first_born:
			Global.new_day.emit()
			first_born=true
			
