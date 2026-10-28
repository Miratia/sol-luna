# Chapitre 7 : la doyenne recueille les jumeaux à la sortie de la forêt.
# Après la fuite (quête "ch7_escape" terminée), en arrivant dans le village par le haut : la doyenne monte
# à leur rencontre (« Quickly. Follow me. », dialogues/ch7_elder_rescue_a.json), les emmène sur la place,
# puis leur parle de la lanterne et des graines Lumen (ch7_elder_rescue_b.json) : la quête "ch7_lumen" commence.
# Elle reste ensuite sur la place (PNJ "Elder" de la carte, présent avec le drapeau "ch7_elder_met").
extends Node

const DONE_FLAG := "ch7_elder_met"
# Positions (en pixels) : la route du haut (colonnes 23 à 26), puis la place, au-dessus du puits.
const ELDER_START := Vector2(392, 230)
const ELDER_MEET := Vector2(392, 104)
const ELDER_SPOT := Vector2(344, 236)        # sa place sur la carte (case 21, 14)
const PLAYER_SPOT := Vector2(384, 236)
const COMPANION_SPOT := Vector2(408, 236)


func should_play() -> bool:
	return Progress.get_state("ch7_escape") == Progress.DONE and not Progress.get_flag(DONE_FLAG)


func play(map: Node2D) -> void:
	var player: Node2D = map.get_node("Player")
	var companion: Node2D = map.get_node("Companion")
	Cutscene.start()
	companion.stop_following()

	# La doyenne monte la route à leur rencontre.
	var elder := Cutscene.spawn_npc(map, "elder", "elder", ELDER_START, "up")
	await Cutscene.walk(elder, [ELDER_MEET], 40.0)
	elder.face("up")
	player.face("down")
	companion.face("down")
	await Cutscene.talk("ch7_elder_rescue_a")

	# Elle les emmène sur la place (sans diagonale : la caméra tremblerait).
	await Cutscene.walk(elder, [Vector2(ELDER_MEET.x, ELDER_SPOT.y), ELDER_SPOT], 40.0)
	await Cutscene.walk_together([
		[player, [Vector2(PLAYER_SPOT.x, player.position.y), PLAYER_SPOT]],
		[companion, [Vector2(COMPANION_SPOT.x, companion.position.y), COMPANION_SPOT]],
	])
	elder.face("right")
	player.face("left")
	companion.face("left")
	await Cutscene.wait(0.3)
	await Cutscene.talk("ch7_elder_rescue_b")

	# Fin du dialogue : le drapeau "ch7_elder_met" fait apparaître la doyenne de la carte à la même place.
	elder.queue_free()
	player.reset_trail(companion.FOLLOW_DISTANCE)
	companion.follow(player)
	Cutscene.finish()
