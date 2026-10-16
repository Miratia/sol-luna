# Tutoriel du panneau des quêtes, montré la première fois qu'on l'ouvre (drapeau "tutorial_journal").
# Étape par étape, tout le panneau s'assombrit SAUF la zone expliquée (le "focus", entourée d'un
# cadre doré qui pulse), et un petit rectangle à côté explique ce que c'est.
#   Touche d'action : étape suivante.   Échap : passer tout le tutoriel.
# Textes : "journal_steps" et "journal_buttons" dans dialogues/tutorial.json.
extends Control

const TUTORIAL_FILE := "res://dialogues/tutorial.json"
# Marge autour de la zone éclairée, et écart entre la zone et le rectangle d'explication.
const PADDING := 3.0
const GAP := 6.0
const MOVE_SECONDS := 0.25

signal finished

# Étapes lues dans tutorial.json : [{"target": ..., "title": ..., "text": ...}, ...].
var steps: Array = []
var buttons_text: Dictionary = {}
var current: int = 0
var running: bool = false
var journal: Control = null
# Rectangle éclairé en ce moment (il glisse d'une zone à l'autre).
var hole := Rect2()

@onready var shade: ColorRect = $Shade
@onready var frame: Panel = $Frame
@onready var box: PanelContainer = $Box
@onready var step_label: Label = $Box/Content/Step
@onready var title_label: Label = $Box/Content/Title
@onready var text_label: Label = $Box/Content/Text
@onready var buttons: HBoxContainer = $Box/Content/Buttons


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var file := FileAccess.open(TUTORIAL_FILE, FileAccess.READ)
	if file != null:
		var data = JSON.parse_string(file.get_as_text())
		if data is Dictionary:
			steps = data.get("journal_steps", [])
			buttons_text = data.get("journal_buttons", {})


# Lance le tutoriel sur le panneau "journal_node" (une seule fois dans la partie).
func start(journal_node: Control) -> void:
	if running or Progress.get_flag("tutorial_journal") or steps.is_empty():
		return
	journal = journal_node
	running = true
	visible = true
	current = 0
	hole = Rect2(size / 2.0, Vector2.ZERO)
	_show_step(true)


func _process(_delta: float) -> void:
	if not running:
		return
	# Le cadre doré pulse doucement.
	frame.modulate.a = 0.6 + 0.4 * sin(Time.get_ticks_msec() / 250.0)
	var material := shade.material as ShaderMaterial
	material.set_shader_parameter("area_size", size)
	material.set_shader_parameter("hole", Vector4(hole.position.x, hole.position.y, hole.size.x, hole.size.y))
	frame.position = hole.position
	frame.size = hole.size


# Le tutoriel passe avant le panneau : ses touches ne vont pas au panneau.
func _input(event: InputEvent) -> void:
	if not running:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_next()
	elif event.is_action_pressed("ui_cancel"):
		_finish()
	if event is InputEventKey:
		get_viewport().set_input_as_handled()


func _next() -> void:
	current += 1
	if current >= steps.size():
		_finish()
	else:
		_show_step(false)


func _finish() -> void:
	running = false
	visible = false
	Progress.set_flag("tutorial_journal")
	finished.emit()


# Affiche l'étape "current" : la zone éclairée glisse vers sa cible, puis le rectangle se place à côté.
func _show_step(first: bool) -> void:
	var step: Dictionary = steps[current]
	var target := _target_rect(step.get("target", ""))
	if target.size == Vector2.ZERO:
		# Zone absente (ex. pas de récompense pour cette quête) : on passe à l'étape suivante.
		_next()
		return
	target = target.grow(PADDING)
	step_label.text = "%d / %d" % [current + 1, steps.size()]
	title_label.text = step.get("title", "")
	text_label.text = step.get("text", "")
	_build_buttons(current == steps.size() - 1)
	if first:
		hole = target
	else:
		create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).tween_method(_set_hole, hole, target, MOVE_SECONDS)
	# Le rectangle d'explication prend sa taille, puis on le place à côté de la zone.
	box.reset_size()
	await get_tree().process_frame
	box.position = _box_position(target, box.size)


func _set_hole(rect: Rect2) -> void:
	hole = rect


# Zone du panneau à éclairer pour une cible donnée (en coordonnées de l'écran).
func _target_rect(target: String) -> Rect2:
	var node: Control = null
	match target:
		"tabs": node = journal.tabs_box
		"list": node = journal.list
		"detail": node = journal.detail
		"objective": node = journal.detail.get_node_or_null("ObjectiveBox")
		"reward": node = journal.detail.get_node_or_null("RewardRow")
		"footer":
			# Les touches en bas à gauche et le compteur en bas à droite : toute la bande du bas.
			var keys: Rect2 = journal.footer.get_global_rect()
			return keys.merge(journal.counter.get_global_rect())
	if node == null or not node.is_visible_in_tree():
		return Rect2()
	var rect := node.get_global_rect()
	if target == "detail":
		# Pour le détail, on éclaire seulement le titre et le lieu (le haut de la colonne).
		var bottom := rect.position.y
		for child in journal.detail.get_children():
			bottom = child.get_global_rect().end.y
			if child is HBoxContainer:
				break
		rect.size.y = bottom - rect.position.y
	return rect


# Place le rectangle d'explication à droite de la zone s'il y a la place, sinon à gauche,
# sinon en dessous ou au-dessus ; il reste toujours entièrement à l'écran.
func _box_position(target: Rect2, box_size: Vector2) -> Vector2:
	var screen := size
	var candidates := [
		Vector2(target.end.x + GAP, target.position.y),
		Vector2(target.position.x - GAP - box_size.x, target.position.y),
		Vector2(target.position.x, target.end.y + GAP),
		Vector2(target.position.x, target.position.y - GAP - box_size.y),
	]
	for spot in candidates:
		if spot.x >= 2 and spot.y >= 2 and spot.x + box_size.x <= screen.x - 2 and spot.y + box_size.y <= screen.y - 2:
			return spot
	return Vector2(clampf(candidates[2].x, 2, screen.x - box_size.x - 2), clampf(candidates[2].y, 2, screen.y - box_size.y - 2))


# Les deux boutons en bas du rectangle : "Skip" (Échap) et "Next" (ou "Done" à la dernière étape).
func _build_buttons(last: bool) -> void:
	for child in buttons.get_children():
		buttons.remove_child(child)
		child.queue_free()
	if not last:
		buttons.add_child(_make_button(Keys.names("ui_cancel")[0] if not Keys.names("ui_cancel").is_empty() else "Esc", buttons_text.get("skip", "")))
	buttons.add_child(_make_button(Keys.letter("interact"), buttons_text.get("done" if last else "next", "")))


func _make_button(key: String, text: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	var chip := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.95, 0.93, 0.88)
	style.set_corner_radius_all(2)
	style.content_margin_left = 2
	style.content_margin_right = 2
	chip.add_theme_stylebox_override("panel", style)
	var key_label := Label.new()
	key_label.text = key
	key_label.add_theme_font_size_override("font_size", 5)
	key_label.add_theme_color_override("font_color", Color(0.15, 0.17, 0.22))
	chip.add_child(key_label)
	row.add_child(chip)
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 6)
	label.add_theme_color_override("font_color", Color(0.97, 0.84, 0.52))
	row.add_child(label)
	return row
