extends AnimatableBody3D

@export var interrupteurs: Array[InterrupteurRoue]
@export var son: AudioStreamPlayer3D
@export var hauteur := 3.0
@export var duree_ouverture := 3.0
@export var duree_fermeture := 2.0
@export var reste_ouverte := false
@export var volume_db := 0.0
@export var vitesse_fondu := 200.0

var progression := 0.0
var bloquee := false
var position_fermee: Vector3


func _ready() -> void:
	position_fermee = position


func _physics_process(delta: float) -> void:
	var appuie := interrupteurs.any(func(i): return i.est_actionne())
	var ancienne_progression := progression

	if appuie or bloquee:
		progression = move_toward(progression, 1.0, delta / duree_ouverture)
	else:
		progression = move_toward(progression, 0.0, delta / duree_fermeture)

	if reste_ouverte and progression >= 1.0:
		bloquee = true

	var t := smoothstep(0.0, 1.0, progression)
	position = position_fermee + Vector3.UP * hauteur * t

	for i in interrupteurs:
		i.tourner(t)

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
