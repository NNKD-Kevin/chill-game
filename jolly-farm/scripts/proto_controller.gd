
extends CharacterBody3D
class_name player
@onready var _1_st_person: Camera3D = $"Head/1st Person"
@onready var _2_nd_person: Camera3D = $"Head/2nd Person"
@onready var _3_rd_person: Camera3D = $"Head/3rd Person"
@onready var viewpoints=[_1_st_person,_2_nd_person,_3_rd_person]
var viewpoint_index=2
@onready var watering_can: Node3D = $WateringCan_01
@onready var sickle: Node3D = $Sickle
@onready var hanging_lantern: Node3D = $hanging_lantern

@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export var can_move : bool = true

@export var has_gravity : bool = true
@export var can_jump : bool = true
@export var can_sprint : bool = false
@export var can_freefly : bool = false
var water_left=5
@export_group("Speeds")
## Look around rotation speed.
@export var look_speed : float = 0.002
## Normal speed.
@export var base_speed : float = 7.0
## Speed of jump.
@export var jump_velocity : float = 4.5
## How fast do we run?
@export var sprint_speed : float = 10.0
## How fast do we freefly?
@export var freefly_speed : float = 25.0

@export_group("Input Actions")
## Name of Input Action to move Left.
@export var input_left : String = "a"
## Name of Input Action to move Right.
@export var input_right : String = "d"
## Name of Input Action to move Forward.
@export var input_forward : String = "w"
## Name of Input Action to move Backward.
@export var input_back : String = "s"
## Name of Input Action to Jump.
@export var input_jump : String = "ui_accept"
## Name of Input Action to Sprint.
@export var input_sprint : String = "sprint"
## Name of Input Action to toggle freefly mode.
@export var input_freefly : String = "freefly"
@export var key_look_speed : float = 2.0
@export var input_look_left: String='ui_left'
@export var input_look_right: String='ui_right'
@export var input_look_up: String='ui_up'
@export var input_look_down: String='ui_down'

var holding_box=null
var mouse_captured : bool = false
var look_rotation : Vector2
var move_speed : float = 0.0
var freeflying : bool = false
var holding_water=false
## IMPORTANT REFERENCES
@onready var head: Node3D = $Head
@onready var collider: CollisionShape3D = $Collider
var holding_item=null
@onready var names={watering_can:"watering_can",sickle:"sickle",hanging_lantern:"lantern"}
func _ready() -> void:
	check_input_mappings()
	look_rotation.y = rotation.y
	look_rotation.x = head.rotation.x
	_3_rd_person.make_current()
func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("viewpoint"):
		viewpoint_index+=1
		viewpoints[viewpoint_index%3].make_current()
	if Input.is_action_just_pressed("1stItem"):
		switch_item_to(watering_can)
	if Input.is_action_just_pressed("2ndItem"):
		switch_item_to(sickle)
	if Input.is_action_just_pressed('3rdItem'):
		switch_item_to(hanging_lantern)
	"res://assets/rabbits&hen/"

func _unhandled_input(event: InputEvent) -> void:
	# Mouse capturing
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		capture_mouse()
	if Input.is_key_pressed(KEY_ESCAPE):
		release_mouse()
	
	# Look around
	if mouse_captured and event is InputEventMouseMotion:
		rotate_look(event.relative)
	
	# Toggle freefly mode
	if can_freefly and Input.is_action_just_pressed(input_freefly):
		if not freeflying:
			enable_freefly()
		else:
			disable_freefly()
func _process(delta: float) -> void:
	if velocity!=Vector3(0,0,0):
		animation_player.play('walk')
	else:
		animation_player.play('idle')
	Global.player_x=position.x
	Global.player_z=position.z
	var look_input:=Input.get_vector(input_look_left,input_look_right,input_look_up,input_look_down)
	if look_input!=Vector2.ZERO:
		rotate_look(look_input * key_look_speed / look_speed * delta)


func _physics_process(delta: float) -> void:
	# If freeflying, handle freefly and nothing else
	if can_freefly and freeflying:
		var input_dir := Input.get_vector(input_left, input_right, input_forward, input_back)
		var motion := (head.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		motion *= freefly_speed * delta
		move_and_collide(motion)
		return
	
	# Apply gravity to velocity
	if has_gravity:
		if not is_on_floor():
			velocity += get_gravity() * delta

	# Apply jumping
	if can_jump:
		if Input.is_action_just_pressed(input_jump) and is_on_floor():
			velocity.y = jump_velocity

	# Modify speed based on sprinting
	if can_sprint and Input.is_action_pressed(input_sprint):
			move_speed = sprint_speed
	else:
		move_speed = base_speed

	# Apply desired movement to velocity
	if can_move:
		var input_dir := Input.get_vector(input_left, input_right, input_forward, input_back)
		var move_dir := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if move_dir:
			velocity.x = move_dir.x * move_speed
			velocity.z = move_dir.z * move_speed
		else:
			velocity.x = move_toward(velocity.x, 0, move_speed)
			velocity.z = move_toward(velocity.z, 0, move_speed)
	else:
		velocity.x = 0
		velocity.y = 0
	
	# Use velocity to actually move
	move_and_slide()


## Rotate us to look around.
## Base of controller rotates around y (left/right). Head rotates around x (up/down).
## Modifies look_rotation based on rot_input, then resets basis and rotates by look_rotation.
func rotate_look(rot_input : Vector2):
	look_rotation.x -= rot_input.y * look_speed
	look_rotation.x = clamp(look_rotation.x, deg_to_rad(-85), deg_to_rad(85))
	look_rotation.y -= rot_input.x * look_speed
	transform.basis = Basis()
	rotate_y(look_rotation.y)
	head.transform.basis = Basis()
	head.rotate_x(look_rotation.x)


func enable_freefly():
	collider.disabled = true
	freeflying = true
	velocity = Vector3.ZERO

func disable_freefly():
	collider.disabled = false
	freeflying = false


func capture_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	mouse_captured = true


func release_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	mouse_captured = false

func switch_item_to(item):
	watering_can.visible=false
	sickle.visible=false
	hanging_lantern.visible=false
	if holding_item!=item:
		holding_item=item
		holding_item.visible=true
		Global.player_holding=names[item]
	else:
		holding_item=null
		Global.player_holding=null
	holding_water=holding_item==watering_can
	if not holding_water:
		water_left=0
	Global.light_on=hanging_lantern.visible
## Checks if some Input Actions haven't been created.
## Disables functionality accordingly.
func check_input_mappings():
	if can_move and not InputMap.has_action(input_left):
		push_error("Movement disabled. No InputAction found for input_left: " + input_left)
		can_move = false
	if can_move and not InputMap.has_action(input_right):
		push_error("Movement disabled. No InputAction found for input_right: " + input_right)
		can_move = false
	if can_move and not InputMap.has_action(input_forward):
		push_error("Movement disabled. No InputAction found for input_forward: " + input_forward)
		can_move = false
	if can_move and not InputMap.has_action(input_back):
		push_error("Movement disabled. No InputAction found for input_back: " + input_back)
		can_move = false
	if can_jump and not InputMap.has_action(input_jump):
		push_error("Jumping disabled. No InputAction found for input_jump: " + input_jump)
		can_jump = false
	if can_sprint and not InputMap.has_action(input_sprint):
		push_error("Sprinting disabled. No InputAction found for input_sprint: " + input_sprint)
		can_sprint = false
	if can_freefly and not InputMap.has_action(input_freefly):
		push_error("Freefly disabled. No InputAction found for input_freefly: " + input_freefly)
		can_freefly = false
