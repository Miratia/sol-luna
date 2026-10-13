# Gestionnaire de progression : il retient ce que le joueur a fait pendant la partie.
# C'est un autoload : on l'appelle "Progress" partout dans le code.
#   - l'état de chaque quête : pas commencée, en cours (avec un compteur), terminée ;
#   - des "drapeaux" : de petites informations, par exemple "la couronne est trouvée".
# Rien n'est enregistré sur le disque (pas de sauvegarde dans la démo) : tout repart de zéro
# quand on relance le jeu.
extends Node

# Signal envoyé dès qu'une quête change (commencée, avancée, terminée).
signal quests_changed
# Signal envoyé quand une quête est terminée.
signal quest_completed(quest_id: String)

const QUESTS_FILE := "res://dialogues/quests.json"
const QUEST_HUD_SCENE := preload("res://scenes/ui/quest_hud.tscn")

# Les trois états possibles d'une quête.
const NOT_STARTED := "not_started"
const ACTIVE := "active"
const DONE := "done"

# Description des quêtes, lue dans quests.json (objectif, nombre à atteindre, quête suivante).
var quest_definitions: Dictionary = {}
# Textes de l'interface liés aux quêtes (par exemple "Quest complete!").
var ui_texts: Dictionary = {}
# État de chaque quête commencée : identifiant -> NOT_STARTED, ACTIVE ou DONE.
var quest_states: Dictionary = {}
# Compteur de chaque quête (ex. 2 villageois aidés sur 3).
var quest_counts: Dictionary = {}
# Drapeaux : nom -> valeur.
var flags: Dictionary = {}


func _ready() -> void:
	var file := FileAccess.open(QUESTS_FILE, FileAccess.READ)
	if file == null:
		push_error("Impossible d'ouvrir " + QUESTS_FILE)
	else:
		var data = JSON.parse_string(file.get_as_text())
		if data is Dictionary:
			quest_definitions = data.get("quests", {})
			ui_texts = data.get("ui", {})
	# L'objectif affiché à l'écran, sur un calque au-dessus du jeu (sous les dialogues).
	var layer := CanvasLayer.new()
	layer.layer = 40
	add_child(layer)
	layer.add_child(QUEST_HUD_SCENE.instantiate())


# ---------- Quêtes ----------

func get_state(quest_id: String) -> String:
	return quest_states.get(quest_id, NOT_STARTED)


func start_quest(quest_id: String) -> void:
	if not quest_definitions.has(quest_id):
		push_warning("Quête inconnue : " + quest_id)
		return
	if get_state(quest_id) != NOT_STARTED:
		return
	quest_states[quest_id] = ACTIVE
	quest_counts[quest_id] = 0
	quests_changed.emit()


# Fait avancer une quête en cours (ex. un villageois aidé de plus).
# Quand le compteur atteint le but ("goal"), la quête est terminée... sauf si quests.json
# indique "auto_complete": false : il faut alors aller voir quelqu'un pour la terminer.
func advance_quest(quest_id: String, amount: int = 1) -> void:
	if get_state(quest_id) != ACTIVE:
		return
	quest_counts[quest_id] = min(quest_counts.get(quest_id, 0) + amount, get_goal(quest_id))
	var auto_complete: bool = quest_definitions[quest_id].get("auto_complete", true)
	if quest_counts[quest_id] >= get_goal(quest_id) and auto_complete:
		complete_quest(quest_id)
	else:
		quests_changed.emit()


func get_count(quest_id: String) -> int:
	return quest_counts.get(quest_id, 0)


# Termine une quête, puis commence la suivante (s'il y en a une).
func complete_quest(quest_id: String) -> void:
	if get_state(quest_id) == DONE:
		return
	quest_states[quest_id] = DONE
	quest_completed.emit(quest_id)
	var next_quest: String = quest_definitions.get(quest_id, {}).get("next", "")
	if next_quest != "":
		start_quest(next_quest)
	quests_changed.emit()


func get_goal(quest_id: String) -> int:
	return int(quest_definitions.get(quest_id, {}).get("goal", 1))


# Liste des quêtes en cours, dans l'ordre de quests.json.
func get_active_quests() -> Array:
	var result := []
	for quest_id in quest_definitions:
		if get_state(quest_id) == ACTIVE:
			result.append(quest_id)
	return result


# Texte de l'objectif, avec le compteur s'il y a plusieurs choses à faire, ex. "... (1/3)".
func get_objective_text(quest_id: String) -> String:
	var definition: Dictionary = quest_definitions.get(quest_id, {})
	var goal := get_goal(quest_id)
	# But atteint mais pas encore terminée : on affiche le second objectif ("objective_done").
	if get_count(quest_id) >= goal and definition.has("objective_done"):
		return definition["objective_done"]
	var text: String = definition.get("objective", "")
	if goal > 1:
		text += " (%d/%d)" % [quest_counts.get(quest_id, 0), goal]
	return text


# ---------- Drapeaux ----------

func set_flag(flag_name: String, value: Variant = true) -> void:
	flags[flag_name] = value


func get_flag(flag_name: String, default: Variant = false) -> Variant:
	return flags.get(flag_name, default)


# ---------- Touches de test (uniquement quand on lance le jeu depuis Godot) ----------
# Touches 1, 2, 3 de la rangée du haut (sur un clavier AZERTY : &, é, ") :
#   1 : commencer la première quête   2 : faire avancer la quête en cours   3 : la terminer
# On utilise la POSITION de la touche (physical_keycode), comme pour ZQSD.
# (Pas F1-F3 : l'éditeur Godot et beaucoup d'ordinateurs portables les utilisent déjà.)
func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not (event is InputEventKey and event.pressed and not event.echo):
		return
	var active := get_active_quests()
	match event.physical_keycode:
		KEY_1:
			start_quest(quest_definitions.keys()[0])
		KEY_2:
			if not active.is_empty():
				advance_quest(active[0])
		KEY_3:
			if not active.is_empty():
				complete_quest(active[0])
