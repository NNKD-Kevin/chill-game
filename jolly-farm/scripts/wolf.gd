extends CharacterBody3D
class_name Wolf

const SPEED = 10
const TURN_SPEED=2
const JUMP_VELOCITY = 4.5
var dir:=Vector2.RIGHT
var speed_modifier=0.75
var check='none'
var last_position=Vector3(0,0,0)
var last_rotation=0
@onready var wolf_howl: AudioStreamPlayer3D = $wolf_howl

@onready var animation_player: AnimationPlayer = $wolf_alpha/AnimationPlayer
func _ready() -> void:
	Global.new_day.connect(func():queue_free())
	animation_player.play('Armature|aggressive')
	wolf_howl.play()
	animation_player.speed_scale=2
	set_physics_process(false)



func _physics_process(delta: float) -> void:
	if not Global.light_on:
		dir=Vector2(Global.player_x,Global.player_z)-Vector2(position.x,position.z)
		animation_player.play('Armature|run')
		speed_modifier=1.0
	else:
		animation_player.play('Armature|walk')
		if (Vector2(position.x,position.z)-Vector2(Global.player_x,Global.player_z)).length()<=15:
			dir=Vector2(position.x,position.z)-Vector2(Global.player_x,Global.player_z)
			if check=='right':
				dir=dir.rotated(deg_to_rad(90.0))
			elif check=='left':
				dir=dir.rotated(deg_to_rad(-90.0))
				
		else:
			check='none'
			dir=Vector2(Global.player_x,Global.player_z)-Vector2(position.x,position.z)
		speed_modifier=0.75
	var target_angle := atan2(dir.x, dir.y)
	if check=='none': rotation.y = lerp_angle(rotation.y, target_angle, TURN_SPEED * delta)
	else: rotation.y=target_angle
	var forward := Vector3(sin(rotation.y), 0, cos(rotation.y))
	velocity = forward * SPEED *speed_modifier
	var collision = move_and_collide(velocity * delta)
	if collision:
		var collider = collision.get_collider()
		if collider is player:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			get_tree().change_scene_to_file("res://scenes/defeat.tscn")
			return
		if collision.get_normal().y < 1 and not collider is CharacterBody3D \
		and (Vector2(position.x, position.z) - Vector2(Global.player_x, Global.player_z)).length() <= 15:
			if check == 'none':
				check = 'right'
			elif last_position.distance_to(position) < (SPEED * speed_modifier * delta):
				check = 'left' if check == 'right' else 'right'
	last_position=position
	last_rotation=rotation.y


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	set_physics_process(true)


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is player:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_tree().change_scene_to_file("res://scenes/defeat.tscn")
