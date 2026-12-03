extends CharacterBody3D

const SPEED = 2
const TURN_SPEED=2
const JUMP_VELOCITY = 4.5
var dir:=Vector2.RIGHT
var a=0
@onready var animation_player: AnimationPlayer = $Cow/AnimationPlayer
@onready var rest: Timer = $rest
func _ready() -> void:
	pick_direction()
func pick_direction():
	dir=dir.rotated(randi_range(-1,1)*randi_range(90,180)/TAU)
func _physics_process(delta: float) -> void:
	var target_angle := atan2(dir.x, dir.y)
	rotation.y = lerp_angle(rotation.y, target_angle, TURN_SPEED * delta)
	
	var forward := Vector3(sin(rotation.y), 0, cos(rotation.y))
	velocity = forward * SPEED
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	var collision=move_and_collide(velocity*delta)
	if collision and collision.get_normal().y<1:
		pick_direction()
