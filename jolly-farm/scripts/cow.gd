extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5


func _physics_process(delta: float) -> void:
	visible=true
	# Add the gravity.
	#if not is_on_floor():
		#velocity += get_gravity() * delta
		
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	position.z=0
	velocity.x = randf_range(-1,1) * SPEED
	velocity.y = randf_range(-1,1) * SPEED
	move_and_slide()
