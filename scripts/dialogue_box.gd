# Boîte de conversation en bas de l'écran : le portrait de celui qui parle à gauche (s'il en a un,
# voir "portrait" dans characters.json), son nom dans l'onglet, le texte qui s'écrit lettre par
# lettre, et une petite flèche quand on peut continuer.
#   Touche d'action : afficher tout le texte d'un coup, puis passer à la réplique suivante.
extends Control

# Signal envoyé après la dernière réplique.
signal finished

# Vitesse d'écriture du texte, en lettres par seconde.
const LETTERS_PER_SECOND := 40.0

# Les répliques à afficher : chacune est un dictionnaire {"speaker": ..., "text": ...}.
var lines: Array = []
# Numéro de la réplique affichée.
var current: int = 0
# Nombre de lettres déjà affichées (avec une virgule, pour avancer en douceur).
var shown_letters: float = 0.0
# Vrai pendant la toute première image : évite que l'appui qui a lancé la conversation
# ne fasse aussi passer la première réplique.
var ignore_input: bool = true

@onready var portrait_frame: TextureRect = $Area/PortraitFrame
@onready var portrait: TextureRect = $Area/PortraitFrame/Portrait
@onready var box: NinePatchRect = $Area/Box
@onready var name_label: Label = $Area/Box/Name
@onready var text_label: Label = $Area/Box/Text
@onready var next_arrow: TextureRect = $Area/Box/NextArrow


func show_lines(new_lines: Array) -> void:
	lines = new_lines
	_show_line(0)
	# On attend une image avant d'écouter la touche d'action.
	await get_tree().process_frame
	ignore_input = false


func _show_line(index: int) -> void:
	current = index
	var speaker: String = lines[index].get("speaker", "")
	name_label.text = speaker
	_show_portrait(Dialogue.get_portrait(speaker))
	text_label.text = lines[index].get("text", "")
	# visible_characters = nombre de lettres visibles : on commence à 0 et on augmente petit à petit.
	shown_letters = 0.0
	text_label.visible_characters = 0
	next_arrow.visible = false


# Godot appelle _process() à chaque image ; "delta" est le temps écoulé depuis l'image précédente.
func _process(delta: float) -> void:
	if _is_line_complete():
		# La flèche clignote : visible une demi-seconde sur deux.
		next_arrow.visible = fmod(Time.get_ticks_msec() / 500.0, 2.0) < 1.0
		return
	shown_letters += LETTERS_PER_SECOND * delta
	text_label.visible_characters = int(shown_letters)


func _unhandled_input(event: InputEvent) -> void:
	if ignore_input or not event.is_action_pressed("interact"):
		return
	get_viewport().set_input_as_handled()
	if not _is_line_complete():
		# Le texte s'écrit encore : on l'affiche en entier tout de suite.
		shown_letters = text_label.text.length()
		text_label.visible_characters = -1
	elif current + 1 < lines.size():
		_show_line(current + 1)
	else:
		finished.emit()


# Affiche le portrait à gauche de la boîte. Sans portrait, le cadre disparaît et la boîte
# reprend toute la largeur (46 pixels de plus à gauche).
func _show_portrait(texture: Texture2D) -> void:
	portrait.texture = texture
	portrait_frame.visible = texture != null
	var left := 46.0 if texture != null else 0.0
	box.position.x = left
	box.size.x = 300.0 - left
	text_label.size.x = box.size.x - 16.0
	next_arrow.position.x = box.size.x - 14.0


func _is_line_complete() -> bool:
	return text_label.visible_characters == -1 or text_label.visible_characters >= text_label.text.length()
