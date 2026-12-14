extends Node3D
@onready var directional_light_3d: DirectionalLight3D = $DirectionalLight3D
@onready var audio_stream_player_3d: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var coin_count: Label = $Control/CoinCount



func _process(delta: float) -> void:
	coin_count.text=str(Global.coins)

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is player:
		if body.water_left<3 and body.holding_water:
			audio_stream_player_3d.play()
			body.water_left=3
			print('refilled')
			


	pass # Replace with function body.
