extends Node3D
@onready var corns: Node3D = $Corns
@onready var childs=corns.get_children()
var attached=false
var play=null
var original_position=null
func _ready() -> void:
	original_position=position
	Global.harvest.connect(func():update())
	for child in childs:
		child.visible=false
func _process(delta: float) -> void:
	if attached:
		var forward := Vector3.FORWARD.rotated(Vector3.UP, play.global_rotation.y)
		global_position = play.global_position + forward * 1 + Vector3(0, 1, 0)
		global_rotation.y=play.global_rotation.y	

func update():
	print(Global.corns)
	for i in range(min(Global.corns,childs.size())):
		childs[i].visible=true
		print(childs[i].name, " visible: ", childs[i].visible)


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is player:
		attached=true
		play=body
		body.holding_box=self
		
