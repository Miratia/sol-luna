# Chapitre 5, scène 3 : le départ (dans le hall de la fresque).
# Après la cuisinière (quête "ch1_departure"), quand les jumeaux entrent dans le hall : le roi Auberon
# et trois soldats du Raid les attendent devant la fresque. Les jumeaux s'avancent, le dialogue se joue
# (dialogues/ch1_departure.json), puis tout le monde descend le tapis vers la sortie et l'écran passe au noir.
# En attendant Windleaf (étape 4), un carton provisoire « To be continued » s'affiche et le joueur
# se retrouve dans le hall.
# Jouée une seule fois.
extends Node

# Drapeau levé à la fin : la scène ne se rejoue plus.
const DONE_FLAG := "ch1_departure_scene_done"
const QUEST_ID := "ch1_departure"

# Positions dans le hall (en pixels). Le tapis central est entre x = 288 et x = 352 (milieu : 320).
const KING_POSITION := Vector2(320, 150)        # devant la fresque, au bout du tapis
const CAPTAIN_POSITION := Vector2(360, 156)     # à droite du roi
const SOLDIER_1_POSITION := Vector2(276, 172)   # de part et d'autre du tapis
const SOLDIER_2_POSITION := Vector2(364, 180)
const PLAYER_SPOT := Vector2(308, 214)          # les jumeaux, face au roi
const COMPANION_SPOT := Vector2(332, 214)
# Tout le monde descend le tapis et s'arrête avant la porte du bas (qui changerait de carte).
const EXIT_Y := 340.0
# Où le joueur se retrouve après le carton provisoire.
const PLAYER_AFTER := Vector2(320, 260)


# La carte demande si la scène doit être jouée (voir map.gd).
func should_play() -> bool:
	return Progress.get_state(QUEST_ID) == Progress.ACTIVE and not Progress.get_flag(DONE_FLAG)


func play(map: Node2D) -> void:
	var player: Node2D = map.get_node("Player")
	var companion: Node2D = map.get_node("Companion")
	Cutscene.start()
	Progress.set_flag(DONE_FLAG)

	# Le roi et le Raid attendent devant la fresque.
	var king := Cutscene.spawn_npc(map, "auberon", "auberon", KING_POSITION, "down")
	var captain := Cutscene.spawn_npc(map, "soldier", "raid_captain", CAPTAIN_POSITION, "down")
	var soldier_1 := Cutscene.spawn_npc(map, "soldier", "", SOLDIER_1_POSITION, "right")
	var soldier_2 := Cutscene.spawn_npc(map, "soldier", "", SOLDIER_2_POSITION, "left")

	# Les jumeaux s'avancent jusqu'à eux.
	companion.stop_following()
	await Cutscene.walk_together([[player, [PLAYER_SPOT]], [companion, [COMPANION_SPOT]]])
	player.face("up")
	companion.face("up")
	await Cutscene.wait(0.3)

	await Cutscene.talk("ch1_departure")

	# Tout le monde descend le tapis vers la sortie, puis l'écran passe au noir.
	await Cutscene.wait(0.3)
	await Cutscene.walk_together([
		[player, [Vector2(PLAYER_SPOT.x, EXIT_Y)]],
		[companion, [Vector2(COMPANION_SPOT.x, EXIT_Y)]],
		# Les soldats passent sur les côtés du tapis, sans gêner les jumeaux.
		[captain, [Vector2(372, 200), Vector2(372, EXIT_Y - 20)]],
		[soldier_1, [Vector2(268, 190), Vector2(268, EXIT_Y - 30)]],
		[soldier_2, [Vector2(388, 190), Vector2(388, EXIT_Y - 40)]],
	])
	await Game.fade_to(1.0)

	# Provisoire, en attendant Windleaf : retour dans le hall (caché par le noir), puis un carton.
	for npc in [king, captain, soldier_1, soldier_2]:
		npc.queue_free()
	player.position = PLAYER_AFTER
	companion.position = PLAYER_AFTER + Vector2(0, -20)
	player.face("down")
	player.reset_trail(companion.FOLLOW_DISTANCE)
	companion.follow(player)
	# Le carton a son propre fond noir : on retire le noir de Game dès qu'il est affiché,
	# sinon il cacherait le carton (il est au-dessus).
	get_tree().create_timer(0.05).timeout.connect(Game.fade_to.bind(0.0))
	await Cutscene.title_card("to_be_continued")
	Progress.complete_quest(QUEST_ID)
	Cutscene.finish()
