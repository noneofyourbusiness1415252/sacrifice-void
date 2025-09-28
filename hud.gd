extends CanvasLayer
class_name HUD

signal start_game

const GAME_OVER_MESSAGE := "The offering has failed"
const READY_MESSAGE := "Sacrifices Must Be Made"
const SCORE_TEMPLATE := "Tithe: %d"

@onready var message_label: Label = $Message
@onready var score_label: Label = $ScoreLabel
@onready var start_button: Button = $StartButton
@onready var message_timer: Timer = $MessageTimer

var message_tween: Tween
var score_tween: Tween
var start_button_tween: Tween
var base_message_color: Color
var hidden_message_color: Color
var score_default_scale: Vector2
var start_button_base_scale: Vector2
var start_button_base_color: Color

func _ready() -> void:
	base_message_color = message_label.modulate
	hidden_message_color = Color(base_message_color.r, base_message_color.g, base_message_color.b, 0.0)
	score_default_scale = score_label.scale
	start_button_base_scale = start_button.scale
	start_button_base_color = start_button.modulate

func show_message(text: String) -> void:
	if is_instance_valid(message_tween):
		message_tween.kill()
	message_label.text = text
	message_label.scale = Vector2(0.88, 0.88)
	message_label.modulate = hidden_message_color
	message_label.show()
	message_tween = create_tween()
	message_tween.tween_property(message_label, "modulate", base_message_color, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	message_tween.parallel().tween_property(message_label, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	message_timer.start()

func show_game_over() -> void:
	show_message(GAME_OVER_MESSAGE)
	await message_timer.timeout
	if is_instance_valid(message_tween):
		message_tween.kill()

	message_label.text = READY_MESSAGE
	message_label.scale = Vector2.ONE
	message_label.modulate = base_message_color
	message_label.show()
	await get_tree().create_timer(1.0).timeout
	if is_instance_valid(start_button_tween):
		start_button_tween.kill()
	start_button.show()
	start_button.scale = start_button_base_scale * 0.85
	var hidden_button_color := Color(start_button_base_color.r, start_button_base_color.g, start_button_base_color.b, 0.0)
	start_button.modulate = hidden_button_color
	start_button_tween = create_tween()
	start_button_tween.tween_property(start_button, "modulate", start_button_base_color, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	start_button_tween.parallel().tween_property(start_button, "scale", start_button_base_scale, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func update_score(points: int) -> void:
	score_label.text = SCORE_TEMPLATE % points
	if is_instance_valid(score_tween):
		score_tween.kill()
	score_label.scale = score_default_scale
	score_tween = create_tween()
	score_tween.tween_property(score_label, "scale", score_default_scale * 1.1, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	score_tween.tween_property(score_label, "scale", score_default_scale, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)

func _on_start_button_pressed() -> void:
	start_button.hide()
	start_game.emit()

func _on_message_timer_timeout() -> void:
	if is_instance_valid(message_tween):
		message_tween.kill()
	message_tween = create_tween()
	message_tween.tween_property(message_label, "modulate", hidden_message_color, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	message_tween.finished.connect(func() -> void:
		message_label.hide()
		message_label.modulate = base_message_color
		message_label.scale = Vector2.ONE)
