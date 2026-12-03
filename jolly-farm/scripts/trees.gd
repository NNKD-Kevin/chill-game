extends MultiMeshInstance3D

func _ready() -> void:
	var shape := CylinderShape3D.new()
	shape.radius = 0.4
	shape.height = 3.0

	for i in multimesh.instance_count:
		var xform := multimesh.get_instance_transform(i)
		var body := StaticBody3D.new()
		var col := CollisionShape3D.new()
		col.shape = shape        # shared resource, cheap
		body.add_child(col)
		add_child(body)
		body.transform = xform
		col.position.y = shape.height / 2.0
