# Outils pour les scènes scriptées (le jeu prend la main, les personnages bougent et parlent seuls).
# C'est un autoload : on l'appelle "Cutscene" partout dans le code.
# Chaque scène est écrite dans son propre script (scripts/cutscenes/), qui enchaîne ces actions :
#   Cutscene.start()                     le joueur ne contrôle plus son personnage
#   await Cutscene.talk("id")            un dialogue (dialogues/<id>.json)
#   await Cutscene.walk(perso, [points]) un personnage marche jusqu'à chaque point, dans l'ordre
#   await Cutscene.wait(secondes)        une pause
#   await Cutscene.walk_together([[perso1, [points]], [perso2, [points]]])  plusieurs en même temps
#   await Cutscene.title_card("id")      carton de titre (dialogues/titles.json)
#   Cutscene.spawn_npc(...)              fait apparaître un PNJ sur la carte
#   Cutscene.finish()                    le joueur reprend la main
extends Node

const NPC_SCENE := preload("res://scenes/characters/npc.tscn")
const TITLE_CARD_SCENE := preload("res://scenes/ui/title_card.tscn")
const TITLES_FILE := "res://dialogues/titles.json"

# Vitesse de marche pendant les scènes, en pixels par seconde (un peu plus lent que le joueur).
const WALK_SPEED := 60.0

# Vrai pendant une scène scriptée : le joueur ne bouge plus et les PNJ ne réagissent pas.
var is_playing: bool = false


func start() -> void:
	is_playing = true


func finish() -> void:
	is_playing = false


func talk(dialogue_id: String) -> void:
	await Dialogue.start_conversation(dialogue_id)


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


# Fait marcher un personnage (le joueur ou un PNJ) jusqu'à chaque point de la liste, en ligne droite.
# Le personnage doit avoir deux fonctions : walk_step(déplacement) et stop_walking().
func walk(actor: Node2D, points: Array, speed: float = WALK_SPEED) -> void:
	for target in points:
		while actor.position.distance_to(target) > 0.5:
			# On attend l'image suivante, puis on avance d'un petit pas vers le point.
			await get_tree().physics_frame
			var step_length := speed * get_physics_process_delta_time()
			var motion: Vector2 = actor.position.move_toward(target, step_length) - actor.position
			actor.walk_step(motion)
	actor.stop_walking()


# Fait marcher plusieurs personnages en même temps. Chaque élément de la liste est
# [personnage, [points]]. On attend que TOUS soient arrivés.
func walk_together(walks: Array, speed: float = WALK_SPEED) -> void:
	# Un dictionnaire, et pas un simple nombre : une fonction "lambda" (func(): ...) reçoit une COPIE
	# des nombres, mais partage les dictionnaires. Chaque marche terminée enlève 1 au compteur.
	var counter := {"remaining": walks.size()}
	for entry in walks:
		# Sans "await" : chaque marche démarre tout de suite, en parallèle des autres.
		_walk_and_count(entry[0], entry[1], speed, func(): counter["remaining"] -= 1)
	while counter["remaining"] > 0:
		await get_tree().physics_frame


func _walk_and_count(actor: Node2D, points: Array, speed: float, on_done: Callable) -> void:
	await walk(actor, points, speed)
	on_done.call()


# Carton de titre : écran noir avec "Act I - Scene I" et le titre de la scène (dialogues/titles.json).
func title_card(title_id: String) -> void:
	var titles := {}
	var file := FileAccess.open(TITLES_FILE, FileAccess.READ)
	if file != null:
		titles = JSON.parse_string(file.get_as_text())
	var entry: Dictionary = titles.get(title_id, {})
	var layer := CanvasLayer.new()
	layer.layer = 90  # au-dessus du jeu et des dialogues, sous le fondu de Game (100)
	add_child(layer)
	var card := TITLE_CARD_SCENE.instantiate()
	layer.add_child(card)
	await card.show_title(entry.get("subtitle", ""), entry.get("title", ""))
	layer.queue_free()


# Fait apparaître un PNJ sur la carte (sans dialogue : il ne réagit pas au joueur).
#   frames : nom des animations (ex. "archivist" pour scenes/characters/archivist_frames.tres)
func spawn_npc(map: Node, frames: String, character_id: String, position: Vector2,
		facing: String = "down", head_height: int = 42) -> Node2D:
	var npc := NPC_SCENE.instantiate()
	npc.sprite_frames = load("res://scenes/characters/%s_frames.tres" % frames)
	npc.character_id = character_id
	npc.facing = facing
	npc.head_height = head_height
	npc.interactive = false
	npc.position = position
	map.add_child(npc)
	return npc
