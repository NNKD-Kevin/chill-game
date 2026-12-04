extends Node3D
@onready var directional_light_3d: DirectionalLight3D = $DirectionalLight3D
@onready var audio_stream_player_3d: AudioStreamPlayer3D = $AudioStreamPlayer3D





func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is player:
		if not body.has_water and body.holding_water:
			audio_stream_player_3d.play()
			body.has_water=true
			print('refilled')
			
