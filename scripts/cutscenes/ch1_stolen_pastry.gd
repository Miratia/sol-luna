# Chapitre 3, scène 4 : la pâtisserie volée (dans la cour).
# Après avoir rendu les livres à l'archiviste, la première fois que les jumeaux arrivent dans la cour :
# ils avancent vers la boulangère et le villageois, puis la partie 1 du dialogue se joue
# (dialogues/ch1_stolen_pastry_a.json). Si le joueur présente la couronne pendant un mensonge du
# villageois, la partie 2 suit aussitôt et la quête est terminée ; sinon la quête reste en cours
# et il faudra reparler au villageois (dialogues/ch1_courtyard_pastry_villager.json).
# Jouée une seule fois.
extends Node

# Drapeau levé à la fin : la scène ne se rejoue plus.
const DONE_FLAG := "ch1_stolen_pastry_scene_done"

# Positions dans la cour (en pixels). La boulangère est sur la case (8, 15), le villageois sur (10, 15),
# dans l'allée de gauche (le massif rond du centre bloque le passage tout droit).
# Les trajets ne vont qu'à l'horizontale ou à la verticale : en diagonale, la caméra tremblait.
const PLAYER_PATH := [Vector2(280, 172), Vector2(232, 172), Vector2(232, 220), Vector2(152, 220)]
# Le compagnon suit le même chemin, derrière le joueur, et s'arrête juste avant lui (sans le traverser).
const COMPANION_PATH := [Vector2(280, 172), Vector2(232, 172), Vector2(232, 220), Vector2(176, 220)]


# La carte demande si la scène doit être jouée (voir map.gd).
func should_play() -> bool:
	return Progress.get_state("ch1_archivist_books") == Progress.DONE \
		and Progress.get_state("ch1_stolen_pastry") == Progress.NOT_STARTED \
		and not Progress.get_flag(DONE_FLAG)


func play(map: Node2D) -> void:
	var player: Node2D = map.get_node("Player")
	var companion: Node2D = map.get_node("Companion")
	Cutscene.start()
	# Le drapeau est levé tout de suite : la scène ne se relance pas si on quitte la carte pendant qu'elle se joue.
	Progress.set_flag(DONE_FLAG)

	# Les jumeaux avancent jusqu'à la place, côte à côte.
	companion.stop_following()
	await Cutscene.walk_together([
		[player, PLAYER_PATH],
		[companion, COMPANION_PATH],
	])
	player.face("down")
	companion.face("down")
	await Cutscene.wait(0.3)

	# Partie 1 (et partie 2 si la perle devient violette : voir "on_crown" dans le dialogue).
	await Cutscene.talk("ch1_stolen_pastry_a")

	# Le compagnon se replace derrière le joueur, puis recommence à le suivre.
	await Cutscene.walk(companion, [player.position + Vector2(-20, 0)])
	player.reset_trail(companion.FOLLOW_DISTANCE)
	companion.follow(player)
	Cutscene.finish()
