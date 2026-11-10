# Acte I, scène I : les jumeaux parlent de la légende à l'entrée du hall, remontent le tapis
# côte à côte jusqu'à la fresque, puis parlent de leurs parents. L'archiviste arrive de l'aile
# du château et leur demande de l'aider.
# Jouée une seule fois, au tout début du jeu (dans le hall de la fresque).
extends Node

# Drapeau levé à la fin : la scène ne se rejoue plus.
const DONE_FLAG := "ch1_fresco_scene_done"

# Positions dans le hall (en pixels). Le tapis central est entre x = 288 et x = 352 (milieu : 320).
const PLAYER_START := Vector2(308, 444)          # à l'entrée, à gauche sur le tapis
const COMPANION_START := Vector2(332, 444)       # à côté, à droite
const PLAYER_AT_FRESCO := Vector2(308, 236)      # côte à côte sous la fresque
const COMPANION_AT_FRESCO := Vector2(332, 236)
const ARCHIVIST_START := Vector2(8, 300)         # dans la salle de gauche, à l'entrée de l'aile
const ARCHIVIST_PATH := [Vector2(250, 300), Vector2(250, 236), Vector2(284, 236)]  # jusqu'aux jumeaux
const ARCHIVIST_WAY_BACK := [Vector2(250, 236), Vector2(250, 300), Vector2(8, 300)]


# La carte demande si la scène doit être jouée (voir map.gd).
func should_play() -> bool:
	return not Progress.get_flag(DONE_FLAG)


func play(map: Node2D) -> void:
	var player: Node2D = map.get_node("Player")
	var companion: Node2D = map.get_node("Companion")
	Cutscene.start()

	# Les jumeaux côte à côte à l'entrée, tournés l'un vers l'autre (le compagnon ne suit plus le joueur).
	companion.stop_following()
	player.position = PLAYER_START
	companion.position = COMPANION_START
	player.face("right")
	companion.face("left")

	# Carton de titre (l'écran est noir, puis s'ouvre sur les jumeaux).
	await Cutscene.title_card("act1_scene1")

	# Scène 1 : la légende qu'ils doivent réciter.
	await Cutscene.talk("ch1_castle_walk")

	# Ils remontent le tapis ensemble, côte à côte, puis regardent la fresque.
	await Cutscene.walk_together([[player, [PLAYER_AT_FRESCO]], [companion, [COMPANION_AT_FRESCO]]])
	player.face("up")
	companion.face("up")
	await Cutscene.wait(0.4)

	# Scène 2 : devant la fresque.
	await Cutscene.talk("ch1_fresco")

	# L'archiviste arrive de l'aile du château ; les jumeaux se tournent vers elle.
	var archivist := Cutscene.spawn_npc(map, "archivist", "archivist", ARCHIVIST_START, "right")
	await Cutscene.walk(archivist, ARCHIVIST_PATH)
	archivist.face("right")
	player.face("left")
	companion.face("left")
	await Cutscene.talk("ch1_fresco_archivist")   # à la fin : la quête des livres commence

	# Elle repart vers les archives, et disparaît.
	await Cutscene.walk(archivist, ARCHIVIST_WAY_BACK)
	archivist.queue_free()

	# Fin de la scène 2 : les jumeaux se regardent avant de retourner aux préparatifs.
	player.face("right")
	companion.face("left")
	await Cutscene.talk("ch1_fresco_end")

	# Le compagnon se replace derrière le joueur, puis recommence à le suivre.
	player.face("down")
	await Cutscene.walk(companion, [player.position + Vector2(0, -20)])
	player.reset_trail(companion.FOLLOW_DISTANCE)
	companion.follow(player)

	Progress.set_flag(DONE_FLAG)
	Cutscene.finish()
	# Tutoriel : le joueur doit trouver la carte du royaume (sur la table, sous le tableau du hall) et l'utiliser.
	Progress.start_quest("ch1_kingdom_map")
