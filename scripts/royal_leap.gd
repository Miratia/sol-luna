# Menu « The Royal Leap » : la carte du monde et le voyage rapide (touche M, action "royal_leap").
# Le jeu est en pause et flouté derrière. On voit :
#   - la carte du monde, avec le nom de chaque région (grisé, avec un cadenas, si elle est hors de la démo) ;
#   - un repère par destination (gris si elle n'est pas encore découverte), et « You are here » ;
#   - à droite, la destination choisie : son nom, le prix du voyage en Valor, la Valor du joueur, un message.
# Choisir : flèches (ou ZQSD), ou la souris (survol). Voyager : touche d'action ou clic, puis « Yes ».
# Fermer : M ou Échap (le joueur n'a pas bougé).
# Règles : il faut avoir découvert la destination (visité sa carte), payer le voyage en Valor (economy.json),
# et ne pas être pendant une quête qui l'interdit ("blocked_during_quests", ex. le tutoriel de la carte du hall).
# Données et textes : dialogues/royal_leap.json.
extends Control

const DATA_FILE := "res://dialogues/royal_leap.json"
const MARKER_TEXTURE := preload("res://assets/ui/map_marker.png")
const LOCK_TEXTURE := preload("res://assets/placeholders/royal_leap_lock.png")

const FONT_MEDIUM := preload("res://assets/ui/fonts/montserrat/Montserrat-Medium.ttf")
const FONT_SEMIBOLD := preload("res://assets/ui/fonts/montserrat/Montserrat-SemiBold.ttf")
const FADE_SECONDS := 0.15
const GOLD := Color(0.97, 0.84, 0.52)
const TEXT := Color(0.96, 0.94, 0.88)
const TEXT_DIM := Color(0.74, 0.73, 0.7)
const RED := Color(0.95, 0.55, 0.5)
const INK := Color(0.25, 0.16, 0.1)
const PAPER := Color(0.94, 0.88, 0.74)
# Repère d'une destination pas encore découverte.
const UNDISCOVERED := Color(0.45, 0.45, 0.48)

var data: Dictionary = {}
# Brume sombre posée sur les régions verrouillées (un dégradé rond, du centre vers le bord).
var fog_texture: GradientTexture2D
var texts: Dictionary = {}
var is_open: bool = false
# Destinations (lues dans le fichier) et le bouton-repère de chacune, dans le même ordre.
var destinations: Array = []
var markers: Array[TextureButton] = []
# Numéro de la destination choisie, et de celle où se trouve le joueur (-1 = aucune).
var selected: int = 0
var here: int = -1
# Vrai pendant la question « Leap to … ? », et le bouton choisi (0 = Yes, 1 = No).
var confirming: bool = false
var choice: int = 0

@onready var title_label: Label = $Title
@onready var map_rect: TextureRect = $Map
@onready var fog_layer: Control = $Map/Fog
@onready var region_layer: Control = $Map/Regions
@onready var marker_layer: Control = $Map/Markers
@onready var here_label: Label = $Map/Here
@onready var info_name: Label = $Info/Content/Name
@onready var info_region: Label = $Info/Content/Region
@onready var info_needed: Label = $Info/Content/Needed/Value
@onready var info_needed_text: Label = $Info/Content/Needed/Text
@onready var info_have: Label = $Info/Content/Have/Value
@onready var info_have_text: Label = $Info/Content/Have/Text
@onready var info_status: Label = $Info/Content/Status
@onready var footer: HBoxContainer = $FooterBox/Footer
@onready var confirm_box: PanelContainer = $Confirm
@onready var confirm_label: Label = $Confirm/Content/Question
@onready var yes_button: Button = $Confirm/Content/Buttons/Yes
@onready var no_button: Button = $Confirm/Content/Buttons/No
@onready var tutorial: Control = $Tutorial
# Ce qu'on cache pendant l'étape du tutoriel qui montre la boussole (pour la voir en haut à gauche).
@onready var menu_parts: Array[CanvasItem] = [$Backdrop, $Title, $Map, $Info, $FooterBox]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	add_to_group("royal_leap")
	var file := FileAccess.open(DATA_FILE, FileAccess.READ)
	if file != null:
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			data = parsed
	texts = data.get("texts", {})
	destinations = data.get("destinations", [])
	title_label.text = texts.get("title", "")
	info_needed_text.text = texts.get("valor_needed", "")
	info_have_text.text = texts.get("your_valor", "")
	here_label.text = texts.get("you_are_here", "")
	fog_texture = _make_fog_texture()
	_build_regions()
	_build_markers()
	yes_button.text = texts.get("yes", "")
	no_button.text = texts.get("no", "")
	yes_button.pressed.connect(_answer.bind(true))
	no_button.pressed.connect(_answer.bind(false))
	yes_button.mouse_entered.connect(_set_choice.bind(0))
	no_button.mouse_entered.connect(_set_choice.bind(1))
	confirm_box.visible = false


# ---------- Ouvrir et fermer ----------

# Le menu ne s'ouvre que s'il est débloqué (tutoriel du départ, drapeau "royal_leap_unlocked"), sur une carte,
# quand rien d'autre n'est en cours (dialogue, scène, autre menu).
func can_open() -> bool:
	var scene := get_tree().current_scene
	return Progress.get_flag("royal_leap_unlocked") and scene != null and scene.is_in_group("map") \
		and not Dialogue.is_active and not Cutscene.is_playing and not get_tree().paused


# Demandé par la boussole en haut à gauche (scripts/quest_hud.gd).
func request_open() -> void:
	if not is_open and can_open():
		open()


func _unhandled_input(event: InputEvent) -> void:
	if not is_open and event.is_action_pressed("royal_leap") and can_open():
		get_viewport().set_input_as_handled()
		open()


func open() -> void:
	is_open = true
	visible = true
	get_tree().paused = true
	# Le joueur est-il sur la carte d'une destination ? (« You are here »)
	var map_name := get_tree().current_scene.scene_file_path.get_file().get_basename()
	here = -1
	for i in destinations.size():
		if destinations[i].get("map", "") == map_name:
			here = i
	confirming = false
	confirm_box.visible = false
	# Les touches sont écrites à l'ouverture (et non au lancement) : elles suivent le clavier du joueur.
	_build_footer()
	_refresh_markers()
	_select(here if here >= 0 else _first_discovered())
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, FADE_SECONDS)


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
	if not is_open or tutorial.running:
		return
	if confirming:
		_confirm_input(event)
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_try_leap(selected)
	elif event.is_action_pressed("royal_leap") or event.is_action_pressed("ui_cancel"):
		close()
	elif event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		_move(Vector2.LEFT)
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		_move(Vector2.RIGHT)
	elif event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_move(Vector2.UP)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_move(Vector2.DOWN)
	else:
		return
	get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if not is_open or markers.is_empty():
		return
	# Le repère choisi pulse doucement.
	var pulse := 1.0 + 0.15 * sin(Time.get_ticks_msec() / 160.0)
	for i in markers.size():
		markers[i].scale = Vector2.ONE * (pulse if i == selected else 1.0)


# ---------- Tutoriel (pendant la scène du départ) ----------

# Débloque le Royal Leap (drapeau "royal_leap_unlocked" : la boussole s'allume), ouvre le menu et montre
# son tutoriel (une fois : drapeau "tutorial_royal_leap"), puis ferme le menu.
# Appelé par scripts/cutscenes/ch1_departure.gd.
func run_tutorial() -> void:
	Progress.set_flag("royal_leap_unlocked")
	if Progress.get_flag("tutorial_royal_leap"):
		return
	open()
	tutorial.start(self, data.get("tutorial_steps", []), "tutorial_royal_leap")
	if tutorial.running:
		await tutorial.finished
	for part in menu_parts:
		part.modulate.a = 1.0
	await close()


# Au début de chaque étape : pour la boussole, on cache le menu pour la voir en haut à gauche.
func tutorial_step(target: String) -> void:
	for part in menu_parts:
		part.modulate.a = 0.0 if target == "icon" else 1.0


# Zone à éclairer pour une étape du tutoriel (en coordonnées de l'écran).
func tutorial_target_rect(target: String) -> Rect2:
	match target:
		"icon":
			var icon := get_tree().get_first_node_in_group("royal_leap_icon") as Control
			return icon.get_global_rect() if icon != null else Rect2()
		"map":
			# Les repères des destinations (avec un peu de marge pour leurs noms).
			var area := Rect2(markers[0].get_global_rect())
			for marker in markers:
				area = area.merge(marker.get_global_rect())
			return area.grow(10)
		"info": return ($Info as Control).get_global_rect()
		"footer": return ($FooterBox as Control).get_global_rect()
	return Rect2()


# ---------- Voyager ----------

# Pourquoi on ne peut pas voyager vers cette destination ("" = on peut).
func leap_problem(index: int) -> String:
	for quest_id in data.get("blocked_during_quests", []):
		if Progress.get_state(quest_id) == Progress.ACTIVE:
			return texts.get("unavailable", "")
	if index == here:
		return texts.get("you_are_here", "")
	if not is_discovered(index):
		return texts.get("undiscovered", "")
	var cost := Progress.get_leap_cost(destinations[index].get("id", ""))
	if not Progress.can_afford(cost):
		return String(texts.get("not_enough", "")).format([cost])
	return ""


# Touche d'action ou clic sur un repère : la question « Leap to … ? », ou le message qui dit pourquoi pas.
func _try_leap(index: int) -> void:
	_select(index)
	if leap_problem(index) != "":
		# Le message clignote pour attirer l'œil.
		info_status.modulate.a = 0.2
		create_tween().tween_property(info_status, "modulate:a", 1.0, 0.25)
		return
	confirming = true
	confirm_label.text = String(texts.get("confirm", "")).format(
		[destinations[index].get("name", ""), Progress.get_leap_cost(destinations[index].get("id", ""))])
	_set_choice(0)
	confirm_box.visible = true


func _confirm_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("royal_leap"):
		_answer(false)
	elif event.is_action_pressed("move_left") or event.is_action_pressed("ui_left") 			or event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		_set_choice(1 - choice)
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_answer(choice == 0)
	else:
		return
	get_viewport().set_input_as_handled()


# Le bouton choisi est doré, l'autre est terne.
func _set_choice(value: int) -> void:
	choice = value
	yes_button.modulate = Color.WHITE if choice == 0 else Color(0.6, 0.6, 0.6)
	no_button.modulate = Color.WHITE if choice == 1 else Color(0.6, 0.6, 0.6)


func _answer(yes: bool) -> void:
	if not confirming:
		return
	confirming = false
	confirm_box.visible = false
	if yes:
		_leap(selected)


# Le voyage : le jeu reprend, l'écran passe au noir (Game.change_map), et le joueur apparaît
# au point d'arrivée de la destination. Le menu se cache quand la nouvelle carte est là.
func _leap(index: int) -> void:
	var destination: Dictionary = destinations[index]
	# Le voyage se paie en Valor (prix dans dialogues/economy.json).
	if not Progress.spend_valor(Progress.get_leap_cost(destination.get("id", ""))):
		return
	is_open = false
	get_tree().paused = false
	get_tree().scene_changed.connect(func(): visible = false, CONNECT_ONE_SHOT)
	Game.change_map("res://scenes/maps/%s.tscn" % destination.get("map", ""), destination.get("spawn", ""))


# ---------- Choisir une destination ----------

func is_discovered(index: int) -> bool:
	return Progress.has_visited(destinations[index].get("unlock_map", ""))


func _first_discovered() -> int:
	for i in destinations.size():
		if is_discovered(i):
			return i
	return 0


# Va à la destination la plus proche dans la direction demandée (dans un cône de 60° de chaque côté).
func _move(direction: Vector2) -> void:
	var from := _marker_point(selected)
	var best := -1
	var best_score := INF
	for i in destinations.size():
		if i == selected:
			continue
		var offset := _marker_point(i) - from
		if offset.length() < 0.5 or offset.normalized().dot(direction) < 0.5:
			continue
		# Plus c'est loin, ou à côté de la direction, moins c'est intéressant.
		var score := offset.length() * (2.0 - offset.normalized().dot(direction))
		if score < best_score:
			best = i
			best_score = score
	if best >= 0:
		_select(best)


func _select(index: int) -> void:
	if destinations.is_empty():
		return
	selected = clampi(index, 0, destinations.size() - 1)
	var destination: Dictionary = destinations[selected]
	var discovered := is_discovered(selected)
	var needed := Progress.get_leap_cost(destination.get("id", ""))
	info_name.text = destination.get("name", "") if discovered else texts.get("unknown_name", "")
	info_region.text = _region_name(destination.get("region", ""))
	info_needed.text = str(needed)
	info_have.text = str(Progress.valor)
	info_have.add_theme_color_override("font_color", TEXT if Progress.valor >= needed else RED)
	# Le message en bas de la fiche : pourquoi on ne peut pas voyager (sinon rien).
	info_status.text = leap_problem(selected)
	_refresh_markers()


# ---------- Construction ----------

# Le nom de chaque région à sa place ("label"). Une région hors de la démo est assombrie (une brume
# sombre sur sa zone "rect"), et son nom est gris, avec un cadenas.
func _build_regions() -> void:
	for region in data.get("regions", []):
		var rect: Array = region.get("rect", [0, 0, 0, 0])
		var label_point: Array = region.get("label", [(rect[0] + rect[2]) / 2.0, (rect[1] + rect[3]) / 2.0])
		var playable: bool = region.get("playable", true)
		if not playable:
			var fog := TextureRect.new()
			fog.texture = fog_texture
			fog.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
			# Un peu plus grande que la zone : le bord de la brume est très doux.
			var zone := Rect2(rect[0], rect[1], rect[2] - rect[0], rect[3] - rect[1]).grow(8)
			fog.position = zone.position
			fog.size = zone.size
			fog_layer.add_child(fog)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 2)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not playable:
			var lock := TextureRect.new()
			lock.texture = LOCK_TEXTURE
			lock.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			lock.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			row.add_child(lock)
		var label := _make_label(region.get("name", ""), FONT_SEMIBOLD, 6, TEXT if playable else Color(0.7, 0.69, 0.68))
		label.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.05))
		label.add_theme_constant_override("outline_size", 3)
		row.add_child(label)
		region_layer.add_child(row)
		row.reset_size()
		row.position = (Vector2(label_point[0], label_point[1]) - row.size / 2.0).round()


func _make_fog_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	gradient.colors = PackedColorArray([Color(0.04, 0.04, 0.07, 0.62), Color(0.04, 0.04, 0.07, 0.45), Color(0.04, 0.04, 0.07, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


# Un bouton-repère par destination : survol = choisir.
func _build_markers() -> void:
	for i in destinations.size():
		var point: Array = destinations[i].get("marker", [0, 0])
		var button := TextureButton.new()
		button.texture_normal = MARKER_TEXTURE
		button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		button.focus_mode = Control.FOCUS_NONE
		button.size = MARKER_TEXTURE.get_size()
		# La pointe du repère (en bas, au milieu) touche le point demandé ; il grandit depuis sa pointe.
		button.position = Vector2(point[0], point[1]) - Vector2(button.size.x / 2.0, button.size.y)
		button.pivot_offset = Vector2(button.size.x / 2.0, button.size.y)
		button.mouse_entered.connect(func(): if not confirming: _select(i))
		button.pressed.connect(func(): if not confirming: _try_leap(i))
		marker_layer.add_child(button)
		markers.append(button)


# Couleur de chaque repère, et « You are here » sous celui du lieu actuel.
func _refresh_markers() -> void:
	for i in markers.size():
		var color := Color.WHITE if is_discovered(i) else UNDISCOVERED
		# Le repère choisi est plus lumineux que les autres.
		markers[i].modulate = color * 1.35 if i == selected else color * Color(0.85, 0.85, 0.85)
	here_label.visible = here >= 0
	if here >= 0:
		here_label.reset_size()
		var point := _marker_point(here)
		here_label.position = (point + Vector2(-here_label.size.x / 2.0, 1)).round()


func _marker_point(index: int) -> Vector2:
	var point: Array = destinations[index].get("marker", [0, 0])
	return Vector2(point[0], point[1])


func _region_name(region_id: String) -> String:
	for region in data.get("regions", []):
		if region.get("id", "") == region_id:
			return region.get("name", "")
	return ""


# En bas : les touches (choisir, voyager, fermer).
func _build_footer() -> void:
	for child in footer.get_children():
		footer.remove_child(child)
		child.queue_free()
	var hints := [
		[Keys.letter("move_up") + Keys.letter("move_left") + Keys.letter("move_down") + Keys.letter("move_right"), "keys_select"],
		[Keys.letter("interact"), "keys_leap"],
		[Keys.letter("royal_leap"), "keys_close"],
	]
	for hint in hints:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 3)
		row.add_child(_make_chip(hint[0]))
		row.add_child(_make_label(texts.get(hint[1], ""), FONT_MEDIUM, 6, TEXT_DIM))
		footer.add_child(row)


func _make_label(text: String, font: Font, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _make_chip(text: String) -> Control:
	var chip := PanelContainer.new()
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.95, 0.93, 0.88)
	style.set_corner_radius_all(2)
	style.content_margin_left = 2
	style.content_margin_right = 2
	chip.add_theme_stylebox_override("panel", style)
	chip.add_child(_make_label(text, FONT_SEMIBOLD, 6, Color(0.15, 0.17, 0.22)))
	return chip
