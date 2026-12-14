extends Node3D
@onready var collider: CollisionShape3D = $"../market_stall/market_stall/StaticBody3D/CollisionShape3D"
@onready var collider2: CollisionShape3D = $"../market_stall/farmer/Armature/Skeleton3D/farmer/StaticBody3D/CollisionShape3D"
@onready var collider3: CollisionShape3D = $Area3D/CollisionShape3D
@onready var colliders=[collider,collider2,collider3]
@onready var coin_sound: AudioStreamPlayer3D = $CoinSound

func _ready() -> void:
	Global.new_day.connect(func():showing())
	Global.new_night.connect(func():hiding())

func hiding():
	visible=false
	for c in colliders:
		c.disabled=true
func showing():
	visible=true
	for c in colliders:
		c.disabled=false


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is player and visible:
		if body.holding_box!=null:
			coin_sound.play()
			Global.coins+=2*Global.corns
			Global.corns=0
			body.holding_box.attached=false
			body.holding_box.position=body.holding_box.original_position
			body.holding_box=null
