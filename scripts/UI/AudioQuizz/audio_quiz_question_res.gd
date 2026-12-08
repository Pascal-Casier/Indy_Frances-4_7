class_name AudioQuizQuestion
extends Resource
## Une question posée pendant le dialogue.

## Seconde de l'audio à laquelle la question apparaît (le dialogue se met en pause).
@export var trigger_time: float = 0.0
## La question, en portugais.
@export_multiline var question: String = ""
## Les réponses proposées, en portugais.
@export var answers: Array[String] = []
## Index (à partir de 0) de la bonne réponse dans "answers".
@export var correct_index: int = 0
