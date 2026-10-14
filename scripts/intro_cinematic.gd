# Cinématique d'ouverture : une suite de "tableaux" décrits dans dialogues/intro.json.
# Chaque tableau :
#   - des calques ("layers") : une image (ou une couleur unie) qui glisse doucement de "from" à "to"
#     pendant le tableau. Les calques lointains bougent peu, les proches bougent plus : c'est la
#     parallaxe, qui donne une impression de profondeur ;
#   - des textes ("captions") affichés l'un après l'autre en bas de l'écran, lettre par lettre ;
#   - une transition d'entrée : "crossfade" (fondu enchaîné) ou "black" (passage par le noir).
# Espace / Entrée : afficher tout le texte, puis passer à la suite.  Échap : passer la cinématique.
# Sans appui, la suite arrive toute seule ("auto_advance_seconds" après la fin d'un texte).
extends Control

const INTRO_FILE := "res://dialogues/intro.json"
# Scène lancée à la fin de la cinématique.
const NEXT_SCENE := "res://scenes/ui/twin_choice.tscn"
# Vitesse d'écriture des textes, en lettres par seconde.
const LETTERS_PER_SECOND := 30.0
# Durée du fondu enchaîné entre deux tableaux, en secondes.
const CROSSFADE_SECONDS := 1.0
# Durée minimale d'un tableau (pour le glissement des calques), en secondes.
const MIN_TABLEAU_SECONDS := 4.0

var tableaux: Array = []
# Secondes d'attente après un texte complet avant de continuer tout seul (0 = attendre une touche).
var auto_advance_seconds: float = 3.0
var tableau_index: int = -1
var caption_index: int = 0
var captions: Array = []
# Nombre de lettres affichées (avec une virgule pour avancer en douceur).
var shown_letters: float = 0.0
# Temps passé depuis que le texte en cours est complet.
var hold_time: float = 0.0
# Vrai pendant un passage par le noir : on ignore les touches.
var is_busy: bool = true
# Le tableau affiché (un Control qui contient ses calques).
var current_view: Control = null

@onready var stage: Control = $Stage
@onready var text_box: ColorRect = $TextBox
@onready var text_label: Label = $TextBox/Text


func _ready() -> void:
	_load()
	if tableaux.is_empty():
		push_warning("Aucun tableau dans " + INTRO_FILE)
		finish()
		return
	# L'écran commence noir, puis le premier tableau apparaît en fondu.
	Game.fade_rect.color.a = 1.0
	_build_view(0)
	await Game.fade_to(0.0)
	is_busy = false


func _load() -> void:
	var file := FileAccess.open(INTRO_FILE, FileAccess.READ)
	if file == null:
		push_error("Impossible d'ouvrir " + INTRO_FILE)
		return
	var data = JSON.parse_string(file.get_as_text())
	if data is Dictionary:
		tableaux = data.get("tableaux", [])
		auto_advance_seconds = float(data.get("auto_advance_seconds", 3.0))


# Godot appelle _process() à chaque image ("delta" = temps écoulé depuis la précédente).
func _process(delta: float) -> void:
	if is_busy or tableau_index < 0:
		return
	if not _is_caption_complete():
		shown_letters += LETTERS_PER_SECOND * delta
		text_label.visible_characters = int(shown_letters)
		return
	# Texte complet : on attend un peu, puis on continue tout seul.
	hold_time += delta
	if auto_advance_seconds > 0.0 and hold_time >= auto_advance_seconds:
		_next()


func _unhandled_input(event: InputEvent) -> void:
	if is_busy:
		return
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if not _is_caption_complete():
			text_label.visible_characters = -1   # -1 = tout le texte
			shown_letters = text_label.text.length()
		else:
			_next()
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		finish()


# Passe au texte suivant, ou au tableau suivant, ou termine la cinématique.
func _next() -> void:
	if caption_index + 1 < captions.size():
		_show_caption(caption_index + 1)
	elif tableau_index + 1 < tableaux.size():
		_go_to_tableau(tableau_index + 1)
	else:
		finish()


func _go_to_tableau(index: int) -> void:
	var transition: String = tableaux[index].get("transition", "crossfade")
	if transition == "black":
		is_busy = true
		await Game.fade_to(1.0)
		_build_view(index)
		await Game.fade_to(0.0)
		is_busy = false
	else:
		_build_view(index, true)


# Construit le tableau numéro "index" : ses calques (qui commencent à glisser) et son premier texte.
func _build_view(index: int, crossfade: bool = false) -> void:
	tableau_index = index
	var tableau: Dictionary = tableaux[index]
	captions = tableau.get("captions", [])
	if captions.is_empty():
		captions = [""]   # tableau sans texte : un "texte vide" qui dure le temps d'attente

	var view := Control.new()
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(view)

	# Un tween fait glisser tous les calques en même temps, pendant toute la durée du tableau.
	var seconds := _estimate_seconds(captions)
	var tween: Tween = null   # créé seulement si au moins un calque bouge
	for layer in tableau.get("layers", []):
		var node := _make_layer(layer)
		view.add_child(node)
		if layer.has("from"):
			node.position = _to_vector(layer["from"])
			if tween == null:
				tween = view.create_tween().set_parallel(true)
			tween.tween_property(node, "position", _to_vector(layer.get("to", layer["from"])), seconds)

	# Fondu enchaîné : le nouveau tableau apparaît par-dessus l'ancien, puis l'ancien disparaît.
	var old_view := current_view
	current_view = view
	if old_view != null:
		if crossfade:
			view.modulate.a = 0.0
			var fade := view.create_tween()
			fade.tween_property(view, "modulate:a", 1.0, CROSSFADE_SECONDS)
			fade.tween_callback(old_view.queue_free)
		else:
			old_view.queue_free()
	_show_caption(0)


# Un calque : une image (TextureRect à sa taille réelle) ou une couleur qui remplit l'écran.
func _make_layer(layer: Dictionary) -> Control:
	if layer.has("image") and layer["image"] != "":
		var picture := TextureRect.new()
		picture.texture = load(layer["image"])
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return picture
	var fill := ColorRect.new()
	fill.color = Color(layer.get("color", "#000000"))
	fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return fill


func _show_caption(index: int) -> void:
	caption_index = index
	text_label.text = captions[index]
	text_box.visible = captions[index] != ""
	shown_letters = 0.0
	text_label.visible_characters = 0
	hold_time = 0.0


# Durée estimée d'un tableau : le temps d'écrire et de lire chaque texte.
func _estimate_seconds(texts: Array) -> float:
	var total := 0.0
	for text in texts:
		total += String(text).length() / LETTERS_PER_SECOND + max(auto_advance_seconds, 1.5)
	return max(total, MIN_TABLEAU_SECONDS)


func _is_caption_complete() -> bool:
	return text_label.visible_characters == -1 or text_label.visible_characters >= text_label.text.length()


func _to_vector(values: Array) -> Vector2:
	return Vector2(values[0], values[1])


# Fin de la cinématique : on passe à l'écran de choix (avec le fondu du gestionnaire Game).
func finish() -> void:
	is_busy = true
	Game.change_map(NEXT_SCENE, "")
