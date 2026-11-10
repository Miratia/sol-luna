# L'inventaire du joueur : les objets qu'il possède, et en quelle quantité.
# C'est un autoload : on l'appelle "Inventory" partout dans le code. C'est le SEUL endroit qui gère les objets.
#   Inventory.add_item("ladder")            le joueur reçoit un objet (ou plusieurs : add_item("lumen_seeds", 3))
#   Inventory.remove_item("ladder")         il le donne ou le consomme
#   Inventory.has_item("ladder")            vrai s'il en a au moins un ; get_count("lumen_seeds") : combien
#   Inventory.can_use("kingdom_map")        vrai si l'objet peut être utilisé maintenant ; use_item(...) : l'utiliser
#   Inventory.to_dict() / from_dict(...)    pour une future sauvegarde
# Les objets sont décrits dans dialogues/items.json (nom, description, icône, empilable, utilisable...).
# L'écran de l'inventaire : scenes/ui/inventory.tscn (scripts/inventory_screen.gd).
#
# Utiliser un objet : l'inventaire ne sait pas ce que fait chaque objet. Il demande aux nœuds du groupe
# "item_user" (ex. la scène de la forêt pour la lanterne) : celui qui répond vrai à can_use_item(id)
# reçoit use_item(id). Si personne ne répond, le bouton « Use » est grisé.
extends Node

# Envoyé quand le contenu de l'inventaire change.
signal changed
# Envoyé quand le joueur utilise un objet (bouton « Use »).
signal item_used(item_id: String)

const ITEMS_FILE := "res://dialogues/items.json"

# Description des objets (items.json, partie "items") et textes de l'écran (partie "ui").
var definitions: Dictionary = {}
var ui_texts: Dictionary = {}
# Ce que le joueur possède : identifiant -> quantité (toujours au moins 1), dans l'ordre où il l'a reçu.
var items: Dictionary = {}


func _ready() -> void:
	var file := FileAccess.open(ITEMS_FILE, FileAccess.READ)
	if file == null:
		push_error("Impossible d'ouvrir " + ITEMS_FILE)
		return
	var data = JSON.parse_string(file.get_as_text())
	if data is Dictionary:
		definitions = data.get("items", {})
		ui_texts = data.get("ui", {})


# ---------- Contenu ----------

# Le joueur reçoit un objet. "found" : vrai quand il le trouve ou le reçoit pendant le jeu (bandeau
# « Item found » pour les objets importants, Valor des objets ramassés) ; faux pour remettre un état
# (menu de test, future sauvegarde).
func add_item(item_id: String, count: int = 1, found: bool = true) -> void:
	if count <= 0:
		return
	if not definitions.has(item_id):
		push_warning("Objet inconnu : " + item_id)
	# Un objet qui ne s'empile pas : on n'en a jamais plus d'un.
	if is_stackable(item_id):
		items[item_id] = get_count(item_id) + count
	elif has_item(item_id):
		return
	else:
		items[item_id] = 1
	changed.emit()
	if not found:
		return
	var definition: Dictionary = definitions.get(item_id, {})
	if definition.get("announce", false):
		Progress.item_found.emit(item_id)
	if definition.get("pickup_reward", false):
		Progress.add_valor(Progress.get_pickup_reward())
	# Tutoriel : la couronne de Lily se présente pendant un dialogue ; la carte s'utilise depuis l'inventaire.
	if item_id == "lily_crown":
		Progress.request_hint("crown")
	if item_id == "kingdom_map":
		Progress.request_hint("inventory")


# Le joueur donne ou consomme un objet. Renvoie faux s'il n'en a pas assez.
func remove_item(item_id: String, count: int = 1) -> bool:
	if get_count(item_id) < count:
		return false
	items[item_id] = get_count(item_id) - count
	if items[item_id] <= 0:
		items.erase(item_id)
	changed.emit()
	return true


func has_item(item_id: String) -> bool:
	return get_count(item_id) > 0


func get_count(item_id: String) -> int:
	return int(items.get(item_id, 0))


func is_stackable(item_id: String) -> bool:
	return definitions.get(item_id, {}).get("stackable", false)


# Vide l'inventaire (nouvelle partie, menu de test).
func reset() -> void:
	items.clear()
	changed.emit()


# ---------- Utiliser un objet ----------

# Le nœud qui peut utiliser cet objet maintenant (groupe "item_user"), ou null.
func _user_for(item_id: String) -> Node:
	if not has_item(item_id) or not definitions.get(item_id, {}).get("usable", false):
		return null
	for node in get_tree().get_nodes_in_group("item_user"):
		if node.can_use_item(item_id):
			return node
	return null


func can_use(item_id: String) -> bool:
	return _user_for(item_id) != null


# Utilise l'objet (s'il peut l'être). Renvoie vrai si quelque chose s'est passé.
func use_item(item_id: String) -> bool:
	var user := _user_for(item_id)
	if user == null:
		return false
	user.use_item(item_id)
	item_used.emit(item_id)
	return true


# ---------- Sauvegarde (à venir) ----------

func to_dict() -> Dictionary:
	return {"items": items.duplicate()}


func from_dict(data: Dictionary) -> void:
	items.clear()
	var saved: Dictionary = data.get("items", {})
	for item_id in saved:
		items[item_id] = int(saved[item_id])
	changed.emit()
