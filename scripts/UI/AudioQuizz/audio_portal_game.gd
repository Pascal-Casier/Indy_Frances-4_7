extends Area3D

@onready var audio_game_duolingo: AudioDialogueQuiz = $Audio_game_duolingo
var player :CharacterBody3D = null

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		audio_game_duolingo.show()
		player = body
		player.can_move = false
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		


func _on_audio_game_duolingo_success() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	player.can_move = true
	player = null
	queue_free()
	
