# Chapitres 4 et 5 : le présage, puis l'appel du roi (dans la salle du trône).
# Quand les jumeaux arrivent pour la quête "ch1_kings_summons" :
#   1. le présage : le roi, deux sages et le chef du Raid (les jumeaux ne sont pas là), sans musique ;
#   2. fondu au noir : les sages repartent, les jumeaux entrent et remontent jusqu'au roi ;
#   3. l'appel du roi : la quête se termine (+20 de valeur) et la quête de la forge commence.
# Jouée une seule fois.
extends Node

# Drapeau levé à la fin : la scène ne se rejoue plus.
const DONE_FLAG := "ch1_throne_scene_done"

# Positions dans la salle du trône (en pixels). Le roi se tient devant le trône (case 14, 4).
# Les premiers lampadaires sont plus bas et plus écartés : de la place pour tout le monde devant le roi.
const SAGE_1_POSITION := Vector2(196, 128)      # devant le roi, à gauche
const SAGE_2_POSITION := Vector2(268, 128)      # devant le roi, à droite
const CAPTAIN_POSITION := Vector2(232, 150)     # le chef du Raid, derrière les sages
const CAMERA_DURING_OMEN := Vector2(232, 124)   # le joueur, invisible, sert de caméra
const PLAYER_START := Vector2(224, 284)         # les jumeaux entrent par le bas de la salle
const COMPANION_START := Vector2(240, 284)
const PLAYER_AT_KING := Vector2(222, 132)       # côte à côte devant le roi
const COMPANION_AT_KING := Vector2(242, 132)


# La carte demande si la scène doit être jouée (voir map.gd).
func should_play() -> bool:
	return Progress.get_state("ch1_kings_summons") == Progress.ACTIVE and not Progress.get_flag(DONE_FLAG)


func play(map: Node2D) -> void:
	var player: Node2D = map.get_node("Player")
	var companion: Node2D = map.get_node("Companion")
	var king: Node2D = map.get_node("Auberon")
	Cutscene.start()
	# Pendant le présage, la musique se tait (elle revient quand les jumeaux entrent, voir plus bas).
	Music.stop(0.5)

	# 1. Le présage. Les jumeaux sont cachés ; le joueur, invisible, place la caméra devant le roi.
	companion.stop_following()
	player.visible = false
	companion.visible = false
	player.position = CAMERA_DURING_OMEN
	companion.position = CAMERA_DURING_OMEN
	var sage_1 := Cutscene.spawn_npc(map, "sage_1", "sage_1", SAGE_1_POSITION, "up")
	var sage_2 := Cutscene.spawn_npc(map, "sage_2", "sage_2", SAGE_2_POSITION, "up")
	var captain := Cutscene.spawn_npc(map, "soldier", "raid_captain", CAPTAIN_POSITION, "up")
	king.face("down")
	await Cutscene.wait(0.6)
	await Cutscene.talk("ch1_omen")
	await Cutscene.wait(0.4)

	# 2. Fondu au noir : les sages et le chef du Raid partent, les jumeaux arrivent par le bas de la salle.
	await Game.fade_to(1.0)
	sage_1.queue_free()
	sage_2.queue_free()
	captain.queue_free()
	player.position = PLAYER_START
	companion.position = COMPANION_START
	player.visible = true
	companion.visible = true
	player.face("up")
	companion.face("up")
	Music.play_for_map("throne_room")
	await Game.fade_to(0.0)
	await Cutscene.walk_together([[player, [PLAYER_AT_KING]], [companion, [COMPANION_AT_KING]]])
	player.face("up")
	companion.face("up")
	await Cutscene.wait(0.3)

	# 3. L'appel du roi (à la fin : quête terminée, la forge commence).
	await Cutscene.talk("ch1_kings_summons")

	# Le compagnon se replace derrière le joueur, puis recommence à le suivre.
	player.face("down")
	await Cutscene.walk(companion, [player.position + Vector2(0, -20)])
	player.reset_trail(companion.FOLLOW_DISTANCE)
	companion.follow(player)

	Progress.set_flag(DONE_FLAG)
	Cutscene.finish()
