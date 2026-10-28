# Chapitre 7 : le Raid quitte Windleaf par la forêt.
# Après la scène du soldat dégrisé (quête "ch7_sober_soldier" terminée, la perle était violette) :
# le capitaine annonce le départ, la doyenne descend de la place pour prévenir que le passage est dangereux
# en cette saison (dialogues/ch7_departure.json) ; le Raid ne l'écoute pas et part par la route du haut.
# Les soldats disparaissent du camp (drapeau "ch7_raid_left") ; quête "ch7_follow_raid" : les suivre dans la forêt.
extends Node

const QUEST := "ch7_sober_soldier"
const DONE_FLAG := "ch7_raid_left"
const RAID := ["Raid_captain", "Raid_soldier_1", "Raid_soldier_2", "Raid_soldier_3"]

# Positions (en pixels). Les jumeaux se rangent à droite de la route, au-dessus du potager ; le capitaine
# vient au bord de la route ; la doyenne descend de la place. Marches sans diagonale (la caméra tremblerait).
const PLAYER_SPOT := Vector2(456, 396)
const COMPANION_SPOT := Vector2(480, 396)
const CAPTAIN_SPOT := Vector2(376, 412)
const ELDER_START := Vector2(424, 230)
const ELDER_SPOT := Vector2(424, 380)
# Le Raid remonte la route (colonnes 23 à 26) et sort par le haut de la carte.
const ROAD_X := [376, 392, 408, 400]
const ROAD_Y := 476.0
const EXIT_Y := -40.0


func _ready() -> void:
	Progress.quest_completed.connect(_on_quest_completed)


func _on_quest_completed(quest_id: String) -> void:
	if quest_id == QUEST and should_play():
		play.call_deferred(get_parent().get_parent())


func should_play() -> bool:
	return Progress.get_state(QUEST) == Progress.DONE and not Progress.get_flag(DONE_FLAG)


func play(map: Node2D) -> void:
	var player: Node2D = map.get_node("Player")
	var companion: Node2D = map.get_node("Companion")
	var raid: Array[Node2D] = []
	for npc_name in RAID:
		raid.append(map.get_node(npc_name) as Node2D)
	var captain := raid[0]
	Cutscene.start()

	# Les jumeaux se rangent au bord de la route ; le capitaine s'avance.
	companion.stop_following()
	await Cutscene.walk_together([
		[player, [Vector2(player.position.x, PLAYER_SPOT.y), PLAYER_SPOT]],
		[companion, [Vector2(companion.position.x, COMPANION_SPOT.y), COMPANION_SPOT]],
		[captain, [Vector2(captain.position.x, ROAD_Y), Vector2(CAPTAIN_SPOT.x, ROAD_Y), CAPTAIN_SPOT]],
	])
	captain.face("right")
	player.face("left")
	companion.face("left")

	# La doyenne descend de la place.
	var elder := Cutscene.spawn_npc(map, "elder", "elder", ELDER_START, "down")
	await Cutscene.walk(elder, [ELDER_SPOT], 40.0)
	elder.face("down")
	await Cutscene.wait(0.3)
	await Cutscene.talk("ch7_departure")

	# La doyenne repart vers la place ; le Raid remonte la route et quitte le village.
	var walks := [[elder, [ELDER_START]]]
	for i in raid.size():
		var soldier := raid[i]
		var x: float = ROAD_X[i]
		if i == 0:
			walks.append([soldier, [Vector2(x, soldier.position.y), Vector2(x, EXIT_Y)]])
		else:
			walks.append([soldier, [Vector2(soldier.position.x, ROAD_Y), Vector2(x, ROAD_Y), Vector2(x, EXIT_Y)]])
	await Cutscene.walk_together(walks)
	elder.queue_free()
	Progress.set_flag(DONE_FLAG)

	player.reset_trail(companion.FOLLOW_DISTANCE)
	companion.follow(player)
	Cutscene.finish()
	Progress.start_quest("ch7_follow_raid")
