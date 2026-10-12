# Écran de choix du jumeau jouable (Sol ou Luna), après la cinématique d'ouverture.
# Les textes (question, noms) sont lus dans dialogues/twin_choice.json.
#   ← / → (ou Q / D) : changer de jumeau      Espace / Entrée : confirmer
extends Control

const TEXTS_FILE := "res://dialogues/twin_choice.json"
# Scène lancée après le choix.
const NEXT_SCENE := "res://scenes/maps/fresco_hall.tscn"

# Couleurs appliquées aux jumeaux : normal pour celui qui est sélectionné, assombri pour l'autre.
const SELECTED_COLOR := Color(1, 1, 1)
const UNSELECTED_COLOR := Color(0.35, 0.35, 0.45)
# Couleur du nom du jumeau sélectionné.
const SELECTED_NAME_COLOR := Color(1, 0.85, 0.4)

# Les deux jumeaux, dans l'ordre de l'écran (gauche puis droite).
# Chaque identifiant correspond à un nœud enfant de "Twins" et à une entrée du JSON.
const TWIN_IDS := ["sol", "luna"]

# Numéro du jumeau sélectionné dans TWIN_IDS (0 = Sol, à gauche).
var selected: int = 0
# Vrai une fois le choix confirmé : on ignore alors les touches.
var is_done: bool = false

# Raccourcis vers les nœuds de la scène.
@onready var question_label: Label = $Question
@onready var twin_nodes: Array = [$Twins/Sol, $Twins/Luna]


func _ready() -> void:
	load_texts()
	update_selection()


func _unhandled_input(event: InputEvent) -> void:
	if is_done:
		return
	# "ui_left" / "ui_right" : flèches. "move_left" / "move_right" : nos actions (Q / D aussi).
	if event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		selected = 0
		update_selection()
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		selected = 1
		update_selection()
	elif event.is_action_pressed("ui_accept"):
		confirm()


# Lit le JSON et écrit la question et les noms dans les Labels.
func load_texts() -> void:
	var file := FileAccess.open(TEXTS_FILE, FileAccess.READ)
	if file == null:
		push_error("Impossible d'ouvrir " + TEXTS_FILE)
		return
	var data = JSON.parse_string(file.get_as_text())
	if data == null:
		push_error("Fichier JSON invalide : " + TEXTS_FILE)
		return
	question_label.text = data.get("question", "")
	for i in TWIN_IDS.size():
		var twin_data: Dictionary = data["twins"].get(TWIN_IDS[i], {})
		twin_nodes[i].get_node("Name").text = twin_data.get("name", "")


# Met en avant le jumeau sélectionné et assombrit l'autre.
func update_selection() -> void:
	for i in twin_nodes.size():
		var is_selected := i == selected
		var portrait: TextureRect = twin_nodes[i].get_node("Portrait")
		var name_label: Label = twin_nodes[i].get_node("Name")
		# "modulate" teinte un nœud : blanc = couleurs d'origine, gris = assombri.
		portrait.modulate = SELECTED_COLOR if is_selected else UNSELECTED_COLOR
		name_label.modulate = SELECTED_NAME_COLOR if is_selected else UNSELECTED_COLOR


# Confirme le choix : on le retient dans le gestionnaire Game, puis on lance le jeu.
func confirm() -> void:
	is_done = true
	Game.chosen_twin = TWIN_IDS[selected]
	Game.change_map(NEXT_SCENE, "")
