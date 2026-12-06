extends Area3D

@export var porte: Node3D              # À assigner dans l'inspecteur
@export var hauteur := 3.0             # De combien la porte monte (en mètres)
@export var duree_ouverture := 3.0     # Temps à maintenir pour l'ouvrir (secondes)
@export var duree_fermeture := 2.0     # Temps de redescente (secondes)
@export var reste_ouverte := false     # Bloquer la porte une fois en haut ?
@export var son: AudioStreamPlayer3D   # À assigner dans l'inspecteur
@export var volume_db := 0.0           # Volume pendant le mouvement
@export var vitesse_fondu := 200.0     # En décibels par seconde
@export var roue: Node3D                   # À assigner dans l'inspecteur
@export var tours_roue := 2.0              # Nombre de tours pour une ouverture complète
@export var axe_roue := Vector3(0, 0, 1)   # Axe de rotation local (Z par défaut)
@onready var label_3d: Label3D = %Label3D

var base_roue: Basis                       # Orientation de départ
var joueur_proche := false
var progression := 0.0                 # 0 = fermée, 1 = ouverte
var bloquee := false
var position_fermee: Vector3


func _ready() -> void:
	position_fermee = porte.position
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	base_roue = roue.basis


func _physics_process(delta: float) -> void:
	var appuie := joueur_proche and Input.is_action_pressed("interact")
	var ancienne_progression := progression
	if appuie or bloquee:
		progression = move_toward(progression, 1.0, delta / duree_ouverture)
	else:
		progression = move_toward(progression, 0.0, delta / duree_fermeture)

	if reste_ouverte and progression >= 1.0:
		bloquee = true

	# smoothstep adoucit le début et la fin du mouvement
	var t := smoothstep(0.0, 1.0, progression)
	porte.position = position_fermee + Vector3.UP * hauteur * t
	var angle := t * tours_roue * TAU
	roue.basis = base_roue * Basis(axe_roue.normalized(), angle)
	_gerer_son(progression != ancienne_progression, delta)


func _gerer_son(en_mouvement: bool, delta: float) -> void:
	if en_mouvement:
		if not son.playing:
			son.volume_db = -40.0
			son.play()
		son.volume_db = move_toward(son.volume_db, volume_db, vitesse_fondu * delta)
	elif son.playing:
		son.volume_db = move_toward(son.volume_db, -40.0, vitesse_fondu * delta)
		if son.volume_db <= -40.0:
			son.stop()

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		joueur_proche = true
		label_3d.show()


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("Player"):
		joueur_proche = false
		label_3d.hide()
