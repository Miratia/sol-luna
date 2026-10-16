# Panneau des quêtes (journal) : il glisse depuis la gauche quand on appuie sur Tab ou J
# (ou quand on clique sur le parchemin en haut à gauche). Le jeu est en pause pendant qu'il est ouvert.
#   - Onglets en haut : All / Main / Side / Done (flèches gauche et droite, ou Q et D).
#   - Liste des quêtes rangées par catégorie, avec un écusson de couleur (flèches haut et bas pour choisir).
#   - Sous la quête choisie : son objectif en cours.
#   - En bas : nombre de quêtes en cours et terminées.
# Titres, catégories et textes : dialogues/quests.json ("title", "category", "ui").
extends Control

# Onglets : identifiant -> catégories montrées ("done" = quêtes terminées).
const TABS := ["all", "main", "side", "done"]
const SECTIONS := {"all": ["main", "side", "done"], "main": ["main"], "side": ["side"], "done": ["done"]}
# Image de chaque écusson dans quest_shields.png (7 x 9 chacun).
const SHIELD_INDEX := {"main": 0, "side": 1, "done": 2}
const SHIELDS := preload("res://assets/ui/quest_shields.png")
# Petite police pour les objectifs et les titres de section (même famille, plus fine).
const SMALL_FONT := preload("res://assets/ui/fonts/PixelOperator.ttf")
const SLIDE_SECONDS := 0.15
# Couleurs (parchemin, encre, onglets).
const INK := Color(0.2, 0.14, 0.12)
const INK_LIGHT := Color(0.42, 0.3, 0.22)
const TAB_ON := Color(1.0, 0.85, 0.48)
const TAB_OFF := Color(0.72, 0.6, 0.5)
const HIGHLIGHT := Color(0.95, 0.8, 0.42, 0.85)

var is_open: bool = false
var tab: int = 0
# Quête choisie dans la liste (son identifiant), et la liste des quêtes visibles dans l'onglet.
var selected: String = ""
var visible_quests: Array[String] = []

@onready var sheet: Control = $Sheet
@onready var tab_labels: Array = [$Sheet/Header/All, $Sheet/Header/Main, $Sheet/Header/Side, $Sheet/Header/Done]
@onready var tab_underline: ColorRect = $Sheet/Header/Underline
@onready var list: VBoxContainer = $Sheet/List
@onready var counter: Label = $Sheet/Counter


func _ready() -> void:
	# Le panneau marche même quand le jeu est en pause (c'est lui qui la met).
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	for i in TABS.size():
		tab_labels[i].text = Progress.ui_texts.get("journal_tab_" + TABS[i], "")
	Progress.quests_changed.connect(func(): if is_open: _refresh())


func toggle() -> void:
	if is_open:
		close()
	else:
		open()


func open() -> void:
	if is_open or Dialogue.is_active or Cutscene.is_playing:
		return
	is_open = true
	visible = true
	get_tree().paused = true
	_refresh()
	# Le panneau glisse depuis la gauche.
	sheet.position.x = -sheet.size.x
	create_tween().tween_property(sheet, "position:x", 4.0, SLIDE_SECONDS)


func close() -> void:
	if not is_open:
		return
	is_open = false
	get_tree().paused = false
	var tween := create_tween()
	tween.tween_property(sheet, "position:x", -sheet.size.x, SLIDE_SECONDS)
	await tween.finished
	if not is_open:
		visible = false


func _input(event: InputEvent) -> void:
	if not is_open:
		return
	if event.is_action_pressed("toggle_quests") or event.is_action_pressed("ui_cancel"):
		close()
	elif event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		_change_tab(-1)
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		_change_tab(1)
	elif event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_move_selection(-1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_move_selection(1)
	else:
		return
	get_viewport().set_input_as_handled()


func _change_tab(step: int) -> void:
	tab = wrapi(tab + step, 0, TABS.size())
	selected = ""
	_refresh()


func _move_selection(step: int) -> void:
	if visible_quests.is_empty():
		return
	var index := visible_quests.find(selected)
	selected = visible_quests[clampi(index + step, 0, visible_quests.size() - 1)]
	_refresh()


# Catégorie d'une quête pour le panneau : "done" si elle est terminée, sinon "main" ou "side".
func _category_of(quest_id: String) -> String:
	if Progress.get_state(quest_id) == Progress.DONE:
		return "done"
	return Progress.quest_definitions[quest_id].get("category", "side")


# Reconstruit tout le contenu du panneau (onglets, liste, compteur).
func _refresh() -> void:
	for i in tab_labels.size():
		tab_labels[i].add_theme_color_override("font_color", TAB_ON if i == tab else TAB_OFF)
	tab_underline.position.x = tab_labels[tab].position.x
	tab_underline.size.x = tab_labels[tab].size.x
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()

	# Quêtes visibles, section par section.
	var sections := {}
	for quest_id in Progress.quest_definitions:
		if Progress.get_state(quest_id) == Progress.NOT_STARTED:
			continue
		var category := _category_of(quest_id)
		if category in SECTIONS[TABS[tab]]:
			if not sections.has(category):
				sections[category] = []
			sections[category].append(quest_id)
	visible_quests.clear()
	for category in SECTIONS[TABS[tab]]:
		visible_quests.append_array(sections.get(category, []))
	if not visible_quests.has(selected):
		selected = visible_quests[0] if not visible_quests.is_empty() else ""

	for category in SECTIONS[TABS[tab]]:
		if not sections.has(category):
			continue
		# Titre de section (seulement dans l'onglet "All", où plusieurs catégories sont mélangées).
		if TABS[tab] == "all":
			list.add_child(_make_label(Progress.ui_texts.get("journal_section_" + category, ""), true, INK_LIGHT, HORIZONTAL_ALIGNMENT_CENTER))
		for quest_id in sections[category]:
			list.add_child(_make_row(quest_id, category))
	if visible_quests.is_empty():
		list.add_child(_make_label(Progress.ui_texts.get("journal_empty", ""), true, INK_LIGHT, HORIZONTAL_ALIGNMENT_CENTER))

	var active := 0
	var done := 0
	for quest_id in Progress.quest_definitions:
		match Progress.get_state(quest_id):
			Progress.ACTIVE: active += 1
			Progress.DONE: done += 1
	counter.text = String(Progress.ui_texts.get("journal_counter", "")).format([active, done])


# Une ligne de la liste : écusson + titre ; sous la quête choisie, son objectif.
func _make_row(quest_id: String, category: String) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	var shield := TextureRect.new()
	var atlas := AtlasTexture.new()
	atlas.atlas = SHIELDS
	atlas.region = Rect2(SHIELD_INDEX[category] * 7, 0, 7, 9)
	shield.texture = atlas
	shield.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(shield)
	var title := _make_label(Progress.quest_definitions[quest_id].get("title", quest_id), false, INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	if quest_id == selected:
		# La quête choisie est surlignée, et son objectif est écrit dessous.
		var highlight := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = HIGHLIGHT
		style.content_margin_left = 2
		style.content_margin_right = 2
		highlight.add_theme_stylebox_override("panel", style)
		highlight.add_child(row)
		box.add_child(highlight)
		var text: String
		if category == "done":
			text = Progress.ui_texts.get("journal_section_done", "")
		else:
			text = Progress.get_objective_text(quest_id)
		var objective := _make_label(text, true, INK_LIGHT)
		var indent := MarginContainer.new()
		indent.add_theme_constant_override("margin_left", 12)
		indent.add_child(objective)
		box.add_child(indent)
	else:
		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 2)
		margin.add_child(row)
		box.add_child(margin)
	return box


func _make_label(text: String, small: bool, color: Color, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = align
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("line_spacing", 0)
	if small:
		label.add_theme_font_override("font", SMALL_FONT)
		label.add_theme_font_size_override("font_size", 8)
	return label
