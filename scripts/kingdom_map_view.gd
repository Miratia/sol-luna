# Carte du royaume en grand, ouverte quand le joueur utilise la carte de son inventaire (« Use » sur l'objet
# "kingdom_map", trouvé dans le hall de la fresque). Elle fait partie de l'interface (ajoutée par progress.gd).
# Le jeu est en pause et flouté derrière ; on voit le plan de Deervalor (assets/ui/kingdom_map.png),
# le nom de chaque endroit, et un repère doré qui pulse là où l'on se trouve (« You are here » ; le lieu de
# chaque carte du jeu est dans "map_places" ; pas de repère hors de Deervalor).
# La première fois, un petit encadré explique qu'on peut la regarder quand on veut, et la quête du
# tutoriel "ch1_kingdom_map" se termine quand on la referme.
#   Touche d'action ou Échap : fermer.
# Textes et positions des noms : dialogues/kingdom_map.json.
extends Control

const MAP_FILE := "res://dialogues/kingdom_map.json"
const FONT_MEDIUM := preload("res://assets/ui/fonts/montserrat/Montserrat-Medium.ttf")
const FONT_SEMIBOLD := preload("res://assets/ui/fonts/montserrat/Montserrat-SemiBold.ttf")
const FADE_SECONDS := 0.15
const INK := Color(0.25, 0.16, 0.1)
const PAPER := Color(0.94, 0.88, 0.74)
const GOLD := Color(0.97, 0.84, 0.52)
const TEXT_DIM := Color(0.74, 0.73, 0.7)
# Position de la carte : au centre, ou décalée à gauche pour laisser la place à l'encadré du tutoriel.
const MAP_X_CENTER := 48.0
const MAP_X_EXPLAIN := 6.0
const MAP_ITEM := "kingdom_map"
const QUEST_ID := "ch1_kingdom_map"

signal closed

var data: Dictionary = {}
var is_open: bool = false
# Vrai pendant que l'encadré du tutoriel est affiché.
var explaining: bool = false

@onready var title_label: Label = $Title
@onready var map_rect: TextureRect = $Map
@onready var names: Control = $Map/Names
@onready var marker: TextureRect = $Map/Marker
@onready var footer: HBoxContainer = $Footer
@onready var box: PanelContainer = $Box
@onready var box_title: Label = $Box/Content/Title
@onready var box_text: Label = $Box/Content/Text
@onready var box_buttons: HBoxContainer = $Box/Content/Buttons


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var file := FileAccess.open(MAP_FILE, FileAccess.READ)
	if file != null:
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			data = parsed
	title_label.text = data.get("title", "")
	_build_names()
	# L'inventaire demande à ce nœud s'il peut utiliser la carte (voir scripts/inventory.gd).
	add_to_group("item_user")


# On peut regarder la carte n'importe quand sur une carte du jeu, hors dialogue et scène scriptée.
func can_use_item(item_id: String) -> bool:
	var scene := get_tree().current_scene
	return item_id == MAP_ITEM and not is_open and scene != null and scene.is_in_group("map") \
		and not Dialogue.is_active and not Cutscene.is_playing


# « Use » sur la carte : elle s'ouvre, avec le repère sur le lieu où l'on est. La première fois, l'encadré
# du tutoriel ; quand on la referme, la quête du tutoriel est terminée.
func use_item(_item_id: String) -> void:
	var map_name := get_tree().current_scene.scene_file_path.get_file().get_basename()
	var first_time: bool = not Progress.get_flag("tutorial_kingdom_map")
	Progress.set_flag("tutorial_kingdom_map")
	open(data.get("map_places", {}).get(map_name, ""), first_time)
	if Progress.get_state(QUEST_ID) == Progress.ACTIVE:
		await closed
		Progress.complete_quest(QUEST_ID)


# Ouvre la carte, avec le repère sur le lieu "here_id". "explain" : montrer l'encadré du tutoriel.
func open(here_id: String, explain: bool) -> void:
	if is_open:
		return
	is_open = true
	visible = true
	get_tree().paused = true
	_place_marker(here_id)
	_build_footer()
	explaining = explain
	box.visible = false
	modulate.a = 0.0
	map_rect.position.x = MAP_X_EXPLAIN if explain else MAP_X_CENTER
	map_rect.position.y = 22.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, FADE_SECONDS)
	tween.tween_property(map_rect, "position:y", 18.0, FADE_SECONDS * 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if explain:
		await tween.finished
		_show_explanation()


func close() -> void:
	if not is_open:
		return
	is_open = false
	explaining = false
	get_tree().paused = false
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
	await tween.finished
	if not is_open:
		visible = false
	closed.emit()


func _process(_delta: float) -> void:
	if is_open:
		# Le repère « vous êtes ici » pulse doucement.
		marker.modulate.a = 0.65 + 0.35 * sin(Time.get_ticks_msec() / 200.0)


func _input(event: InputEvent) -> void:
	if not is_open:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		if explaining:
			# Première touche : on range l'encadré et la carte revient au centre ; la suivante la fermera.
			explaining = false
			_build_footer()
			var tween := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tween.tween_property(box, "modulate:a", 0.0, FADE_SECONDS)
			tween.tween_property(map_rect, "position:x", MAP_X_CENTER, FADE_SECONDS * 2.0)
		else:
			close()
	# Aucune touche ne passe au jeu derrière (sinon la touche qui ferme la carte la rouvrirait aussitôt).
	if event is InputEventKey or event is InputEventAction or event is InputEventJoypadButton:
		get_viewport().set_input_as_handled()


# Écrit le nom de chaque endroit sur la carte, centré sur sa position.
func _build_names() -> void:
	for place in data.get("places", []):
		var label := Label.new()
		label.text = place.get("name", "")
		label.add_theme_font_override("font", FONT_SEMIBOLD)
		label.add_theme_font_size_override("font_size", 5)
		label.add_theme_color_override("font_color", INK)
		label.add_theme_color_override("font_outline_color", PAPER)
		label.add_theme_constant_override("outline_size", 2)
		names.add_child(label)
		label.reset_size()
		label.position = Vector2(place.get("x", 0), place.get("y", 0)) - label.size / 2.0


# Pose le repère sur le lieu "here_id" (sa position "pin", sinon celle de son nom).
func _place_marker(here_id: String) -> void:
	marker.visible = false
	for place in data.get("places", []):
		if place.get("id", "") != here_id:
			continue
		var pin: Array = place.get("pin", [place.get("x", 0), place.get("y", 0)])
		# La pointe du repère (en bas, au milieu) touche le point demandé.
		marker.position = Vector2(pin[0], pin[1]) - Vector2(marker.size.x / 2.0, marker.size.y)
		marker.visible = true


# En bas : la légende du repère, et la touche pour fermer.
func _build_footer() -> void:
	for child in footer.get_children():
		footer.remove_child(child)
		child.queue_free()
	if marker.visible:
		var legend := HBoxContainer.new()
		legend.add_theme_constant_override("separation", 3)
		var icon := TextureRect.new()
		icon.texture = marker.texture
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		legend.add_child(icon)
		legend.add_child(_make_label(data.get("you_are_here", ""), FONT_MEDIUM, 6, GOLD))
		footer.add_child(legend)
	footer.add_child(_make_key_hint(Keys.names("ui_cancel")[0] if not Keys.names("ui_cancel").is_empty() else "Esc", data.get("close", "")))


# L'encadré du tutoriel, à droite de la carte (décalée à gauche pour lui laisser la place).
func _show_explanation() -> void:
	if not explaining:
		return
	var tutorial: Dictionary = data.get("tutorial", {})
	box_title.text = tutorial.get("title", "")
	box_text.text = tutorial.get("text", "")
	for child in box_buttons.get_children():
		box_buttons.remove_child(child)
		child.queue_free()
	box_buttons.add_child(_make_key_hint(Keys.letter("interact"), tutorial.get("button", "")))
	box.visible = true
	box.reset_size()
	await get_tree().process_frame
	# À droite de la carte, centré en hauteur sur elle.
	var map_box := map_rect.get_rect()
	box.position = Vector2(map_box.end.x + 4.0, map_box.get_center().y - box.size.y / 2.0)
	box.modulate.a = 0.0
	create_tween().tween_property(box, "modulate:a", 1.0, FADE_SECONDS)


func _make_label(text: String, font: Font, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


# Une touche dans un petit cadre clair, suivie de ce qu'elle fait (ex. « E Got it »).
func _make_key_hint(key: String, text: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	var chip := PanelContainer.new()
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.95, 0.93, 0.88)
	style.set_corner_radius_all(2)
	style.content_margin_left = 2
	style.content_margin_right = 2
	chip.add_theme_stylebox_override("panel", style)
	chip.add_child(_make_label(key, FONT_SEMIBOLD, 5, Color(0.15, 0.17, 0.22)))
	row.add_child(chip)
	row.add_child(_make_label(text, FONT_MEDIUM, 6, TEXT_DIM if not explaining else GOLD))
	return row
