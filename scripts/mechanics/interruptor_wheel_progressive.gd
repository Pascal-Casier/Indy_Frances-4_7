class_name InterrupteurRoue
extends Area3D

@export var roue: Node3D
@export var tours_roue := 2.0
@export var axe_roue := Vector3(0, 0, 1)
@onready var label_3d: Label3D = %Label3D

var joueur_proche := false
var base_roue: Basis


func _ready() -> void:
	base_roue = roue.basis
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func est_actionne() -> bool:
	return joueur_proche and Input.is_action_pressed("interact")


func tourner(t: float) -> void:
	roue.basis = base_roue * Basis(axe_roue.normalized(), t * tours_roue * TAU)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		joueur_proche = true
		label_3d.show()


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("Player"):
		joueur_proche = false
		label_3d.hide()
