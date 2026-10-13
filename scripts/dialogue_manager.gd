# Gestionnaire de dialogues.
# C'est un autoload : on l'appelle "Dialogue" partout dans le code.
# Il lit les fichiers JSON de dialogues/ et affiche la boîte de conversation.
extends Node

# Signal envoyé quand une conversation se termine (avec l'identifiant du dialogue).
signal conversation_finished(dialogue_id: String)

const DIALOGUES_FOLDER := "res://dialogues/"
# Fichier qui donne le nom affiché de chaque personnage (ex. "baker" -> "Baker").
const CHARACTERS_FILE := "res://dialogues/characters.json"
const DIALOGUE_BOX_SCENE := preload("res://scenes/ui/dialogue_box.tscn")

# Vrai pendant une conversation : le joueur ne bouge pas et les PNJ ne réagissent pas.
var is_active: bool = false

# Calque dessiné par-dessus le jeu (sous le fondu au noir de Game, qui est sur le calque 100).
var ui_layer: CanvasLayer

# Noms des personnages, lus une seule fois dans characters.json.
var characters: Dictionary = {}


func _ready() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 50
	add_child(ui_layer)
	var file := FileAccess.open(CHARACTERS_FILE, FileAccess.READ)
	if file != null:
		var data = JSON.parse_string(file.get_as_text())
		if data is Dictionary:
			characters = data


# Renvoie le nom affiché d'un personnage (vide s'il n'est pas dans characters.json).
func get_character_name(character_id: String) -> String:
	return characters.get(character_id, {}).get("name", "")


# Lit dialogues/<dialogue_id>.json et renvoie son contenu (un dictionnaire), ou {} en cas de problème.
func load_dialogue(dialogue_id: String) -> Dictionary:
	var path := DIALOGUES_FOLDER + dialogue_id + ".json"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Dialogue introuvable : " + path)
		return {}
	var data = JSON.parse_string(file.get_as_text())
	if data == null or not data.has("lines"):
		push_error("Fichier de dialogue invalide : " + path)
		return {}
	return data


# Lance une conversation : la boîte apparaît en bas de l'écran et affiche les répliques une par une.
func start_conversation(dialogue_id: String) -> void:
	if is_active:
		return
	var data := load_dialogue(dialogue_id)
	if data.is_empty():
		return
	is_active = true
	var box := DIALOGUE_BOX_SCENE.instantiate()
	ui_layer.add_child(box)
	box.show_lines(data["lines"])
	# "await" attend que la boîte envoie son signal "finished" (dernière réplique lue).
	await box.finished
	box.queue_free()
	is_active = false
	conversation_finished.emit(dialogue_id)
