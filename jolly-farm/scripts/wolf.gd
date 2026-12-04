extends CharacterBody3D

const SPEED = 50
const TURN_SPEED=2
const JUMP_VELOCITY = 4.5
var dir:=Vector2.RIGHT
var speed_modifier=0.75


@onready var animation_player: AnimationPlayer = $wolf_alpha/AnimationPlayer


func _physics_process(delta: float) -> void:
	if not Global.light_on:
		dir=Vector2(Global.player_x,Global.player_z)-Vector2(position.x,position.z)
		animation_player.play('Armature|run')
		speed_modifier=1.0
	else:
		animation_player.play('Armature|walk')
		if (Vector2(position.x,position.z)-Vector2(Global.player_x,Global.player_z)).length()<=15:
			dir=Vector2(position.x,position.z)-Vector2(Global.player_x,Global.player_z)
		else:
			dir=Vector2(Global.player_x,Global.player_z)-Vector2(position.x,position.z)
		speed_modifier=0.75
	var target_angle := atan2(dir.x, dir.y)
	rotation.y = lerp_angle(rotation.y, target_angle, TURN_SPEED * delta)
	
	var forward := Vector3(sin(rotation.y), 0, cos(rotation.y))
	velocity = forward * SPEED *speed_modifier
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	var collision=move_and_collide(velocity*delta)
	if collision and collision.get_normal().y<1:
		pass
