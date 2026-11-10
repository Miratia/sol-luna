# La Valor du joueur, en haut à droite de l'écran, visible sur les cartes : une petite icône
# (assets/ui/valor_icon.png) suivie du montant. Il lit le montant dans Progress (autoload).
# Quand la Valor change : le nombre défile jusqu'au nouveau montant (nombres entiers, sans lissage),
# fait un petit saut d'un pixel, et un "+15" (doré) ou "-10" (rouge) apparaît dessous puis monte.
extends Control

# Durée du défilement du nombre, et durée d'affichage du "+15", en secondes.
const COUNT_SECONDS := 0.6
const GAIN_SECONDS := 1.5
# Durée du petit saut du nombre (secondes) et écart entre l'icône et le nombre (pixels).
const HOP_SECONDS := 0.12
const ICON_GAP := 3
const GAIN_COLOR := Color(1, 0.84, 0.4)
const LOSS_COLOR := Color(0.95, 0.42, 0.36)

# Montant affiché (il avance par nombres entiers vers le vrai montant).
var shown_valor: int = 0

@onready var box: Control = $Box
@onready var icon: TextureRect = $Box/Icon
@onready var amount_label: Label = $Box/Amount
@onready var gain_label: Label = $Box/Gain


func _ready() -> void:
	gain_label.visible = false
	_set_shown_valor(Progress.valor)
	Progress.valor_changed.connect(_on_valor_changed)


func _process(_delta: float) -> void:
	# Comme les objectifs : rien n'est affiché hors des cartes (groupe "map", voir map.gd).
	var scene := get_tree().current_scene
	box.visible = scene != null and scene.is_in_group("map")


func _on_valor_changed(amount: int) -> void:
	# 0 : le montant a été remis à jour d'un coup (ex. menu de test) ; pas de défilement ni de « +0 ».
	if amount == 0:
		_set_shown_valor(Progress.valor)
		return
	create_tween().tween_method(_set_shown_valor, shown_valor, Progress.valor, COUNT_SECONDS)
	_hop()
	_show_gain(amount)


# Affiche le montant, et colle l'icône juste à gauche du nombre (qui est aligné à droite).
func _set_shown_valor(value: int) -> void:
	shown_valor = value
	amount_label.text = str(value)
	var text_width := amount_label.get_theme_font("font").get_string_size(
		amount_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, amount_label.get_theme_font_size("font_size")).x
	icon.position.x = box.size.x - ceilf(text_width) - ICON_GAP - icon.size.x


# Petit saut : le nombre et l'icône montent d'un pixel, puis redescendent.
func _hop() -> void:
	amount_label.position.y = -1.0
	icon.position.y = -1.0
	await get_tree().create_timer(HOP_SECONDS).timeout
	amount_label.position.y = 0.0
	icon.position.y = 0.0


# Le "+15" (ou "-10") apparaît sous le nombre, monte un peu et disparaît en fondu.
func _show_gain(amount: int) -> void:
	gain_label.text = ("+%d" if amount > 0 else "%d") % amount
	gain_label.add_theme_color_override("font_color", GAIN_COLOR if amount > 0 else LOSS_COLOR)
	gain_label.visible = true
	gain_label.position.y = 13.0
	gain_label.modulate.a = 1.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(gain_label, "position:y", 9.0, GAIN_SECONDS)
	tween.tween_property(gain_label, "modulate:a", 0.0, GAIN_SECONDS).set_delay(GAIN_SECONDS / 2.0)
	await tween.finished
	gain_label.visible = false
