# Gestionnaire de progression : il retient ce que le joueur a fait pendant la partie.
# C'est un autoload : on l'appelle "Progress" partout dans le code.
#   - l'état de chaque quête : pas commencée, en cours (avec un compteur), terminée ;
#   - des "drapeaux" : de petites informations, par exemple "la couronne est trouvée" ;
#   - la Valor : une ressource que le joueur gagne (quêtes, objets ramassés, certains dialogues) et
#     dépense (ouvrir un passage, voyage rapide, achats). Tous les montants sont dans dialogues/economy.json.
#     Fonctions : add_valor, spend_valor, can_afford ; signal valor_changed.
# Rien n'est enregistré sur le disque (pas de sauvegarde dans la démo) : tout repart de zéro
# quand on relance le jeu.
extends Node

# Signal envoyé dès qu'une quête change (commencée, avancée, terminée).
signal quests_changed
# Signal envoyé quand une quête est terminée.
signal quest_completed(quest_id: String)
# Signal envoyé quand une quête commence.
signal quest_started(quest_id: String)
# Signal envoyé quand une quête en cours avance sans être terminée (ex. 1 villageois aidé de plus).
signal quest_advanced(quest_id: String)
# Signal envoyé quand on trouve un objet important (voir dialogues/items.json).
signal item_found(item_id: String)
# Signal envoyé quand la Valor change ("amount" = points gagnés, ex. 15, ou dépensés, ex. -10 ;
# 0 = remise à jour d'un coup, ex. menu de test). Le nouveau montant : Progress.valor.
signal valor_changed(amount: int)
# Signal envoyé pour afficher un court message au joueur (ex. "il faut 15 points de valeur").
signal notice(text: String)
# Signal envoyé pour demander un message du tutoriel (voir tutorial_hint.gd et dialogues/tutorial.json).
signal hint_requested(hint_id: String)
# Envoyé quand un drapeau change (ex. pour montrer ou cacher un objet, voir quest_object.gd).
signal flag_changed(flag_name: String)

const QUESTS_FILE := "res://dialogues/quests.json"
const ITEMS_FILE := "res://dialogues/items.json"
const ECONOMY_FILE := "res://dialogues/economy.json"
const QUEST_HUD_SCENE := preload("res://scenes/ui/quest_hud.tscn")
const VALOR_BAR_SCENE := preload("res://scenes/ui/valor_bar.tscn")
const TUTORIAL_HINT_SCENE := preload("res://scenes/ui/tutorial_hint.tscn")
const EVENT_BANNER_SCENE := preload("res://scenes/ui/event_banner.tscn")
const QUEST_GUIDE_SCRIPT := preload("res://scripts/quest_guide.gd")
const INTERACT_PROMPT_SCRIPT := preload("res://scripts/interact_prompt.gd")
const ROYAL_LEAP_SCENE := preload("res://scenes/ui/royal_leap.tscn")
const HELP_PANEL_SCENE := preload("res://scenes/ui/help_panel.tscn")
const DEBUG_MENU_SCRIPT := preload("res://scripts/debug_menu.gd")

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
# Cartes déjà visitées (nom du fichier de scenes/maps/, sans .tscn) : elles débloquent les destinations
# du voyage rapide « The Royal Leap » (voir dialogues/royal_leap.json).
var visited_maps: Array[String] = []
# Objets importants : description (lue dans items.json), et objets trouvés.
var item_definitions: Dictionary = {}
var items_found: Array[String] = []
# La Valor du joueur, et tous les montants du jeu (lus dans economy.json : récompenses, prix, coûts).
var valor: int = 0
var economy: Dictionary = {}


func _ready() -> void:
	var file := FileAccess.open(QUESTS_FILE, FileAccess.READ)
	if file == null:
		push_error("Impossible d'ouvrir " + QUESTS_FILE)
	else:
		var data = JSON.parse_string(file.get_as_text())
		if data is Dictionary:
			quest_definitions = data.get("quests", {})
			ui_texts = data.get("ui", {})
	var economy_file := FileAccess.open(ECONOMY_FILE, FileAccess.READ)
	if economy_file != null:
		var economy_data = JSON.parse_string(economy_file.get_as_text())
		if economy_data is Dictionary:
			economy = economy_data
	# L'objectif affiché à l'écran, sur un calque au-dessus du jeu (sous les dialogues).
	var layer := CanvasLayer.new()
	layer.layer = 40
	add_child(layer)
	layer.add_child(QUEST_HUD_SCENE.instantiate())
	layer.add_child(VALOR_BAR_SCENE.instantiate())
	layer.add_child(TUTORIAL_HINT_SCENE.instantiate())
	# Les flèches qui montrent où aller pour une quête (champ "guide" dans quests.json).
	layer.add_child(QUEST_GUIDE_SCRIPT.new())
	# Le mot « › Talk », « › Search »... à côté de ce avec quoi le joueur peut interagir.
	layer.add_child(INTERACT_PROMPT_SCRIPT.new())
	# La carte du monde et le voyage rapide (touche M).
	layer.add_child(ROYAL_LEAP_SCENE.instantiate())
	# Le panneau d'aide : revoir les instructions du tutoriel (bouton « ? » ou touche H).
	layer.add_child(HELP_PANEL_SCENE.instantiate())
	# Menu de test « Aller à… » (F9), seulement quand on lance le jeu depuis Godot.
	if OS.is_debug_build():
		layer.add_child(DEBUG_MENU_SCRIPT.new())
	# Les bandeaux d'événement passent au-dessus de tout (même des dialogues), sous le fondu de Game.
	var banner_layer := CanvasLayer.new()
	banner_layer.layer = 80
	add_child(banner_layer)
	banner_layer.add_child(EVENT_BANNER_SCENE.instantiate())
	var items_file := FileAccess.open(ITEMS_FILE, FileAccess.READ)
	if items_file != null:
		var items_data = JSON.parse_string(items_file.get_as_text())
		if items_data is Dictionary:
			item_definitions = items_data.get("items", {})


# ---------- Remise à zéro ----------

# Efface toute la progression (quêtes, drapeaux, objets, cartes visitées, valeur).
# Utilisé par le menu de test (scripts/debug_menu.gd) ; servira aussi pour « Nouvelle partie ».
func reset() -> void:
	quest_states.clear()
	quest_counts.clear()
	flags.clear()
	items_found.clear()
	visited_maps.clear()
	valor = 0
	quests_changed.emit()
	valor_changed.emit(0)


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
	quest_started.emit(quest_id)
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
		quest_advanced.emit(quest_id)
		quests_changed.emit()


func get_count(quest_id: String) -> int:
	return quest_counts.get(quest_id, 0)


# Termine une quête, puis commence la suivante (s'il y en a une).
func complete_quest(quest_id: String) -> void:
	if get_state(quest_id) == DONE:
		return
	quest_states[quest_id] = DONE
	quest_completed.emit(quest_id)
	# Chaque quête terminée rapporte de la Valor ("quest_rewards" dans economy.json).
	add_valor(get_quest_reward(quest_id))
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
	# Le passage qui y mène est fermé et le joueur n'a pas de quoi l'ouvrir : on le précise (ex. "(15 Valor needed)").
	if not is_gate_open(quest_id) and not can_afford(get_gate_cost(quest_id)):
		text += " " + String(ui_texts.get("valor_required", "")).format([get_gate_cost(quest_id)])
	return text


# ---------- Valor ----------

# Le joueur gagne de la Valor.
func add_valor(amount: int) -> void:
	if amount <= 0:
		return
	valor += amount
	valor_changed.emit(amount)
	request_hint("valor")


# Vrai si le joueur a au moins ce montant.
func can_afford(amount: int) -> bool:
	return valor >= amount


# Le joueur dépense de la Valor. Renvoie faux (et ne retire rien) s'il n'en a pas assez.
func spend_valor(amount: int) -> bool:
	if not can_afford(amount):
		return false
	if amount > 0:
		valor -= amount
		valor_changed.emit(-amount)
	return true


# Valor gagnée en terminant une quête, et en ramassant un objet (economy.json).
func get_quest_reward(quest_id: String) -> int:
	return int(economy.get("quest_rewards", {}).get(quest_id, 0))


func get_pickup_reward() -> int:
	return int(economy.get("pickup_reward", 0))


# Prix d'un objet acheté dans un dialogue ("prices" dans economy.json).
func get_price(price_name: String) -> int:
	return int(economy.get("prices", {}).get(price_name, 0))


# Prix d'un voyage rapide vers une destination ("royal_leap_costs" dans economy.json).
func get_leap_cost(destination_id: String) -> int:
	var costs: Dictionary = economy.get("royal_leap_costs", {})
	return int(costs.get(destination_id, costs.get("default", 0)))


# Prix à payer une fois pour ouvrir le passage qui mène à une quête ("gate_costs" dans economy.json, 0 = libre).
func get_gate_cost(quest_id: String) -> int:
	return int(economy.get("gate_costs", {}).get(quest_id, 0))


# Vrai si le passage qui mène à la quête est ouvert : gratuit, déjà payé, ou quête déjà terminée.
func is_gate_open(quest_id: String) -> bool:
	return get_gate_cost(quest_id) == 0 or get_flag("gate_open_" + quest_id) or get_state(quest_id) == DONE


# Le joueur paie le passage qui mène à la quête ; il reste ouvert ensuite. Renvoie faux s'il n'a pas assez.
func open_gate(quest_id: String) -> bool:
	if is_gate_open(quest_id):
		return true
	if not spend_valor(get_gate_cost(quest_id)):
		return false
	set_flag("gate_open_" + quest_id)
	return true


# Demande un message du tutoriel (il n'est montré qu'une fois, voir tutorial_hint.gd).
func request_hint(hint_id: String) -> void:
	hint_requested.emit(hint_id)


# ---------- Objets ----------

# Le joueur trouve un objet important (une seule fois par objet).
func find_item(item_id: String) -> void:
	if items_found.has(item_id):
		return
	if not item_definitions.has(item_id):
		push_warning("Objet inconnu : " + item_id)
	items_found.append(item_id)
	item_found.emit(item_id)
	# Tutoriel : la couronne de Lily se présente pendant un dialogue (touche C).
	if item_id == "lily_crown":
		request_hint("crown")


func has_item(item_id: String) -> bool:
	return items_found.has(item_id)


# ---------- Cartes visitées ----------

# Appelé par chaque carte à l'arrivée (voir map.gd).
func visit_map(map_name: String) -> void:
	if not visited_maps.has(map_name):
		visited_maps.append(map_name)


func has_visited(map_name: String) -> bool:
	return visited_maps.has(map_name)


# ---------- Drapeaux ----------

func set_flag(flag_name: String, value: Variant = true) -> void:
	flags[flag_name] = value
	flag_changed.emit(flag_name)


# Vrai si TOUS les drapeaux de la liste sont vrais. Liste : noms séparés par "+" (ex. "has_ladder+has_ribbon").
# Liste vide : vrai.
func flags_all(list: String) -> bool:
	for flag_name in list.split("+", false):
		if not get_flag(flag_name.strip_edges()):
			return false
	return true


func get_flag(flag_name: String, default: Variant = false) -> Variant:
	return flags.get(flag_name, default)


# ---------- Touches de test (uniquement quand on lance le jeu depuis Godot) ----------
# Touches 1, 2, 3 de la rangée du haut (sur un clavier AZERTY : &, é, ") :
#   1 : commencer la première quête   2 : faire avancer la quête en cours   3 : la terminer
#   4 : +5 points de valeur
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
		KEY_4:
			add_valor(5)

