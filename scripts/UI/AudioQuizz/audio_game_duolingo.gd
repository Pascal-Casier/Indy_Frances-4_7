class_name AudioDialogueQuiz
extends Control
## Joue un dialogue (.ogg) et pose des questions à des moments précis.
## Émet "success" si le score final atteint success_threshold (70 % par défaut).

signal success
signal failure
signal finished(score_ratio: float)

@export var dialogue: AudioStream
@export var questions: Array[AudioQuizQuestion] = []
@export_range(0.0, 1.0, 0.01) var success_threshold: float = 0.7
@export var shuffle_answers: bool = true
@export var autoplay: bool = false
@export var feedback_delay: float = 1.0
@export var text_correct: String = "Correto! ✅"
@export var text_wrong: String = "Incorreto ❌"
@export var text_retry: String = "Recomeçar"

var _player: AudioStreamPlayer
var _question_label: Label
var _answers_box: VBoxContainer
var _feedback_label: Label
var _retry_button: Button
var _sorted: Array[AudioQuizQuestion] = []
var _next_index: int = 0
var _correct_count: int = 0
var _waiting_answer: bool = false
var _audio_done: bool = false
var _running: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	_player = AudioStreamPlayer.new()
	add_child(_player)
	_player.finished.connect(_on_audio_finished)
	if autoplay:
		start()


func start() -> void:
	_sorted = questions.duplicate()
	_sorted.sort_custom(func(a: AudioQuizQuestion, b: AudioQuizQuestion): return a.trigger_time < b.trigger_time)
	_next_index = 0
	_correct_count = 0
	_waiting_answer = false
	_audio_done = false
	_running = true
	_retry_button.hide()
	_clear_question()
	if dialogue == null:
		_audio_done = true
		_advance()
		return
	_player.stream = dialogue
	_player.stream_paused = false
	_player.play()


func _process(_delta: float) -> void:
	if not _running or _waiting_answer or _audio_done:
		return
	if _next_index < _sorted.size() \
			and _player.get_playback_position() >= _sorted[_next_index].trigger_time:
		_player.stream_paused = true
		_ask(_sorted[_next_index])


func _on_audio_finished() -> void:
	_audio_done = true
	if not _waiting_answer:
		_advance()


## Après le dialogue : pose les questions restantes, puis termine.
func _advance() -> void:
	if _next_index < _sorted.size():
		_ask(_sorted[_next_index])
	else:
		_finish()


func _ask(q: AudioQuizQuestion) -> void:
	_waiting_answer = true
	_feedback_label.text = ""
	_question_label.text = q.question

	var order: Array = range(q.answers.size())
	if shuffle_answers:
		order.shuffle()
	for i in order:
		var btn := Button.new()
		btn.text = q.answers[i]
		btn.pressed.connect(_on_answer_pressed.bind(i == q.correct_index))
		_answers_box.add_child(btn)


func _on_answer_pressed(is_correct: bool) -> void:
	for b in _answers_box.get_children():
		(b as Button).disabled = true
	if is_correct:
		_correct_count += 1
	_feedback_label.text = text_correct if is_correct else text_wrong
	_next_index += 1

	await get_tree().create_timer(feedback_delay).timeout

	_clear_question()
	_waiting_answer = false
	if _audio_done:
		_advance()
	else:
		_player.stream_paused = false


func _finish() -> void:
	_running = false
	var total := _sorted.size()
	var ratio := 1.0 if total == 0 else float(_correct_count) / float(total)
	_clear_question()
	_question_label.text = "%d / %d  (%d %%)" % [_correct_count, total, roundi(ratio * 100.0)]
	finished.emit(ratio)
	if ratio >= success_threshold:
		%ExitButton.show()
	else:
		failure.emit()
		_retry_button.show()


func _clear_question() -> void:
	_question_label.text = ""
	_feedback_label.text = ""
	for c in _answers_box.get_children():
		c.queue_free()


func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 300)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 15)
	margin.add_child(vbox)

	_question_label = Label.new()
	_question_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_question_label)

	_answers_box = VBoxContainer.new()
	_answers_box.add_theme_constant_override("separation", 10)
	_answers_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_answers_box)
	_question_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_feedback_label = Label.new()
	_feedback_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_feedback_label)
	_retry_button = Button.new()
	_retry_button.text = text_retry
	_retry_button.hide()
	_retry_button.pressed.connect(start)
	vbox.add_child(_retry_button)


func _on_exit_button_pressed() -> void:
	success.emit()
	queue_free()


func _on_start_button_pressed() -> void:
	%PanelStart.queue_free()
	start()
