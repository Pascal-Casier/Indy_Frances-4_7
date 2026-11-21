extends Node

@export var door_nb : int = -1
@export var label_message: Label3D
@export var largeur_max_message: float = 400.0
@export var porte: Node
@export var dalles: Array[Area3D]

@export var audio_validation: AudioStreamPlayer
@export var audio_erreur: AudioStreamPlayer

# Glissez ici votre ressource ListeMotsEnigme (.tres)
@export var liste_mots: ListeMotsEnigme
@export var longueur_sequence: int = 3

const METAL_CLICK = preload("uid://on8ir7nf7sub")

var sequence_attendue: Array[String] = []
var index_actuel: int = 0
var enigme_resolue: bool = false
var texte_indice_actuel: String = ""
var en_erreur: bool = false

func _ready():
	configurer_label_message()

	for dalle in dalles:
		dalle.dalle_activee.connect(_on_dalle_marchee)

	initialiser_enigme()

func configurer_label_message():
	if not label_message:
		return
	label_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label_message.width = largeur_max_message

func _construire_dictionnaire_depuis_ressource() -> Dictionary:
	var dict := {}
	if not liste_mots:
		return dict

	for paire in liste_mots.paires:
		if paire != null:
			var pt := paire.portugais.strip_edges()
			var fr := paire.francais.strip_edges()
			if not pt.is_empty() and not fr.is_empty():
				dict[pt] = fr
	return dict

func initialiser_enigme():
	var dictionnaire_mots := _construire_dictionnaire_depuis_ressource()

	if dalles.is_empty() or dictionnaire_mots.is_empty():
		push_warning("EnigmeManager : Aucune dalle ou ressource ListeMotsEnigme vide/manquante.")
		return

	sequence_attendue.clear()
	index_actuel = 0
	enigme_resolue = false
	en_erreur = false

	var nb_mots_a_tirer = min(longueur_sequence, dalles.size())
	nb_mots_a_tirer = min(nb_mots_a_tirer, dictionnaire_mots.size())

	var cles_pt: Array = dictionnaire_mots.keys()
	cles_pt.shuffle()

	var mots_fr_requis: Array[String] = []
	texte_indice_actuel = "Marchez sur les mots dans cet ordre :\n"

	for i in range(nb_mots_a_tirer):
		var mot_pt = str(cles_pt[i])
		var mot_fr = str(dictionnaire_mots[mot_pt])

		sequence_attendue.append(mot_fr)
		texte_indice_actuel += str(i + 1) + ". " + mot_pt + "\n"

		if not mots_fr_requis.has(mot_fr):
			mots_fr_requis.append(mot_fr)

	if label_message:
		label_message.text = texte_indice_actuel

	var mots_pour_dalles: Array[String] = mots_fr_requis.duplicate()

	var autres_mots_fr: Array[String] = []
	for valeur in dictionnaire_mots.values():
		var mot_str = str(valeur)
		if not mots_pour_dalles.has(mot_str) and not autres_mots_fr.has(mot_str):
			autres_mots_fr.append(mot_str)

	autres_mots_fr.shuffle()

	for mot_distracteur in autres_mots_fr:
		if mots_pour_dalles.size() >= dalles.size():
			break
		mots_pour_dalles.append(mot_distracteur)

	var idx_secours = 0
	var toutes_valeurs = dictionnaire_mots.values()
	while mots_pour_dalles.size() < dalles.size() and toutes_valeurs.size() > 0:
		mots_pour_dalles.append(str(toutes_valeurs[idx_secours % toutes_valeurs.size()]))
		idx_secours += 1

	mots_pour_dalles.shuffle()

	for i in range(dalles.size()):
		dalles[i].configurer_mot(mots_pour_dalles[i])
		dalles[i].reinitialiser_visuel()

func _on_dalle_marchee(mot_fr: String, dalle_node: Node):
	if enigme_resolue or sequence_attendue.is_empty():
		return

	if mot_fr == sequence_attendue[index_actuel]:
		index_actuel += 1
		jouer_son(audio_validation)

		if index_actuel >= sequence_attendue.size():
			enigme_resolue = true
			if label_message:
				label_message.text = "Bravo ! La porte est ouverte."
			audio_erreur.stream = METAL_CLICK
			audio_erreur.play()
			Global.emit_open_door_gate(door_nb)
			if porte and porte.has_method("ouvrir"):
				porte.ouvrir()
	else:
		jouer_son(audio_erreur)
		reinitialiser_progression(dalle_node)

func jouer_son(player: AudioStreamPlayer):
	if player and player.stream:
		player.play()

func reinitialiser_progression(dalle_fautive: Node):
	index_actuel = 0
	en_erreur = true

	for dalle in dalles:
		if dalle != dalle_fautive:
			dalle.reinitialiser_visuel()

	if dalle_fautive and dalle_fautive.has_method("indiquer_erreur"):
		dalle_fautive.indiquer_erreur(0.6)

	if label_message:
		label_message.text = "Mauvaise dalle ! Recommencez."

	await get_tree().create_timer(1.5).timeout

	if not enigme_resolue and label_message:
		label_message.text = texte_indice_actuel
		en_erreur = false
