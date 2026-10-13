# Bulle de réplique au-dessus d'un PNJ, pour les phrases auxquelles le héros n'a pas besoin de répondre.
# Elle s'adapte à la longueur du texte, affiche les répliques une par une, puis disparaît toute seule.
extends Node2D

# Largeur maximale du texte, en pixels : au-delà, le texte passe à la ligne.
const MAX_TEXT_WIDTH := 120
# Marges entre le bord de la bulle et le texte (petites, pour que la bulle prenne peu de place).
const PADDING_X := 4
const PADDING_Y := 2
# Espace entre deux lignes de texte, en pixels.
const LINE_SPACING := 1
# Temps d'affichage d'une réplique : un minimum, plus un peu de temps par lettre.
const MIN_SECONDS := 2.0
const SECONDS_PER_LETTER := 0.05

# NinePatchRect : une image découpée en 9 morceaux ("9-slice"). Les coins ne bougent pas,
# les bords et le centre s'étirent : la bulle garde ses coins nets à n'importe quelle taille.
@onready var background: NinePatchRect = $Background
@onready var tail: TextureRect = $Tail
@onready var text_label: Label = $Text


# Affiche les répliques une par une, puis supprime la bulle.
# Les autres scripts peuvent attendre la fin avec "await".
func say(lines: Array) -> void:
	for line in lines:
		_show_text(line.get("text", ""))
		var seconds := MIN_SECONDS + SECONDS_PER_LETTER * text_label.text.length()
		await get_tree().create_timer(seconds).timeout
	queue_free()


# Écrit le texte et redimensionne la bulle juste autour de lui.
# Le point (0, 0) de la bulle est le bout de sa pointe : la bulle se construit au-dessus.
func _show_text(text: String) -> void:
	var font := text_label.get_theme_font("font")
	var font_size := text_label.get_theme_font_size("font_size")

	# 1. On coupe le texte en lignes nous-mêmes, mot par mot, sans dépasser MAX_TEXT_WIDTH.
	#    Comme ça, on connaît la largeur exacte de la ligne la plus longue.
	var lines: Array[String] = []
	var current_line := ""
	for word in text.split(" "):
		var candidate := word if current_line == "" else current_line + " " + word
		if current_line != "" and _width(font, font_size, candidate) > MAX_TEXT_WIDTH:
			lines.append(current_line)
			current_line = word
		else:
			current_line = candidate
	lines.append(current_line)

	var text_width := 0
	for line in lines:
		text_width = max(text_width, _width(font, font_size, line))
	var line_height := int(font.get_height(font_size)) + LINE_SPACING
	var text_height := lines.size() * line_height - LINE_SPACING

	# 2. On écrit le texte (les lignes sont séparées par "\n", le retour à la ligne).
	text_label.text = "\n".join(lines)
	text_label.add_theme_constant_override("line_spacing", LINE_SPACING)

	# 3. Taille et position de la bulle : centrée horizontalement, posée sur la pointe.
	var bubble_size := Vector2i(text_width + PADDING_X * 2, text_height + PADDING_Y * 2 + 2)
	var tail_height := int(tail.texture.get_height())
	var top_left := Vector2i(-bubble_size.x / 2, -bubble_size.y - tail_height + 1)
	background.position = top_left
	background.size = bubble_size
	text_label.position = top_left + Vector2i(PADDING_X, PADDING_Y)
	text_label.size = Vector2(text_width, text_height)
	tail.position = Vector2i(-int(tail.texture.get_width()) / 2, -tail_height)


# Largeur d'un texte en pixels, arrondie au pixel supérieur.
func _width(font: Font, font_size: int, text: String) -> int:
	return ceili(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
