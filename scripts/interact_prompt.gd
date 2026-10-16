# Petit mot affiché à côté de ce avec quoi le joueur peut interagir, ex. « E › Talk » à côté d'un PNJ,
# « E › Search » devant une étagère à fouiller, « E › Look » devant la carte du royaume.
# Les objets concernés sont dans le groupe "interactable" et ont deux fonctions :
#   prompt_kind()   -> "talk", "search", "look"... ou "" quand on ne peut pas interagir en ce moment ;
#   prompt_anchor() -> le point (dans la carte) à droite duquel le mot s'affiche.
# Un seul mot à la fois : celui de l'objet le plus proche du joueur. Caché pendant les dialogues,
# les scènes scriptées et quand le jeu est en pause. Textes : "prompt_<kind>" dans quests.json ("ui").
# Ce nœud est ajouté au-dessus du jeu par progress.gd.
extends Control

const FONT_MEDIUM := preload("res://assets/ui/fonts/montserrat/Montserrat-Medium.ttf")
const FONT_SEMIBOLD := preload("res://assets/ui/fonts/montserrat/Montserrat-SemiBold.ttf")
const GOLD := Color(0.97, 0.84, 0.52)
const TEXT := Color(0.96, 0.95, 0.92)
const APPEAR_SECONDS := 0.15

# Objet dont le mot est affiché en ce moment, et le mot (pour savoir quand il change).
var current: Node2D = null
var current_kind: String = ""

var pill: PanelContainer
var key_label: Label
var word_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	pill.visible = false


# La pastille : [touche] › mot, sur un fond sombre arrondi avec un fin bord doré.
func _build() -> void:
	pill = PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.1, 0.15, 0.82)
	style.border_color = Color(GOLD, 0.45)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 2
	style.content_margin_right = 5
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	pill.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	pill.add_child(row)

	var chip := PanelContainer.new()
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var chip_style := StyleBoxFlat.new()
	chip_style.bg_color = Color(0.95, 0.93, 0.88)
	chip_style.set_corner_radius_all(3)
	chip_style.content_margin_left = 2
	chip_style.content_margin_right = 2
	chip.add_theme_stylebox_override("panel", chip_style)
	key_label = _make_label(FONT_SEMIBOLD, 5, Color(0.15, 0.17, 0.22))
	chip.add_child(key_label)
	row.add_child(chip)

	var arrow := _make_label(FONT_SEMIBOLD, 7, GOLD)
	arrow.text = "›"
	row.add_child(arrow)
	word_label = _make_label(FONT_MEDIUM, 6, TEXT)
	row.add_child(word_label)
	add_child(pill)


func _make_label(font: Font, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _process(_delta: float) -> void:
	var target := _nearest_target()
	if target == null:
		current = null
		current_kind = ""
		pill.visible = false
		return
	var kind: String = target.prompt_kind()
	if target != current or kind != current_kind:
		# Nouveau mot : il apparaît en fondu en glissant un peu vers la droite.
		current = target
		current_kind = kind
		key_label.text = Keys.letter("interact")
		word_label.text = Progress.ui_texts.get("prompt_" + kind, kind)
		pill.visible = true
		pill.reset_size()
		pill.modulate.a = 0.0
		create_tween().tween_property(pill, "modulate:a", 1.0, APPEAR_SECONDS)
	# Position à l'écran du point donné par l'objet (la caméra est prise en compte), centrée en hauteur.
	var point: Vector2 = get_viewport().get_canvas_transform() * target.prompt_anchor()
	var spot := point - Vector2(0, pill.size.y / 2.0)
	spot.x += (1.0 - pill.modulate.a) * -3.0
	# Toujours entièrement à l'écran.
	spot.x = clampf(spot.x, 2.0, size.x - pill.size.x - 2.0)
	spot.y = clampf(spot.y, 2.0, size.y - pill.size.y - 2.0)
	pill.position = spot.round()


# L'objet le plus proche du joueur avec lequel on peut interagir en ce moment (sinon null).
func _nearest_target() -> Node2D:
	if Dialogue.is_active or Cutscene.is_playing or get_tree().paused:
		return null
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return null
	var best: Node2D = null
	var best_distance := INF
	for node in get_tree().get_nodes_in_group("interactable"):
		if not node.has_method("prompt_kind") or node.prompt_kind() == "":
			continue
		var distance: float = player.global_position.distance_squared_to(node.global_position)
		if distance < best_distance:
			best = node
			best_distance = distance
	return best
