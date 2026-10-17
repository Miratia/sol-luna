# Acte II, chapitre 6 : l'arrivée à Windleaf (dans le village).
# Juste après la scène du départ : carton « Act II - Scene I », puis les jumeaux entrent par le portail
# du village avec le Raid. Les jumeaux montent jusqu'à la place ; le Raid s'installe au camp (à gauche),
# où ses soldats restent ensuite (personnages de décor de la carte : Raid_captain, Raid_soldier_1...).
# Jouée une seule fois.
extends Node

# Drapeau levé à la fin : la scène ne se rejoue plus.
const DONE_FLAG := "ch6_arrival_scene_done"
# Les soldats du Raid posés au camp sur la carte (cachés pendant la scène, le temps que le Raid y arrive).
const CAMP_NPCS := ["Raid_captain", "Raid_soldier_1", "Raid_soldier_2", "Raid_soldier_3"]

# Positions dans le village (en pixels). Le portail est en bas, au milieu (case 20, 27).
const PLAYER_START := Vector2(304, 424)        # dans le portail
const COMPANION_START := Vector2(328, 424)
const PLAYER_AT_SQUARE := Vector2(304, 250)    # sur la place, au centre du village
const COMPANION_AT_SQUARE := Vector2(328, 250)
# Le Raid entre derrière les jumeaux, puis tourne à gauche vers le camp.
const RAID_START := [Vector2(298, 448), Vector2(322, 448), Vector2(298, 468), Vector2(322, 468)]
const TURN_Y := 334.0


func should_play() -> bool:
	return Progress.get_flag("ch1_departure_scene_done") and not Progress.get_flag(DONE_FLAG)


func play(map: Node2D) -> void:
	var player: Node2D = map.get_node("Player")
	var companion: Node2D = map.get_node("Companion")
	Cutscene.start()
	Progress.set_flag(DONE_FLAG)

	# Les soldats du camp sont cachés : le Raid qui entre va prendre leur place.
	var camp: Array[Node2D] = []
	for npc_name in CAMP_NPCS:
		var npc := map.get_node(npc_name) as Node2D
		npc.visible = false
		camp.append(npc)

	companion.stop_following()
	player.position = PLAYER_START
	companion.position = COMPANION_START
	player.face("up")
	companion.face("up")
	var raid: Array[Node2D] = []
	for i in camp.size():
		var frames := "soldier"
		raid.append(Cutscene.spawn_npc(map, frames, "", RAID_START[i], "up"))

	# Carton de titre (l'écran est noir, puis s'ouvre sur le portail).
	await Cutscene.title_card("act2_scene1")

	# Tout le monde entre : les jumeaux montent jusqu'à la place, le Raid tourne vers le camp.
	var walks := [
		[player, [PLAYER_AT_SQUARE]],
		[companion, [COMPANION_AT_SQUARE]],
	]
	for i in raid.size():
		var spot: Vector2 = camp[i].position
		walks.append([raid[i], [Vector2(RAID_START[i].x, TURN_Y), Vector2(spot.x, TURN_Y), spot]])
	await Cutscene.walk_together(walks)

	# Le Raid est au camp : on remet les soldats de la carte à leur place.
	for i in raid.size():
		raid[i].queue_free()
		camp[i].visible = true
	player.face("down")
	await Cutscene.walk(companion, [player.position + Vector2(0, -20)])
	player.reset_trail(companion.FOLLOW_DISTANCE)
	companion.follow(player)
	Cutscene.finish()
