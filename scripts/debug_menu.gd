# Menu de TEST « Aller à… » : la touche ² (en haut à gauche du clavier, sous Échap ; « ` » sur un clavier
# QWERTY) ou F9 ouvre une liste de points de départ (debug/checkpoints.json).
# En choisir un remet la partie à zéro, met les quêtes, drapeaux, valeur, objets et cartes visitées
# de ce moment de l'histoire, puis place le joueur sur la bonne carte : on peut tester une scène
# sans rejouer tout le début.
# Il n'existe que quand on lance le jeu depuis Godot (OS.is_debug_build(), voir progress.gd) :
# jamais dans le jeu exporté. Textes en français : c'est un outil pour l'équipe, pas pour les joueurs.
#   ² ou F9 : ouvrir / fermer.   Flèches (ou ZQSD) : choisir.   Touche d'action : y aller.   Échap : fermer.
# (Sur beaucoup de portables, F9 coupe le son : il faut Fn + F9. D'où la touche ², toujours à portée.)
extends Control

const DATA_FILE := "res://debug/checkpoints.json"
const FONT := preload("res://assets/ui/fonts/montserrat/Montserrat-Medium.ttf")
const GOLD := Color(0.97, 0.84, 0.52)

var data: Dictionary = {}
var checkpoints: Array = []
var selected: int = 0
var is_open: bool = false

var panel: PanelContainer
var list: VBoxContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var file := FileAccess.open(DATA_FILE, FileAccess.READ)
	if file != null:
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			data = parsed
	checkpoints = data.get("checkpoints", [])
	_build()


func _build() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.1, 0.15, 0.97)
	style.border_color = Color(0.9, 0.4, 0.4)
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(6)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	panel.add_child(column)
	column.add_child(_make_label("TEST : aller à… (touche ²)", GOLD, 7))
	list = VBoxContainer.new()
	list.add_theme_constant_override("separation", 1)
	column.add_child(list)
	for checkpoint in checkpoints:
		list.add_child(_make_label(checkpoint.get("name", ""), Color.WHITE, 6))
	column.add_child(_make_label("Flèches : choisir   E : y aller   Échap : fermer", Color(0.7, 0.7, 0.7), 5))


func _make_label(text: String, color: Color, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event.physical_keycode == KEY_QUOTELEFT or event.keycode == KEY_F9):
		get_viewport().set_input_as_handled()
		if is_open:
			_close()
		elif not Dialogue.is_active and not Cutscene.is_playing and not get_tree().paused and not Game.is_changing_map:
			_open()
		return
	if not is_open:
		return
	if event.is_action_pressed("ui_cancel"):
		_close()
	elif event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_select(selected - 1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_select(selected + 1)
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_go(checkpoints[selected])
	if event is InputEventKey or event is InputEventAction:
		get_viewport().set_input_as_handled()


func _open() -> void:
	if checkpoints.is_empty():
		return
	is_open = true
	visible = true
	get_tree().paused = true
	_select(selected)
	panel.reset_size()
	panel.position = ((size - panel.size) / 2.0).round()


func _close() -> void:
	is_open = false
	visible = false
	get_tree().paused = false


func _select(index: int) -> void:
	selected = wrapi(index, 0, checkpoints.size())
	for i in list.get_child_count():
		var label := list.get_child(i) as Label
		label.add_theme_color_override("font_color", GOLD if i == selected else Color.WHITE)
		label.text = ("> " if i == selected else "   ") + String(checkpoints[i].get("name", ""))


# Remet la partie dans l'état du point de départ, puis change de carte.
func _go(checkpoint: Dictionary) -> void:
	_close()
	Progress.reset()
	for quest_id in checkpoint.get("done", []):
		Progress.quest_states[quest_id] = Progress.DONE
		Progress.quest_counts[quest_id] = Progress.get_goal(quest_id)
	for quest_id in checkpoint.get("active", []):
		Progress.quest_states[quest_id] = Progress.ACTIVE
		Progress.quest_counts[quest_id] = 0
	# Quêtes en cours déjà avancées (ex. 2 villageois interrogés sur 5) : "counts" {"<quête>": <nombre>}.
	var counts: Dictionary = checkpoint.get("counts", {})
	for quest_id in counts:
		Progress.quest_counts[quest_id] = int(counts[quest_id])
	var flag_names: Array = checkpoint.get("flags", []).duplicate()
	if checkpoint.get("skip_tutorials", true):
		flag_names.append_array(data.get("common", {}).get("flags", []))
	for flag_name in flag_names:
		Progress.set_flag(flag_name)
	for item_id in checkpoint.get("items", []):
		# Objets de l'inventaire ("item_counts" : quantité des objets qui s'empilent, 1 par défaut).
		Inventory.add_item(item_id, int(checkpoint.get("item_counts", {}).get(item_id, 1)), false)
	for map_name in checkpoint.get("visited", []):
		Progress.visit_map(map_name)
	Progress.valor = int(checkpoint.get("valor", 0))
	Progress.quests_changed.emit()
	Progress.valor_changed.emit(0)
	Game.change_map("res://scenes/maps/%s.tscn" % checkpoint.get("map", ""), checkpoint.get("spawn", ""))
