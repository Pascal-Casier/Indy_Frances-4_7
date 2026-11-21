extends Area3D

var player : CharacterBody3D

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		player = body
		if Global.wheels_picked_up_nbr < 4:
			Dialogic.start("toofewwheels")
			player.can_move = false
			get_viewport().set_input_as_handled()
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			Dialogic.timeline_ended.connect(_on_timeline_ended)
			
		if Global.wheels_picked_up_nbr == 4:
			Loader.chang_level("res://scenes/UI/main_menu.tscn")

func _on_timeline_ended():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	Dialogic.timeline_ended.disconnect(_on_timeline_ended)
	if player:
		player.can_move = true
	player = null
