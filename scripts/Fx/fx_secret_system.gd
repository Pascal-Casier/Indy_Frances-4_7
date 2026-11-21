extends Node3D

enum MovementType {
	VERTICAL,
	LATERAL,
	ROTATION_Y
}

enum LateralAxis {
	X,
	Z
}

@export var door_number : int = -1
@export var target_node : Node3D
@export var move_time: float = 1.0
@export var repeatable: bool = false ## Si faux, le mécanisme ne s'active qu'une seule fois
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D

@export_category("Paramètres de Mouvement")
@export var movement_type : MovementType = MovementType.VERTICAL:
	set(value):
		movement_type = value
		notify_property_list_changed()

@export var move_distance: float = 3.0 ## Distance du déplacement (en mètres) pour Vertical ou Latéral
@export var lateral_axis: LateralAxis = LateralAxis.X ## Axe pour le déplacement latéral (X ou Z)
@export var rotation_amount: float = 90.0 ## Angle de rotation sur l'axe Y (en degrés)

var initial_position: Vector3
var initial_rotation: Vector3
var is_moving: bool = false
var has_triggered: bool = false
var is_open: bool = false

func _get_property_list() -> Array[Dictionary]:
	var properties: Array[Dictionary] = []
	
	if movement_type == MovementType.ROTATION_Y:
		properties.append({
			"name": "rotation_amount",
			"type": TYPE_FLOAT,
			"usage": PROPERTY_USAGE_DEFAULT
		})
	else:
		properties.append({
			"name": "move_distance",
			"type": TYPE_FLOAT,
			"usage": PROPERTY_USAGE_DEFAULT
		})
		if movement_type == MovementType.LATERAL:
			properties.append({
				"name": "lateral_axis",
				"type": TYPE_INT,
				"usage": PROPERTY_USAGE_DEFAULT,
				"hint": PROPERTY_HINT_ENUM,
				"hint_string": "X,Z"
			})
			
	return properties

func _ready() -> void:
	if target_node:
		initial_position = target_node.position
		initial_rotation = target_node.rotation_degrees
	
	Global.open_door_gate.connect(open_door)
	
func open_door(nbr: int) -> void:
	if is_moving or door_number != nbr or not target_node:
		return
	if not repeatable and has_triggered:
		return
		
	is_moving = true
	has_triggered = true
	
	# Détermine si l'on va vers l'état ouvert ou vers l'état fermé
	var going_to_open := not is_open
	
	if audio_player and audio_player.stream:
		audio_player.play()
	
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	
	match movement_type:
		MovementType.VERTICAL:
			var target_y := initial_position.y + move_distance if going_to_open else initial_position.y
			tween.tween_property(target_node, "position:y", target_y, move_time)
			
		MovementType.LATERAL:
			if lateral_axis == LateralAxis.X:
				var target_x := initial_position.x + move_distance if going_to_open else initial_position.x
				tween.tween_property(target_node, "position:x", target_x, move_time)
			else:
				var target_z := initial_position.z + move_distance if going_to_open else initial_position.z
				tween.tween_property(target_node, "position:z", target_z, move_time)
				
		MovementType.ROTATION_Y:
			var target_rot_y := initial_rotation.y + rotation_amount if going_to_open else initial_rotation.y
			tween.tween_property(target_node, "rotation_degrees:y", target_rot_y, move_time)
	
	await tween.finished
	
	if audio_player:
		audio_player.stop()
		
	is_open = going_to_open
	is_moving = false
