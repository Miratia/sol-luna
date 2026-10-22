# Boîte de conversation façon Genshin Impact, en bas de l'écran : un dégradé sombre, le nom de celui
# qui parle en doré au centre (entre deux petits traits), le texte blanc centré qui s'écrit lettre
# par lettre, et une petite flèche dorée quand on peut continuer. Le portrait du personnage
# (s'il en a un, voir "portrait" dans characters.json) est posé en bas à gauche.
#   Touche d'action : afficher tout le texte d'un coup, puis passer à la réplique suivante.
#   Touche C (si le joueur a la couronne de Lily) : présenter la couronne ; la perle s'allume selon le
#   champ "crown" de la réplique (voir scripts/crown_reveal.gd).
# La boîte contient 2 lignes : une réplique plus longue est coupée en pages (voir _split_into_pages).
extends Control

# Signal envoyé après la dernière réplique.
signal finished

# Vitesse d'écriture du texte, en lettres par seconde.
const LETTERS_PER_SECOND := 40.0
# Nombre de lignes de texte dans la boîte. Une réplique plus longue est coupée en plusieurs
# "pages" : la suite s'affiche au prochain appui sur la touche d'action.
const LINES_PER_PAGE := 2

# Les répliques à afficher : chacune est un dictionnaire {"speaker": ..., "text": ...}.
var lines: Array = []
# Numéro de la réplique affichée.
var current: int = 0
# Nombre de lettres déjà affichées (avec une virgule, pour avancer en douceur).
var shown_letters: float = 0.0
# Identifiant du dialogue affiché (donné par dialogue_manager.gd) : sert à noter ce qu'a montré la perle.
var dialogue_id: String = ""
# Dernière couleur montrée par la perle pendant ce dialogue ("green", "purple" ou "" si rien).
var crown_result: String = ""
# Vrai pendant la toute première image : évite que l'appui qui a lancé la conversation
# ne fasse aussi passer la première réplique.
var ignore_input: bool = true

@onready var portrait: TextureRect = $Portrait
@onready var name_row: HBoxContainer = $NameRow
@onready var name_label: Label = $NameRow/Name
@onready var text_label: Label = $Text
@onready var next_arrow: TextureRect = $NextArrow
@onready var crown_reveal: Control = $CrownReveal


func show_lines(new_lines: Array) -> void:
	lines = _split_into_pages(new_lines)
	_show_line(0)
	# On attend une image avant d'écouter la touche d'action.
	await get_tree().process_frame
	ignore_input = false


func _show_line(index: int) -> void:
	current = index
	var speaker: String = lines[index].get("speaker", "")
	name_label.text = speaker
	name_row.visible = speaker != ""
	_show_portrait(Dialogue.get_portrait(speaker, dialogue_id))
	text_label.text = lines[index].get("text", "")
	# visible_characters = nombre de lettres visibles : on commence à 0 et on augmente petit à petit.
	shown_letters = 0.0
	text_label.visible_characters = 0
	next_arrow.visible = false
	# La couronne présentée pendant la réplique précédente se range.
	crown_reveal.hide_reveal()


# Godot appelle _process() à chaque image ; "delta" est le temps écoulé depuis l'image précédente.
func _process(delta: float) -> void:
	if _is_line_complete():
		# La flèche clignote : visible une demi-seconde sur deux.
		next_arrow.visible = fmod(Time.get_ticks_msec() / 500.0, 2.0) < 1.0
		return
	shown_letters += LETTERS_PER_SECOND * delta
	text_label.visible_characters = int(shown_letters)


func _unhandled_input(event: InputEvent) -> void:
	if not ignore_input and event.is_action_pressed("present_crown") and crown_reveal.can_present():
		get_viewport().set_input_as_handled()
		_present_crown()
		return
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


# Présente la couronne pendant la réplique affichée. Ce qu'a montré la perle est noté dans un drapeau
# "crown_<id du dialogue>" ("green" ou "purple"), pour que d'autres dialogues puissent en tenir compte.
func _present_crown() -> void:
	var result = lines[current].get("crown")
	var color: String = result if result is String else ""
	if color != "":
		crown_result = color
		if dialogue_id != "":
			Progress.set_flag("crown_" + dialogue_id, color)
	crown_reveal.present(color)


# Découpe chaque réplique trop longue en pages de LINES_PER_PAGE lignes (même personnage,
# même portrait). On coupe entre deux mots, jamais au milieu d'un mot.
func _split_into_pages(raw_lines: Array) -> Array:
	var pages := []
	for line in raw_lines:
		# Largeur du texte : l'écran moins les marges de chaque côté (56 pixels, la place du portrait).
		# (2 pixels de marge en plus : Godot ne doit jamais avoir besoin de couper la ligne lui-même.)
		var width := get_viewport_rect().size.x - 2.0 * 56.0 - 2.0
		for page_text in _page_texts(String(line.get("text", "")), width):
			var page: Dictionary = line.duplicate()
			page["text"] = page_text
			pages.append(page)
	return pages


# Remplit les pages phrase par phrase (une page ne finit pas au milieu d'une phrase).
# Une phrase trop longue pour une page entière est coupée après une virgule ;
# s'il n'y a pas de virgule qui convienne, elle est coupée entre deux lignes.
func _page_texts(text: String, width: float) -> Array[String]:
	var sentences: Array[String] = []
	# Une phrase : des caractères jusqu'à un point (ou ! ou ?), puis les espaces qui suivent.
	var regex := RegEx.create_from_string("[^.!?]+[.!?]*\\s*")
	for found in regex.search_all(text):
		sentences.append(found.get_string().strip_edges())
	var pages: Array[String] = []
	_pack(sentences, width, pages)
	return pages


# Range des morceaux de texte dans les pages, le plus possible par page, sans les couper.
func _pack(pieces: Array[String], width: float, pages: Array[String]) -> void:
	var current := ""
	for piece in pieces:
		var attempt := piece if current == "" else current + " " + piece
		if _fits(attempt, width):
			current = attempt
			continue
		if current != "":
			pages.append(current)
			current = ""
		if _fits(piece, width):
			current = piece
		elif piece.contains(", "):
			# Trop long : on coupe après les virgules, puis on range ces morceaux plus petits.
			var clauses: Array[String] = []
			for clause in piece.split(", "):
				clauses.append(clause + ",")
			clauses[-1] = clauses[-1].trim_suffix(",")
			_pack(clauses, width, pages)
		else:
			# Pas de virgule : on coupe entre deux lignes.
			var wrapped := _wrap(piece, width)
			while wrapped.size() > LINES_PER_PAGE:
				pages.append(" ".join(wrapped.slice(0, LINES_PER_PAGE)))
				wrapped = wrapped.slice(LINES_PER_PAGE)
			current = " ".join(wrapped)
	if current != "":
		pages.append(current)


func _fits(text: String, width: float) -> bool:
	return _wrap(text, width).size() <= LINES_PER_PAGE


# Coupe un texte en lignes qui tiennent dans "width" pixels, avec la police de la boîte.
func _wrap(text: String, width: float) -> Array[String]:
	var font := text_label.get_theme_font("font")
	var size := text_label.get_theme_font_size("font_size")
	var result: Array[String] = []
	var current_line := ""
	for word in text.split(" ", false):
		var attempt := word if current_line == "" else current_line + " " + word
		if current_line != "" and font.get_string_size(attempt, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
			result.append(current_line)
			current_line = word
		else:
			current_line = attempt
	if current_line != "":
		result.append(current_line)
	return result


# Affiche le portrait en bas à gauche (sans cadre, posé sur le dégradé), s'il y en a un.
func _show_portrait(texture: Texture2D) -> void:
	portrait.texture = texture
	portrait.visible = texture != null


func _is_line_complete() -> bool:
	return text_label.visible_characters == -1 or text_label.visible_characters >= text_label.text.length()
