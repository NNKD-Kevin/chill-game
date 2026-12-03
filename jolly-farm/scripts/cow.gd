extends CharacterBody3D

const SPEED = 2
const JUMP_VELOCITY = 4.5
var a=0
var b=0

func _ready() -> void:
	position.y=0 
	a=randf_range(-1,1)
	b=randf_range(-1,1)
func _physics_process(delta: float) -> void:
	visible=true
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	var collision=move_and_collide(velocity*delta)
	if collision:
		a=randf_range(-1,1)
		b=randf_range(-1,1)
		collision=false
		print('duynon')
	velocity.x = a * SPEED
	velocity.z = b * SPEED
	velocity.y=0
	look_at(global_position-velocity,Vector3.UP)
