# Acte II, chapitre 6 : l'arrivée à Windleaf (dans le village).
# Juste après la scène du départ : carton « Act II - Scene I », puis les jumeaux entrent par le portail
# du village avec le Raid. Les jumeaux montent jusqu'à la place ; le Raid s'installe au camp (en bas à gauche),
# où ses soldats restent ensuite (personnages de décor de la carte : Raid_captain, Raid_soldier_1...).
# Jouée une seule fois.
extends Node

# Drapeau levé à la fin : la scène ne se rejoue plus.
const DONE_FLAG := "ch6_arrival_scene_done"
# Les soldats du Raid posés au camp sur la carte (cachés pendant la scène, le temps que le Raid y arrive).
const CAMP_NPCS := ["Raid_captain", "Raid_soldier_1", "Raid_soldier_2", "Raid_soldier_3"]

# Positions dans le village (en pixels). On arrive par le bas : le pont sur le ruisseau, puis l'ouverture
# de la palissade (route de 4 cases, colonnes 23 à 26). Le camp du Raid est en bas, à gauche de la route.
const PLAYER_START := Vector2(384, 588)        # au bout du pont
const COMPANION_START := Vector2(408, 588)
const PLAYER_AT_SQUARE := Vector2(384, 348)    # sur la place, devant le puits
const COMPANION_AT_SQUARE := Vector2(408, 348)
# Le Raid entre derrière les jumeaux, puis tourne à gauche vers le camp (entre le feu et la palissade).
const RAID_START := [Vector2(378, 612), Vector2(402, 612), Vector2(378, 632), Vector2(402, 632)]
const TURN_Y := 476.0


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
