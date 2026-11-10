# Panneau des quêtes (journal), façon Genshin Impact : Tab ou J (ou le parchemin en haut à gauche)
# l'ouvre par-dessus le jeu flouté ; le jeu est en pause pendant qu'il est ouvert.
#   - En haut : le titre et 4 onglets en icônes (toutes, principales, secondaires, terminées).
#   - À gauche : les quêtes en "cartes", rangées par catégorie (titre + objectif en petit).
#   - À droite : le détail de la quête choisie (lieu, objectif, description, récompense en valeur).
#   - En bas : les touches, et le nombre de quêtes en cours et terminées.
# Touches : haut et bas pour choisir une quête, gauche et droite pour changer d'onglet,
# Tab, J ou Échap pour fermer. Textes : dialogues/quests.json ("title", "location", "description", "ui").
extends Control

# Onglets : identifiant -> catégories montrées ("done" = quêtes terminées).
const TABS := ["all", "main", "side", "done"]
const SECTIONS := {"all": ["main", "side", "done"], "main": ["main"], "side": ["side"], "done": ["done"]}
# Image de chaque icône dans quest_shields.png (7 x 9 chacune).
const ICON_INDEX := {"main": 0, "side": 1, "done": 2, "all": 3}
const ICONS := preload("res://assets/ui/quest_shields.png")
const FONT_REGULAR := preload("res://assets/ui/fonts/montserrat/Montserrat-Regular.ttf")
const FONT_MEDIUM := preload("res://assets/ui/fonts/montserrat/Montserrat-Medium.ttf")
const FONT_SEMIBOLD := preload("res://assets/ui/fonts/montserrat/Montserrat-SemiBold.ttf")
const FADE_SECONDS := 0.15
# Couleurs.
const TEXT := Color(0.96, 0.94, 0.88)
const TEXT_DIM := Color(0.74, 0.73, 0.7)
const GOLD := Color(0.92, 0.8, 0.52)
const CARD := Color(0.22, 0.26, 0.36, 0.92)
const CARD_SELECTED := Color(0.29, 0.34, 0.47, 0.96)
const CARD_DONE := Color(0.2, 0.22, 0.27, 0.85)
const BORDER := Color(0.97, 0.94, 0.84)

var is_open: bool = false
var tab: int = 0
# Quête choisie (son identifiant), et les quêtes visibles dans l'onglet, dans l'ordre de la liste.
var selected: String = ""
var visible_quests: Array[String] = []
# Carte de la quête choisie (pour faire défiler la liste jusqu'à elle).
var selected_card: Control = null

@onready var heading: Label = $Heading
@onready var tabs_box: HBoxContainer = $Tabs
@onready var list: ScrollContainer = $List
@onready var items: VBoxContainer = $List/Items
@onready var detail: VBoxContainer = $Detail
@onready var footer: HBoxContainer = $Footer
@onready var counter: Label = $Counter
@onready var tutorial: Control = $Tutorial


func _ready() -> void:
	# Le panneau marche même quand le jeu est en pause (c'est lui qui la met).
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	heading.text = Progress.ui_texts.get("journal_heading", "")
	Progress.quests_changed.connect(func(): if is_open: _refresh())
	add_to_group("quest_journal")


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
	_build_footer()
	_refresh()
	# Apparition en fondu, la liste glisse un peu depuis la gauche.
	modulate.a = 0.0
	list.position.x = 2.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, FADE_SECONDS)
	tween.tween_property(list, "position:x", 10.0, FADE_SECONDS * 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# La première fois : le tutoriel du panneau (une fois l'apparition finie et la mise en page calculée).
	if not Progress.get_flag("tutorial_journal"):
		await tween.finished
		tutorial.start(self, tutorial.load_steps("journal_steps"), "tutorial_journal")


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


# ---------- Construction du contenu ----------

func _refresh() -> void:
	_build_tabs()
	_clear(items)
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

	selected_card = null
	for category in SECTIONS[TABS[tab]]:
		if not sections.has(category):
			continue
		items.add_child(_make_section_title(category))
		for quest_id in sections[category]:
			items.add_child(_make_card(quest_id, category))
	if visible_quests.is_empty():
		items.add_child(_make_label(Progress.ui_texts.get("journal_empty", ""), FONT_MEDIUM, 6, TEXT_DIM, true))
	_build_detail()

	var active := 0
	var done := 0
	for quest_id in Progress.quest_definitions:
		match Progress.get_state(quest_id):
			Progress.ACTIVE: active += 1
			Progress.DONE: done += 1
	counter.text = String(Progress.ui_texts.get("journal_counter", "")).format([active, done])
	# La liste défile jusqu'à la quête choisie (une fois la mise en page calculée).
	# Pour la première quête, on remonte tout en haut, pour voir aussi le titre de la section.
	if not visible_quests.is_empty() and selected == visible_quests[0]:
		list.set_deferred("scroll_vertical", 0)
	elif selected_card != null:
		list.ensure_control_visible.call_deferred(selected_card)


# Les 4 onglets : une icône chacun, l'onglet actif dans un rond clair souligné.
# Les touches pour changer d'onglet sont rappelées de chaque côté.
func _build_tabs() -> void:
	_clear(tabs_box)
	tabs_box.add_child(_make_key_chip(Keys.letter("move_left")))
	for i in TABS.size():
		var holder := PanelContainer.new()
		holder.custom_minimum_size = Vector2(18, 16)
		var style := StyleBoxFlat.new()
		style.bg_color = Color(1, 1, 1, 0.18) if i == tab else Color(0, 0, 0, 0)
		style.set_corner_radius_all(8)
		style.border_width_bottom = 1 if i == tab else 0
		style.border_color = BORDER
		holder.add_theme_stylebox_override("panel", style)
		var icon := _make_icon(TABS[i])
		icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.modulate = Color.WHITE if i == tab else Color(1, 1, 1, 0.55)
		holder.add_child(icon)
		tabs_box.add_child(holder)
	tabs_box.add_child(_make_key_chip(Keys.letter("move_right")))


func _make_section_title(category: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	var icon := _make_icon(category)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)
	row.add_child(_make_label(Progress.ui_texts.get("journal_section_" + category, ""), FONT_SEMIBOLD, 7, GOLD))
	return row


# Une carte de quête : titre, et objectif en petit. La carte choisie a un contour clair et une flèche.
func _make_card(quest_id: String, category: String) -> Control:
	var is_selected := quest_id == selected
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 1)
	var arrow := _make_label("›" if is_selected else "", FONT_SEMIBOLD, 8, BORDER)
	arrow.custom_minimum_size = Vector2(4, 0)
	row.add_child(arrow)
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = CARD_SELECTED if is_selected else (CARD_DONE if category == "done" else CARD)
	style.set_corner_radius_all(2)
	style.content_margin_left = 6
	style.content_margin_right = 4
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	if is_selected:
		style.set_border_width_all(1)
		style.border_color = BORDER
	card.add_theme_stylebox_override("panel", style)
	var texts := VBoxContainer.new()
	texts.add_theme_constant_override("separation", 0)
	var title_color := TEXT if category != "done" else TEXT_DIM
	texts.add_child(_make_label(Progress.quest_definitions[quest_id].get("title", quest_id), FONT_SEMIBOLD, 7, title_color, true))
	texts.add_child(_make_label(_short_status(quest_id, category), FONT_MEDIUM, 5, TEXT_DIM, true))
	card.add_child(texts)
	row.add_child(card)
	if is_selected:
		selected_card = row
	return row


# Ce qu'on écrit sous le titre d'une carte : l'objectif en cours, ou "Completed".
func _short_status(quest_id: String, category: String) -> String:
	if category == "done":
		return Progress.ui_texts.get("journal_section_done", "")
	return Progress.get_objective_text(quest_id)


# La partie droite : le détail de la quête choisie.
func _build_detail() -> void:
	_clear(detail)
	if selected == "":
		return
	var definition: Dictionary = Progress.quest_definitions[selected]
	var category := _category_of(selected)
	detail.add_child(_make_label(definition.get("title", selected), FONT_SEMIBOLD, 10, TEXT, true))
	var place := HBoxContainer.new()
	place.add_theme_constant_override("separation", 3)
	var pin := _make_icon("all")
	pin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	place.add_child(pin)
	place.add_child(_make_label(definition.get("location", ""), FONT_MEDIUM, 6, GOLD))
	detail.add_child(place)
	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(0, 0.5)
	line.color = Color(BORDER, 0.3)
	detail.add_child(line)
	# L'objectif, dans un encadré.
	var objective_box := PanelContainer.new()
	objective_box.name = "ObjectiveBox"   # le tutoriel du panneau le retrouve par ce nom
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 0.07)
	style.set_corner_radius_all(2)
	style.content_margin_left = 5
	style.content_margin_right = 5
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	objective_box.add_theme_stylebox_override("panel", style)
	objective_box.add_child(_make_label("›  " + _short_status(selected, category), FONT_MEDIUM, 7, TEXT, true))
	detail.add_child(objective_box)
	detail.add_child(_make_label(definition.get("description", ""), FONT_REGULAR, 6, TEXT_DIM, true))
	# La récompense en valeur.
	var reward := Progress.get_quest_reward(selected)
	if reward > 0:
		var reward_row := HBoxContainer.new()
		reward_row.name = "RewardRow"
		reward_row.add_theme_constant_override("separation", 4)
		reward_row.add_child(_make_label(Progress.ui_texts.get("journal_reward", ""), FONT_MEDIUM, 6, TEXT_DIM))
		reward_row.add_child(_make_label("+%d %s" % [reward, Progress.ui_texts.get("valor", "")], FONT_SEMIBOLD, 7, GOLD))
		detail.add_child(reward_row)


# En bas à gauche : les touches (choisir, onglets, fermer).
func _build_footer() -> void:
	_clear(footer)
	var hints := [
		[Keys.letter("move_up") + " " + Keys.letter("move_down"), "journal_keys_select"],
		[Keys.letter("move_left") + " " + Keys.letter("move_right"), "journal_keys_tabs"],
		[Keys.names("toggle_quests")[0], "journal_keys_close"],
	]
	for hint in hints:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 3)
		row.add_child(_make_key_chip(hint[0]))
		row.add_child(_make_label(Progress.ui_texts.get(hint[1], ""), FONT_MEDIUM, 6, TEXT_DIM))
		footer.add_child(row)


# ---------- Tutoriel (scripts/spotlight_tutorial.gd) ----------

# Zone du panneau à éclairer pour une étape du tutoriel (en coordonnées de l'écran).
func tutorial_target_rect(target: String) -> Rect2:
	var node: Control = null
	match target:
		"tabs": node = tabs_box
		"list": node = list
		"detail": node = detail
		"objective": node = detail.get_node_or_null("ObjectiveBox")
		"reward": node = detail.get_node_or_null("RewardRow")
		"footer":
			# Les touches en bas à gauche et le compteur en bas à droite : toute la bande du bas.
			return footer.get_global_rect().merge(counter.get_global_rect())
	if node == null or not node.is_visible_in_tree():
		return Rect2()
	var rect := node.get_global_rect()
	if target == "detail":
		# Pour le détail, on éclaire seulement le titre et le lieu (le haut de la colonne).
		var bottom := rect.position.y
		for child in detail.get_children():
			bottom = child.get_global_rect().end.y
			if child is HBoxContainer:
				break
		rect.size.y = bottom - rect.position.y
	return rect


# ---------- Petits éléments ----------

# "wrap" : le texte passe à la ligne s'il est trop long. À n'utiliser que pour un texte qui a une
# largeur (dans une colonne) : dans une rangée horizontale, Godot lui donnerait une largeur nulle.
func _make_label(text: String, font: Font, size: int, color: Color, wrap := false) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("line_spacing", -1)
	return label


# Une icône de quest_shields.png (en pixel art, agrandie sans flou).
func _make_icon(kind: String) -> TextureRect:
	var atlas := AtlasTexture.new()
	atlas.atlas = ICONS
	atlas.region = Rect2(ICON_INDEX[kind] * 7, 0, 7, 9)
	var icon := TextureRect.new()
	icon.texture = atlas
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return icon


# Une touche dans un petit cadre arrondi (ex. "Q").
func _make_key_chip(text: String) -> Control:
	var chip := PanelContainer.new()
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.95, 0.93, 0.88)
	style.set_corner_radius_all(2)
	style.content_margin_left = 2
	style.content_margin_right = 2
	chip.add_theme_stylebox_override("panel", style)
	var label := _make_label(text, FONT_SEMIBOLD, 6, Color(0.15, 0.17, 0.22))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chip.add_child(label)
	return chip


func _clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
