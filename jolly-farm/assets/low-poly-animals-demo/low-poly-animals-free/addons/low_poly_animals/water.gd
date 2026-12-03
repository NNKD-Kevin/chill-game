@tool
extends Node3D
## The pond's water (its `water` parts) under water.gdshader: waved, faceted, glinting.

const WATER := preload("water.gdshader")

@export var water: PackedStringArray


func _ready() -> void:
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if m.name in water:
			var made := ShaderMaterial.new()
			made.shader = WATER
			made.set_shader_parameter("atlas", (m.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture)
			made.set_shader_parameter("wave", 0.018)  # a pond's ripple, under its shore
			m.material_override = made
