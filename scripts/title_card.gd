# Carton de titre : écran noir, "Act I - Scene I" puis le titre de la scène, en fondu.
extends Control

# Durées, en secondes.
const TEXT_FADE_IN := 0.8
const HOLD := 2.0
const TEXT_FADE_OUT := 0.6
const BLACK_FADE_OUT := 0.8

@onready var background: ColorRect = $Background
@onready var texts: VBoxContainer = $Texts
@onready var subtitle_label: Label = $Texts/Subtitle
@onready var title_label: Label = $Texts/Title


# Affiche le carton, puis le fait disparaître. Les autres scripts attendent la fin avec "await".
func show_title(subtitle: String, title: String) -> void:
	subtitle_label.text = subtitle
	title_label.text = title
	# "modulate.a" = opacité : 0 invisible, 1 complètement visible.
	texts.modulate.a = 0.0
	await _fade(texts, 1.0, TEXT_FADE_IN)
	await get_tree().create_timer(HOLD).timeout
	await _fade(texts, 0.0, TEXT_FADE_OUT)
	await _fade(background, 0.0, BLACK_FADE_OUT)


func _fade(node: CanvasItem, alpha: float, seconds: float) -> void:
	var tween := create_tween()
	tween.tween_property(node, "modulate:a", alpha, seconds)
	await tween.finished
