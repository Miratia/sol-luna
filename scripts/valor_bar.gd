# Jauge de valeur ("Valor") en haut à droite de l'écran, visible sur les cartes.
# Elle lit les points dans Progress (autoload) et se remplit en douceur quand ils changent.
# Un petit trait clair marque le seuil à atteindre pour la fin (threshold dans quests.json),
# et un "+15" apparaît sous la barre puis monte quand on gagne des points.
extends Control

# Durée du remplissage de la barre, en secondes.
const FILL_SECONDS := 0.8
# Durée d'affichage du "+15", en secondes.
const GAIN_SECONDS := 1.5

# Valeur affichée (avec une virgule : elle avance petit à petit vers la vraie valeur).
var shown_valor: float = 0.0

@onready var box: Control = $Box
@onready var name_label: Label = $Box/Name
@onready var back: ColorRect = $Box/Frame/Back
@onready var fill: ColorRect = $Box/Frame/Fill
@onready var shine: ColorRect = $Box/Frame/Fill/Shine
@onready var threshold_mark: ColorRect = $Box/Frame/Threshold
@onready var gain_label: Label = $Box/Gain


func _ready() -> void:
	name_label.text = Progress.ui_texts.get("valor", "")
	gain_label.visible = false
	# Le trait du seuil, placé à la bonne proportion de la barre (ex. 70 sur 100 = 70 %).
	threshold_mark.position.x = back.position.x + round(back.size.x * Progress.valor_threshold / float(Progress.valor_max))
	shown_valor = Progress.valor
	_draw_fill()
	Progress.valor_changed.connect(_on_valor_changed)


func _process(_delta: float) -> void:
	# Comme les objectifs : rien n'est affiché hors des cartes (groupe "map", voir map.gd).
	var scene := get_tree().current_scene
	box.visible = scene != null and scene.is_in_group("map")


func _on_valor_changed(amount: int) -> void:
	# La barre se remplit en douceur jusqu'à la nouvelle valeur.
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_method(_set_shown_valor, shown_valor, float(Progress.valor), FILL_SECONDS)
	# 0 : la valeur a été remise à jour d'un coup (ex. menu de test) ; pas de « +0 ».
	if amount != 0:
		_show_gain(amount)


func _set_shown_valor(value: float) -> void:
	shown_valor = value
	_draw_fill()


# Largeur de la partie remplie, en pixels entiers (pixel art : pas de demi-pixel).
func _draw_fill() -> void:
	var width := roundi(back.size.x * shown_valor / float(Progress.valor_max))
	fill.size.x = width
	shine.size.x = width
	fill.visible = width > 0


# Le "+15" apparaît sous la barre, monte un peu et disparaît en fondu.
func _show_gain(amount: int) -> void:
	gain_label.text = ("+%d" if amount > 0 else "%d") % amount
	gain_label.visible = true
	gain_label.position.y = 13.0
	gain_label.modulate.a = 1.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(gain_label, "position:y", 9.0, GAIN_SECONDS)
	tween.tween_property(gain_label, "modulate:a", 0.0, GAIN_SECONDS).set_delay(GAIN_SECONDS / 2.0)
	await tween.finished
	gain_label.visible = false
