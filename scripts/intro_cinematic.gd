# Cinématique d'ouverture : une suite de diapositives (une image, un texte facultatif).
# Le contenu est lu dans dialogues/intro.json : on peut ajouter, retirer ou réordonner
# des diapositives sans toucher à ce script.
#   Espace / Entrée : diapositive suivante      Échap : passer toute la cinématique
extends Control

# Fichier qui décrit les diapositives.
const SLIDES_FILE := "res://dialogues/intro.json"
# Scène lancée à la fin de la cinématique.
const NEXT_SCENE := "res://scenes/maps/fresco_hall.tscn"

# Liste des diapositives lues dans le fichier JSON.
var slides: Array = []
# Numéro de la diapositive affichée (0 = la première).
var current: int = 0
# Vrai pendant un fondu : on ignore alors les touches.
var is_busy: bool = false

# Raccourcis vers les nœuds de la scène.
@onready var background: ColorRect = $Background
@onready var picture: TextureRect = $Picture
@onready var text_box: ColorRect = $TextBox
@onready var text_label: Label = $TextBox/Text


func _ready() -> void:
	slides = load_slides()
	if slides.is_empty():
		push_warning("Aucune diapositive dans " + SLIDES_FILE)
		finish()
		return
	# L'écran commence noir, puis la première diapositive apparaît en fondu.
	Game.fade_rect.color.a = 1.0
	show_slide(0)
	is_busy = true
	await Game.fade_to(0.0)
	is_busy = false


# Godot appelle _unhandled_input() à chaque appui de touche.
# "ui_accept" (Entrée, Espace) et "ui_cancel" (Échap) sont des actions fournies par Godot.
func _unhandled_input(event: InputEvent) -> void:
	if is_busy:
		return
	if event.is_action_pressed("ui_accept"):
		next_slide()
	elif event.is_action_pressed("ui_cancel"):
		finish()


# Lit le fichier JSON et renvoie la liste des diapositives.
func load_slides() -> Array:
	var file := FileAccess.open(SLIDES_FILE, FileAccess.READ)
	if file == null:
		push_error("Impossible d'ouvrir " + SLIDES_FILE)
		return []
	# JSON.parse_string transforme le texte JSON en données GDScript (ici un dictionnaire).
	var data = JSON.parse_string(file.get_as_text())
	if data == null or not data.has("slides"):
		push_error("Fichier JSON invalide : " + SLIDES_FILE)
		return []
	return data["slides"]


# Affiche la diapositive numéro "index".
func show_slide(index: int) -> void:
	current = index
	var slide: Dictionary = slides[index]

	# L'image : si le chemin est vide, on affiche une couleur provisoire à la place.
	var image_path: String = slide.get("image", "")
	if image_path != "":
		picture.texture = load(image_path)
	else:
		picture.texture = null
	background.color = Color(slide.get("placeholder_color", "#000000"))

	# Le texte : la boîte n'apparaît que s'il y a du texte.
	var text: String = slide.get("text", "")
	text_label.text = text
	text_box.visible = text != ""


# Passe à la diapositive suivante, avec un fondu au noir. À la fin, on termine.
func next_slide() -> void:
	if current + 1 >= slides.size():
		finish()
		return
	is_busy = true
	await Game.fade_to(1.0)
	show_slide(current + 1)
	await Game.fade_to(0.0)
	is_busy = false


# Fin de la cinématique : on passe à la scène suivante (avec le fondu du gestionnaire).
func finish() -> void:
	is_busy = true
	Game.change_map(NEXT_SCENE, "")
