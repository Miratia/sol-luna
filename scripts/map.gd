# Script commun à toutes les cartes (attaché au nœud racine de chaque carte).
# À l'arrivée sur la carte, il place le joueur sur le bon point d'arrivée,
# puis il ajoute le jumeau compagnon juste derrière lui.
extends Node2D

const COMPANION_SCENE := preload("res://scenes/characters/companion.tscn")


# Godot appelle _ready() quand la carte et tous ses enfants sont prêts.
func _ready() -> void:
	# Le groupe "map" permet aux autres scripts de savoir qu'on est sur une carte
	# (par exemple pour afficher l'objectif en cours, voir quest_hud.gd).
	add_to_group("map")
	# La carte est notée comme visitée (elle débloque sa destination du voyage rapide, « The Royal Leap »).
	Progress.visit_map(scene_file_path.get_file().get_basename())
	# La musique de la carte (voir scripts/music.gd) : elle continue si c'est la même qu'avant.
	Music.play_for_map(scene_file_path.get_file().get_basename())
	var player := $Player
	_place_player(player)
	_add_companion(player)
	_start_cutscene()


func _place_player(player: Node2D) -> void:
	# Pas de point d'arrivée demandé (par exemple au lancement du jeu) :
	# le joueur reste à la position prévue dans la carte.
	if Game.next_spawn == "":
		return

	# On cherche le repère qui porte ce nom dans le dossier SpawnPoints de la carte.
	var spawn := get_node_or_null("SpawnPoints/" + Game.next_spawn) as Marker2D
	if spawn == null:
		push_warning("Point d'arrivée introuvable : " + Game.next_spawn)
		return

	# On déplace le joueur sur le repère et on le tourne dans la bonne direction.
	# La direction est rangée dans les métadonnées du repère ("facing").
	player.position = spawn.position
	player.face(spawn.get_meta("facing", "down"))

	# Le point d'arrivée a servi : on l'efface.
	Game.next_spawn = ""


func _add_companion(player: Node2D) -> void:
	# La trace du joueur repart de zéro : comme s'il venait de faire quelques pas en avant,
	# le compagnon apparaît donc juste derrière lui.
	var companion := COMPANION_SCENE.instantiate()
	player.reset_trail(companion.FOLLOW_DISTANCE)
	# Enfant direct de la carte, comme le joueur : il profite du tri en profondeur (Y-sort).
	add_child(companion)
	companion.follow(player)


# Les scènes scriptées de la carte sont rangées dans le nœud "Cutscenes" (voir build_map.py, ;cutscene=).
# On lance la première qui doit être jouée (should_play), une fois la carte complètement prête.
func _start_cutscene() -> void:
	var cutscenes := get_node_or_null("Cutscenes")
	if cutscenes == null:
		return
	for cutscene in cutscenes.get_children():
		if cutscene.should_play():
			cutscene.play.call_deferred(self)
			return
