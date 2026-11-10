# L'écran de l'inventaire : la touche I (action "inventory"), le bouton X de la manette ou le bouton du sac
# en haut à gauche l'ouvrent par-dessus le jeu flouté ; le jeu est en pause pendant qu'il est ouvert.
# C'est un livre ouvert (assets/ui/inventory_book.png, fait avec PixelLab), écrit à l'encre brune :
#   - page de gauche : le titre et la grille des objets possédés (avec la quantité pour ceux qui s'empilent) ;
#   - page de droite : l'objet choisi en grand, son nom, sa description et le bouton « Use », grisé quand
#     l'objet ne peut pas être utilisé ici ;
#   - sous le livre : les touches.
# Icônes des objets : assets/ui/items/<id>.png (24 x 24, faites avec PixelLab ; chemin dans dialogues/items.json).
# Touches : les flèches pour choisir un objet, la touche d'action pour l'utiliser, I ou Échap pour fermer.
# Tutoriel : la première fois qu'on l'ouvre avec la carte du royaume, un projecteur montre la grille puis
# le bouton « Use » ("inventory_steps" de dialogues/tutorial.json ; scripts/spotlight_tutorial.gd).
# À la souris : un clic sur un objet le choisit, un clic sur « Use » l'utilise.
# Le contenu vient de l'autoload Inventory (scripts/inventory.gd) ; les textes de dialogues/items.json.
extends Control

const FONT_REGULAR := preload("res://assets/ui/fonts/montserrat/Montserrat-Regular.ttf")
const FONT_MEDIUM := preload("res://assets/ui/fonts/montserrat/Montserrat-Medium.ttf")
const FONT_SEMIBOLD := preload("res://assets/ui/fonts/montserrat/Montserrat-SemiBold.ttf")
const FADE_SECONDS := 0.15
# À l'ouverture, le livre monte de quelques pixels (par pixels entiers) en apparaissant.
const RISE_PIXELS := 6
# Taille d'une case de la grille (pixels), et taille des icônes (pixels ; agrandies sans flou sur la page de droite).
const SLOT_SIZE := 26
const ICON_SIZE := 24
# Couleurs de l'encre sur le parchemin.
const INK := Color(0.27, 0.17, 0.11)
const INK_DIM := Color(0.42, 0.31, 0.22)
const INK_RED := Color(0.48, 0.16, 0.12)
const SLOT := Color(0.58, 0.44, 0.3, 0.16)
const SLOT_SELECTED := Color(0.58, 0.44, 0.3, 0.32)
const SLOT_BORDER := Color(0.48, 0.34, 0.22, 0.55)
const BUTTON := Color(0.55, 0.2, 0.14)
const BUTTON_TEXT := Color(0.98, 0.93, 0.82)
const BUTTON_OFF := Color(0.6, 0.5, 0.4, 0.5)
# Texte des touches, sous le livre (sur le jeu flouté).
const TEXT_DIM := Color(0.86, 0.84, 0.8)

var is_open: bool = false
# Objet choisi (son identifiant), et les objets de la grille dans l'ordre.
var selected: String = ""
var shown_items: Array[String] = []
# Le bouton « Use » et le message affiché dessous (construits avec la fiche de l'objet).
var use_button: PanelContainer = null
var status_label: Label = null

@onready var book: Control = $Book
@onready var heading: Label = $Book/Heading
@onready var grid: GridContainer = $Book/Grid
@onready var empty_label: Label = $Book/Empty
@onready var detail: VBoxContainer = $Book/Detail
@onready var footer: HBoxContainer = $Footer
@onready var tutorial: Control = $Tutorial
# Hauteur du livre quand il est en place (il monte jusque-là à l'ouverture).
@onready var book_top: float = $Book.position.y


func _ready() -> void:
	# L'écran marche même quand le jeu est en pause (c'est lui qui la met).
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	Inventory.changed.connect(func(): if is_open: _refresh())
	add_to_group("inventory_screen")


# On peut ouvrir l'inventaire sur une carte, hors dialogue, hors scène scriptée, et si rien d'autre
# n'a mis le jeu en pause (panneau des quêtes, aide, voyage rapide, bandeau...).
func can_open() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.is_in_group("map") and not Dialogue.is_active \
		and not Cutscene.is_playing and not get_tree().paused and not Game.is_changing_map


func toggle() -> void:
	if is_open:
		close()
	elif can_open():
		open()


func open() -> void:
	if is_open:
		return
	is_open = true
	visible = true
	get_tree().paused = true
	# Les textes sont posés à l'ouverture : l'écran est créé avant que l'inventaire n'ait lu items.json.
	heading.text = Inventory.ui_texts.get("title", "")
	empty_label.text = Inventory.ui_texts.get("empty", "")
	_build_footer()
	_refresh()
	# Le livre apparaît en fondu et monte de quelques pixels (pixels entiers : pas de flou).
	modulate.a = 0.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, FADE_SECONDS)
	tween.tween_method(_set_book_offset, RISE_PIXELS, 0, FADE_SECONDS * 1.5)
	# La première fois avec la carte : la carte est choisie, et le tutoriel montre la grille puis « Use ».
	if Inventory.has_item("kingdom_map") and not Progress.get_flag("tutorial_inventory_tour"):
		selected = "kingdom_map"
		_refresh()
		await tween.finished
		tutorial.start(self, tutorial.load_steps("inventory_steps"), "tutorial_inventory_tour")


func _set_book_offset(offset: int) -> void:
	book.position.y = book_top + offset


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


func _unhandled_input(event: InputEvent) -> void:
	if not is_open and event.is_action_pressed("inventory") and can_open():
		get_viewport().set_input_as_handled()
		open()


func _input(event: InputEvent) -> void:
	# Pendant le tutoriel, ses touches ne vont pas au livre.
	if not is_open or tutorial.running:
		return
	if event.is_action_pressed("inventory") or event.is_action_pressed("ui_cancel"):
		close()
	elif event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		_move_selection(-1)
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		_move_selection(1)
	elif event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_move_selection(-grid.columns)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_move_selection(grid.columns)
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_use_selected()
	else:
		return
	get_viewport().set_input_as_handled()


func _move_selection(step: int) -> void:
	if shown_items.is_empty():
		return
	var index := shown_items.find(selected) + step
	# En haut ou en bas de la grille : on reste sur place plutôt que de sauter ailleurs.
	if index < 0 or index >= shown_items.size():
		return
	selected = shown_items[index]
	_refresh()


# Utilise l'objet choisi : l'écran se ferme, puis l'objet fait son effet (ex. la carte s'ouvre).
# S'il ne peut pas être utilisé ici, un message clignote sous le bouton.
func _use_selected() -> void:
	if selected == "":
		return
	if not Inventory.can_use(selected):
		if status_label != null:
			status_label.text = Inventory.ui_texts.get("cannot_use", "")
			status_label.modulate.a = 0.2
			create_tween().tween_property(status_label, "modulate:a", 1.0, 0.25)
		return
	var item_id := selected
	await close()
	Inventory.use_item(item_id)


# Zone de l'écran à éclairer pour une étape du tutoriel (voir scripts/spotlight_tutorial.gd).
func tutorial_target_rect(target: String) -> Rect2:
	match target:
		"grid":
			return grid.get_global_rect()
		"use":
			if use_button != null:
				return detail.get_global_rect()
	return Rect2()


# ---------- Construction du contenu ----------

func _refresh() -> void:
	shown_items.clear()
	for item_id in Inventory.items:
		shown_items.append(item_id)
	if not shown_items.has(selected):
		selected = shown_items[0] if not shown_items.is_empty() else ""
	empty_label.visible = shown_items.is_empty()
	_clear(grid)
	for item_id in shown_items:
		grid.add_child(_make_slot(item_id))
	_build_detail()


# Une case de la grille : l'icône de l'objet, sa quantité s'il y en a plusieurs, un bord clair si elle est choisie.
func _make_slot(item_id: String) -> Control:
	var slot := Panel.new()
	slot.custom_minimum_size = Vector2(SLOT_SIZE, SLOT_SIZE)
	slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	# Un emplacement dessiné sur la page : un fond un peu plus foncé que le parchemin et un bord à l'encre ;
	# l'objet choisi a un fond plus marqué et un bord rouge.
	var style := StyleBoxFlat.new()
	style.bg_color = SLOT_SELECTED if item_id == selected else SLOT
	style.set_corner_radius_all(2)
	style.set_border_width_all(1)
	style.border_color = INK_RED if item_id == selected else SLOT_BORDER
	slot.add_theme_stylebox_override("panel", style)
	var icon := _make_icon(item_id, 1)
	icon.position = Vector2(1, 1)
	slot.add_child(icon)
	var count := Inventory.get_count(item_id)
	if count > 1:
		var label := _make_label(str(count), FONT_SEMIBOLD, 6, BUTTON_TEXT)
		label.add_theme_color_override("font_shadow_color", INK)
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.position = Vector2(0, SLOT_SIZE - 9)
		label.size = Vector2(SLOT_SIZE - 2, 8)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(label)
	slot.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			selected = item_id
			_refresh())
	return slot


# La fiche de l'objet choisi : image en grand, nom, description, bouton « Use », message.
func _build_detail() -> void:
	_clear(detail)
	use_button = null
	status_label = null
	if selected == "":
		return
	var definition: Dictionary = Inventory.definitions.get(selected, {})
	# L'objet en grand (deux fois sa taille, sans flou), au milieu de la page.
	var big_icon := _make_icon(selected, 2)
	big_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	detail.add_child(big_icon)
	var count := Inventory.get_count(selected)
	var title: String = definition.get("name", selected)
	if count > 1:
		title += "  x%d" % count
	var name_label := _make_label(title, FONT_SEMIBOLD, 8, INK_RED, true)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.add_child(name_label)
	detail.add_child(_make_label(definition.get("description", ""), FONT_REGULAR, 6, INK, true))

	# Le bouton « Use » : doré quand l'objet peut être utilisé ici, grisé sinon.
	var usable := Inventory.can_use(selected)
	use_button = PanelContainer.new()
	use_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	use_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if usable else Control.CURSOR_ARROW
	var style := StyleBoxFlat.new()
	style.bg_color = BUTTON if usable else BUTTON_OFF
	style.set_corner_radius_all(2)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	use_button.add_theme_stylebox_override("panel", style)
	var use_label := _make_label(Inventory.ui_texts.get("use", ""), FONT_SEMIBOLD, 7, BUTTON_TEXT if usable else Color(0.97, 0.93, 0.85, 0.75))
	use_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	use_button.add_child(use_label)
	use_button.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_use_selected())
	detail.add_child(use_button)
	status_label = _make_label("", FONT_MEDIUM, 6, INK_DIM, true)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.add_child(status_label)


func _build_footer() -> void:
	_clear(footer)
	var hints := [
		[Keys.letter("move_up") + " " + Keys.letter("move_left") + " " + Keys.letter("move_down") + " " + Keys.letter("move_right"), "keys_select"],
		[Keys.letter("interact"), "keys_use"],
		[Keys.letter("inventory"), "keys_close"],
	]
	for hint in hints:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 3)
		row.add_child(_make_key_chip(hint[0]))
		row.add_child(_make_label(Inventory.ui_texts.get(hint[1], ""), FONT_MEDIUM, 6, TEXT_DIM))
		footer.add_child(row)


# ---------- Petits éléments ----------

# L'icône d'un objet (24 x 24), agrandie "icon_scale" fois sans flou.
func _make_icon(item_id: String, icon_scale: int) -> TextureRect:
	var icon := TextureRect.new()
	var path: String = Inventory.definitions.get(item_id, {}).get("icon", "")
	if path != "" and ResourceLoader.exists(path):
		icon.texture = load(path)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE) * icon_scale
	icon.size = icon.custom_minimum_size
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _make_label(text: String, font: Font, font_size: int, color: Color, wrap := false) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("line_spacing", -1)
	return label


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
