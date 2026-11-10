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


# Renvoie le portrait (une image) du personnage dont le nom affiché est "speaker" (ex. "Archivist"),
# ou null s'il n'a pas de portrait dans characters.json.
# Deux personnages peuvent avoir le même nom (ex. "Villager" à Deervalor et à Windleaf) : un dialogue
# précise alors lequel avec "portraits" : {"Villager": "windleaf_villager"} (nom affiché -> identifiant).
func get_portrait(speaker: String, dialogue_id: String = "") -> Texture2D:
	if dialogue_id != "":
		var chosen_id: String = load_dialogue(dialogue_id).get("portraits", {}).get(speaker, "")
		var portrait_path: String = characters.get(chosen_id, {}).get("portrait", "")
		if portrait_path != "":
			return load(portrait_path)
	for character_id in characters:
		var character: Dictionary = characters[character_id]
		if character.get("name", "") == speaker and character.get("portrait", "") != "":
			return load(character["portrait"])
	return null


# Lit dialogues/<dialogue_id>.json et renvoie son contenu (un dictionnaire), ou {} en cas de problème.
func load_dialogue(dialogue_id: String) -> Dictionary:
	var path := DIALOGUES_FOLDER + dialogue_id + ".json"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Dialogue introuvable : " + path)
		return {}
	var data = JSON.parse_string(file.get_as_text())
	if data == null or not (data.has("lines") or data.has("variants")):
		push_error("Fichier de dialogue invalide : " + path)
		return {}
	return data


# Choisit la version du dialogue à jouer.
# Un fichier de dialogue peut avoir plusieurs versions ("variants"), chacune avec des conditions
# ("if") : on prend la PREMIÈRE dont toutes les conditions sont vraies.
# Sans "variants", le fichier entier est la seule version.
# Renvoie {} si aucune version ne convient.
func pick_variant(data: Dictionary) -> Dictionary:
	if not data.has("variants"):
		return data
	for variant in data["variants"]:
		if _conditions_met(variant.get("if", {})):
			return variant
	return {}


# Conditions possibles (on peut en combiner plusieurs) :
#   "quest": "<id>" avec "state": "not_started" / "active" / "done"
#                    et/ou "count_at_least": <nombre>
#   "flag": "<nom>"  avec "value": <valeur> (true par défaut)
#   "valor_at_least": <nombre>, ou le nom d'un prix de dialogues/economy.json (ex. "lumen_seeds") :
#                    le joueur a au moins cette Valor (ex. pour acheter)
# Vrai si toutes les conditions sont remplies (aussi utilisé par les flèches de guidage, quest_guide.gd).
func conditions_met(conditions: Dictionary) -> bool:
	return _conditions_met(conditions)


func _conditions_met(conditions: Dictionary) -> bool:
	if conditions.has("quest"):
		var quest_id: String = conditions["quest"]
		if conditions.has("state") and Progress.get_state(quest_id) != conditions["state"]:
			return false
		if conditions.has("count_at_least") and Progress.get_count(quest_id) < int(conditions["count_at_least"]):
			return false
	if conditions.has("valor_at_least") and not Progress.can_afford(_valor_amount(conditions["valor_at_least"])):
		return false
	if conditions.has("flag"):
		var flag_value = Progress.get_flag(conditions["flag"])
		var wanted = conditions.get("value", true)
		# On compare d'abord le type : Godot refuse de comparer, par exemple, false et "purple".
		if typeof(flag_value) != typeof(wanted) or flag_value != wanted:
			return false
	return true


# Effets à la fin d'un dialogue ("on_end") :
#   "start_quest", "advance_quest", "complete_quest" : "<id de quête>"
#   "add_valor" : <nombre> : le joueur gagne de la Valor
#   "spend_valor" : <nombre>, ou le nom d'un prix de dialogues/economy.json : le joueur dépense de la Valor
#                   (ex. pour acheter quelque chose). Dans un texte, {price:<nom>} affiche ce prix.
#   "add_item" : "<id d'objet>" (dialogues/items.json) : l'objet entre dans l'inventaire (scripts/inventory.gd) ;
#                plusieurs d'un coup : {"lumen_seeds": 3}
#   "remove_item" : "<id d'objet>", ou une liste ["ladder", "ribbon"] : l'objet sort de l'inventaire (donné, posé)
#   "set_flag" : "<nom>" (le drapeau vaut true), ou un dictionnaire {"<nom>": <valeur>, ...}
#   "minigame" : "<nom>" : lance le mini-jeu scenes/ui/<nom>_game.tscn (ex. "archery", le tir à l'arc)
# Un montant de Valor écrit dans un dialogue : un nombre, ou le nom d'un prix d'economy.json.
func _valor_amount(value) -> int:
	return Progress.get_price(value) if value is String else int(value)


# Remplace {price:<nom>} par le prix (economy.json) dans les répliques d'un dialogue.
func _with_prices(lines: Array) -> Array:
	var result := []
	for line in lines:
		var copy: Dictionary = line.duplicate()
		var text := String(copy.get("text", ""))
		for price_name in Progress.economy.get("prices", {}):
			text = text.replace("{price:%s}" % price_name, str(Progress.get_price(price_name)))
		copy["text"] = text
		result.append(copy)
	return result


func apply_effects(effects: Dictionary) -> void:
	if effects.has("start_quest"):
		Progress.start_quest(effects["start_quest"])
	if effects.has("advance_quest"):
		Progress.advance_quest(effects["advance_quest"])
	if effects.has("complete_quest"):
		Progress.complete_quest(effects["complete_quest"])
	if effects.has("add_valor"):
		Progress.add_valor(int(effects["add_valor"]))
	if effects.has("spend_valor"):
		Progress.spend_valor(_valor_amount(effects["spend_valor"]))
	if effects.has("add_item"):
		var added = effects["add_item"]
		if added is String:
			Inventory.add_item(added)
		else:
			for item_id in added:
				Inventory.add_item(item_id, int(added[item_id]))
	if effects.has("remove_item"):
		var removed = effects["remove_item"]
		for item_id in ([removed] if removed is String else removed):
			Inventory.remove_item(item_id)
	if effects.has("minigame"):
		var game: Node = load("res://scenes/ui/%s_game.tscn" % effects["minigame"]).instantiate()
		ui_layer.add_child(game)
	if effects.has("set_flag"):
		var flags_to_set = effects["set_flag"]
		if flags_to_set is String:
			Progress.set_flag(flags_to_set)
		else:
			for flag_name in flags_to_set:
				Progress.set_flag(flag_name, flags_to_set[flag_name])


# Lance une conversation : la boîte apparaît en bas de l'écran et affiche les répliques une par une.
# À la fin, on applique les effets de la version jouée (commencer une quête, etc.).
# "on_crown" (facultatif) : {"purple": "<id>", "green": "<id>"} : si le joueur a présenté la couronne
# pendant ce dialogue et que la perle a pris cette couleur, le dialogue "<id>" suit aussitôt.
func start_conversation(dialogue_id: String) -> void:
	if is_active:
		return
	var variant := pick_variant(load_dialogue(dialogue_id))
	if variant.get("lines", []).is_empty():
		return
	is_active = true
	var box := DIALOGUE_BOX_SCENE.instantiate()
	box.dialogue_id = dialogue_id
	ui_layer.add_child(box)
	box.show_lines(_with_prices(variant["lines"]))
	# "await" attend que la boîte envoie son signal "finished" (dernière réplique lue).
	await box.finished
	var crown_result: String = box.crown_result
	box.queue_free()
	is_active = false
	apply_effects(variant.get("on_end", {}))
	conversation_finished.emit(dialogue_id)
	var next_dialogue: String = variant.get("on_crown", {}).get(crown_result, "")
	if next_dialogue != "":
		await start_conversation(next_dialogue)
