# Panneau d'aide (bouton « ? » en haut à gauche, ou touche H, action "help") : revoir les instructions
# du tutoriel. Le jeu est en pause et flouté derrière.
#   - La liste des messages du tutoriel déjà vus (se déplacer, les quêtes, parler...), avec les touches
#     du clavier du joueur. Ceux qu'on n'a pas encore vus restent cachés (ex. la couronne, pour ne pas
#     la dévoiler avant la scène de la pâtisserie volée).
#   - En bas, des boutons pour revoir les visites guidées : le panneau des quêtes, et le Royal Leap
#     (une fois débloqué).
# Fermer : H, Échap, ou le bouton « ? ». Textes : "help" dans dialogues/tutorial.json.
extends Control

const TUTORIAL_FILE := "res://dialogues/tutorial.json"
const FADE_SECONDS := 0.15
const GOLD := Color(0.97, 0.84, 0.52)
const TEXT := Color(0.96, 0.94, 0.88)
const INK := Color(0.25, 0.16, 0.1)
# Ordre des sujets dans le panneau (identifiants des messages de "hints").
const TOPICS := ["move", "objectives", "talk", "search", "valor", "crown", "inventory"]

var is_open: bool = false
# Messages du tutoriel ("hints") et textes du panneau ("help"), lus dans tutorial.json.
var hints: Dictionary = {}
var texts: Dictionary = {}

@onready var title_label: Label = $Panel/Content/Title
@onready var topics_grid: GridContainer = $Panel/Content/Topics
@onready var tours_row: HBoxContainer = $Panel/Content/Tours


func _ready() -> void:
	# Le panneau marche aussi quand le jeu est en pause (c'est lui qui le met en pause).
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	add_to_group("help_panel")
	var file := FileAccess.open(TUTORIAL_FILE, FileAccess.READ)
	if file != null:
		var data = JSON.parse_string(file.get_as_text())
		if data is Dictionary:
			hints = data.get("hints", {})
			texts = data.get("help", {})
	title_label.text = texts.get("title", "")


# Le panneau ne s'ouvre que sur une carte, quand rien d'autre n'est en cours (dialogue, scène, autre menu).
func can_open() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.is_in_group("map") and not Dialogue.is_active \
		and not Cutscene.is_playing and not get_tree().paused


# Demandé par le bouton « ? » (scripts/quest_hud.gd) : ouvre, ou ferme si c'est déjà ouvert.
func toggle() -> void:
	if is_open:
		close()
	elif can_open():
		open()


func _unhandled_input(event: InputEvent) -> void:
	if not is_open and event.is_action_pressed("help") and can_open():
		get_viewport().set_input_as_handled()
		open()


func _input(event: InputEvent) -> void:
	if is_open and (event.is_action_pressed("help") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		close()


func open() -> void:
	is_open = true
	get_tree().paused = true
	_build()
	visible = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, FADE_SECONDS)
	# Le premier bouton de visite guidée est choisi : flèches pour changer, Espace / Entrée pour lancer.
	if tours_row.get_child_count() > 0:
		(tours_row.get_child(0) as Button).grab_focus()


func close() -> void:
	if not is_open:
		return
	is_open = false
	get_tree().paused = false
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
	await tween.finished
	if not is_open:
		visible = false


# Remplit le panneau : un sujet par message déjà vu, puis les boutons des visites guidées.
func _build() -> void:
	# On retire tout de suite les anciens éléments (queue_free seul les laisse en place jusqu'à la fin de l'image).
	for child in topics_grid.get_children() + tours_row.get_children():
		child.get_parent().remove_child(child)
		child.queue_free()
	var topic_names: Dictionary = texts.get("topics", {})
	for topic in TOPICS:
		if not hints.has(topic) or not Progress.get_flag("tutorial_" + topic):
			continue
		var name_label := Label.new()
		name_label.text = topic_names.get(topic, topic)
		name_label.add_theme_color_override("font_color", GOLD)
		topics_grid.add_child(name_label)
		var text_label := Label.new()
		text_label.text = _fill_keys(_without_prefix(hints[topic].get("text", "")))
		text_label.add_theme_color_override("font_color", TEXT)
		text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text_label.custom_minimum_size.x = 160
		text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		topics_grid.add_child(text_label)
	_add_tour_button(texts.get("tour_journal", ""), _replay_journal)
	if Progress.get_flag("royal_leap_unlocked"):
		_add_tour_button(texts.get("tour_royal_leap", ""), _replay_royal_leap)


# Un message qui commence par son propre titre (ex. « Movement : Move with... ») : on retire ce titre,
# déjà affiché à gauche dans le panneau.
func _without_prefix(text: String) -> String:
	var parts := text.split(" : ", true, 1)
	if parts.size() == 2 and parts[0].length() <= 16:
		return parts[1]
	return text


func _add_tour_button(label: String, action: Callable) -> void:
	var button := Button.new()
	button.text = label
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_color_override("font_color", INK)
	button.add_theme_color_override("font_hover_color", INK)
	button.add_theme_color_override("font_focus_color", INK)
	button.add_theme_color_override("font_pressed_color", INK)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = GOLD if state != "normal" else Color(GOLD, 0.7)
		style.set_corner_radius_all(3)
		style.content_margin_left = 6
		style.content_margin_right = 6
		style.content_margin_top = 1
		style.content_margin_bottom = 1
		button.add_theme_stylebox_override(state, style)
	button.pressed.connect(action)
	tours_row.add_child(button)


# Revoir la visite guidée du panneau des quêtes : on la marque « pas encore vue », puis on ouvre le panneau.
func _replay_journal() -> void:
	await close()
	Progress.set_flag("tutorial_journal", false)
	get_tree().call_group("quest_journal", "open")


# Revoir la visite guidée du Royal Leap.
func _replay_royal_leap() -> void:
	await close()
	Progress.set_flag("tutorial_royal_leap", false)
	get_tree().call_group("royal_leap", "run_tutorial")


# Remplace {keys:ACTION} et {letter:ACTION} par les noms des touches (voir scripts/keys.gd).
func _fill_keys(text: String) -> String:
	var result := text
	for action in InputMap.get_actions():
		if result.contains("{keys:%s}" % action):
			result = result.replace("{keys:%s}" % action, " / ".join(Keys.names(action)))
		if result.contains("{letter:%s}" % action):
			result = result.replace("{letter:%s}" % action, Keys.letter(action))
	return result
