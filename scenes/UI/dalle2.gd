extends Area3D # Ou Area2D selon votre jeu

@export var label_mot: Label3D # Utilisez Label si vous êtes en 2D

var mot_francais: String = ""

signal dalle_activee(mot: String, dalle_node: Node)

func _ready():
	body_entered.connect(_on_body_entered)

func configurer_mot(nouveau_mot_fr: String):
	mot_francais = nouveau_mot_fr
	if label_mot:
		label_mot.text = mot_francais

func _on_body_entered(body: Node3D):
	if body.is_in_group("Player"):
		activer_visuel()
		dalle_activee.emit(mot_francais, self)

func activer_visuel():
	if label_mot:
		label_mot.modulate = Color.GREEN

func indiquer_erreur(duree: float = 0.6):
	if label_mot:
		label_mot.modulate = Color.RED
	await get_tree().create_timer(duree).timeout
	reinitialiser_visuel()

func reinitialiser_visuel():
	if label_mot:
		label_mot.modulate = Color.WHITE
